// Pure Dart: used by the app at startup, by the tests and by
// `dart run tools/validate_content.dart`.

import 'content_models.dart';

/// Upper bounds that keep every item readable on a phone wallpaper.
abstract final class ContentLimits {
  /// The word with its article ("der Apfel").
  static const int word = 24;
  static const int article = 4;
  static const int term = 48;
  static const int meaning = 100;
  static const int example = 160;
  static const int ipa = 40;
  static const int text = 120;
  static const int detail = 220;
}

/// Characters every wallpaper style can draw.
///
/// Display fonts miss many symbols (π, √, IPA), so the renderer falls back
/// to Gentium Book Plus. Printable ASCII plus [extra] are the characters
/// that font was checked to cover; anything else would show as an empty
/// box, so the schema rejects it. To allow a new character, check that
/// Gentium Book Plus has a glyph for it first, then add it here.
abstract final class ContentGlyphs {
  static const String extra =
      '¡£ª«°±²³·º»¼½¾¿ÀÁÂÃÄÆÇÈÉÊËÌÍÎÏÑÒÓÔÕÖ×ÙÚÛÜßàáâãäæçèéêëìíîïðñòóôõö÷ùúûüÿāČēĞğİıŋŒœŞşŸɑɔəɜɝɡɪʃʊʌʒˈˌːΔΣαβγθλμπφ–—‘’“”„…€→√∞∫≈≤≥';

  static final Set<int> _extra = extra.runes.toSet();

  static bool supports(int rune) =>
      (rune >= 0x20 && rune <= 0x7E) || _extra.contains(rune);

  /// The unsupported characters in every string inside [json].
  static Set<String> unsupportedIn(Object? json) => switch (json) {
    final String s => {
      for (final r in s.runes)
        if (!supports(r)) String.fromCharCode(r),
    },
    final Map<String, Object?> m => {
      for (final v in m.values) ...unsupportedIn(v),
    },
    final List<Object?> l => {for (final v in l) ...unsupportedIn(v)},
    _ => const {},
  };
}

enum IssueSeverity { error, warning }

class ContentIssue {
  const ContentIssue(this.severity, this.categoryId, this.itemId, this.message);

  final IssueSeverity severity;
  final String categoryId;

  /// Null when the issue concerns the whole file.
  final String? itemId;
  final String message;

  bool get isError => severity == IssueSeverity.error;

  @override
  String toString() =>
      '[${severity.name}] $categoryId${itemId == null ? '' : '/$itemId'}: $message';
}

/// Result of validating one category file.
class CategoryValidation {
  CategoryValidation(this.category);

  final ContentCategory category;
  final List<ContentItem> items = [];
  final List<ContentIssue> issues = [];

  /// Ids of items that failed validation and were left out of [items].
  final Set<String> rejectedIds = {};

  bool get hasErrors => issues.any((i) => i.isError);
}

