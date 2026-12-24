// Pure Dart: no Flutter imports, so `tools/validate_content.dart` can use it
// with `dart run`.

/// CEFR levels of the language-word categories.
enum CefrLevel {
  a1('A1'),
  a2('A2'),
  b1('B1'),
  b2('B2'),
  c1('C1');

  const CefrLevel(this.code);
  final String code;

  static CefrLevel? tryParse(Object? code) {
    for (final level in values) {
      if (level.code == code) return level;
    }
    return null;
  }
}

/// How a category's items are shaped.
enum ContentKind {
  /// `word`, `level`, `meaning{}`, `example{}`.
  word,

  /// `text{}`, `detail{}`.
  text,

  /// `term` (the same in every language: a command, a formula, a Turkish
  /// proverb), `text{}` (what it means) and `detail{}`.
  term,
}

/// How the interests list is grouped.
enum CategoryGroup {
  languages,
  software,
  knowledge,
  mind,

  /// The user's own list; it has no bundled content.
  mine,
}

/// Grammatical gender of a noun in German, Spanish or French.
enum GrammaticalGender {
  masculine('m'),
  feminine('f'),
  neuter('n');

  const GrammaticalGender(this.code);
  final String code;

  static GrammaticalGender? tryParse(Object? code) {
    for (final g in values) {
      if (g.code == code) return g;
    }
    return null;
  }
}

/// A string in several languages, keyed by language code (`tr`, `en`, ...).
class LocalizedText {
  const LocalizedText(this.values);

  final Map<String, String> values;

  /// The text in [language], falling back to English, then to any value.
  String resolve(String language) =>
      values[language] ?? values['en'] ?? values.values.first;

  bool get isEmpty => values.values.every((v) => v.trim().isEmpty);

  bool has(String language) => (values[language] ?? '').trim().isNotEmpty;
}

/// One piece of daily content.
sealed class ContentItem {
  const ContentItem({
    required this.id,
    required this.categoryId,
    this.isPremium = false,
  });

  final String id;
  final String categoryId;

  /// Reserved for a future premium tier. Everything is free for now.
  final bool isPremium;

  /// Whether it can be marked "I know this" / "show again".
  bool get canMark => ContentCatalog.byId(categoryId)?.canMark ?? false;
}

final class WordItem extends ContentItem {
  const WordItem({
    required super.id,
    required super.categoryId,
    super.isPremium,
    required this.word,
    required this.level,
    required this.meaning,
    required this.example,
    this.language = 'en',
    this.syllables,
    this.ipa,
    this.partOfSpeech,
    this.article,
    this.gender,
  });

  /// The word or phrase, in [language], without its article.
  final String word;

  /// The language of [word] and of the example sentence (`en`, `de`, ...).
  final String language;
  final CefrLevel level;

  /// Meaning of the word in each interface language. In the word's own
  /// language it is a definition, as in a monolingual dictionary.
  final LocalizedText meaning;

  /// Example sentence: the [language] value is the sentence, the other
  /// languages translate it.
  final LocalizedText example;

  /// Optional dictionary details: "re·sil·ient", "rɪˈzɪliənt" (without
  /// slashes) and the part of speech.
  final String? syllables;
  final String? ipa;
  final PartOfSpeech? partOfSpeech;

  /// Definite article of a noun ("der", "la", "l'") and its gender.
  final String? article;
  final GrammaticalGender? gender;

  /// The word as it is learned: "der Apfel", "l'arbre", "resilient".
  String get headword => switch (article) {
    null => word,
    final a when a.endsWith("'") => '$a$word',
    final a => '$a $word',
  };
}

enum PartOfSpeech {
  noun('n.'),
  verb('v.'),
  adj('adj.'),
  adv('adv.'),
  phrase('phr.');

  const PartOfSpeech(this.abbreviation);

  /// The English dictionary abbreviation, the same in every language.
  final String abbreviation;

  static PartOfSpeech? tryParse(Object? name) {
    for (final p in values) {
      if (p.name == name) return p;
    }
    return null;
  }
}

final class TextItem extends ContentItem {
  const TextItem({
    required super.id,
    required super.categoryId,
    super.isPremium,
    required this.text,
    required this.detail,
  });

  final LocalizedText text;
  final LocalizedText detail;
}

final class TermItem extends ContentItem {
  const TermItem({
    required super.id,
    required super.categoryId,
    super.isPremium,
    required this.term,
    required this.text,
    required this.detail,
  });

  /// Written the same in every language: `git stash`, `a² + b² = c²`.
  final String term;
  final LocalizedText text;
  final LocalizedText detail;
}

/// A category the user can subscribe to. Adding one: create
/// `assets/content/<id>.json`, add an entry to [ContentCatalog.categories]
/// and a label in the ARB files.
class ContentCategory {
  const ContentCategory({
    required this.id,
    required this.kind,
    required this.idPrefix,
    required this.group,
    this.language,
    this.isPremium = false,
  });

  final String id;
  final ContentKind kind;
  final CategoryGroup group;

  /// Language of the words of a [ContentKind.word] category, or of the
  /// terms of a [ContentKind.term] category when they are not code
  /// (Turkish proverbs).
  final String? language;

  /// Every item id in this category looks like `<idPrefix>_0001`.
  final String idPrefix;

  /// Reserved for a future premium tier. Everything is free for now.
  final bool isPremium;

  /// Whether its items can be marked "I know this" / "show again".
  bool get canMark => kind == ContentKind.word || group == CategoryGroup.mine;

