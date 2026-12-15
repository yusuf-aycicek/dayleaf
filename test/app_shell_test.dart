import 'package:dayleaf/app/app.dart';
import 'package:dayleaf/l10n/gen/app_localizations.dart';
import 'package:dayleaf/ui/labels.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  for (final (locale, expected) in [
    (const Locale('en'), 'Today'),
    (const Locale('tr'), 'Bugün'),
  ]) {
    testWidgets('app shell is localized: ${locale.languageCode}', (
      tester,
    ) async {
      await tester.pumpWidget(
        DayleafApp(
          locale: locale,
          home: Builder(
            builder: (context) => Text(AppLocalizations.of(context).homeTitle),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text(expected), findsOneWidget);
    });
  }

  test('every supported locale has an ARB translation', () {
    expect(
      AppLocalizations.supportedLocales.map((l) => l.languageCode).toSet(),
      {'en', 'tr', 'es', 'de', 'fr', 'pt', 'it', 'id'},
    );
  });

  test('every language names itself in its own ARB file', () {
    expect(languageName('tr'), 'Türkçe');
    expect(languageName('en'), 'English');
    expect(languageName('es'), 'Español');
    expect(languageName('de'), 'Deutsch');
    expect(languageName('fr'), 'Français');
    expect(languageName('pt'), 'Português (Brasil)');
    expect(languageName('it'), 'Italiano');
    expect(languageName('id'), 'Bahasa Indonesia');
    expect(languageName('xx'), 'xx');
  });
}
