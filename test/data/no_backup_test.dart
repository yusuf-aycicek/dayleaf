import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// The privacy policy says that nothing is backed up. Android backs an app
/// up by default, so this has to be switched off explicitly.
void main() {
  const main = 'android/app/src/main';

  test('the manifest switches the backup off', () {
    final manifest = File('$main/AndroidManifest.xml').readAsStringSync();
    expect(manifest, contains('android:allowBackup="false"'));
    expect(manifest, contains('android:fullBackupContent="false"'));
    expect(
      manifest,
      contains('android:dataExtractionRules="@xml/data_extraction_rules"'),
    );
  });

  test('cloud backup and device transfer exclude every domain', () {
    final rules = File('$main/res/xml/data_extraction_rules.xml')
        .readAsStringSync();
    expect(rules, isNot(contains('<include')));
    for (final section in ['cloud-backup', 'device-transfer']) {
      final body = RegExp(
        '<$section>(.*?)</$section>',
        dotAll: true,
      ).firstMatch(rules)![1]!;
      final excluded = {
        for (final m in RegExp(
          r'<exclude domain="(\w+)" path="\." />',
        ).allMatches(body))
          m[1],
      };
      expect(excluded, {
        for (final domain in ['root', 'file', 'database', 'sharedpref']) ...[
          domain,
          'device_$domain',
        ],
        'external',
      }, reason: section);
    }
  });

  test('the privacy policy says so in both languages', () {
    final policy = File('docs/privacy-policy.md').readAsStringSync();
    expect(policy, contains('**No backup.**'));
    expect(policy, contains('**Yedekleme yok.**'));
  });
}
