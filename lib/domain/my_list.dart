import '../data/content_models.dart';
import '../data/content_schema.dart' show ContentLimits;

/// One entry of the user's own list: a word, a quote or a note, with an
/// optional meaning or detail.
class MyListItem {
  const MyListItem({required this.id, required this.text, this.detail = ''});

  static const int maxText = ContentLimits.text;
  static const int maxDetail = ContentLimits.detail;

  final String id;
  final String text;
  final String detail;

  MyListItem copyWith({String? text, String? detail}) => MyListItem(
    id: id,
    text: text ?? this.text,
    detail: detail ?? this.detail,
  );

  /// The same shape as the bundled texts, so choosing, drawing and
  /// reviewing it needs no special case. It is in one language only.
  ContentItem toContent() => TextItem(
    id: id,
    categoryId: ContentCatalog.myList.id,
    text: LocalizedText({'und': breakable(text)}),
    detail: LocalizedText({'und': breakable(detail)}),
  );

  /// [s] with an invisible break every 16 characters inside words that are
  /// longer than any bundled one, such as a web address: the wallpaper
  /// never cuts a word, so that text would not fit on it.
  static String breakable(String s) =>
      s.replaceAllMapped(RegExp(r'\S{25,}', unicode: true), (m) {
        final runes = m[0]!.runes.toList();
        return [
          for (var i = 0; i < runes.length; i += 16)
            String.fromCharCodes(runes.skip(i).take(16)),
        ].join('\u200B');
      });

  Map<String, Object?> toJson() => {
    'id': id,
    'text': text,
    if (detail.isNotEmpty) 'detail': detail,
  };

  static MyListItem? tryParse(Object? json) => switch (json) {
    {'id': final String id, 'text': final String text}
        when id.isNotEmpty && text.trim().isNotEmpty =>
      MyListItem(
        id: id,
        text: text,
        detail: switch (json['detail']) {
          final String d => d,
          _ => '',
        },
      ),
    _ => null,
  };
}

/// The list as a text file: one entry per line, `text,detail`.
abstract final class MyListCsv {
  /// Fields are always quoted: a quote with a comma stays one field.
  static String encode(List<MyListItem> items) =>
      [for (final i in items) '${_quote(i.text)},${_quote(i.detail)}\r\n']
          .join();

  static String _quote(String s) => '"${s.replaceAll('"', '""')}"';

  /// Reads quoted CSV as well as plain lines. The separator of a line is
  /// its first unquoted tab, semicolon or comma; everything after it is
  /// the detail. Blank lines are ignored.
  static List<(String text, String detail)> decode(String source) {
    if (source.startsWith('\uFEFF')) source = source.substring(1);
    source = source.replaceAll('\r\n', '\n').replaceAll('\r', '\n');
    final rows = <(String, String)>[];
    final fields = [StringBuffer(), StringBuffer()];
    var field = 0;
    var quoted = false;
    // Whether the current field is empty so far: only there does a quote
    // open a quoted field ("5" screen" keeps its inch mark).
    var atStart = true;
    void endRow() {
      final text = clean('${fields[0]}'), detail = clean('${fields[1]}');
      if (text.isNotEmpty) rows.add((text, detail));
      fields[0].clear();
      fields[1].clear();
      field = 0;
      quoted = false;
      atStart = true;
    }

    for (var i = 0; i < source.length; i++) {
      final ch = source[i];
      if (quoted) {
        if (ch != '"') {
          fields[field].write(ch);
        } else if (i + 1 < source.length && source[i + 1] == '"') {
          fields[field].write('"');
          i++;
        } else {
          quoted = false;
        }
      } else if (ch == '\n') {
        endRow();
      } else if (ch == '"' && atStart) {
        quoted = true;
        atStart = false;
      } else if (field == 0 && (ch == ',' || ch == ';' || ch == '\t')) {
        field = 1;
        atStart = true;
      } else {
        fields[field].write(ch);
        if (ch != ' ') atStart = false;
      }
    }
    endRow();
    return rows;
  }

  /// One line without doubled spaces.
  static String clean(String s) => s.replaceAll(RegExp(r'\s+'), ' ').trim();

  /// Adds the rows of [source] to [items]. Rows that are too long or
  /// already in the list are skipped.
  static ({List<MyListItem> items, int added, int skipped}) merge(
    List<MyListItem> items,
    String source, {
    required String Function(int n) newId,
  }) {
    final out = [...items];
    final known = {for (final i in items) i.text.toLowerCase()};
    var skipped = 0;
    for (final (text, detail) in decode(source)) {
      if (text.length > MyListItem.maxText ||
          detail.length > MyListItem.maxDetail ||
          !known.add(text.toLowerCase())) {
        skipped++;
        continue;
      }
      out.add(
        MyListItem(
          id: newId(out.length - items.length),
          text: text,
          detail: detail,
        ),
      );
    }
    return (items: out, added: out.length - items.length, skipped: skipped);
  }
}
