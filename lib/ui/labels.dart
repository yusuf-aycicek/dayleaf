import 'package:flutter/material.dart';

import '../app/daily_wallpaper_service.dart' as service;
import '../data/content_models.dart';
import '../domain/user_settings.dart';
import '../l10n/gen/app_localizations.dart';

/// Localized names for domain values, kept in one place.
extension Labels on AppLocalizations {
  String category(String id) => service.categoryLabel(this, id);

  String categoryDescription(String id) => switch (id) {
    'english_words' => categoryEnglishWordsDescription,
    'english_idioms' => categoryEnglishIdiomsDescription,
    'german_words' => categoryGermanWordsDescription,
    'spanish_words' => categorySpanishWordsDescription,
    'french_words' => categoryFrenchWordsDescription,
    'software_tips' => categorySoftwareTipsDescription,
    'git_commands' => categoryGitCommandsDescription,
    'linux_commands' => categoryLinuxCommandsDescription,
    'sql_tips' => categorySqlTipsDescription,
    'keyboard_shortcuts' => categoryKeyboardShortcutsDescription,
    'general_knowledge' => categoryGeneralKnowledgeDescription,
    'science' => categoryScienceDescription,
    'space' => categorySpaceDescription,
    'geography' => categoryGeographyDescription,
    'math_formulas' => categoryMathFormulasDescription,
    'motivation' => categoryMotivationDescription,
    'proverbs' => categoryProverbsDescription,
    'philosophy_concepts' => categoryPhilosophyConceptsDescription,
    'psychology_concepts' => categoryPsychologyConceptsDescription,
    'etymology' => categoryEtymologyDescription,
    'my_list' => categoryMyListDescription,
    _ => '',
  };

  String group(CategoryGroup g) => switch (g) {
    CategoryGroup.languages => groupLanguages,
    CategoryGroup.software => groupSoftware,
    CategoryGroup.knowledge => groupKnowledge,
    CategoryGroup.mind => groupMind,
    CategoryGroup.mine => categoryMyList,
  };

  /// "German" / "Almanca": the name of a word language in the interface
  /// language.
  String wordLanguage(String code) => switch (code) {
    'en' => wordLanguageEn,
    'de' => wordLanguageDe,
    'es' => wordLanguageEs,
    'fr' => wordLanguageFr,
    _ => code,
  };

  String level(CefrLevel level) => switch (level) {
    CefrLevel.a1 => levelA1,
    CefrLevel.a2 => levelA2,
    CefrLevel.b1 => levelB1,
    CefrLevel.b2 => levelB2,
    CefrLevel.c1 => levelC1,
  };

  String target(WallpaperTarget t) => switch (t) {
    WallpaperTarget.lock => targetLock,
    WallpaperTarget.home => targetHome,
    WallpaperTarget.both => targetBoth,
  };
}

IconData categoryIcon(String id) => switch (id) {
  'english_words' => Icons.translate_rounded,
  'english_idioms' => Icons.format_quote_rounded,
  'german_words' || 'spanish_words' || 'french_words' => Icons.language_rounded,
  'software_tips' => Icons.code_rounded,
  'git_commands' => Icons.merge_type_rounded,
  'linux_commands' => Icons.terminal_rounded,
  'sql_tips' => Icons.storage_rounded,
  'keyboard_shortcuts' => Icons.keyboard_outlined,
  'general_knowledge' => Icons.lightbulb_outline_rounded,
  'science' => Icons.science_outlined,
  'space' => Icons.rocket_launch_outlined,
  'geography' => Icons.public_rounded,
  'math_formulas' => Icons.functions_rounded,
  'motivation' => Icons.wb_sunny_outlined,
  'proverbs' => Icons.auto_stories_outlined,
  'philosophy_concepts' => Icons.psychology_alt_outlined,
  'psychology_concepts' => Icons.psychology_outlined,
  'etymology' => Icons.history_edu_outlined,
  'my_list' => Icons.edit_note_rounded,
  _ => Icons.category_outlined,
};

IconData targetIcon(WallpaperTarget t) => switch (t) {
  WallpaperTarget.lock => Icons.lock_outline_rounded,
  WallpaperTarget.home => Icons.home_outlined,
  WallpaperTarget.both => Icons.smartphone_rounded,
};

/// The language word meanings are shown in: the user's choice, else the
/// interface language.
String meaningLanguageOf(BuildContext context, UserSettings? settings) =>
    settings?.meaningLanguageCode ??
    Localizations.localeOf(context).languageCode;

/// Language names are shown in their own language.
/// A language's own name ("Türkçe", "English"), read from its ARB file, so
/// adding a language needs no code change here.
String languageName(String code) {
  try {
    return lookupAppLocalizations(Locale(code)).languageNativeName;
  } on FlutterError {
    return code;
  }
}

/// A short, language-neutral code for each category, shown in mono on the
/// interest cards and the Today label.
String categoryCode(String id) => switch (id) {
  'english_words' => 'EN',
  'english_idioms' => 'EN·IDIOM',
  'german_words' => 'DE',
  'spanish_words' => 'ES',
  'french_words' => 'FR',
  'software_tips' => 'DEV',
  'git_commands' => 'GIT',
  'linux_commands' => 'SHELL',
  'sql_tips' => 'SQL',
  'keyboard_shortcuts' => 'KEYS',
  'general_knowledge' => 'GK',
  'science' => 'SCI',
  'space' => 'SPACE',
  'geography' => 'GEO',
  'math_formulas' => 'MATH',
  'motivation' => 'MOTIV',
  'proverbs' => 'TR·SÖZ',
  'philosophy_concepts' => 'PHIL',
  'psychology_concepts' => 'PSY',
  'etymology' => 'ETYM',
  'my_list' => 'MY',
  _ => id.toUpperCase(),
};
