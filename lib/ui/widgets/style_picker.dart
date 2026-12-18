import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/daily_wallpaper_service.dart' show categoryLabel;
import '../../app/providers.dart';
import '../../app/wallpaper_text.dart';
import '../../core/clock.dart';
import '../../data/content_models.dart';
import '../../domain/user_settings.dart';
import '../../l10n/gen/app_localizations.dart';
import '../../rendering/style/style_book.dart';
import '../../rendering/wallpaper_content.dart';
import '../../rendering/layout.dart';
import '../../rendering/wallpaper_renderer.dart';
import '../design/components.dart';
import '../design/palette.dart';
import '../theme.dart';

/// What the style previews show: a real item of [categoryId] (at the
/// user's English level for words), so the badge and the text always
/// match. Until the content has loaded, a motivation line with the
/// motivation badge.
WallpaperContent previewSample({
  required ContentLibrary? library,
  required String? categoryId,
  required CefrLevel level,
  required AppLocalizations l10n,
  int? day,
  String? meaningLanguage,
}) {
  day ??= dayIndexOf(DateTime.now());
  final items = categoryId == null || library == null
      ? const <ContentItem>[]
      : library.itemsOf(categoryId);
  if (items.isNotEmpty) {
    final item = items.firstWhere(
      (i) => i is! WordItem || i.level == level,
      orElse: () => items.first,
    );
    return wallpaperContentFor(
      item,
      l10n: l10n,
      day: day,
      meaningLanguage: meaningLanguage,
    );
  }
  final tr = l10n.localeName.startsWith('tr');
  return WallpaperContent(
    language: tr ? 'tr' : 'en',
    categoryId: 'motivation',
    categoryLabel: categoryLabel(l10n, 'motivation'),
    day: day,
    labels: wallpaperLabels(l10n, day),
    title: tr ? 'Küçük adımlar birikir.' : 'Small steps add up.',
    body: tr
        ? 'Günde on dakika, bir yılda 60 saatten fazla eder.'
        : 'Ten minutes a day is more than 60 hours a year.',
  );
}

/// The category a family's previews show: one of the user's interests the
/// family suits, else the family's first suited category.
String? previewCategory(StyleFamily family, UserSettings settings) {
  for (final c in family.fits) {
    if (settings.categoryIds.contains(c)) return c;
  }
  return family.fits.firstOrNull ?? settings.categoryIds.firstOrNull;
}

/// The end of a recipe name, after its family: "dictionary_ivory" → "ivory".
String recipeVariant(StyleRecipe r) {
  final prefix = '${r.family.id}_';
  return r.name.startsWith(prefix) ? r.name.substring(prefix.length) : r.name;
}

/// "Sözlük · Fildişi": the name of a recipe, from its family and colour.
String recipeLabel(AppLocalizations l10n, StyleBook book, StyleRecipe r) {
  final lang = l10n.localeName.split('_').first;
  return l10n.styleNamed(
    r.family.name(lang),
    l10n.styleVariant(recipeVariant(r)),
  );
}

/// Summary for the settings row.
String styleSummary(AppLocalizations l10n, StyleBook? book, UserSettings s) {
  if (s.styleSurprise) {
    final n = book == null
        ? s.styleFamilies.length
        : book.families.where((f) => s.styleFamilies.contains(f.id)).length;
    return n == 0 || (book != null && n == book.families.length)
        ? l10n.styleSummaryAll
        : l10n.styleSummarySurprise(n);
  }
  final r = book?.byName(s.styleName) ?? book?.recipes.firstOrNull;
  return r == null || book == null ? '' : recipeLabel(l10n, book, r);
}

/// Adds or removes [family] from the surprise families. An empty list
/// means every family; the last family cannot be removed (returns null).
List<String>? toggleFamily(
  StyleBook book,
  List<String> selected,
  String family,
) {
  final all = [for (final f in book.families) f.id];
  final set = selected.isEmpty ? {...all} : {...selected};
  if (!set.remove(family)) set.add(family);
  if (set.isEmpty) return null;
  final ordered = [
    for (final id in all)
      if (set.contains(id)) id,
  ];
  return ordered.length == all.length ? const [] : ordered;
}

/// The "Surprise me" card and the style families as a three-column grid
/// of live previews. With the surprise on, a tap toggles the whole family;
/// with it off, it chooses one recipe.
class StylePicker extends ConsumerWidget {
  const StylePicker({
    super.key,
    required this.settings,
    required this.onChanged,
  });

  final UserSettings settings;
  final void Function(UserSettings Function(UserSettings)) onChanged;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final p = DayleafPalette.of(context);
    final book = ref.watch(styleBookProvider).value;
    final library = ref.watch(contentLibraryProvider).value;
    final lang = Localizations.localeOf(context).languageCode;
    if (book == null) {
      return const Padding(
        padding: EdgeInsets.all(24),
        child: Center(child: CircularProgressIndicator()),
      );
    }
    final surprise = settings.styleSurprise;
    final chosen = book.byName(settings.styleName) ?? book.recipes.first;
    bool familyOn(String id) =>
        settings.styleFamilies.isEmpty || settings.styleFamilies.contains(id);