  String get assetPath => 'assets/content/$id.json';
}

abstract final class ContentCatalog {
  static const englishWords = ContentCategory(
    id: 'english_words',
    kind: ContentKind.word,
    idPrefix: 'en',
    group: CategoryGroup.languages,
    language: 'en',
  );
  static const englishIdioms = ContentCategory(
    id: 'english_idioms',
    kind: ContentKind.word,
    idPrefix: 'ei',
    group: CategoryGroup.languages,
    language: 'en',
  );
  static const germanWords = ContentCategory(
    id: 'german_words',
    kind: ContentKind.word,
    idPrefix: 'de',
    group: CategoryGroup.languages,
    language: 'de',
  );
  static const spanishWords = ContentCategory(
    id: 'spanish_words',
    kind: ContentKind.word,
    idPrefix: 'es',
    group: CategoryGroup.languages,
    language: 'es',
  );
  static const frenchWords = ContentCategory(
    id: 'french_words',
    kind: ContentKind.word,
    idPrefix: 'fr',
    group: CategoryGroup.languages,
    language: 'fr',
  );
  static const softwareTips = ContentCategory(
    id: 'software_tips',
    kind: ContentKind.text,
    idPrefix: 'sw',
    group: CategoryGroup.software,
  );
  static const gitCommands = ContentCategory(
    id: 'git_commands',
    kind: ContentKind.term,
    idPrefix: 'git',
    group: CategoryGroup.software,
  );
  static const linuxCommands = ContentCategory(
    id: 'linux_commands',
    kind: ContentKind.term,
    idPrefix: 'lx',
    group: CategoryGroup.software,
  );
  static const sqlTips = ContentCategory(
    id: 'sql_tips',
    kind: ContentKind.term,
    idPrefix: 'sql',
    group: CategoryGroup.software,
  );
  static const keyboardShortcuts = ContentCategory(
    id: 'keyboard_shortcuts',
    kind: ContentKind.term,
    idPrefix: 'kb',
    group: CategoryGroup.software,
  );
  static const generalKnowledge = ContentCategory(
    id: 'general_knowledge',
    kind: ContentKind.text,
    idPrefix: 'gk',
    group: CategoryGroup.knowledge,
  );
  static const science = ContentCategory(
    id: 'science',
    kind: ContentKind.text,
    idPrefix: 'sc',
    group: CategoryGroup.knowledge,
  );
  static const space = ContentCategory(
    id: 'space',
    kind: ContentKind.text,
    idPrefix: 'sp',
    group: CategoryGroup.knowledge,
  );
  static const geography = ContentCategory(
    id: 'geography',
    kind: ContentKind.text,
    idPrefix: 'geo',
    group: CategoryGroup.knowledge,
  );
  static const mathFormulas = ContentCategory(
    id: 'math_formulas',
    kind: ContentKind.term,
    idPrefix: 'mf',
    group: CategoryGroup.knowledge,
  );
  static const motivation = ContentCategory(
    id: 'motivation',
    kind: ContentKind.text,
    idPrefix: 'mo',
    group: CategoryGroup.mind,
  );
  static const proverbs = ContentCategory(
    id: 'proverbs',
    kind: ContentKind.term,
    idPrefix: 'pv',
    group: CategoryGroup.mind,
    language: 'tr',
  );
  static const philosophyConcepts = ContentCategory(
    id: 'philosophy_concepts',
    kind: ContentKind.text,
    idPrefix: 'ph',
    group: CategoryGroup.mind,
  );
  static const psychologyConcepts = ContentCategory(
    id: 'psychology_concepts',
    kind: ContentKind.text,
    idPrefix: 'ps',
    group: CategoryGroup.mind,
  );
  static const etymology = ContentCategory(
    id: 'etymology',
    kind: ContentKind.text,
    idPrefix: 'et',
    group: CategoryGroup.mind,
  );

  /// Display and rotation order, grouped by [CategoryGroup].
  static const List<ContentCategory> categories = [
    englishWords,
    englishIdioms,
    germanWords,
    spanishWords,
    frenchWords,
    softwareTips,
    gitCommands,
    linuxCommands,
    sqlTips,
    keyboardShortcuts,
    generalKnowledge,
    science,
    space,
    geography,
    mathFormulas,
    motivation,
    proverbs,
    philosophyConcepts,
    psychologyConcepts,
    etymology,
  ];

  /// The user's own words, quotes and notes. Not in [categories]: its
  /// items come from the phone's storage, not from an asset file.
  static const myList = ContentCategory(
    id: 'my_list',
    kind: ContentKind.text,
    idPrefix: 'my',
    group: CategoryGroup.mine,
  );

  /// Everything the user can select, in rotation order.
  static const List<ContentCategory> selectable = [...categories, myList];

  static ContentCategory? byId(String id) {
    for (final c in selectable) {
      if (c.id == id) return c;
    }
    return null;
  }
}

/// All loaded content, by category id.
class ContentLibrary {
  const ContentLibrary(this.itemsByCategory);

  final Map<String, List<ContentItem>> itemsByCategory;

  /// This library with [items] as the content of [categoryId].
  ContentLibrary withCategory(String categoryId, List<ContentItem> items) =>
      ContentLibrary({...itemsByCategory, categoryId: items});

  List<ContentItem> itemsOf(String categoryId) =>
      itemsByCategory[categoryId] ?? const [];

  ContentItem? findById(String id) {
    for (final items in itemsByCategory.values) {
      for (final item in items) {
        if (item.id == id) return item;
      }
    }
    return null;
  }
}
