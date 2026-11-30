import 'package:dayleaf/data/content_models.dart';
import 'package:dayleaf/data/content_repository.dart';
import 'package:dayleaf/domain/user_settings.dart';
import 'package:dayleaf/l10n/gen/app_localizations.dart';
import 'package:dayleaf/ui/widgets/style_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import '../helpers/samples.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final en = lookupAppLocalizations(const Locale('en'));
  final tr = lookupAppLocalizations(const Locale('tr'));
  final book = loadStyleBook();
  late ContentLibrary library;

  setUpAll(() async {
    library = await ContentRepository(
      bundle: rootBundle,
      languages: const ['en', 'tr'],
    ).load();
  });

  test('every style has a translated, unique name in both languages', () {
    for (final l10n in [en, tr]) {
      final names = <String>{};
      for (final r in book.recipes) {
        final label = recipeLabel(l10n, book, r);
        // The select message falls back to the raw key when a variant has
        // no translation; a raw key contains "_" or is all lowercase.
        final variant = l10n.styleVariant(recipeVariant(r));
        expect(variant, isNot(recipeVariant(r)), reason: r.name);
        expect(names.add(label), isTrue, reason: 'duplicate $label');
      }
    }
    final ivory = book.byName('dictionary_ivory')!;
    expect(recipeLabel(tr, book, ivory), 'Sözlük · Fildişi');
    expect(recipeLabel(en, book, ivory), 'Dictionary · Ivory');
  });

  // Regression: the previews said "ENGLISH WORD" above a motivation line.
  test('the preview shows an item of the badge category', () {
    for (final c in ContentCatalog.categories) {
      final sample = previewSample(
        library: library,
        categoryId: c.id,
        level: CefrLevel.b2,
        l10n: en,
      );
      expect(sample.categoryId, c.id);
      final item = library
          .itemsOf(c.id)
          .firstWhere(
            (i) =>
                sample.title ==
                switch (i) {
                  WordItem() => i.headword,
                  TextItem() => i.text.resolve('en'),
                  TermItem() => i.term,
                },
          );
      if (item is WordItem) expect(item.level, CefrLevel.b2);
    }
  });

  test('before the content loads the sample is a motivation line', () {
    final sample = previewSample(
      library: null,
      categoryId: 'english_words',
      level: CefrLevel.b1,
      l10n: en,
    );
    expect(sample.badge, 'Motivation');
  });

  test("a family previews one of the user's interests it suits", () {
    final terminal = book.families.firstWhere((f) => f.id == 'terminal');
    expect(
      previewCategory(
        terminal,
        const UserSettings(categoryIds: ['english_words', 'motivation']),
      ),
      'english_words',
    );
    expect(
      previewCategory(
        terminal,
        const UserSettings(categoryIds: ['motivation']),
      ),
      'software_tips',
    );
  });

  test('family toggling: empty means all, the last one stays', () {
    final all = [for (final f in book.families) f.id];
    final withoutRiso = toggleFamily(book, const [], 'riso')!;
    expect(withoutRiso, [
      for (final id in all)
        if (id != 'riso') id,
    ]);
    expect(toggleFamily(book, withoutRiso, 'riso'), isEmpty);
    expect(toggleFamily(book, const ['riso'], 'riso'), isNull);
  });

  test('settings summary and recipe names', () {
    expect(
      styleSummary(tr, book, const UserSettings()),
      'Sürpriz · bütün aileler',
    );
    expect(
      styleSummary(
        tr,
        book,
        const UserSettings(styleFamilies: ['riso', 'terminal']),
      ),
      'Sürpriz · 2 aile',
    );
    expect(
      styleSummary(
        tr,
        book,
        const UserSettings(styleSurprise: false, styleName: 'terminal_ocean'),
      ),
      'Terminal · Okyanus',
    );
  });
}
