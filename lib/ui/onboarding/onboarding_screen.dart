import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/daily_wallpaper_service.dart';
import '../../app/providers.dart';
import '../../core/app_config.dart';
import '../../core/clock.dart';
import '../../data/content_models.dart';
import '../../domain/user_settings.dart';
import '../../l10n/gen/app_localizations.dart';
import '../../rendering/wallpaper_renderer.dart';
import '../design/components.dart';
import '../design/palette.dart';
import '../labels.dart';
import '../theme.dart';
import '../widgets/style_picker.dart';
import '../widgets/ya_logo.dart';

enum _Step { welcome, interests, styles, target, apply }

/// First run, five steps: welcome (with the language) → interests (with
/// the word levels) → styles → where → apply. Choices are saved as they
/// are made, so the language switches immediately and nothing is lost if
/// the app is closed midway.
class OnboardingScreen extends ConsumerStatefulWidget {
  const OnboardingScreen({super.key});

  @override
  ConsumerState<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends ConsumerState<OnboardingScreen> {
  int _index = 0;
  bool _applying = false;

  void _update(UserSettings Function(UserSettings) change) =>
      ref.read(settingsProvider.notifier).change(change);

  void _go(int index) => setState(() => _index = index);

  Future<void> _finish() async {
    setState(() => _applying = true);
    final l10n = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    // Completing onboarding makes the root replace this screen, so nothing
    // below may use `ref` or `context` after the first await.
    final settings = ref.read(settingsProvider.notifier);
    final service = ref.read(serviceProvider);
    final container = ProviderScope.containerOf(context, listen: false);
    await settings.change((s) => s.copyWith(onboardingComplete: true));
    final result = await service.ensureToday(
      trigger: ApplyTrigger.user,
      force: true,
    );
    container.invalidate(progressProvider);
    if (mounted) setState(() => _applying = false);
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

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final settings = ref.watch(settingsProvider).value ?? const UserSettings();
    const steps = _Step.values;
    final index = _index.clamp(0, steps.length - 1);
    final step = steps[index];
    final counter = l10n.stepOf(index + 1, steps.length);

    final Widget page = switch (step) {
      _Step.welcome => _WelcomePage(
        counter: counter,
        settings: settings,
        onLanguage: (c) => _update((x) => x.withLanguage(c)),
        onStart: () => _go(1),
      ),
      _Step.interests => _StepPage(
        counter: counter,
        title: l10n.onboardingInterestsTitle,
        body: l10n.onboardingInterestsBody,
        onBack: () => _go(index - 1),
        action: PrimaryButton(
          label: settings.categoryIds.isEmpty
              ? l10n.selectAtLeastOne
              : l10n.continueSelected(settings.categoryIds.length),
          trailingIcon: Icons.arrow_forward_rounded,
          onPressed: settings.categoryIds.isEmpty ? null : () => _go(2),
        ),
        children: [_Interests(settings: settings, onChanged: _update)],
      ),
      _Step.styles => _StepPage(
        counter: counter,
        title: l10n.onboardingTemplateTitle,
        body: l10n.onboardingTemplateBody,
        onBack: () => _go(index - 1),
        action: PrimaryButton(
          label: l10n.next,
          trailingIcon: Icons.arrow_forward_rounded,
          onPressed: () => _go(3),
        ),
        children: [StylePicker(settings: settings, onChanged: _update)],
      ),
      _Step.target => _StepPage(
        counter: counter,
        title: l10n.onboardingTargetTitle,
        body: l10n.onboardingTargetBody,
        onBack: () => _go(index - 1),
        action: PrimaryButton(
          label: l10n.next,
          trailingIcon: Icons.arrow_forward_rounded,
          onPressed: () => _go(4),
        ),
        children: [
          for (final t in WallpaperTarget.values)
            Padding(
              padding: const EdgeInsets.only(bottom: 14, right: 4),
              child: SelectableCard(
                multi: false,
                selected: settings.target == t,
                color: DayleafPalette.yellow,
                onTap: () => _update((x) => x.copyWith(target: t)),
                child: Row(
                  children: [
                    Icon(targetIcon(t)),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Text(
                        l10n.target(t),
                        style: AppType.sansStyle(16, FontWeight.w700),
                      ),
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
      _Step.apply => _StepPage(
        counter: counter,
        title: l10n.onboardingApplyTitle,
        body: l10n.onboardingApplyBody,
        onBack: _applying ? null : () => _go(index - 1),
        action: PrimaryButton(
          label: l10n.onboardingApplyButton,
          icon: Icons.wallpaper_rounded,
          busy: _applying,
          onPressed: _finish,
        ),
        children: const [_ApplyArt()],
      ),
    };

    return Scaffold(
      body: AnimatedSwitcher(
        duration: const Duration(milliseconds: 200),
        child: KeyedSubtree(key: ValueKey(step), child: page),
      ),
    );
  }
}

/// Adds or removes [id], keeping catalog order.
List<String> toggleCategory(List<String> ids, String id) {
  final set = {...ids};
  if (!set.remove(id)) set.add(id);
  return [
    for (final c in ContentCatalog.selectable)
      if (set.contains(c.id)) c.id,
  ];
}

/// The step counter ("2 / 5") with a back arrow from the second step on.
class _TopBar extends StatelessWidget {
  const _TopBar({required this.counter, this.onBack, this.showBack = true});

  final String counter;
  final VoidCallback? onBack;
  final bool showBack;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final p = DayleafPalette.of(context);
    return SizedBox(
      height: 48,
      child: Row(
        children: [
          if (showBack)
            IconButton(
              tooltip: l10n.back,
              onPressed: onBack,
              icon: Icon(Icons.arrow_back_rounded, color: p.ink),
            )
          else
            const SizedBox(width: 4),
          MonoText(counter, size: 13, weight: FontWeight.w700, color: p.ink),
        ],
      ),
    );
  }
}

/// A step with a scrolling body and a fixed primary action at the bottom.
class _StepPage extends StatelessWidget {
  const _StepPage({
    required this.counter,
    required this.title,
    required this.body,
    required this.children,
    required this.action,
    required this.onBack,
  });

  final String counter;
  final String title;
  final String body;
  final List<Widget> children;
  final Widget action;
  final VoidCallback? onBack;

  @override
  Widget build(BuildContext context) {
    final p = DayleafPalette.of(context);
    return SafeArea(
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(8, 4, 16, 0),
            child: _TopBar(counter: counter, onBack: onBack),
          ),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
              children: [
                ScreenTitle(title, size: 34),
                const SizedBox(height: 10),
                Text(
                  body,
                  style: AppType.sansStyle(
                    15,
                    FontWeight.w400,
                    height: 1.4,
                  ).copyWith(color: p.inkSoft),
                ),
                const SizedBox(height: 20),
                ...children,
              ],
            ),
          ),
          DecoratedBox(
            decoration: BoxDecoration(
              border: Border(
                top: BorderSide(color: p.line, width: kInkBorder),
              ),
            ),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 14, 24, 18),
              child: action,
            ),
          ),
        ],
      ),
    );
  }
}

