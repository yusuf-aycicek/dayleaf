import 'dart:convert';
import 'dart:io';
import 'dart:ui';

import 'package:dayleaf/app/wallpaper_text.dart';
import 'package:dayleaf/core/clock.dart';
import 'package:dayleaf/data/content_models.dart';
import 'package:dayleaf/data/content_schema.dart';
import 'package:dayleaf/domain/my_list.dart';
import 'package:dayleaf/l10n/gen/app_localizations.dart';
import 'package:dayleaf/rendering/style/style_book.dart';
import 'package:dayleaf/rendering/wallpaper_content.dart';

/// 10 November 2026, the day of the reference designs.
final sampleDay = dayIndexOf(DateTime(2026, 11, 10));

/// Every interface and content language.
final appLanguages = [
  for (final l in AppLocalizations.supportedLocales) l.languageCode,
];

AppLocalizations l10nFor(String language) =>
    lookupAppLocalizations(Locale(language));

List<ContentItem> realItems() => [
  for (final c in ContentCatalog.categories)
    ...validateCategory(
      c,
      jsonDecode(File(c.assetPath).readAsStringSync()),
      languages: appLanguages,
    ).items,
];

StyleBook loadStyleBook() => StyleBook.parse(
  jsonDecode(File(StyleBook.assetPath).readAsStringSync())
      as Map<String, Object?>,
  languages: appLanguages,
);

/// One real item per category: "resilient" for words.
WallpaperContent sampleFor(String categoryId, {String language = 'tr'}) {
  final items = realItems().where((i) => i.categoryId == categoryId);
  final item = categoryId == ContentCatalog.englishWords.id
      ? items.firstWhere((i) => (i as WordItem).word == 'resilient')
      : items.first;
  return wallpaperContentFor(item, l10n: l10nFor(language), day: sampleDay);
}

/// The longest real items in every language plus synthetic ones at the
/// schema's length limits.
List<WallpaperContent> stressContents() {
  final items = realItems();
  int len(ContentItem i, String lang) => switch (i) {
    WordItem() =>
      i.word.length +
          i.meaning.resolve(lang).length +
          i.example.values.values.join().length,
    TextItem() => i.text.resolve(lang).length + i.detail.resolve(lang).length,
    TermItem() => i.term.length + i.text.resolve(lang).length,
  };
  List<ContentItem> longest(String lang, int n) => ([
    ...items,
  ]..sort((a, b) => len(b, lang).compareTo(len(a, lang)))).take(n).toList();
  String words(int n) =>
      List.filled(n ~/ 6 + 1, 'kelime').join(' ').substring(0, n);
  final labels = wallpaperLabels(l10nFor('tr'), sampleDay);
  return [
    for (final lang in appLanguages)
      for (final i in {
        ...longest(lang, lang == 'tr' || lang == 'en' ? 4 : 2),
        ...items.whereType<WordItem>().where((w) => w.word == 'opportunity'),
      })
        wallpaperContentFor(i, l10n: l10nFor(lang), day: sampleDay),
    WallpaperContent(
      language: 'tr',
      categoryId: 'english_words',
      categoryLabel: 'İngilizce kelime',
      day: sampleDay,
      labels: labels,
      level: 'C1',
      title: 'w' * ContentLimits.word,
      titleLanguage: 'en',
      syllables: 'w' * ContentLimits.word,
      ipa: 'ɪ' * ContentLimits.ipa,
      partOfSpeech: 'adj.',
      partOfSpeechName: 'sıfat',
      subtitle: words(ContentLimits.meaning),
      body: words(ContentLimits.example),
      footnote: words(ContentLimits.example),
    ),
    WallpaperContent(
      language: 'en',
      categoryId: 'proverbs',
      categoryLabel: 'Turkish proverb',
      day: sampleDay,
      labels: labels,
      title: words(ContentLimits.term),
      titleLanguage: 'tr',
      body: words(ContentLimits.text),
    ),
    WallpaperContent(
      language: 'en',
      categoryId: 'german_words',
      categoryLabel: 'German word',
      day: sampleDay,
      labels: labels,
      level: 'C1',
      title: 'w' * ContentLimits.word,
      titleLanguage: 'de',
      partOfSpeech: 'n. f.',
      partOfSpeechName: 'noun, feminine',
      subtitle: words(ContentLimits.meaning),
      body: words(ContentLimits.example),
      footnote: words(ContentLimits.example),
    ),
    WallpaperContent(
      language: 'tr',
      categoryId: 'general_knowledge',
      categoryLabel: 'Genel kültür bilgisi',
      day: sampleDay,
      labels: labels,
      title: words(ContentLimits.text),
      body: words(ContentLimits.detail),
    ),
    // The user's own list: no detail, and text that cannot be wrapped at
    // a space.
    for (final text in ['ok', words(MyListItem.maxText).replaceAll(' ', '-')])
      wallpaperContentFor(
        MyListItem(id: 'my_1', text: text).toContent(),
        l10n: l10nFor('tr'),
        day: sampleDay,
      ),
  ];
}
