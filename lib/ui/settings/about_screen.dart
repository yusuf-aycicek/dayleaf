import 'package:flutter/material.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../core/app_config.dart';
import '../../l10n/gen/app_localizations.dart';
import '../design/components.dart';
import '../design/palette.dart';
import '../theme.dart';
import '../widgets/ya_logo.dart';

class AboutScreen extends StatelessWidget {
  const AboutScreen({super.key});

  static Future<void> _open(String url) =>
      launchUrl(Uri.parse(url), mode: LaunchMode.externalApplication);

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final p = DayleafPalette.of(context);
    return Scaffold(
      appBar: AppBar(),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 32),
        children: [
          const ScreenTitle(AppConfig.appName, size: 44),
          const SizedBox(height: 6),
          FutureBuilder<PackageInfo>(
            future: PackageInfo.fromPlatform(),
            builder: (context, snap) => MonoText(
              l10n.aboutVersion(
                snap.data == null
                    ? '…'
                    : '${snap.data!.version} (${snap.data!.buildNumber})',
              ),
              size: 12,
              weight: FontWeight.w600,
              color: p.inkSoft,
            ),
          ),
          const SizedBox(height: 14),
          Text(
            l10n.aboutDescription,
            style: AppType.sansStyle(
              16,
              FontWeight.w400,
              height: 1.4,
            ).copyWith(color: p.ink),
          ),
          const SizedBox(height: 24),
          InkBox(
            color: p.ink,
            radius: 16,
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                const YaLogo(size: 44),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        AppConfig.developerName,
                        style: AppType.sansStyle(
                          17,
                          FontWeight.w800,
                        ).copyWith(color: p.onInk),
                      ),
                      const SizedBox(height: 2),
                      MonoText(l10n.aboutDeveloper, size: 11.5, color: p.onInk),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 18),
          GroupCard(
            children: [
              SettingRow(
                icon: Icons.code_rounded,
                title: l10n.aboutSourceCode,
                trailing: Icon(Icons.open_in_new_rounded, color: p.ink),
                onTap: () => _open(AppConfig.repositoryUrl),
              ),
              SettingRow(
                icon: Icons.privacy_tip_outlined,
                title: l10n.aboutPrivacy,
                trailing: Icon(Icons.open_in_new_rounded, color: p.ink),
                onTap: () => _open(AppConfig.privacyPolicyUrl),
              ),
              SettingRow(
                icon: Icons.description_outlined,
                title: l10n.aboutLicenses,
                onTap: () => showLicensePage(
                  context: context,
                  applicationName: AppConfig.appName,
                  applicationIcon: const Padding(
                    padding: EdgeInsets.all(8),
                    child: YaLogo(size: 40),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