    void tapFamily(String id) {
      final next = toggleFamily(book, settings.styleFamilies, id);
      if (next == null) {
        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(SnackBar(content: Text(l10n.styleKeepOne)));
        return;
      }
      onChanged((s) => s.copyWith(styleFamilies: next));
    }

    void setSurprise(bool v) => onChanged(
      (s) => s.copyWith(
        styleSurprise: v,
        styleName: s.styleName ?? book.recipes.first.name,
      ),
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        InkBox(
          color: DayleafPalette.yellow,
          child: Material(
            type: MaterialType.transparency,
            child: InkWell(
              borderRadius: BorderRadius.circular(14),
              onTap: () => setSurprise(!surprise),
              child: Padding(
                padding: const EdgeInsets.fromLTRB(14, 12, 10, 12),
                child: Row(
                  children: [
                    const Icon(
                      Icons.shuffle_rounded,
                      color: DayleafPalette.onAccent,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            l10n.styleSurprise,
                            style: AppType.sansStyle(
                              16,
                              FontWeight.w800,
                            ).copyWith(color: DayleafPalette.onAccent),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            l10n.styleSurpriseSubtitle,
                            style: AppType.sansStyle(
                              13,
                              FontWeight.w500,
                            ).copyWith(color: DayleafPalette.onAccent),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    InkSwitch(value: surprise, onChanged: setSurprise),
                  ],
                ),
              ),
            ),
          ),
        ),
        const SizedBox(height: 14),
        Text(
          surprise ? l10n.styleFamiliesHint : l10n.styleChooseHint,
          style: AppType.sansStyle(
            14,
            FontWeight.w400,
          ).copyWith(color: p.inkSoft),
        ),
        for (final family in book.families)
          _FamilyGrid(
            family: family,
            recipes: book.ofFamily(family.id),
            language: lang,
            sample: previewSample(
              library: library,
              categoryId: previewCategory(family, settings),
              level: settings.levelFor(
                ContentCatalog.byId(previewCategory(family, settings) ?? '')
                        ?.language ??
                    'en',
              ),
              l10n: l10n,
              meaningLanguage: settings.meaningLanguageFor(lang),
            ),
            surprise: surprise,
            familySelected: familyOn(family.id),
            chosen: surprise ? null : chosen.name,
            labelOf: (r) => recipeLabel(l10n, book, r),
            onFamilyTap: () => tapFamily(family.id),
            onRecipeTap: (r) => surprise
                ? tapFamily(family.id)
                : onChanged((s) => s.copyWith(styleName: r.name)),
          ),
      ],
    );
  }
}

class _FamilyGrid extends StatelessWidget {
  const _FamilyGrid({
    required this.family,
    required this.recipes,
    required this.language,
    required this.sample,
    required this.surprise,
    required this.familySelected,
    required this.chosen,
    required this.labelOf,
    required this.onFamilyTap,
    required this.onRecipeTap,
  });

  final StyleFamily family;
  final List<StyleRecipe> recipes;
  final String language;
  final WallpaperContent sample;
  final bool surprise;
  final bool familySelected;
  final String? chosen;
  final String Function(StyleRecipe) labelOf;
  final VoidCallback onFamilyTap;
  final ValueChanged<StyleRecipe> onRecipeTap;

  @override
  Widget build(BuildContext context) {
    final p = DayleafPalette.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // In surprise mode the heading toggles the family too.
        Semantics(
          button: surprise,
          checked: surprise ? familySelected : null,
          child: InkWell(
            onTap: surprise ? onFamilyTap : null,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(2, 20, 2, 10),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      family.name(language).toUpperCase(),
                      style: AppType.monoStyle(
                        12.5,
                        weight: FontWeight.w700,
                      ).copyWith(color: p.ink),
                    ),
                  ),
                  if (surprise)
                    Icon(
                      familySelected
                          ? Icons.check_circle_rounded
                          : Icons.radio_button_unchecked_rounded,
                      size: 22,
                      color: p.ink,
                    ),
                ],
              ),
            ),
          ),
        ),
        LayoutBuilder(
          builder: (context, constraints) {
            const gap = 12.0;
            final w = (constraints.maxWidth - 2 * gap - 4) / 3;
            return Wrap(
              spacing: gap,
              runSpacing: gap + 4,
              children: [
                for (final r in recipes)
                  SizedBox(
                    width: w,
                    child: _StyleTile(
                      recipe: r,
                      sample: sample,
                      label: labelOf(r),
                      selected: surprise ? familySelected : r.name == chosen,
                      onTap: () => onRecipeTap(r),
                    ),
                  ),
              ],
            );
          },
        ),
      ],
    );
  }
}

