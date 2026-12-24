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
    this.meaningLanguageCode,
    this.categoryIds = const [],
    this.levels = const {},
    this.target = WallpaperTarget.both,
    this.styleSurprise = true,
    this.styleFamilies = const [],
    this.styleName,
    this.dailyChangeEnabled = true,
    this.onboardingComplete = false,
    this.showProgress = true,
    this.twiceDaily = false,
    this.photoId,
  });

  /// Interface and content language; null means "follow the system".
  final String? languageCode;

  /// Language of word meanings and example translations; null follows the
  /// interface language. A word in this very language gets a definition in
  /// its own language (a monolingual dictionary).
  final String? meaningLanguageCode;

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

  /// Whether the Today screen shows the progress card.
  final bool showProgress;

  /// A second leaf from [eveningHour] on.
  final bool twiceDaily;

  /// The user's own background photo; null draws the style's background.
  final String? photoId;

  static const int eveningHour = 18;

  /// Which leaf of the day belongs to [time]: 0, or 1 in the evening.
  int slotAt(DateTime time) => twiceDaily && time.hour >= eveningHour ? 1 : 0;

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

  /// The meaning language when the interface is in [interfaceLanguage].
  String meaningLanguageFor(String interfaceLanguage) =>
      meaningLanguageCode ?? interfaceLanguage;

  /// True when a word category (with its level) is selected: only then
  /// does the meaning language matter.
  bool get hasWordCategory => wordLanguages.isNotEmpty;

  UserSettings withLanguage(String language) =>
      copyWith(languageCode: language);

  UserSettings withLevel(String language, CefrLevel level) =>
      copyWith(levels: {...levels, language: level});

  UserSettings withPhoto(String? id) => _copy(photoId: id);

  UserSettings copyWith({
    String? languageCode,
    String? meaningLanguageCode,
    List<String>? categoryIds,
    Map<String, CefrLevel>? levels,
    WallpaperTarget? target,
    bool? styleSurprise,
    List<String>? styleFamilies,
    String? styleName,
    bool? dailyChangeEnabled,
    bool? onboardingComplete,
    bool? showProgress,
    bool? twiceDaily,
  }) => _copy(
    languageCode: languageCode,
    meaningLanguageCode: meaningLanguageCode,
    categoryIds: categoryIds,
    levels: levels,
    target: target,
    styleSurprise: styleSurprise,
    styleFamilies: styleFamilies,
    styleName: styleName,
    dailyChangeEnabled: dailyChangeEnabled,
    onboardingComplete: onboardingComplete,
    showProgress: showProgress,
    twiceDaily: twiceDaily,
    photoId: photoId,
  );

  /// [photoId] is always replaced, so that it can become null.
  UserSettings _copy({
    String? languageCode,
    String? meaningLanguageCode,
    List<String>? categoryIds,
    Map<String, CefrLevel>? levels,
    WallpaperTarget? target,
    bool? styleSurprise,
    List<String>? styleFamilies,
    String? styleName,
    bool? dailyChangeEnabled,
    bool? onboardingComplete,
    bool? showProgress,
    bool? twiceDaily,
    required String? photoId,
  }) => UserSettings(
    languageCode: languageCode ?? this.languageCode,
    meaningLanguageCode: meaningLanguageCode ?? this.meaningLanguageCode,
    categoryIds: categoryIds ?? this.categoryIds,
    levels: levels ?? this.levels,
    target: target ?? this.target,
    styleSurprise: styleSurprise ?? this.styleSurprise,
    styleFamilies: styleFamilies ?? this.styleFamilies,
    styleName: styleName ?? this.styleName,
    dailyChangeEnabled: dailyChangeEnabled ?? this.dailyChangeEnabled,
    onboardingComplete: onboardingComplete ?? this.onboardingComplete,
    showProgress: showProgress ?? this.showProgress,
    twiceDaily: twiceDaily ?? this.twiceDaily,
    photoId: photoId,
  );

  Map<String, Object?> toJson() => {
    'languageCode': languageCode,
    'meaningLanguageCode': meaningLanguageCode,
    'categoryIds': categoryIds,
    'levels': {for (final e in levels.entries) e.key: e.value.code},
    'target': target.name,
    'styleSurprise': styleSurprise,
    'styleFamilies': styleFamilies,
    'styleName': styleName,
    'dailyChangeEnabled': dailyChangeEnabled,
    'onboardingComplete': onboardingComplete,
    'showProgress': showProgress,
    'twiceDaily': twiceDaily,
    'photoId': photoId,
  };

  factory UserSettings.fromJson(Map<String, Object?> json) => UserSettings(
    languageCode: json['languageCode'] as String?,
    meaningLanguageCode: json['meaningLanguageCode'] as String?,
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
    showProgress: json['showProgress'] as bool? ?? true,
    twiceDaily: json['twiceDaily'] as bool? ?? false,
    photoId: json['photoId'] as String?,
  );
}
