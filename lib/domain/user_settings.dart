import '../data/content_models.dart';

/// Where the generated wallpaper is applied.
enum WallpaperTarget {
  lock,
  home,
  both;

  static WallpaperTarget parse(Object? name) =>
      values.firstWhere((t) => t.name == name, orElse: () => both);
}

/// Everything the user picks in onboarding and settings.
class UserSettings {
  const UserSettings({
    this.languageCode,
    this.categoryIds = const [],
    this.levels = const {},
    this.target = WallpaperTarget.both,
    this.styleSurprise = true,
    this.styleFamilies = const [],
    this.styleName,
    this.dailyChangeEnabled = true,
    this.onboardingComplete = false,
  });

  /// Interface and content language; null means "follow the system".
  final String? languageCode;

  /// Selected categories. Rotation follows [ContentCatalog.categories] order.
  final List<String> categoryIds;

  /// CEFR level per word language (`en`, `de`, ...). A language that is
  /// not in the map uses [defaultLevel].
  final Map<String, CefrLevel> levels;
  final WallpaperTarget target;

  /// "Surprise me every day": a different recipe each day from
  /// [styleFamilies] (empty means every family).
  final bool styleSurprise;
  final List<String> styleFamilies;

  /// The one recipe used when [styleSurprise] is off.
  final String? styleName;
  final bool dailyChangeEnabled;
  final bool onboardingComplete;

  /// Level of a language that has no saved level yet.
  static CefrLevel defaultLevel(String language) =>
      language == 'en' ? CefrLevel.b1 : CefrLevel.a1;

  CefrLevel levelFor(String language) =>
      levels[language] ?? defaultLevel(language);

  /// Word languages of the selected categories, in catalog order.
  List<String> get wordLanguages => [
    ...{
      for (final c in ContentCatalog.categories)
        if (c.kind == ContentKind.word &&
            c.language != null &&
            categoryIds.contains(c.id))
          c.language!,
    },
  ];

  UserSettings withLevel(String language, CefrLevel level) =>
      copyWith(levels: {...levels, language: level});

  UserSettings copyWith({
    String? languageCode,
    List<String>? categoryIds,
    Map<String, CefrLevel>? levels,
    WallpaperTarget? target,
    bool? styleSurprise,
    List<String>? styleFamilies,
    String? styleName,
    bool? dailyChangeEnabled,
    bool? onboardingComplete,
  }) => UserSettings(
    languageCode: languageCode ?? this.languageCode,
    categoryIds: categoryIds ?? this.categoryIds,
    levels: levels ?? this.levels,
    target: target ?? this.target,
    styleSurprise: styleSurprise ?? this.styleSurprise,
    styleFamilies: styleFamilies ?? this.styleFamilies,
    styleName: styleName ?? this.styleName,
    dailyChangeEnabled: dailyChangeEnabled ?? this.dailyChangeEnabled,
    onboardingComplete: onboardingComplete ?? this.onboardingComplete,
  );

  Map<String, Object?> toJson() => {
    'languageCode': languageCode,
    'categoryIds': categoryIds,
    'levels': {for (final e in levels.entries) e.key: e.value.code},
    'target': target.name,
    'styleSurprise': styleSurprise,
    'styleFamilies': styleFamilies,
    'styleName': styleName,
    'dailyChangeEnabled': dailyChangeEnabled,
    'onboardingComplete': onboardingComplete,
  };

  factory UserSettings.fromJson(Map<String, Object?> json) => UserSettings(
    languageCode: json['languageCode'] as String?,
    categoryIds: [
      for (final id in (json['categoryIds'] as List<Object?>? ?? const []))
        if (id is String && ContentCatalog.byId(id) != null) id,
    ],
    levels: {
      // Older versions stored one "englishLevel".
      'en': ?CefrLevel.tryParse(json['englishLevel']),
      if (json['levels'] case final Map<String, Object?> saved)
        for (final e in saved.entries) e.key: ?CefrLevel.tryParse(e.value),
    },
    target: WallpaperTarget.parse(json['target']),
    // Older versions stored a "templateId"; the new styles replace it.
    styleSurprise: json['styleSurprise'] as bool? ?? true,
    styleFamilies: [
      for (final id in (json['styleFamilies'] as List<Object?>? ?? const []))
        if (id is String) id,
    ],
    styleName: json['styleName'] as String?,
    dailyChangeEnabled: json['dailyChangeEnabled'] as bool? ?? true,
    onboardingComplete: json['onboardingComplete'] as bool? ?? false,
  );
}