class _StyleTile extends StatelessWidget {
  const _StyleTile({
    required this.recipe,
    required this.sample,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final StyleRecipe recipe;
  final WallpaperContent sample;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final p = DayleafPalette.of(context);
    final preview = ClipRRect(
      borderRadius: BorderRadius.circular(10.5),
      child: AspectRatio(
        aspectRatio: StylePreview.aspectRatio,
        child: StylePreview(recipe: recipe, content: sample),
      ),
    );
    return Semantics(
      button: true,
      selected: selected,
      label: label,
      child: GestureDetector(
        onTap: onTap,
        behavior: HitTestBehavior.opaque,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Stack(
              clipBehavior: Clip.none,
              children: [
                if (selected)
                  Container(
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: p.ink, width: 2),
                      boxShadow: const [
                        BoxShadow(
                          color: DayleafPalette.pink,
                          offset: kHardShadow,
                          blurRadius: 0,
                        ),
                      ],
                    ),
                    child: preview,
                  )
                else
                  Opacity(
                    opacity: 0.5,
                    child: CustomPaint(
                      foregroundPainter: _DashedBorder(color: p.ink),
                      child: Padding(
                        padding: const EdgeInsets.all(2),
                        child: preview,
                      ),
                    ),
                  ),
                if (selected)
                  const Positioned(
                    top: -7,
                    right: -7,
                    child: CheckBadge(size: 20),
                  ),
              ],
            ),
            const SizedBox(height: 6),
            ExcludeSemantics(
              child: Text(
                label,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: AppType.monoStyle(
                  10.5,
                  weight: FontWeight.w600,
                ).copyWith(color: selected ? p.ink : p.inkSoft),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _DashedBorder extends CustomPainter {
  _DashedBorder({required this.color});

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = kInkBorder;
    final path = Path()
      ..addRRect(
        RRect.fromRectAndRadius(
          (Offset.zero & size).deflate(kInkBorder / 2),
          const Radius.circular(12),
        ),
      );
    for (final metric in path.computeMetrics()) {
      for (var d = 0.0; d < metric.length; d += 9) {
        canvas.drawPath(metric.extractPath(d, d + 5), paint);
      }
    }
  }

  @override
  bool shouldRepaint(_DashedBorder old) => old.color != color;
}

/// The safe-area part of a real render of [recipe] with [content]: the
/// region where the text sits, which is what tells styles apart.
class StylePreview extends StatefulWidget {
  const StylePreview({super.key, required this.recipe, required this.content});

  final StyleRecipe recipe;
  final WallpaperContent content;

  /// Render size of the whole wallpaper before cropping.
  static const Size renderSize = Size(300, 650);

  /// The crop: the text safe area with a little margin.
  static Rect get crop =>
      WallpaperSafeArea.textBox(renderSize).inflate(renderSize.width * 0.04);

  static double get aspectRatio => crop.width / crop.height;

  @override
  State<StylePreview> createState() => _StylePreviewState();
}

/// Cropped previews, shared between screens. Holds one handle per image;
/// widgets get their own clones, so eviction never frees an image that is
/// on screen.
final _cache = <String, ui.Image>{};
const _cacheLimit = 64;

class _StylePreviewState extends State<StylePreview> {
  ui.Image? _image;

  String get _key =>
      '${widget.recipe.name}|${widget.content.language}|'
      '${widget.content.categoryId}|${widget.content.title}';

  @override
  void initState() {
    super.initState();
    _render();
  }

  @override
  void didUpdateWidget(StylePreview old) {
    super.didUpdateWidget(old);
    if (old.recipe.name != widget.recipe.name ||
        old.content.title != widget.content.title ||
        old.content.language != widget.content.language) {
      _render();
    }
  }

  Future<void> _render() async {
    final key = _key;
    var cached = _cache.remove(key);
    if (cached == null) {
      const size = StylePreview.renderSize;
      final r = await WallpaperRenderer.render(
        content: widget.content,
        recipe: widget.recipe,
        width: size.width.round(),
        height: size.height.round(),
      );
      final crop = StylePreview.crop;
      final recorder = ui.PictureRecorder();
      Canvas(recorder).drawImageRect(
        r.image,
        crop,
        Offset.zero & crop.size,
        Paint()..filterQuality = FilterQuality.medium,
      );
      final picture = recorder.endRecording();
      cached = await picture.toImage(crop.width.round(), crop.height.round());
      picture.dispose();
      r.dispose();
      // Another preview may have rendered the same key meanwhile.
      _cache.remove(key)?.dispose();
    }
    _cache[key] = cached;
    while (_cache.length > _cacheLimit) {
      _cache.remove(_cache.keys.first)!.dispose();
    }
    if (!mounted || key != _key) return;
    final old = _image;
    setState(() => _image = cached!.clone());
    // Free the previous handle only after the frame that replaced it.
    WidgetsBinding.instance.addPostFrameCallback((_) => old?.dispose());
  }

  @override
  void dispose() {
    _image?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => _image == null
      ? ColoredBox(color: widget.recipe.palette.ground)
      : RawImage(image: _image, fit: BoxFit.cover);
}
