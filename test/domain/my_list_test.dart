import 'package:dayleaf/data/content_models.dart';
import 'package:dayleaf/domain/content_selector.dart';
import 'package:dayleaf/domain/my_list.dart';
import 'package:dayleaf/domain/progress.dart';
import 'package:dayleaf/domain/spaced_repetition.dart';
import 'package:dayleaf/domain/user_settings.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const items = [
    MyListItem(id: 'my_1', text: 'carpe diem', detail: 'günü yakala'),
    MyListItem(id: 'my_2', text: 'He said "no", twice; ok', detail: ''),
    MyListItem(id: 'my_3', text: 'ışık', detail: 'a,b;c\td'),
  ];

  group('csv', () {
    test('what is exported is imported unchanged', () {
      expect(MyListCsv.decode('\uFEFF${MyListCsv.encode(items)}'), [
        ('carpe diem', 'günü yakala'),
        ('He said "no", twice; ok', ''),
        // Whitespace is collapsed: an entry is one line.
        ('ışık', 'a,b;c d'),
      ]);
    });

    test('plain lines, any separator, blank lines, Windows line ends', () {
      expect(
        MyListCsv.decode('one\r\n\r\n two ; iki \nthree\tüç, dört\n5" pipe,x'),
        [('one', ''), ('two', 'iki'), ('three', 'üç, dört'), ('5" pipe', 'x')],
      );
      expect(MyListCsv.decode(''), isEmpty);
      expect(MyListCsv.decode(',only a detail'), isEmpty);
    });

    test('merging skips duplicates and entries that are too long', () {
      final long = 'x' * (MyListItem.maxText + 1);
      final r = MyListCsv.merge(
        items,
        'Carpe Diem,again\nnew,yeni\nnew,twice\n$long',
        newId: (n) => 'id$n',
      );
      expect((r.added, r.skipped), (1, 3));
      expect(r.items.last.text, 'new');
      expect({for (final i in r.items) i.id}, hasLength(4));
    });
  });

  group('selection', () {
    final library = const ContentLibrary({})
        .withCategory('my_list', [for (final i in items) i.toContent()]);
    const settings = UserSettings(categoryIds: ['my_list']);

    test('walks the list without repeats, then honors the marks', () {
      final s = ContentSelector(library);
      var p = const ProgressState();
      final seen = <String>{};
      for (var day = 0; day < 3; day++) {
        final (pick, next) = s.pickForDay(day, settings, p);
        seen.add(pick!.item.id);
        p = next;
      }
      expect(seen, hasLength(3));

      p = SpacedRepetition.markKnown(p, 'my_1', 0);
      p = SpacedRepetition.markRepeat(p, 'my_2', 2);
      expect(s.pickForDay(3, settings, p).$1!.item.id, 'my_3');
      final due = s.pickForDay(4, settings, p).$1!;
      expect((due.item.id, due.isReview), ('my_2', true));
    });

    test('an empty list leaves its turn to the other interests', () {
      final other = const ContentLibrary({
        'motivation': [
          TextItem(
            id: 'mo_0001',
            categoryId: 'motivation',
            text: LocalizedText({'en': 'a'}),
            detail: LocalizedText({'en': 'b'}),
          ),
        ],
      });
      for (var day = 0; day < 4; day++) {
        final (pick, _) = ContentSelector(other).pickForDay(
          day,
          const UserSettings(categoryIds: ['motivation', 'my_list']),
          const ProgressState(),
        );
        expect(pick!.categoryId, 'motivation');
      }
    });
  });

  test('settings keep the list selected, and bad entries are dropped', () {
    final s = UserSettings.fromJson(
      const UserSettings(categoryIds: ['motivation', 'my_list']).toJson(),
    );
    expect(s.categoryIds, ['motivation', 'my_list']);
    expect(MyListItem.tryParse({'id': 'my_1', 'text': ' '}), isNull);
    expect(MyListItem.tryParse('nonsense'), isNull);
    expect(MyListItem.tryParse(items[0].toJson())!.detail, 'günü yakala');
  });
}
