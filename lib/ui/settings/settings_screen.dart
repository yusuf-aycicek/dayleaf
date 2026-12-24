import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/daily_wallpaper_service.dart';
import '../../app/providers.dart';
import '../../core/app_config.dart';
import '../../data/content_models.dart';
import '../../domain/user_settings.dart';
import '../../l10n/gen/app_localizations.dart';
import '../../platform/background_tasks.dart';
import '../design/components.dart';
import '../design/palette.dart';
import '../labels.dart';
import '../my_list/my_list_screen.dart';
import '../onboarding/onboarding_screen.dart' show toggleCategory;
import '../widgets/choice_tiles.dart';
import '../theme.dart';
import '../widgets/style_picker.dart';
import '../widgets/ya_logo.dart';
import 'about_screen.dart';
import 'photo_sheet.dart';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final settings = ref.watch(settingsProvider).value;
    if (settings == null) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }
    void update(UserSettings Function(UserSettings) change) =>
        ref.read(settingsProvider.notifier).change(change);
    final language =
        settings.languageCode ?? Localizations.localeOf(context).languageCode;
    final meaningLanguage = settings.meaningLanguageFor(language);

    final p = DayleafPalette.of(context);
    final book = ref.watch(styleBookProvider).value;

    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 32),
          children: [
            const SizedBox(height: 16),
            ScreenTitle(l10n.settingsTitle, size: 44),
            GroupLabel(l10n.settingsGroupContent),
            GroupCard(
              children: [
                SettingRow(
                  icon: Icons.interests_outlined,
                  title: l10n.settingsInterests,
                  value: '${settings.categoryIds.length}',
                  onTap: () => showModalBottomSheet<void>(
                    context: context,
                    showDragHandle: true,
                    isScrollControlled: true,
                    builder: (_) => const _InterestsSheet(),
                  ),
                ),
                SettingRow(
                  icon: categoryIcon(ContentCatalog.myList.id),
                  title: l10n.categoryMyList,
                  value: '${ref.watch(myListProvider).value?.length ?? 0}',
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute<void>(
                      builder: (_) => const MyListScreen(),
                    ),
                  ),
                ),
                for (final lang in settings.wordLanguages)
                  SettingRow(
                    icon: Icons.school_outlined,
                    title: l10n.settingsLevel(l10n.wordLanguage(lang)),
                    value: settings.levelFor(lang).code,
                    onTap: () => _pick<CefrLevel>(
                      context,
                      title: l10n.settingsLevel(l10n.wordLanguage(lang)),
                      options: CefrLevel.values,
                      label: (l) => '${l.code} · ${l10n.level(l)}',
                      selected: settings.levelFor(lang),
                      onSelected: (l) => update((s) => s.withLevel(lang, l)),
                    ),
                  ),
                SettingRow(
                  icon: Icons.translate_rounded,
                  title: l10n.meaningLanguage,
                  value: languageName(meaningLanguage),
                  onTap: () => _pick<String>(
                    context,
                    title: l10n.meaningLanguage,
                    options: appLanguages,
                    label: (c) => languageName(c),
                    selected: meaningLanguage,
                    onSelected: (c) =>
                        update((s) => s.copyWith(meaningLanguageCode: c)),
                  ),
                ),
                Semantics(
                  toggled: settings.showProgress,
                  child: SettingRow(
                    icon: Icons.insights_rounded,
                    title: l10n.settingsShowProgress,
                    onTap: () => update(
                      (s) => s.copyWith(showProgress: !s.showProgress),
                    ),
                    trailing: InkSwitch(
                      value: settings.showProgress,
                      onChanged: (v) =>
                          update((s) => s.copyWith(showProgress: v)),
                    ),
                  ),
                ),
              ],
            ),
            GroupLabel(l10n.settingsGroupLook),
            GroupCard(
              children: [
                SettingRow(
                  icon: Icons.style_outlined,
                  title: l10n.settingsTemplate,
                  value: styleSummary(l10n, book, settings),
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute<void>(
                      builder: (_) => Scaffold(
                        appBar: AppBar(title: Text(l10n.settingsTemplate)),
                        body: Consumer(
                          builder: (context, ref, _) {
                            final s =
                                ref.watch(settingsProvider).value ?? settings;
                            return ListView(
                              padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
                              children: [
                                StylePicker(settings: s, onChanged: update),
                              ],
                            );
                          },
                        ),
                      ),
                    ),
                  ),
                ),
                SettingRow(
                  icon: Icons.photo_outlined,
                  title: l10n.settingsPhoto,
                  value: settings.photoId == null
                      ? l10n.photoOff
                      : l10n.photoOn,
                  onTap: () => showModalBottomSheet<void>(
                    context: context,
                    showDragHandle: true,
                    isScrollControlled: true,
                    builder: (_) => const PhotoSheet(),
                  ),
                ),
                SettingRow(
                  icon: Icons.language_rounded,
                  title: l10n.settingsLanguage,
                  value: languageName(language),
                  onTap: () => _pick<String>(
                    context,
                    title: l10n.settingsLanguage,
                    options: appLanguages,
                    label: (c) => languageName(c),
                    selected: language,
                    onSelected: (c) => update((s) => s.withLanguage(c)),
                  ),
                ),
              ],
            ),
            GroupLabel(l10n.settingsGroupScreen),
            GroupCard(
              children: [
                SettingRow(
                  icon: targetIcon(settings.target),
                  title: l10n.settingsTarget,
                  value: l10n.target(settings.target),
                  onTap: () => _pick<WallpaperTarget>(
                    context,
                    title: l10n.settingsTarget,
                    options: WallpaperTarget.values,
                    label: l10n.target,
                    selected: settings.target,
                    onSelected: (t) => update((s) => s.copyWith(target: t)),
                  ),
                ),
                Semantics(
                  toggled: settings.dailyChangeEnabled,
                  child: SettingRow(
                    icon: Icons.autorenew_rounded,
                    title: l10n.settingsDailyChange,
                    onTap: () => update(
                      (s) =>
                          s.copyWith(dailyChangeEnabled: !s.dailyChangeEnabled),
                    ),
                    trailing: InkSwitch(
                      value: settings.dailyChangeEnabled,
                      onChanged: (v) =>
                          update((s) => s.copyWith(dailyChangeEnabled: v)),
                    ),
                  ),
                ),
                Semantics(
                  toggled: settings.twiceDaily,
                  child: SettingRow(
                    icon: Icons.wb_twilight_rounded,
                    title: l10n.settingsTwiceDaily,
                    onTap: () =>
                        update((s) => s.copyWith(twiceDaily: !s.twiceDaily)),
                    trailing: InkSwitch(
                      value: settings.twiceDaily,
                      onChanged: (v) =>
                          update((s) => s.copyWith(twiceDaily: v)),
                    ),
                  ),
                ),
              ],
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(4, 8, 4, 0),
              child: Text(
                settings.twiceDaily
                    ? l10n.settingsTwiceDailySubtitle
                    : l10n.settingsDailyChangeSubtitle,
                style: AppType.sansStyle(
                  12.5,
                  FontWeight.w400,
                ).copyWith(color: p.inkSoft),
              ),
            ),
            const SizedBox(height: 28),
            const _AboutCard(),
            if (kDebugMode) const _DebugSection(),
          ],
        ),
      ),
    );
  }

  static Future<void> _pick<T>(
    BuildContext context, {
    required String title,
    required List<T> options,
    required String Function(T) label,
    required T selected,
    required ValueChanged<T> onSelected,
  }) => showModalBottomSheet<void>(
    context: context,
    showDragHandle: true,
    isScrollControlled: true,
    builder: (sheet) => SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.only(bottom: 16),
              child: ScreenTitle(title, size: 26),
            ),
            for (final o in options)
              ChoiceTile(
                title: label(o),
                selected: o == selected,
                onTap: () {
                  onSelected(o);
                  Navigator.pop(sheet);
                },
              ),
          ],
        ),
      ),
    ),
  );
}