/// Validates the decoded JSON of one category file.
///
/// Items with errors are rejected (not added to [CategoryValidation.items]),
/// so the app can keep running with the valid rest. [languages] are the
/// interface languages; every translatable field must have all of them.
CategoryValidation validateCategory(
  ContentCategory category,
  Object? json, {
  required List<String> languages,
}) {
  final result = CategoryValidation(category);
  void fileError(String message) => result.issues.add(
    ContentIssue(IssueSeverity.error, category.id, null, message),
  );

  if (json is! Map<String, Object?>) {
    fileError('root must be a JSON object');
    return result;
  }
  if (json['category'] != category.id) {
    fileError('"category" must be "${category.id}", found ${json['category']}');
  }
  if (json['kind'] != category.kind.name) {
    fileError('"kind" must be "${category.kind.name}", found ${json['kind']}');
  }
  final filePremium = json['isPremium'];
  if (filePremium is! bool) {
    fileError('"isPremium" must be true or false');
  } else if (filePremium != category.isPremium) {
    fileError(
      '"isPremium" is $filePremium, the catalog says ${category.isPremium}',
    );
  }
  final items = json['items'];
  if (items is! List<Object?>) {
    fileError('"items" must be a list');
    return result;
  }

  final idPattern = RegExp('^${RegExp.escape(category.idPrefix)}_\\d{4}\$');
  final seenIds = <String>{};
  final seenTexts = <String, String>{};

  for (var index = 0; index < items.length; index++) {
    final raw = items[index];
    final label = raw is Map && raw['id'] is String
        ? raw['id'] as String
        : '#${index + 1}';
    final itemIssues = <ContentIssue>[];
    void error(String m) => itemIssues.add(
      ContentIssue(IssueSeverity.error, category.id, label, m),
    );
    void warning(String m) => itemIssues.add(
      ContentIssue(IssueSeverity.warning, category.id, label, m),
    );

    if (raw is! Map<String, Object?>) {
      error('item must be an object');
      result.issues.addAll(itemIssues);
      continue;
    }

    final id = raw['id'];
    if (id is! String || !idPattern.hasMatch(id)) {
      error('"id" must look like ${category.idPrefix}_0001');
    } else if (!seenIds.add(id)) {
      error('duplicate id');
    }

    final premium = raw['isPremium'];
    if (premium != null && premium is! bool) {
      error('"isPremium" must be true or false');
    }

    final allowedKeys = switch (category.kind) {
      ContentKind.word => {
        'id',
        'level',
        'word',
        'meaning',
        'example',
        'syllables',
        'ipa',
        'pos',
        'article',
        'gender',
        'isPremium',
      },
      ContentKind.text => {'id', 'text', 'detail', 'isPremium'},
      ContentKind.term => {'id', 'term', 'text', 'detail', 'isPremium'},
    };
    for (final key in raw.keys) {
      if (!allowedKeys.contains(key)) {
        warning('unknown field "$key" is ignored');
      }
    }

    LocalizedText? localized(
      String field,
      int maxLength, {
      List<String>? required,
    }) {
      final value = raw[field];
      if (value is! Map<String, Object?>) {
        error('"$field" must be an object of translations');
        return null;
      }
      final map = <String, String>{};
      for (final MapEntry(:key, value: text) in value.entries) {
        if (text is! String) {
          error('"$field.$key" must be a string');
          continue;
        }
        final trimmed = text.trim();
        if (trimmed.isEmpty) continue;
        if (trimmed.length > maxLength) {
          error(
            '"$field.$key" is ${trimmed.length} characters, limit is $maxLength',
          );
        }
        map[key] = trimmed;
      }
      for (final language in required ?? languages) {
        if (!map.containsKey(language)) {
          error('missing translation "$field.$language"');
        }
      }
      return LocalizedText(map);
    }

    String? duplicateKey;
    ContentItem? item;
    switch (category.kind) {
      case ContentKind.word:
        final word = raw['word'];
        final level = CefrLevel.tryParse(raw['level']);
        final wordLanguage = category.language ?? 'en';
        final article = raw['article'];
        final gender = raw['gender'];
        if (article != null &&
            (article is! String ||
                article.trim().isEmpty ||
                article.length > ContentLimits.article)) {
          error(
            '"article" must be a short string such as "der", "la" or "l\'"',
          );
        }
        if (gender != null && GrammaticalGender.tryParse(gender) == null) {
          error('"gender" must be one of m, f, n');
        }
        if (wordLanguage != 'en' &&
            raw['pos'] == 'noun' &&
            (article == null || gender == null)) {
          error('nouns in "$wordLanguage" need "article" and "gender"');
        }
        if (word is! String || word.trim().isEmpty) {
          error('"word" is required');
        } else if (word.trim().length +
                (article is String ? article.length + 1 : 0) >
            ContentLimits.word) {
          error(
            '"word" with its article is longer than ${ContentLimits.word} characters',
          );
        }
        if (level == null) {
          error(
            '"level" must be one of ${CefrLevel.values.map((l) => l.code).join(', ')}',
          );
        }
        // Every interface language may show the word, so the meaning is
        // needed in all of them, including the word's own language: there
        // it is a definition, as in a monolingual dictionary.
        final meaning = localized(
          'meaning',
          ContentLimits.meaning,
          required: {wordLanguage, ...languages}.toList(),
        );
        // A definition that only repeats the word is a placeholder.
        if (meaning != null &&
            word is String &&
            meaning.has(wordLanguage) &&
            _normalize(meaning.values[wordLanguage]!) == _normalize(word)) {
          error('"meaning.$wordLanguage" must define the word, not repeat it');
        }
        // The example sentence is in the word's language; the interface
        // languages translate it.
        final example = localized(
          'example',
          ContentLimits.example,
          required: {wordLanguage, ...languages}.toList(),
        );
        final syllables = raw['syllables'];
        if (syllables != null &&
            (syllables is! String ||
                word is! String ||
                syllables.replaceAll('·', '') != word.trim())) {
          error('"syllables" must be the word split with "·" (re·sil·ient)');
        }
        final ipa = raw['ipa'];
        if (ipa != null &&
            (ipa is! String ||
                ipa.trim().isEmpty ||
                ipa.length > ContentLimits.ipa ||
                ipa.contains('/'))) {
          error(
            '"ipa" must be at most ${ContentLimits.ipa} characters, without slashes',
          );
        }
        final pos = raw['pos'];
        if (pos != null && PartOfSpeech.tryParse(pos) == null) {
          error(
            '"pos" must be one of ${PartOfSpeech.values.map((p) => p.name).join(', ')}',
          );
        }
        if (word is String) duplicateKey = _normalize(word);
        if (itemIssues.every((i) => !i.isError)) {
          item = WordItem(
            id: id as String,
            categoryId: category.id,
            isPremium: premium == true,
            word: (word as String).trim(),
            level: level!,
            meaning: meaning!,
            example: example!,
            language: wordLanguage,
            syllables: syllables as String?,
            ipa: (ipa as String?)?.trim(),
            partOfSpeech: PartOfSpeech.tryParse(pos),
            article: (article as String?)?.trim(),
            gender: GrammaticalGender.tryParse(gender),
          );
        }
      case ContentKind.text:
        final text = localized('text', ContentLimits.text);
        final detail = localized('detail', ContentLimits.detail);
        if (text != null && text.has('en')) {
          duplicateKey = _normalize(text.values['en']!);
        }
        if (itemIssues.every((i) => !i.isError)) {
          item = TextItem(
            id: id as String,
            categoryId: category.id,
            isPremium: premium == true,
            text: text!,
            detail: detail!,
          );
        }
      case ContentKind.term:
        final term = raw['term'];
        if (term is! String || term.trim().isEmpty) {
          error('"term" is required');
        } else if (term.trim().length > ContentLimits.term) {
          error(
            '"term" is ${term.trim().length} characters, limit is ${ContentLimits.term}',
          );
        }
        final text = localized('text', ContentLimits.text);
        final detail = localized('detail', ContentLimits.detail);
        if (term is String) duplicateKey = term.trim().toLowerCase();
        if (itemIssues.every((i) => !i.isError)) {
          item = TermItem(
            id: id as String,
            categoryId: category.id,
            isPremium: premium == true,
            term: (term as String).trim(),
            text: text!,
            detail: detail!,
          );
        }
    }

    final unsupported = ContentGlyphs.unsupportedIn(raw);
    if (unsupported.isNotEmpty) {
      error(
        'no font can draw ${unsupported.map((c) => '"$c"').join(' ')}'
        ' (see ContentGlyphs)',
      );
      item = null;
    }

    if (duplicateKey != null) {
      final previous = seenTexts[duplicateKey];
      if (previous != null) {
        error('same content as $previous');
        item = null;
      } else {
        seenTexts[duplicateKey] = label;
      }
    }

    result.issues.addAll(itemIssues);
    if (item != null) {
      result.items.add(item);
    } else if (id is String) {
      result.rejectedIds.add(id);
    }
  }
  return result;
}

/// Checks that ids are unique across categories (prefixes normally
/// guarantee it, but a copy-pasted id would slip through per-file checks).
List<ContentIssue> validateAcrossCategories(
  Iterable<CategoryValidation> results,
) {
  final owner = <String, String>{};
  final issues = <ContentIssue>[];
  for (final result in results) {
    for (final item in result.items) {
      final other = owner[item.id];
      if (other != null && other != result.category.id) {
        issues.add(
          ContentIssue(
            IssueSeverity.error,
            result.category.id,
            item.id,
            'id is also used in $other',
          ),
        );
      }
      owner[item.id] = result.category.id;
    }
  }
  return issues;
}

String _normalize(String s) => s
    .toLowerCase()
    .replaceAll(RegExp(r'[^\p{L}\p{N}]+', unicode: true), ' ')
    .trim();
