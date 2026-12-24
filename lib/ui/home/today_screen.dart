import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:share_plus/share_plus.dart';

import '../../app/daily_wallpaper_service.dart';
import '../../app/providers.dart';
import '../../core/app_config.dart';
import '../../core/clock.dart';
import '../../domain/content_selector.dart';
import '../../domain/user_settings.dart';
import '../../l10n/gen/app_localizations.dart';
import '../design/components.dart';
import '../design/palette.dart';
import '../labels.dart';
import '../progress/progress_screen.dart';
import '../theme.dart';
import '../widgets/content_tile.dart';
import '../widgets/style_picker.dart';

class TodayScreen extends ConsumerStatefulWidget {
  const TodayScreen({super.key});

  @override
  ConsumerState<TodayScreen> createState() => _TodayScreenState();
}

class _TodayScreenState extends ConsumerState<TodayScreen> {
  bool _applying = false;
  bool _sharing = false;
  bool _restyling = false;

  Future<void> _apply() async {
    final l10n = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    setState(() => _applying = true);
    final result = await ref
        .read(serviceProvider)
        .ensureToday(trigger: ApplyTrigger.user, force: true);
    ref.invalidate(progressProvider);
    if (!mounted) return;
    setState(() => _applying = false);
    messenger.showSnackBar(
      SnackBar(
        content: Text(
          result.outcome == ApplyOutcome.applied
              ? l10n.applied
              : l10n.applyFailed,
        ),
      ),
    );
  }

  /// Today in a different style, for today only (nothing is applied).
  Future<void> _tryAnotherStyle() async {
    final l10n = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    setState(() => _restyling = true);
    try {
      await ref.read(serviceProvider).tryAnotherStyle();
      ref.invalidate(todayProvider);
      await ref.read(todayProvider.future);
    } finally {
      if (mounted) setState(() => _restyling = false);
    }
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(l10n.tryAnotherStyleDone)));
  }

  Future<void> _share(DailyPick pick) async {
    setState(() => _sharing = true);
    try {
      final settings = await ref.read(settingsProvider.future);
      final png = await ref.read(serviceProvider).sharePng(pick, settings);
      await SharePlus.instance.share(
        ShareParams(
          files: [
            XFile.fromData(
              png,
              mimeType: 'image/png',
              name: '${AppConfig.appName}.png',
            ),
          ],
          fileNameOverrides: ['${AppConfig.appName}.png'],
        ),
      );
    } finally {
      if (mounted) setState(() => _sharing = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final p = DayleafPalette.of(context);
    final lang = Localizations.localeOf(context).languageCode;
    final today = ref.watch(todayProvider);
    final settings = ref.watch(settingsProvider).value ?? const UserSettings();
    final progress = ref.watch(progressProvider).value;

    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: today.when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (e, _) => Center(child: Text('$e')),
          data: (pick) {
            final header = _Header(
              date: pick == null
                  ? null
                  : [
                      DateFormat(
                        'EEEE · d MMMM',
                        lang,
                      ).format(dateOfDayIndex(pick.day)),
                      if (settings.twiceDaily)
                        pick.slot == 1 ? l10n.slotEvening : l10n.slotMorning,
                    ].join(' · '),
              surprise: settings.styleSurprise,
            );
            if (pick == null) {
              return ListView(
                padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
                children: [
                  header,
                  const SizedBox(height: 40),
                  Text(
                    l10n.noContent,
                    textAlign: TextAlign.center,
                    style: AppType.sansStyle(
                      16,
                      FontWeight.w500,
                    ).copyWith(color: p.inkSoft),
                  ),
                ],
              );
            }
            final isFavorite =
                progress?.favorites.contains(pick.item.id) ?? false;
            final known = progress?.known.contains(pick.item.id) ?? false;
            final repeat = progress?.reviews.containsKey(pick.item.id) ?? false;
            return ListView(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
              children: [
                header,
                const SizedBox(height: 22),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Expanded(flex: 9, child: _Preview()),
                    const SizedBox(width: 18),
                    Expanded(
                      flex: 11,
                      child: _Details(pick: pick, settings: settings),
                    ),
                  ],
                ),
                const SizedBox(height: 26),
                PrimaryButton(
                  label: l10n.applyNow,
                  icon: Icons.wallpaper_rounded,
                  busy: _applying,
                  onPressed: _apply,
                ),
                const SizedBox(height: 14),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: SecondaryButton(
                        label: isFavorite ? l10n.unfavorite : l10n.favorite,
                        selected: isFavorite,
                        icon: isFavorite
                            ? Icons.favorite_rounded
                            : Icons.favorite_border_rounded,
                        onPressed: () => ref
                            .read(progressProvider.notifier)
                            .toggleFavorite(pick.item.id),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: SecondaryButton(
                        label: l10n.share,
                        icon: Icons.ios_share_rounded,
                        onPressed: _sharing ? null : () => _share(pick),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                SecondaryButton(
                  label: l10n.tryAnotherStyle,
                  icon: Icons.style_rounded,
                  onPressed: _restyling ? null : _tryAnotherStyle,
                ),
                if (pick.item.canMark) ...[
                  const SizedBox(height: 12),
                  _WordButtons(
                    itemId: pick.item.id,
                    known: known,
                    repeat: repeat,
                  ),
                ],
                if (settings.showProgress) ...[
                  const SizedBox(height: 26),
                  const ProgressCard(),
                ],
              ],
            );
          },
        ),
      ),
    );
  }
}

class _Header extends StatelessWidget {
  const _Header({required this.date, required this.surprise});