/// The black card at the bottom: logo, name and version; opens About.
class _AboutCard extends StatelessWidget {
  const _AboutCard();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final p = DayleafPalette.of(context);
    return Semantics(
      button: true,
      label: l10n.settingsAbout,
      child: Material(
        color: p.ink,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: BorderSide(color: p.line, width: kInkBorder),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: () => Navigator.push(
            context,
            MaterialPageRoute<void>(builder: (_) => const AboutScreen()),
          ),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                const YaLogo(size: 40),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        l10n.settingsAbout,
                        style: AppType.sansStyle(
                          17,
                          FontWeight.w800,
                        ).copyWith(color: p.onInk),
                      ),
                      const SizedBox(height: 2),
                      MonoText(
                        '${AppConfig.appName} 1.0 · ${AppConfig.developerName}',
                        size: 11.5,
                        color: p.onInk,
                      ),
                    ],
                  ),
                ),
                Icon(Icons.arrow_forward_rounded, color: p.onInk),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _InterestsSheet extends ConsumerWidget {
  const _InterestsSheet();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final s = ref.watch(settingsProvider).value ?? const UserSettings();
    final hasMyList = ref.watch(myListProvider).value?.isNotEmpty ?? false;
    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            ScreenTitle(l10n.settingsInterests, size: 26),
            for (final g in CategoryGroup.values)
              if (g != CategoryGroup.mine || hasMyList) ...[
                GroupLabel(l10n.group(g)),
                for (final c in ContentCatalog.selectable)
                  if (c.group == g)
                    ChoiceTile(
                      title: l10n.category(c.id),
                      subtitle: l10n.categoryDescription(c.id),
                      icon: categoryIcon(c.id),
                      multi: true,
                      color: DayleafPalette.groupColor(g),
                      selected: s.categoryIds.contains(c.id),
                      onTap: () {
                        final next = toggleCategory(s.categoryIds, c.id);
                        // At least one interest must stay selected.
                        if (next.isEmpty) return;
                        ref
                            .read(settingsProvider.notifier)
                            .change((x) => x.copyWith(categoryIds: next));
                      },
                    ),
              ],
            const SizedBox(height: 12),
            PrimaryButton(
              label: l10n.done,
              onPressed: () => Navigator.pop(context),
            ),
          ],
        ),
      ),
    );
  }
}

