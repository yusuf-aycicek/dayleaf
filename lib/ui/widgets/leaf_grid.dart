import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../app/providers.dart';
import '../../core/clock.dart';
import '../../data/content_models.dart';
import '../../l10n/gen/app_localizations.dart';
import '../design/components.dart';
import '../design/palette.dart';
import '../theme.dart';
import '../labels.dart';
import 'content_tile.dart';

/// One past wallpaper: the item, the day it was shown and its style.
typedef Leaf = ({ContentItem item, int? day, String? styleName});

/// A screen title over a two-column grid of small wallpaper previews,
/// each with its date and content below. Used by history and favorites.
class LeafGrid extends ConsumerWidget {
  const LeafGrid({
    super.key,
    required this.title,
    required this.leaves,
    required this.empty,
  });

  final String title;
  final List<Leaf> leaves;
  final Widget empty;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final favorites =
        ref.watch(progressProvider).value?.favorites ?? const <String>[];
    final rows = (leaves.length + 1) ~/ 2;
    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: CustomScrollView(
          slivers: [
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(20, 28, 20, 18),
              sliver: SliverToBoxAdapter(child: ScreenTitle(title, size: 44)),
            ),
            if (leaves.isEmpty)
              SliverFillRemaining(hasScrollBody: false, child: empty)
            else
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(20, 0, 20, 28),
                sliver: SliverList.separated(
                  itemCount: rows,
                  separatorBuilder: (_, _) => const SizedBox(height: 22),
                  itemBuilder: (context, row) => Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      for (var i = row * 2; i < row * 2 + 2; i++) ...[
                        if (i.isOdd) const SizedBox(width: 16),
                        Expanded(
                          child: i < leaves.length
                              ? _LeafCard(
                                  leaf: leaves[i],
                                  isFavorite: favorites.contains(
                                    leaves[i].item.id,
                                  ),
                                )
                              : const SizedBox.shrink(),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _LeafCard extends ConsumerWidget {
  const _LeafCard({required this.leaf, required this.isFavorite});

  final Leaf leaf;
  final bool isFavorite;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final p = DayleafPalette.of(context);
    final lang = Localizations.localeOf(context).languageCode;
    final size = ref.watch(displaySizeProvider).value ?? (1080, 2400);
    final meaningLang = meaningLanguageOf(
      context,
      ref.watch(settingsProvider).value,
    );
    final (title, _) = contentLines(leaf.item, lang, meaningLang);
    final date = leaf.day == null
        ? null
        : DateFormat('d MMM yyyy', lang).format(dateOfDayIndex(leaf.day!));
    final thumb = leaf.day == null
        ? null
        : ref.watch(
            thumbnailProvider((
              itemId: leaf.item.id,
              day: leaf.day!,
              styleName: leaf.styleName,
            )),
          );

    void open() => showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      builder: (_) => ContentDetail(
        item: leaf.item,
        language: lang,
        meaningLanguage: meaningLang,
      ),
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Stack(
          children: [
            Semantics(
              button: true,
              label: title,
              child: GestureDetector(
                onTap: open,
                child: AspectRatio(
                  aspectRatio: size.$1 / size.$2,
                  child: Container(
                    decoration: BoxDecoration(
                      color: p.card,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: p.line, width: kInkBorder),
                    ),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(14 - kInkBorder),
                      child: switch (thumb) {
                        AsyncValue(value: final bytes?) => Image.memory(
                          bytes,
                          fit: BoxFit.cover,
                          gaplessPlayback: true,
                        ),
                        _ => const SizedBox.expand(),
                      },
                    ),
                  ),
                ),
              ),
            ),
            Positioned(
              top: 6,
              right: 6,
              child: Material(
                color: isFavorite ? DayleafPalette.pink : p.paper,
                shape: CircleBorder(
                  side: BorderSide(color: p.line, width: kInkBorder),
                ),
                child: IconButton(
                  visualDensity: VisualDensity.compact,
                  tooltip: isFavorite ? l10n.unfavorite : l10n.favorite,
                  onPressed: () => ref
                      .read(progressProvider.notifier)
                      .toggleFavorite(leaf.item.id),
                  icon: Icon(
                    isFavorite
                        ? Icons.favorite_rounded
                        : Icons.favorite_border_rounded,
                    size: 18,
                    color: isFavorite ? DayleafPalette.onAccent : p.ink,
                  ),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        if (date != null)
          MonoText(date, size: 11, weight: FontWeight.w600, color: p.inkSoft),
        const SizedBox(height: 2),
        Text(
          title,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: AppType.sansStyle(
            14,
            FontWeight.w700,
            height: 1.2,
          ).copyWith(color: p.ink),
        ),
      ],
    );
  }
}
