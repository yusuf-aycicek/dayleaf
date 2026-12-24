import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/providers.dart';
import '../../l10n/gen/app_localizations.dart';
import '../design/components.dart';
import '../design/palette.dart';
import '../theme.dart';

/// Chooses, changes or removes the user's own background photo.
class PhotoSheet extends ConsumerStatefulWidget {
  const PhotoSheet({super.key});

  @override
  ConsumerState<PhotoSheet> createState() => _PhotoSheetState();
}

class _PhotoSheetState extends ConsumerState<PhotoSheet> {
  bool _busy = false;
  bool _failed = false;

  Future<void> _choose() async {
    setState(() {
      _busy = true;
      _failed = false;
    });
    try {
      final id = await ref.read(serviceProvider).photos?.pick();
      if (id != null) {
        await ref
            .read(settingsProvider.notifier)
            .change((s) => s.withPhoto(id));
      }
    } catch (e) {
      debugPrint('dayleaf: choosing a photo failed: $e');
      _failed = true;
    }
    if (mounted) setState(() => _busy = false);
  }

  Future<void> _remove() async {
    // The setting first: a wallpaper drawn in between must not need a file
    // that is already gone.
    await ref.read(settingsProvider.notifier).change((s) => s.withPhoto(null));
    await ref.read(serviceProvider).photos?.clear();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final p = DayleafPalette.of(context);
    final chosen = ref.watch(settingsProvider).value?.photoId != null;
    final photo = ref.watch(photoProvider).value;
    final style = AppType.sansStyle(14, FontWeight.w400);
    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            ScreenTitle(l10n.settingsPhoto, size: 26),
            const SizedBox(height: 10),
            Text(l10n.photoHint, style: style.copyWith(color: p.inkSoft)),
            const SizedBox(height: 16),
            if (chosen && photo != null) ...[
              Center(
                child: InkBox(
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(12.5),
                    child: Image.memory(
                      photo,
                      height: 160,
                      fit: BoxFit.contain,
                      gaplessPlayback: true,
                      excludeFromSemantics: true,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 20),
            ],
            if (_failed) ...[
              Semantics(
                liveRegion: true,
                child: Text(
                  l10n.photoFailed,
                  style: style.copyWith(
                    color: p.ink,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              const SizedBox(height: 12),
            ],
            PrimaryButton(
              label: chosen ? l10n.photoChange : l10n.photoChoose,
              icon: Icons.photo_library_outlined,
              busy: _busy,
              onPressed: _choose,
            ),
            if (chosen) ...[
              const SizedBox(height: 14),
              SecondaryButton(
                label: l10n.photoRemove,
                icon: Icons.close_rounded,
                onPressed: _busy ? null : _remove,
              ),
            ],
          ],
        ),
      ),
    );
  }
}
