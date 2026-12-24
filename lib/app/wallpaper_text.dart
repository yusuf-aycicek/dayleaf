import '../core/clock.dart';
import '../data/content_models.dart';
import '../l10n/gen/app_localizations.dart';
import '../rendering/wallpaper_content.dart';
import 'daily_wallpaper_service.dart' show categoryLabel;

/// Date texts of [day] in the language of [l10n]. Month and weekday names
/// come from the ARB files, so this works in the background engine too
/// (no date-format data to load).
WallpaperLabels wallpaperLabels(AppLocalizations l10n, int day) {
  final date = dateOfDayIndex(day);
  final months = l10n.wpMonths.split(',');
  final weekdays = l10n.wpWeekdays.split(',');
  final dayOfYear = date.difference(DateTime.utc(date.year)).inDays + 1;
  final daysInYear = DateTime.utc(date.year + 1)
      .difference(DateTime.utc(date.year))
      .inDays;
  final month = months[date.month - 1].trim();
  return WallpaperLabels(
    longDate: l10n.wpLongDate(date.day, month, date.year),
    year: date.year,
    month: month,
    weekday: weekdays[date.weekday - 1].trim(),
    dayOfMonth: date.day,
    dayOfYear: dayOfYear,
    daysInYear: daysInYear,
    dayOfYearText: l10n.wpDayOfYear(dayOfYear),
    daysLeftText: l10n.wpDaysLeft(daysInYear - dayOfYear),
    wordOfDay: l10n.wpWordOfDay,
    keyLevel: l10n.wpKeyLevel,
    keyType: l10n.wpKeyType,
    keyMeaning: l10n.wpKeyMeaning,
    keyCategory: l10n.wpKeyCategory,
  );
}

String partOfSpeechName(AppLocalizations l10n, PartOfSpeech p) => switch (p) {
  PartOfSpeech.noun => l10n.posNoun,
  PartOfSpeech.verb => l10n.posVerb,
  PartOfSpeech.adj => l10n.posAdj,
  PartOfSpeech.adv => l10n.posAdv,
  PartOfSpeech.phrase => l10n.posPhrase,
};

String genderName(AppLocalizations l10n, GrammaticalGender g) => switch (g) {
  GrammaticalGender.masculine => l10n.genderMasculine,
  GrammaticalGender.feminine => l10n.genderFeminine,
  GrammaticalGender.neuter => l10n.genderNeuter,
};

/// The wallpaper text of [item] on [day] in the language of [l10n]. Word
/// meanings and example translations are in [meaningLanguage] (default:
/// the language of [l10n]); a word in that very language gets its
/// monolingual definition and no translation.
WallpaperContent wallpaperContentFor(
  ContentItem item, {
  required AppLocalizations l10n,
  required int day,
  String? meaningLanguage,
}) {
  final language = l10n.localeName.split('_').first;
  final meaning = meaningLanguage ?? language;
  final labels = wallpaperLabels(l10n, day);
  final label = categoryLabel(l10n, item.categoryId);
  return switch (item) {
    WordItem() => WallpaperContent(
      language: language,
      categoryId: item.categoryId,
      categoryLabel: label,
      day: day,
      labels: labels,
      level: item.level.code,
      title: item.headword,
      titleLanguage: item.language,
      subtitle: item.meaning.resolve(meaning),
      body: item.example.values[item.language] ?? item.example.resolve(meaning),
      footnote: meaning == item.language ? null : item.example.values[meaning],
      syllables: item.syllables,
      ipa: item.ipa,
      partOfSpeech: switch ((item.partOfSpeech, item.gender)) {
        (null, _) => null,
        (final p?, null) => p.abbreviation,
        (final p?, final g?) => '${p.abbreviation} ${g.code}.',
      },
      partOfSpeechName: switch ((item.partOfSpeech, item.gender)) {
        (null, _) => null,
        (final p?, null) => partOfSpeechName(l10n, p),
        (final p?, final g?) =>
          '${partOfSpeechName(l10n, p)}, ${genderName(l10n, g)}',
      },
    ),
    TextItem() => WallpaperContent(
      language: language,
      categoryId: item.categoryId,
      categoryLabel: label,
      day: day,
      labels: labels,
      title: item.text.resolve(language),
      // An entry of the user's list may have no detail.
      body: item.detail.isEmpty ? null : item.detail.resolve(language),
      bodyIsDetail: true,
    ),
    TermItem() => WallpaperContent(
      language: language,
      categoryId: item.categoryId,
      categoryLabel: label,
      day: day,
      labels: labels,
      title: item.term,
      titleLanguage: ContentCatalog.byId(item.categoryId)?.language ?? 'en',
      body: item.text.resolve(language),
    ),
  };
}
