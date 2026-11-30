// Validates the real files in assets/content with the app's own rules,
// so CI fails if a content edit breaks the schema.

import 'dart:convert';
import 'dart:io';

import 'package:dayleaf/data/content_models.dart';
import 'package:dayleaf/data/content_repository.dart';
import 'package:dayleaf/data/content_schema.dart';
import 'package:dayleaf/l10n/gen/app_localizations.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

final languages = AppLocalizations.supportedLocales
    .map((l) => l.languageCode)
    .toList();

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  final results = [
    for (final category in ContentCatalog.categories)
      validateCategory(
        category,
        jsonDecode(File(category.assetPath).readAsStringSync()),
        languages: languages,
      ),
  ];

  for (final r in results) {
    group(r.category.id, () {
      test('has no validation issues', () {
        expect(r.issues, isEmpty, reason: r.issues.join('\n'));
      });
      final minimum = _original.contains(r.category.id) ? 100 : 60;
      test('has at least $minimum items', () {
        expect(r.items.length, greaterThanOrEqualTo(minimum));
      });
    });
  }

  test('ids are unique across categories', () {
    expect(validateAcrossCategories(results), isEmpty);
  });

  test('every CEFR level has words in each language', () {
    for (final r in results) {
      if (r.category.kind != ContentKind.word) continue;
      final words = r.items.whereType<WordItem>();
      final levels = {for (final w in words) w.level};
      // Idioms start at A2; the word lists cover every level.
      final wanted = r.category == ContentCatalog.englishIdioms
          ? CefrLevel.values.skip(1)
          : CefrLevel.values;
      expect(levels.containsAll(wanted), isTrue, reason: r.category.id);
      expect(words.every((w) => w.language == r.category.language), isTrue);
    }
  });

  test('everything is free for now', () {
    expect(ContentCatalog.categories.where((c) => c.isPremium), isEmpty);
    expect(results.expand((r) => r.items).where((i) => i.isPremium), isEmpty);
  });

  test('repository loads all categories from the asset bundle', () async {
    final repo = ContentRepository(bundle: rootBundle, languages: languages);
    final library = await repo.load();
    for (final c in ContentCatalog.categories) {
      expect(
        library.itemsOf(c.id),
        hasLength(greaterThanOrEqualTo(60)),
        reason: c.id,
      );
    }
    expect(repo.issues, isEmpty);
    expect(library.findById('en_0013'), isA<WordItem>());
  });
}

/// The four categories of the first version, grown to 100 items each.
const _original = {
  'english_words',
  'software_tips',
  'general_knowledge',
  'motivation',
};
