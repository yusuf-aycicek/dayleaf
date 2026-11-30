// Pixel comparisons. Excluded on CI (fonts rasterize differently on Linux).
//   flutter test --tags golden                     run locally
//   flutter test --tags golden --update-goldens    regenerate after a design change
//
// The style catalog: every recipe in assets/styles/recipes.json, rendered
// with a sample of the first category its family suits, saved as
// docs/design/catalog/<recipe name>.png (540x1200, Turkish, 10 Nov 2026).
// Category samples: one image per category in the recipe it is paired
// with, saved as docs/design/catalog/categories/<category>.png.
// Store wallpapers: a few recipes in both languages for the Google Play
// graphics (tools/store/store_graphics.py), saved as
// docs/store/wallpapers/<language>/<recipe>.png.
// Lock screen versions: a few recipes with the short content in the lock
// band, saved as docs/design/catalog/lock/<recipe>.png.
@Tags(['golden'])
library;

import 'dart:io';

import 'package:dayleaf/rendering/layout.dart';
import 'package:dayleaf/rendering/wallpaper_renderer.dart';
import 'package:flutter_test/flutter_test.dart';

import '../helpers/samples.dart';
import 'test_fonts.dart';

const catalogDir = 'docs/design/catalog';
const storeDir = 'docs/store/wallpapers';

/// The recipes on the store graphics, each with the category it shows.
const storeSamples = {
  'riso_pink_blue': 'motivation',
  'terminal_amber': 'software_tips',
  'calendar_classic': 'english_words',
  'bauhaus_classic': 'general_knowledge',
  'notebook_lined': 'english_words',
  'waves_sunset': 'english_idioms',
};

/// The recipe each category sample is shown in: commands in terminal and
/// topographic, formulas in notebook and bauhaus, words in dictionary,
/// proverbs and ideas in risograph and calendar.
/// Lock screen samples, each with the category it shows.
const lockSamples = {
  'dictionary_ivory': 'english_words',
  'terminal_amber': 'git_commands',
  'calendar_classic': 'proverbs',
  'wall_calendar_walnut': 'general_knowledge',
  'topo_forest': 'geography',
  'riso_pink_blue': 'motivation',
  'notebook_lined': 'english_words',
};

const categorySamples = {
  'english_words': 'dictionary_ivory',
  'english_idioms': 'dictionary_sage',
  'german_words': 'dictionary_sepia',
  'spanish_words': 'dictionary_rose',
  'french_words': 'dictionary_night',
  'software_tips': 'terminal_amber',
  'git_commands': 'terminal_phosphor',
  'linux_commands': 'terminal_dracula',
  'sql_tips': 'topo_ocean',
  'keyboard_shortcuts': 'topo_charcoal',
  'general_knowledge': 'wall_calendar_walnut',
  'science': 'halftone_teal',
  'space': 'wall_calendar_navy',
  'geography': 'topo_forest',
  'math_formulas': 'notebook_grid',
  'motivation': 'riso_pink_blue',
  'proverbs': 'calendar_classic',
  'philosophy_concepts': 'riso_yellow_violet',
  'psychology_concepts': 'calendar_navy',
  'etymology': 'notebook_cream',
};