class _WelcomePage extends StatelessWidget {
  const _WelcomePage({
    required this.counter,
    required this.settings,
    required this.onLanguage,
    required this.onStart,
  });

  final String counter;
  final UserSettings settings;
  final ValueChanged<String> onLanguage;
  final VoidCallback onStart;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final p = DayleafPalette.of(context);
    final language =
        settings.languageCode ?? Localizations.localeOf(context).languageCode;
    return Stack(
      children: [
        // Two print-ink circles running off the top right corner.
        const Positioned(
          top: -70,
          right: -90,
          child: ExcludeSemantics(
            child: SizedBox(
              width: 300,
              height: 260,
              child: CustomPaint(painter: _CirclesPainter()),
            ),
          ),
        ),
        SafeArea(
          child: LayoutBuilder(
            builder: (context, constraints) => SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(20, 4, 24, 16),
              child: ConstrainedBox(
                constraints: BoxConstraints(
                  minHeight: constraints.maxHeight - 20,
                ),
                child: IntrinsicHeight(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      _TopBar(counter: counter, showBack: false),
                      const SizedBox(height: 64),
                      MisprintTitle(l10n.welcomeTitle, size: 40),
                      const SizedBox(height: 16),
                      Text(
                        l10n.welcomeBody,
                        style: AppType.sansStyle(
                          16,
                          FontWeight.w400,
                          height: 1.4,
                        ).copyWith(color: p.inkSoft),
                      ),
                      const SizedBox(height: 18),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: [
                          Pill(
                            label: l10n.pillNoInternet,
                            icon: Icons.wifi_off_rounded,
                          ),
                          Pill(
                            label: l10n.pillNoTracking,
                            icon: Icons.visibility_off_outlined,
                          ),
                          Pill(
                            label: l10n.pillNoAds,
                            icon: Icons.block_rounded,
                          ),
                        ],
                      ),
                      const Spacer(),
                      const SizedBox(height: 28),
                      const _WelcomePhone(),
                      const SizedBox(height: 28),
                      const Spacer(),
                      GroupLabel(
                        l10n.welcomeLanguage,
                        padding: const EdgeInsets.only(bottom: 10),
                      ),
                      // Two columns: eight language names do not fit in
                      // one row at 360 dp.
                      Wrap(
                        spacing: 12,
                        runSpacing: 10,
                        children: [
                          for (final code in appLanguages)
                            SizedBox(
                              width: (constraints.maxWidth - 44 - 12) / 2,
                              child: SelectableCard(
                                multi: false,
                                selected: language == code,
                                color: DayleafPalette.lightBlue,
                                onTap: () => onLanguage(code),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    MonoText(
                                      code.toUpperCase(),
                                      size: 11,
                                      weight: FontWeight.w700,
                                      color: language == code
                                          ? DayleafPalette.onAccent
                                          : p.inkSoft,
                                    ),
                                    const SizedBox(height: 2),
                                    Text(
                                      languageName(code),
                                      style: AppType.sansStyle(
                                        17,
                                        FontWeight.w800,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                        ],
                      ),
                      const SizedBox(height: 22),
                      PrimaryButton(
                        label: l10n.letsStart,
                        trailingIcon: Icons.arrow_forward_rounded,
                        onPressed: onStart,
                      ),
                      const SizedBox(height: 24),
                      const _Signature(),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

/// A sample wallpaper for the welcome page: the day's style (one of the
/// families that suit words) with a word in the app language. Drawn on
/// the device like every wallpaper; nothing is downloaded.
final _welcomeSample = FutureProvider.autoDispose.family<Uint8List?, String>((
  ref,
  language,
) async {
  final book = await ref.watch(styleBookProvider.future);
  final library = await ref.watch(contentLibraryProvider.future);
  final service = ref.read(serviceProvider);
  final day = dayIndexOf(service.clock.now());
  final recipes = [
    for (final r in book.recipes)
      if (r.family.fits.contains('english_words')) r,
  ];
  if (recipes.isEmpty) return null;
  final recipe = recipes[day % recipes.length];
  final sample = previewSample(
    library: library,
    categoryId: 'english_words',
    level: CefrLevel.b1,
    l10n: lookupAppLocalizations(Locale(language)),
    day: day,
  );
  final rendered = await WallpaperRenderer.render(
    content: sample,
    recipe: recipe,
    width: 360,
    height: 800,
  );
  try {
    return await WallpaperRenderer.encodePng(rendered.image);
  } finally {
    rendered.dispose();
  }
});

/// The sample wallpaper in a small, slightly tilted phone frame.
class _WelcomePhone extends ConsumerWidget {
  const _WelcomePhone();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final p = DayleafPalette.of(context);
    final lang = Localizations.localeOf(context).languageCode;
    final bytes = ref.watch(_welcomeSample(lang)).value;
    // Fixed size whatever the text scale: it is a picture, not text.
    const width = 118.0;
    return ExcludeSemantics(
      child: Center(
        child: Transform.rotate(
          angle: 0.07,
          child: Container(
            width: width,
            height: width * 800 / 360,
            decoration: BoxDecoration(
              color: p.card,
              borderRadius: BorderRadius.circular(18),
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
              borderRadius: BorderRadius.circular(18 - kInkBorder),
              child: bytes == null
                  ? const SizedBox.expand()
                  : Image.memory(
                      bytes,
                      fit: BoxFit.cover,
                      gaplessPlayback: true,
                    ),
            ),
          ),
        ),
      ),
    );
  }
}

class _CirclesPainter extends CustomPainter {
  const _CirclesPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final r = size.height * 0.42;
    canvas
      ..drawCircle(
        Offset(size.width - r * 1.05, r * 1.1),
        r,
        Paint()..color = DayleafPalette.pink,
      )
      ..drawCircle(
        Offset(size.width - r * 0.35, r * 1.45),
        r * 0.9,
        Paint()
          ..color = DayleafPalette.blue
          ..blendMode = BlendMode.multiply,
      );
  }

  @override
  bool shouldRepaint(_CirclesPainter old) => false;
}

/// The interests, grouped, each with its mono code, name and a real
/// example; a selected word category shows its level picker below it.
class _Interests extends ConsumerWidget {
  const _Interests({required this.settings, required this.onChanged});

  final UserSettings settings;
  final void Function(UserSettings Function(UserSettings)) onChanged;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final library = ref.watch(contentLibraryProvider).value;
    final lang = Localizations.localeOf(context).languageCode;
    final meaningLang = settings.meaningLanguageFor(lang);
    // One level picker per language, under its first selected category.
    final levelShownFor = <String>{};
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final g in CategoryGroup.values)
          // The user's own list is still empty at this point.
          if (g != CategoryGroup.mine) ...[
            GroupLabel(l10n.group(g)),
            for (final c in ContentCatalog.categories)
              if (c.group == g) ...[
                _InterestCard(
                  category: c,
                  example: _example(library, c.id, lang, meaningLang),
                  selected: settings.categoryIds.contains(c.id),
                  onTap: () => onChanged(
                    (x) => x.copyWith(
                      categoryIds: toggleCategory(x.categoryIds, c.id),
                    ),
                  ),
                ),
                if (c.kind == ContentKind.word &&
                    c.language != null &&
                    settings.categoryIds.contains(c.id) &&
                    levelShownFor.add(c.language!))
                  Padding(
                    padding: const EdgeInsets.fromLTRB(6, 2, 6, 14),
                    child: _LevelPicker(
                      language: c.language!,
                      level: settings.levelFor(c.language!),
                      onSelected: (l) =>
                          onChanged((x) => x.withLevel(c.language!, l)),
                    ),
                  ),
              ],
            // With a word category selected, the language of its meanings.
            if (g == CategoryGroup.languages && settings.hasWordCategory)
              Padding(
                padding: const EdgeInsets.fromLTRB(6, 0, 6, 14),
                child: _MeaningLanguagePicker(
                  language: meaningLang,
                  onSelected: (code) =>
                      onChanged((x) => x.copyWith(meaningLanguageCode: code)),
                ),
              ),
          ],
      ],
    );
  }

  static String? _example(
    ContentLibrary? library,
    String id,
    String lang,
    String meaningLang,
  ) {
    final item = library?.itemsOf(id).firstOrNull;
    return switch (item) {
      WordItem(:final headword, :final meaning) =>
        '$headword — ${meaning.resolve(meaningLang)}',
      TermItem(:final term) => term,
      TextItem(:final text) => text.resolve(lang),
      _ => null,
    };
  }
}

class _InterestCard extends StatelessWidget {
  const _InterestCard({
    required this.category,
    required this.example,
    required this.selected,
    required this.onTap,
  });

  final ContentCategory category;
  final String? example;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final p = DayleafPalette.of(context);
    final soft = selected ? DayleafPalette.onAccent : p.inkSoft;
    return Padding(
      padding: const EdgeInsets.only(bottom: 12, right: 4),
      child: SelectableCard(
        selected: selected,
        color: DayleafPalette.groupColor(category.group),
        onTap: onTap,
        child: Row(
          children: [
            Icon(categoryIcon(category.id), size: 22),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  MonoText(
                    categoryCode(category.id),
                    size: 10.5,
                    weight: FontWeight.w700,
                    color: soft,
                  ),
                  const SizedBox(height: 2),
                  Text(
                    l10n.category(category.id),
                    style: AppType.sansStyle(16, FontWeight.w800),
                  ),
                  if (example != null) ...[
                    const SizedBox(height: 3),
                    Text(
                      example!,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppType.sansStyle(
                        13,
                        FontWeight.w400,
                      ).copyWith(color: soft),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _LevelPicker extends StatelessWidget {
  const _LevelPicker({
    required this.language,
    required this.level,
    required this.onSelected,
  });

  final String language;
  final CefrLevel level;
  final ValueChanged<CefrLevel> onSelected;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final p = DayleafPalette.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          '${l10n.levelFor(l10n.wordLanguage(language))} · ${l10n.level(level)}',
          style: AppType.sansStyle(13, FontWeight.w600).copyWith(color: p.ink),
        ),
        const SizedBox(height: 6),
        SegmentedChoice<CefrLevel>(
          values: CefrLevel.values,
          selected: level,
          label: (l) => l.code,
          semanticLabel: (l) => '${l.code} · ${l10n.level(l)}',
          onSelected: onSelected,
        ),
      ],
    );
  }
}

/// The language of word meanings, as eight language codes.
class _MeaningLanguagePicker extends StatelessWidget {
  const _MeaningLanguagePicker({
    required this.language,
    required this.onSelected,
  });

  final String language;
  final ValueChanged<String> onSelected;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final p = DayleafPalette.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          '${l10n.meaningLanguage} · ${languageName(language)}',
          style: AppType.sansStyle(13, FontWeight.w600).copyWith(color: p.ink),
        ),
        const SizedBox(height: 2),
        Text(
          l10n.meaningLanguageHint,
          style: AppType.sansStyle(
            12,
            FontWeight.w400,
          ).copyWith(color: p.inkSoft),
        ),
        const SizedBox(height: 6),
        SegmentedChoice<String>(
          values: appLanguages,
          selected: language,
          label: (c) => c.toUpperCase(),
          semanticLabel: languageName,
          onSelected: onSelected,
        ),
      ],
    );
  }
}

class _ApplyArt extends StatelessWidget {
  const _ApplyArt();

  @override
  Widget build(BuildContext context) {
    final p = DayleafPalette.of(context);
    return Padding(
      padding: const EdgeInsets.only(top: 12),
      child: Center(
        child: InkBox(
          color: DayleafPalette.yellow,
          radius: 22,
          shadow: p.buttonShadow,
          padding: const EdgeInsets.all(22),
          child: const Icon(
            Icons.offline_bolt_outlined,
            size: 56,
            color: DayleafPalette.onAccent,
          ),
        ),
      ),
    );
  }
}

/// The small personal signature at the bottom of the welcome page.
class _Signature extends StatelessWidget {
  const _Signature();

  @override
  Widget build(BuildContext context) {
    final p = DayleafPalette.of(context);
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        const YaLogo(size: 26),
        const SizedBox(width: 10),
        Flexible(
          child: MonoText(
            AppConfig.developerName,
            size: 12,
            weight: FontWeight.w600,
            color: p.inkSoft,
          ),
        ),
      ],
    );
  }
}
