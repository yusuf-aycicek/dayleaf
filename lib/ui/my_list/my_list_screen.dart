import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:share_plus/share_plus.dart';

import '../../app/providers.dart';
import '../../data/content_models.dart';
import '../../domain/my_list.dart';
import '../../l10n/gen/app_localizations.dart';
import '../../platform/file_port.dart';
import '../design/components.dart';
import '../design/palette.dart';
import '../onboarding/onboarding_screen.dart' show toggleCategory;
import '../theme.dart';
import '../widgets/empty_state.dart';

/// The user's own words, quotes and notes: add, edit, delete, import and
/// export, and whether they take turns on the wallpaper.
class MyListScreen extends ConsumerWidget {
  const MyListScreen({super.key});

  Future<void> _import(BuildContext context, WidgetRef ref) async {
    final l10n = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    void say(String text) => messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(text)));
    final list = ref.read(myListProvider.notifier);
    try {
      final bytes = await ref.read(filePortProvider).pickText();
      if (bytes == null) return;
      final r = await list.import(utf8.decode(bytes));
      say(l10n.myListImported(r.added, r.skipped));
    } catch (e) {
      debugPrint('dayleaf: import failed: $e');
      say(l10n.myListImportFailed);
    }
  }

  Future<void> _export(List<MyListItem> items) => SharePlus.instance.share(
    ShareParams(
      files: [
        XFile.fromData(
          // The byte order mark makes spreadsheets read it as UTF-8.
          utf8.encode('\uFEFF${MyListCsv.encode(items)}'),
          mimeType: 'text/csv',
          name: 'dayleaf.csv',
        ),
      ],
      fileNameOverrides: ['dayleaf.csv'],
    ),
  );

  void _delete(BuildContext context, WidgetRef ref, MyListItem item, int at) {
    final l10n = AppLocalizations.of(context);
    final list = ref.read(myListProvider.notifier);
    list.remove(item.id);
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(l10n.myListDeleted),
          action: SnackBarAction(
            label: l10n.undo,
            onPressed: () => list.restore(item, at),
          ),
        ),
      );
  }

  static void _open(BuildContext context, [MyListItem? item]) =>
      showModalBottomSheet<void>(
        context: context,
        showDragHandle: true,
        isScrollControlled: true,
        builder: (_) => MyListEditor(item: item),
      );

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final p = DayleafPalette.of(context);
    final items = ref.watch(myListProvider).value ?? const <MyListItem>[];
    final settings = ref.watch(settingsProvider).value;
    final id = ContentCatalog.myList.id;
    final used = settings?.categoryIds.contains(id) ?? false;
    // Something must stay selected, so the only interest cannot go.
    final onlyOne = used && settings!.categoryIds.length == 1;
    void toggle() => ref
        .read(settingsProvider.notifier)
        .change(
          (s) => s.copyWith(categoryIds: toggleCategory(s.categoryIds, id)),
        );

    return Scaffold(
      appBar: AppBar(title: Text(l10n.categoryMyList)),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
          children: [
            if (items.isEmpty)
              EmptyState(icon: Icons.edit_note_rounded, text: l10n.myListEmpty)
            else ...[
              GroupCard(
                children: [
                  Semantics(
                    toggled: used,
                    child: SettingRow(
                      icon: Icons.wallpaper_rounded,
                      title: l10n.myListUse,
                      onTap: onlyOne ? null : toggle,
                      trailing: InkSwitch(
                        value: used,
                        onChanged: (_) => onlyOne ? null : toggle(),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),
            ],
            PrimaryButton(
              label: l10n.myListAdd,
              icon: Icons.add_rounded,
              onPressed: () => _open(context),
            ),
            const SizedBox(height: 20),
            for (final (index, item) in items.indexed)
              Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: InkBox(
                  padding: const EdgeInsets.fromLTRB(14, 8, 4, 8),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              item.text,
                              style: AppType.sansStyle(
                                16,
                                FontWeight.w800,
                              ).copyWith(color: p.ink),
                            ),
                            if (item.detail.isNotEmpty)
                              Text(
                                item.detail,
                                style: AppType.sansStyle(
                                  13,
                                  FontWeight.w400,
                                ).copyWith(color: p.inkSoft),
                              ),
                          ],
                        ),
                      ),
                      IconButton(
                        tooltip: l10n.myListEdit,
                        icon: const Icon(Icons.edit_outlined),
                        onPressed: () => _open(context, item),
                      ),
                      IconButton(
                        tooltip: l10n.myListDelete,
                        icon: const Icon(Icons.delete_outline_rounded),
                        onPressed: () => _delete(context, ref, item, index),
                      ),
                    ],
                  ),
                ),
              ),
            const SizedBox(height: 8),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: SecondaryButton(
                    label: l10n.myListImport,
                    icon: Icons.file_open_outlined,
                    onPressed: () => _import(context, ref),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: SecondaryButton(
                    label: l10n.myListExport,
                    icon: Icons.ios_share_rounded,
                    onPressed: items.isEmpty ? null : () => _export(items),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Text(
              l10n.myListFormat,
              style: AppType.sansStyle(
                12.5,
                FontWeight.w400,
              ).copyWith(color: p.inkSoft),
            ),
          ],
        ),
      ),
    );
  }
}

/// The sheet that adds an entry, or edits [item].
class MyListEditor extends ConsumerStatefulWidget {
  const MyListEditor({super.key, this.item});

  final MyListItem? item;

  @override
  ConsumerState<MyListEditor> createState() => _MyListEditorState();
}

class _MyListEditorState extends ConsumerState<MyListEditor> {
  late final _text = TextEditingController(text: widget.item?.text);
  late final _detail = TextEditingController(text: widget.item?.detail);

  @override
  void dispose() {
    _text.dispose();
    _detail.dispose();
    super.dispose();
  }

  void _save() {
    final text = MyListCsv.clean(_text.text);
    final detail = MyListCsv.clean(_detail.text);
    if (text.isEmpty) return;
    final list = ref.read(myListProvider.notifier);
    final item = widget.item;
    if (item == null) {
      list.add(text, detail);
    } else {
      list.edit(item.copyWith(text: text, detail: detail));
    }
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    Widget field(TextEditingController c, String label, int max) => TextField(
      controller: c,
      maxLength: max,
      minLines: 1,
      maxLines: 4,
      // Line breaks would not survive the one-line-per-entry file.
      keyboardType: TextInputType.text,
      textCapitalization: TextCapitalization.none,
      decoration: InputDecoration(
        labelText: label,
        border: const OutlineInputBorder(),
      ),
      onChanged: (_) => setState(() {}),
    );
    return SafeArea(
      child: SingleChildScrollView(
        padding: EdgeInsets.fromLTRB(
          20,
          0,
          20,
          16 + MediaQuery.viewInsetsOf(context).bottom,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            ScreenTitle(
              widget.item == null ? l10n.myListAdd : l10n.myListEdit,
              size: 26,
            ),
            const SizedBox(height: 16),
            field(_text, l10n.myListText, MyListItem.maxText),
            const SizedBox(height: 8),
            field(_detail, l10n.myListDetail, MyListItem.maxDetail),
            const SizedBox(height: 12),
            PrimaryButton(
              label: l10n.save,
              onPressed: _text.text.trim().isEmpty ? null : _save,
            ),
          ],
        ),
      ),
    );
  }
}