/// Debug builds only: test the daily change without waiting for it.
class _DebugSection extends ConsumerStatefulWidget {
  const _DebugSection();

  @override
  ConsumerState<_DebugSection> createState() => _DebugSectionState();
}

class _DebugSectionState extends ConsumerState<_DebugSection> {
  List<String> _log = const [];
  int _offset = 0;

  @override
  void initState() {
    super.initState();
    _refresh();
  }

  Future<void> _refresh() async {
    final store = ref.read(serviceProvider).store;
    final log = await store.loadBackgroundLog();
    final offset = await store.loadDebugDayOffset();
    if (!mounted) return;
    setState(() {
      _log = log;
      _offset = offset;
    });
  }

  Future<void> _shiftDays(int days) async {
    final service = ref.read(serviceProvider);
    await service.store.saveDebugDayOffset(days);
    final r = await service.ensureToday(trigger: ApplyTrigger.user);
    ref
      ..invalidate(todayProvider)
      ..invalidate(progressProvider);
    _snack('day offset $days: ${r.outcome.name}');
    await _refresh();
  }

  void _snack(String text) =>
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Divider(),
        const ListTile(title: Text('Developer (debug build only)')),
        ListTile(
          leading: const Icon(Icons.play_circle_outline_rounded),
          title: const Text('Run the background task now'),
          subtitle: const Text(
            'One-off WorkManager job, same code as the daily one',
          ),
          onTap: () async {
            await BackgroundTasks.runOnceNow();
            _snack('Enqueued. Check the log below in a few seconds.');
          },
        ),
        ListTile(
          leading: const Icon(Icons.timer_outlined),
          title: const Text('Run the background task in 1 minute'),
          subtitle: const Text(
            'Close the app now to test the job with the app closed',
          ),
          onTap: () async {
            await BackgroundTasks.runOnceNow(delay: const Duration(minutes: 1));
            _snack('Enqueued for 1 minute from now. Close the app.');
          },
        ),
        ListTile(
          leading: const Icon(Icons.fast_forward_rounded),
          title: Text('Pretend it is tomorrow (offset: $_offset)'),
          onTap: () => _shiftDays(_offset + 1),
        ),
        ListTile(
          leading: const Icon(Icons.restore_rounded),
          title: const Text('Reset day offset'),
          onTap: () => _shiftDays(0),
        ),
        ListTile(
          leading: const Icon(Icons.refresh_rounded),
          title: const Text('Background log'),
          subtitle: Text(
            _log.isEmpty ? 'No background runs yet' : _log.take(8).join('\n'),
          ),
          onTap: _refresh,
        ),
      ],
    );
  }
}
