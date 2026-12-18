import 'package:dayleaf/app/daily_wallpaper_service.dart'
    show DailyWallpaperService;
import 'package:dayleaf/app/wallpaper_text.dart';
import 'package:dayleaf/data/content_models.dart';
import 'package:dayleaf/domain/content_selector.dart';
import 'package:dayleaf/domain/progress.dart';
import 'package:dayleaf/domain/user_settings.dart';
import 'package:flutter_test/flutter_test.dart';

import '../helpers/samples.dart';

/// Every interface language × every language category: the category is
/// offered, today's word comes from it, and its meaning and translation
/// are in the right language.
void main() {
  final items = realItems();
  final library = ContentLibrary({
    for (final c in ContentCatalog.categories)
      c.id: [
        for (final i in items)
          if (i.categoryId == c.id) i,
      ],
  });
  final wordCategories = [
    for (final c in ContentCatalog.categories)
      if (c.kind == ContentKind.word) c,
  ];

  test('the five language categories are the word categories', () {
    expect(wordCategories.map((c) => c.id), [
      'english_words',
      'english_idioms',
      'german_words',
      'spanish_words',
      'french_words',
    ]);
  });

  test('every word has a meaning in every language, its own included', () {
    for (final w in items.whereType<WordItem>()) {
      for (final lang in {w.language, ...appLanguages}) {
        expect(w.meaning.has(lang), isTrue, reason: '${w.id} meaning.$lang');
      }
      // In its own language the meaning is a definition, not the word.
      expect(
        w.meaning.values[w.language]!.toLowerCase(),
        isNot(w.word.toLowerCase()),
        reason: w.id,
      );
    }
  });

  for (final ui in appLanguages) {
    for (final c in wordCategories) {
      test('$ui interface × ${c.id}', () {
        final settings = UserSettings(
          languageCode: ui,
          categoryIds: [c.id],
          onboardingComplete: true,
        );
        // Switching to this interface language keeps the category.
        expect(settings.withLanguage(ui).categoryIds, [c.id]);

        final (pick, _) = ContentSelector(library)
            .pickForDay(sampleDay, settings, const ProgressState());
        expect(pick, isNotNull, reason: 'no word for $ui × ${c.id}');
        final word = pick!.item as WordItem;
        expect(word.categoryId, c.id);
        expect(word.language, c.language);
        expect(word.level, settings.levelFor(c.language!));

        final meaningLang = settings.meaningLanguageFor(ui);
        expect(meaningLang, ui, reason: 'meanings follow the interface');
        final content = wallpaperContentFor(
          word,
          l10n: l10nFor(ui),
          day: sampleDay,
          meaningLanguage: meaningLang,
        );
        expect(content.title, word.headword);
        expect(content.titleLanguage, c.language);
        // The exact value in the interface language, never a fallback.
        expect(content.subtitle, word.meaning.values[ui]);
        expect(content.body, word.example.values[c.language]);
        if (ui == c.language) {
          // Monolingual: a definition and no translation of the example.
          expect(content.footnote, isNull);
        } else {
          expect(content.footnote, word.example.values[ui]);
        }

        // An explicit meaning language wins over the interface language.
        for (final chosen in appLanguages) {
          final c2 = wallpaperContentFor(
            word,
            l10n: l10nFor(ui),
            day: sampleDay,
            meaningLanguage: settings
                .copyWith(meaningLanguageCode: chosen)
                .meaningLanguageFor(ui),
          );
          expect(c2.subtitle, word.meaning.values[chosen]);
          expect(
            c2.footnote,
            chosen == c.language ? isNull : word.example.values[chosen],
          );
          // Labels stay in the interface language.
          expect(c2.language, ui);
        }
      });
    }
  }

  test('changing the meaning language changes the applied picture', () {
    const s = UserSettings(languageCode: 'en');
    final a = DailyWallpaperService.applyKey('en_0001', 'x', s, 'en');
    final b = DailyWallpaperService.applyKey(
      'en_0001',
      'x',
      s.copyWith(meaningLanguageCode: 'tr'),
      'en',
    );
    expect(a, isNot(b));
  });
}