  final String? date;
  final bool surprise;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final p = DayleafPalette.of(context);
    return Row(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (date != null)
                MonoText(
                  date!,
                  size: 12.5,
                  weight: FontWeight.w600,
                  color: p.inkSoft,
                ),
              const SizedBox(height: 4),
              ScreenTitle(l10n.homeTitle, size: 44),
            ],
          ),
        ),
        if (surprise) ...[
          const SizedBox(width: 12),
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Pill(
              label: l10n.surpriseBadge,
              icon: Icons.shuffle_rounded,
              color: DayleafPalette.yellow,
              textColor: DayleafPalette.onAccent,
            ),
          ),
        ],
      ],
    );
  }
}

/// The real wallpaper in a phone-shaped frame.
class _Preview extends ConsumerWidget {
  const _Preview();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final p = DayleafPalette.of(context);
    final preview = ref.watch(previewProvider);
    final size = ref.watch(displaySizeProvider).value ?? (1080, 2400);
    return AspectRatio(
      aspectRatio: size.$1 / size.$2,
      child: Semantics(
        image: true,
        label: l10n.previewLabel,
        child: Container(
          decoration: BoxDecoration(
            color: p.card,
            borderRadius: BorderRadius.circular(22),
            border: Border.all(color: p.line, width: kInkBorder),
            boxShadow: [
              BoxShadow(
                color: p.buttonShadow,
                offset: kHardShadow,
                blurRadius: 0,
              ),
            ],
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(22 - kInkBorder),
            child: switch (preview) {
              AsyncValue(value: final bytes?) => Image.memory(
                bytes,
                fit: BoxFit.cover,
                gaplessPlayback: true,
              ),
              _ => const Center(child: CircularProgressIndicator()),
            },
          ),
        ),
      ),
    );
  }
}

/// Category tag, the content and the facts of the day.
class _Details extends ConsumerWidget {
  const _Details({required this.pick, required this.settings});

  final DailyPick pick;
  final UserSettings settings;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final p = DayleafPalette.of(context);
    final lang = Localizations.localeOf(context).languageCode;
    final book = ref.watch(styleBookProvider).value;
    final recipe = book?.byName(pick.styleName);
    final (title, subtitle) = contentLines(
      pick.item,
      lang,
      settings.meaningLanguageFor(lang),
    );
    final description = l10n.categoryDescription(pick.categoryId);

    Widget fact(String label, String value) => Padding(
      padding: const EdgeInsets.only(top: 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          MonoText(
            label,
            size: 10.5,
            weight: FontWeight.w700,
            color: p.inkSoft,
            upper: true,
          ),
          const SizedBox(height: 1),
          Text(
            value,
            style: AppType.sansStyle(
              14,
              FontWeight.w600,
            ).copyWith(color: p.ink),
          ),
        ],
      ),
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Wrap(
          spacing: 6,
          runSpacing: 6,
          children: [
            DecoratedBox(
              decoration: BoxDecoration(
                color: p.ink,
                borderRadius: BorderRadius.circular(6),
              ),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                child: MonoText(
                  categoryCode(pick.categoryId),
                  size: 11,
                  weight: FontWeight.w700,
                  color: p.onInk,
                ),
              ),
            ),
            if (pick.isReview)
              Pill(
                label: l10n.reviewBadge,
                icon: Icons.replay_rounded,
                color: DayleafPalette.pinkTint,
                textColor: DayleafPalette.onAccent,
              ),
          ],
        ),
        const SizedBox(height: 10),
        Text(
          title,
          maxLines: 4,
          overflow: TextOverflow.ellipsis,
          style: AppType.display(22).copyWith(color: p.ink),
        ),
        if (subtitle != null) ...[
          const SizedBox(height: 6),
          Text(
            subtitle,
            maxLines: 4,
            overflow: TextOverflow.ellipsis,
            style: AppType.sansStyle(
              14,
              FontWeight.w500,
              height: 1.3,
            ).copyWith(color: p.ink),
          ),
        ],
        const SizedBox(height: 8),
        Text(
          description,
          maxLines: 3,
          overflow: TextOverflow.ellipsis,
          style: AppType.sansStyle(
            12.5,
            FontWeight.w400,
            height: 1.3,
          ).copyWith(color: p.inkSoft),
        ),
        const SizedBox(height: 4),
        if (recipe != null && book != null)
          fact(l10n.todayStyle, recipeLabel(l10n, book, recipe)),
        fact(l10n.todayScreen, l10n.target(settings.target)),
        fact(
          l10n.todayTomorrow,
          settings.dailyChangeEnabled ? l10n.tomorrowNewLeaf : l10n.tomorrowOff,
        ),
      ],
    );
  }
}

class _WordButtons extends ConsumerWidget {
  const _WordButtons({
    required this.itemId,
    required this.known,
    required this.repeat,
  });

  final String itemId;
  final bool known;
  final bool repeat;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final notifier = ref.read(progressProvider.notifier);
    final messenger = ScaffoldMessenger.of(context);
    void say(String text) => messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(text)));

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: SecondaryButton(
            label: l10n.iKnowThis,
            icon: Icons.check_rounded,
            selected: known,
            onPressed: () async {
              if (known) {
                await notifier.clearMark(itemId);
              } else {
                await notifier.markKnown(itemId);
                say(l10n.knownMarked);
              }
            },
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: SecondaryButton(
            label: l10n.showAgain,
            icon: Icons.replay_rounded,
            selected: repeat,
            onPressed: () async {
              if (repeat) {
                await notifier.clearMark(itemId);
              } else {
                await notifier.markRepeat(itemId);
                say(l10n.repeatMarked);
              }
            },
          ),
        ),
      ],
    );
  }
}