void main() {
  setUpAll(loadAppFonts);
  final book = loadStyleBook();

  for (final recipe in book.recipes) {
    testWidgets('catalog ${recipe.name}', (tester) async {
      final content = sampleFor(recipe.family.fits.first);
      final image = await tester.runAsync(() async {
        final r = await WallpaperRenderer.render(
          content: content,
          recipe: recipe,
          width: 540,
          height: 1200,
        );
        return r.image;
      });
      await expectLater(
        image!,
        matchesGoldenFile('../../$catalogDir/${recipe.name}.png'),
      );
      image.dispose();
    });
  }

  for (final MapEntry(key: name, value: category) in lockSamples.entries) {
    testWidgets('lock screen $name', (tester) async {
      final recipe = book.byName(name)!;
      expect(recipe.family.fits, contains(category));
      final image = await tester.runAsync(() async {
        final r = await WallpaperRenderer.render(
          content: sampleFor(category).forLock(),
          recipe: recipe,
          width: 540,
          height: 1200,
          screen: WallpaperScreen.lock,
        );
        return r.image;
      });
      await expectLater(
        image!,
        matchesGoldenFile('../../$catalogDir/lock/$name.png'),
      );
      image.dispose();
    });
  }

  for (final MapEntry(key: category, value: name) in categorySamples.entries) {
    testWidgets('category sample $category', (tester) async {
      final recipe = book.byName(name)!;
      expect(recipe.family.fits, contains(category));
      final image = await tester.runAsync(() async {
        final r = await WallpaperRenderer.render(
          content: sampleFor(category),
          recipe: recipe,
          width: 540,
          height: 1200,
        );
        return r.image;
      });
      await expectLater(
        image!,
        matchesGoldenFile('../../$catalogDir/categories/$category.png'),
      );
      image.dispose();
    });
  }

  for (final language in ['en', 'tr']) {
    for (final MapEntry(key: name, value: category) in storeSamples.entries) {
      testWidgets('store wallpaper $language $name', (tester) async {
        final recipe = book.byName(name)!;
        expect(recipe.family.fits, contains(category));
        final image = await tester.runAsync(() async {
          final r = await WallpaperRenderer.render(
            content: sampleFor(category, language: language),
            recipe: recipe,
            width: 540,
            height: 1200,
          );
          return r.image;
        });
        await expectLater(
          image!,
          matchesGoldenFile('../../$storeDir/$language/$name.png'),
        );
        image.dispose();
      });
    }
  }

  test('catalog index lists every recipe', () {
    final index = StringBuffer()
      ..writeln('# Style catalog')
      ..writeln()
      ..writeln(
        'Generated by `flutter test --tags golden --update-goldens` '
        '(test/rendering/golden_test.dart). One image per recipe in '
        '`assets/styles/recipes.json`; the file name is the recipe name.',
      )
      ..writeln()
      ..writeln(
        '${book.recipes.length} recipes in ${book.families.length} families.',
      );
    index
      ..writeln()
      ..writeln('One recipe per family (`tools/design/overview.py`):')
      ..writeln()
      ..writeln('<img src="overview.png" width="780">');
    index
      ..writeln()
      ..writeln('## Categories / Kategoriler')
      ..writeln()
      ..writeln('One real item of each category in the recipe it suits.')
      ..writeln()
      ..writeln('| Category | Recipe | Sample |')
      ..writeln('| --- | --- | --- |');
    for (final MapEntry(key: c, value: r) in categorySamples.entries) {
      index.writeln('| $c | $r | <img src="categories/$c.png" width="120"> |');
    }
    index
      ..writeln()
      ..writeln('## Lock screen / Kilit ekranı')
      ..writeln()
      ..writeln(
        'The short version (title and meaning) below the lock screen clock.',
      )
      ..writeln()
      ..writeln('| ${lockSamples.keys.join(' | ')} |')
      ..writeln('|${' --- |' * lockSamples.length}')
      ..writeln(
        '| ${[for (final r in lockSamples.keys) '<img src="lock/$r.png" width="120">'].join(' | ')} |',
      );
    for (final f in book.families) {
      index
        ..writeln()
        ..writeln('## ${f.name('en')} / ${f.name('tr')}')
        ..writeln()
        ..writeln('Suits: ${f.fits.join(', ')}')
        ..writeln();
      final recipes = book.ofFamily(f.id);
      index
        ..writeln('| ${[for (final r in recipes) r.name].join(' | ')} |')
        ..writeln('|${' --- |' * recipes.length}')
        ..writeln(
          '| ${[for (final r in recipes) '<img src="${r.name}.png" width="160">'].join(' | ')} |',
        );
    }
    final file = File('$catalogDir/README.md');
    if (autoUpdateGoldenFiles) {
      file
        ..createSync(recursive: true)
        ..writeAsStringSync(index.toString());
    }
    expect(file.readAsStringSync(), index.toString());
  });

  testWidgets('shared image watermark', (tester) async {
    final image = await tester.runAsync(() async {
      final r = await WallpaperRenderer.render(
        content: sampleFor('software_tips'),
        recipe: book.byName('terminal_amber')!,
        width: 540,
        height: 1200,
      );
      return WallpaperRenderer.withWatermark(r.image, 'Dayleaf');
    });
    await expectLater(
      image!,
      matchesGoldenFile('goldens/shared_watermark.png'),
    );
  });
}
