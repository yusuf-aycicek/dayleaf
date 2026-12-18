/// Date texts of a wallpaper, already in the wallpaper's language.
class WallpaperLabels {
  const WallpaperLabels({
    required this.longDate,
    required this.year,
    required this.month,
    required this.weekday,
    required this.dayOfMonth,
    required this.dayOfYear,
    required this.daysInYear,
    required this.dayOfYearText,
    required this.daysLeftText,
    required this.wordOfDay,
    required this.keyLevel,
    required this.keyType,
    required this.keyMeaning,
    required this.keyCategory,
  });

  /// "10 Kasım 2026" / "November 10, 2026".
  final String longDate;
  final int year;

  /// Month and weekday names, as written in running text ("Kasım", "Salı").
  final String month;
  final String weekday;
  final int dayOfMonth;
  final int dayOfYear;
  final int daysInYear;

  /// "Yılın 314. günü", "Kalan 51 gün".
  final String dayOfYearText;
  final String daysLeftText;

  /// "Günün kelimesi".
  final String wordOfDay;

  /// Keys of the terminal layout: "seviye", "tür", "anlam", "kategori".
  final String keyLevel;
  final String keyType;
  final String keyMeaning;
  final String keyCategory;
}

/// The text of one wallpaper, already resolved to one language.
///
/// Word: [title] the word (with its article), [subtitle] the meaning,
/// [body] the example in the word's language and [footnote] its
/// translation (null when the meaning language is the word's language).
/// Term: [title] the term and [body] what it means. Other categories:
/// [title] the text and [body] the detail.
class WallpaperContent {
  const WallpaperContent({
    required this.language,
    required this.categoryId,
    required this.categoryLabel,
    required this.day,
    required this.labels,
    required this.title,
    String? titleLanguage,
    this.level,
    this.subtitle,
    this.body,
    this.footnote,
    this.syllables,
    this.ipa,
    this.partOfSpeech,
    this.partOfSpeechName,
    this.bodyIsDetail = false,
    this.compact = false,
  }) : titleLanguage = titleLanguage ?? language;

  final String language;
  final String categoryId;
  final String categoryLabel;

  /// Day index (days since 1970-01-01); seeds the background.
  final int day;
  final WallpaperLabels labels;

  final String title;

  /// Words keep their own language's casing rules (English words on a
  /// Turkish wallpaper, Turkish proverbs on an English one).
  final String titleLanguage;

  /// CEFR level code for words ("B1"), null otherwise.
  final String? level;
  final String? subtitle;
  final String? body;
  final String? footnote;

  /// Dictionary details of words, when the content has them.
  final String? syllables;
  final String? ipa;

  /// "adj." / "n. f." and its localized name ("sıfat", "isim, dişil").
  final String? partOfSpeech;
  final String? partOfSpeechName;

  /// True when [body] only adds detail to [title] (texts), so the title
  /// reads on its own. A term's body is what the term means and is kept.
  final bool bodyIsDetail;

  /// Lock screen version: layouts leave out their date lines and headers
  /// (the lock screen shows the date itself) to fit the short band.
  final bool compact;

  bool get isWord => level != null;

  /// The short version for the lock screen, whose free band is small (see
  /// `WallpaperSafeArea`): the title with the meaning of a word or the
  /// explanation of a term. A word's example and its translation, its
  /// dictionary details and the detail under a text stay on the home
  /// screen.
  ///
  /// With [keepBody] false the term's explanation goes too: the renderer
  /// asks for that when even the short version does not fit.
  WallpaperContent forLock({bool keepBody = true}) => WallpaperContent(
    language: language,
    categoryId: categoryId,
    categoryLabel: categoryLabel,
    day: day,
    labels: labels,
    title: title,
    titleLanguage: titleLanguage,
    level: level,
    subtitle: subtitle,
    body: !keepBody || isWord || bodyIsDetail ? null : body,
    partOfSpeech: partOfSpeech,
    partOfSpeechName: partOfSpeechName,
    compact: true,
  );

  /// "B1 · İngilizce kelime" or the category label.
  String get badge => level == null ? categoryLabel : '$level · $categoryLabel';
}

/// `toUpperCase` that knows Turkish dotted/dotless i (i→İ, ı→I).
String upperFor(String text, String language) {
  if (language == 'tr' || language == 'az') {
    text = text.replaceAll('i', 'İ').replaceAll('ı', 'I');
  }
  return text.toUpperCase();
}
