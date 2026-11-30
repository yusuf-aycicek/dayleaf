import 'package:flutter/material.dart';

import '../theme.dart';
import 'palette.dart';

/// Border width of cards, buttons and the tab bar line.
const double kInkBorder = 1.5;

/// Offset of the blur-free "printed" shadows.
const Offset kHardShadow = Offset(4, 4);

/// A box with a 1.5 px ink border, rounded corners and an optional
/// blur-free offset shadow.
class InkBox extends StatelessWidget {
  const InkBox({
    super.key,
    required this.child,
    this.color,
    this.radius = 14,
    this.shadow,
    this.padding,
    this.borderColor,
  });

  final Widget child;
  final Color? color;
  final double radius;

  /// Colour of the 4 px hard shadow; null for none.
  final Color? shadow;
  final EdgeInsetsGeometry? padding;
  final Color? borderColor;

  @override
  Widget build(BuildContext context) {
    final p = DayleafPalette.of(context);
    return Container(
      padding: padding,
      decoration: BoxDecoration(
        color: color ?? p.card,
        borderRadius: BorderRadius.circular(radius),
        border: Border.all(color: borderColor ?? p.line, width: kInkBorder),
        boxShadow: [
          if (shadow != null)
            BoxShadow(color: shadow!, offset: kHardShadow, blurRadius: 0),
        ],
      ),
      child: child,
    );
  }
}

/// The main call to action: ink ground, paper text, 56 px tall, with a
/// pink hard shadow. Shows a spinner while [busy].
class PrimaryButton extends StatelessWidget {
  const PrimaryButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
    this.trailingIcon,
    this.busy = false,
  });

  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;
  final IconData? trailingIcon;
  final bool busy;

  @override
  Widget build(BuildContext context) {
    final p = DayleafPalette.of(context);
    final enabled = onPressed != null && !busy;
    final fg = p.onInk;
    return Semantics(
      button: true,
      enabled: enabled,
      child: AnimatedOpacity(
        duration: const Duration(milliseconds: 120),
        opacity: onPressed == null ? 0.45 : 1,
        child: Container(
          constraints: const BoxConstraints(minHeight: 56),
          decoration: BoxDecoration(
            color: p.ink,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: p.ink, width: kInkBorder),
            boxShadow: [
              BoxShadow(
                color: p.buttonShadow,
                offset: kHardShadow,
                blurRadius: 0,
              ),
            ],
          ),
          child: Material(
            type: MaterialType.transparency,
            child: InkWell(
              borderRadius: BorderRadius.circular(14),
              onTap: enabled ? onPressed : null,
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 18,
                  vertical: 14,
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    if (busy)
                      SizedBox.square(
                        dimension: 18,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: fg,
                        ),
                      )
                    else if (icon != null)
                      Icon(icon, color: fg, size: 20),
                    if (busy || icon != null) const SizedBox(width: 10),
                    Flexible(
                      child: Text(
                        label,
                        textAlign: TextAlign.center,
                        style: AppType.sansStyle(
                          16,
                          FontWeight.w700,
                        ).copyWith(color: fg),
                      ),
                    ),
                    if (trailingIcon != null) ...[
                      const SizedBox(width: 10),
                      Icon(trailingIcon, color: fg, size: 20),
                    ],
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Outlined, see-through secondary button.
class SecondaryButton extends StatelessWidget {
  const SecondaryButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
    this.selected = false,
  });

  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;

  /// Filled with pink (e.g. an active "Favorite").
  final bool selected;

  @override
  Widget build(BuildContext context) {
    final p = DayleafPalette.of(context);
    final fg = selected ? DayleafPalette.onAccent : p.ink;
    return Semantics(
      button: true,
      selected: selected,
      child: Material(
        color: selected ? DayleafPalette.pink : Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
          side: BorderSide(color: p.line, width: kInkBorder),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onPressed,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 48),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  if (icon != null) ...[
                    Icon(icon, size: 18, color: fg),
                    const SizedBox(width: 8),
                  ],
                  Flexible(
                    child: Text(
                      label,
                      textAlign: TextAlign.center,
                      style: AppType.sansStyle(
                        14,
                        FontWeight.w700,
                      ).copyWith(color: fg),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// A small check mark in a black circle, in the corner of selected cards.
class CheckBadge extends StatelessWidget {
  const CheckBadge({super.key, this.size = 22});

  final double size;

  @override
  Widget build(BuildContext context) => Container(
    width: size,
    height: size,
    decoration: const BoxDecoration(
      color: Color(0xFF1A1A1A),
      shape: BoxShape.circle,
    ),
    child: Icon(Icons.check_rounded, size: size * 0.68, color: Colors.white),
  );
}

/// A tappable card that fills with [color] when selected, gets a 4 px
/// hard shadow and a check badge in the corner.
class SelectableCard extends StatelessWidget {
  const SelectableCard({
    super.key,
    required this.selected,
    required this.onTap,
    required this.child,
    this.color = DayleafPalette.pink,
    this.multi = true,
    this.padding = const EdgeInsets.fromLTRB(14, 12, 14, 12),
    this.semanticLabel,
  });

  final bool selected;
  final VoidCallback onTap;
  final Widget child;
  final Color color;
  final bool multi;
  final EdgeInsetsGeometry padding;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final p = DayleafPalette.of(context);
    return Semantics(
      selected: selected,
      checked: multi ? selected : null,
      inMutuallyExclusiveGroup: !multi,
      button: true,
      label: semanticLabel,
      child: Stack(
        // Keeps the parent's width (a card in a column or an Expanded
        // fills it), which the default loose fit would drop.
        fit: StackFit.passthrough,
        clipBehavior: Clip.none,
        children: [
          AnimatedContainer(
            duration: const Duration(milliseconds: 140),
            decoration: BoxDecoration(
              color: selected ? color : p.card,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: p.line, width: kInkBorder),
              boxShadow: [
                BoxShadow(
                  color: selected ? p.hardShadow : Colors.transparent,
                  offset: kHardShadow,
                  blurRadius: 0,
                ),
              ],
            ),
            child: Material(
              type: MaterialType.transparency,
              child: InkWell(
                borderRadius: BorderRadius.circular(14),
                onTap: onTap,
                child: Padding(
                  padding: padding,
                  child: DefaultTextStyle.merge(
                    style: TextStyle(
                      color: selected ? DayleafPalette.onAccent : p.ink,
                    ),
                    child: IconTheme.merge(
                      data: IconThemeData(
                        color: selected ? DayleafPalette.onAccent : p.ink,
                      ),
                      child: child,
                    ),
                  ),
                ),
              ),
            ),
          ),
          if (selected)
            const Positioned(top: -7, right: -7, child: CheckBadge()),
        ],
      ),
    );
  }
}

/// Text in JetBrains Mono, for labels, counters and dates.
class MonoText extends StatelessWidget {
  const MonoText(
    this.text, {
    super.key,
    this.size = 12,
    this.color,
    this.weight = FontWeight.w500,
    this.upper = false,
  });

  final String text;
  final double size;
  final Color? color;
  final FontWeight weight;
  final bool upper;

  @override
  Widget build(BuildContext context) => Text(
    upper ? text.toUpperCase() : text,
    style: AppType.monoStyle(
      size,
      weight: weight,
    ).copyWith(color: color ?? DayleafPalette.of(context).inkSoft),
  );
}

/// A rounded "pill" label.
class Pill extends StatelessWidget {
  const Pill({
    super.key,
    required this.label,
    this.color,
    this.textColor,
    this.icon,
    this.mono = true,
  });

  final String label;
  final Color? color;
  final Color? textColor;
  final IconData? icon;
  final bool mono;

  @override
  Widget build(BuildContext context) {
    final p = DayleafPalette.of(context);
    final fg = textColor ?? (color == null ? p.ink : DayleafPalette.onAccent);
    final style = mono
        ? AppType.monoStyle(11.5, weight: FontWeight.w600)
        : AppType.sansStyle(13, FontWeight.w700);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 5),
      decoration: BoxDecoration(
        color: color ?? Colors.transparent,
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: p.line, width: kInkBorder),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: 14, color: fg),
            const SizedBox(width: 5),
          ],
          Flexible(
            child: Text(label, style: style.copyWith(color: fg)),
          ),
        ],
      ),
    );
  }
}

/// A big screen title in Bricolage Grotesque 800.
class ScreenTitle extends StatelessWidget {
  const ScreenTitle(this.text, {super.key, this.size = 40});

  final String text;
  final double size;

  @override
  Widget build(BuildContext context) => Semantics(
    header: true,
    child: Text(
      text,
      style: AppType.display(size)
          .copyWith(color: DayleafPalette.of(context).ink),
    ),
  );
}

/// A title printed twice: a pink copy 3 px right and down, then the ink
/// on top, like slightly misregistered print.
class MisprintTitle extends StatelessWidget {
  const MisprintTitle(this.text, {super.key, this.size = 40});

  final String text;
  final double size;

  @override
  Widget build(BuildContext context) {
    final style = AppType.display(size);
    return Semantics(
      header: true,
      label: text,
      child: ExcludeSemantics(
        child: Stack(
          children: [
            Transform.translate(
              offset: const Offset(3, 3),
              child: Text(
                text,
                style: style.copyWith(color: DayleafPalette.pink),
              ),
            ),
            Text(
              text,
              style: style.copyWith(color: DayleafPalette.of(context).ink),
            ),
          ],
        ),
      ),
    );
  }
}

/// The ink-track switch with a coloured knob.
class InkSwitch extends StatelessWidget {
  const InkSwitch({
    super.key,
    required this.value,
    required this.onChanged,
    this.knob = DayleafPalette.pink,
  });

  final bool value;
  final ValueChanged<bool>? onChanged;
  final Color knob;

  @override
  Widget build(BuildContext context) {
    final p = DayleafPalette.of(context);
    return Switch(
      value: value,
      onChanged: onChanged,
      trackColor: WidgetStatePropertyAll(
        value ? p.ink : p.ink.withValues(alpha: 0.55),
      ),
      trackOutlineColor: WidgetStatePropertyAll(p.ink),
      trackOutlineWidth: const WidgetStatePropertyAll(kInkBorder),
      thumbColor: WidgetStatePropertyAll(value ? knob : p.paper),
      thumbIcon: WidgetStatePropertyAll(
        Icon(
          value ? Icons.check_rounded : Icons.close_rounded,
          size: 14,
          color: value ? DayleafPalette.onAccent : p.ink,
        ),
      ),
    );
  }
}

/// A row of equal segments (CEFR levels); the selected one is filled.
class SegmentedChoice<T> extends StatelessWidget {
  const SegmentedChoice({
    super.key,
    required this.values,
    required this.selected,
    required this.label,
    required this.onSelected,
    this.color = DayleafPalette.yellow,
    this.semanticLabel,
  });

  final List<T> values;
  final T selected;
  final String Function(T) label;
  final ValueChanged<T> onSelected;
  final Color color;
  final String Function(T)? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final p = DayleafPalette.of(context);
    return Container(
      decoration: BoxDecoration(
        color: p.card,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: p.line, width: kInkBorder),
      ),
      clipBehavior: Clip.antiAlias,
      child: Row(
        children: [
          for (var i = 0; i < values.length; i++) ...[
            if (i > 0) Container(width: kInkBorder, height: 44, color: p.line),
            Expanded(
              child: Semantics(
                button: true,
                selected: values[i] == selected,
                inMutuallyExclusiveGroup: true,
                label: semanticLabel?.call(values[i]),
                child: Material(
                  color: values[i] == selected ? color : Colors.transparent,
                  child: InkWell(
                    onTap: () => onSelected(values[i]),
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(minHeight: 44),
                      child: Center(
                        child: Padding(
                          padding: const EdgeInsets.symmetric(vertical: 8),
                          child: FittedBox(
                            fit: BoxFit.scaleDown,
                            child: Text(
                              label(values[i]),
                              style:
                                  AppType.monoStyle(
                                    13,
                                    weight: FontWeight.w700,
                                  ).copyWith(
                                    color: values[i] == selected
                                        ? DayleafPalette.onAccent
                                        : p.ink,
                                  ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

/// A small uppercase mono heading above a group of settings or cards.
class GroupLabel extends StatelessWidget {
  const GroupLabel(this.text, {super.key, this.padding});

  final String text;
  final EdgeInsetsGeometry? padding;

  @override
  Widget build(BuildContext context) => Padding(
    padding: padding ?? const EdgeInsets.fromLTRB(2, 22, 2, 8),
    child: Semantics(
      header: true,
      child: MonoText(text, upper: true, size: 12, weight: FontWeight.w700),
    ),
  );
}

/// One bordered card holding rows separated by thin lines.
class GroupCard extends StatelessWidget {
  const GroupCard({super.key, required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final p = DayleafPalette.of(context);
    return InkBox(
      child: ClipRRect(
        borderRadius: BorderRadius.circular(12.5),
        child: Material(
          type: MaterialType.transparency,
          child: Column(
            children: [
              for (var i = 0; i < children.length; i++) ...[
                if (i > 0)
                  Divider(
                    height: 1,
                    thickness: 1,
                    color: p.line.withValues(alpha: 0.2),
                  ),
                children[i],
              ],
            ],
          ),
        ),
      ),
    );
  }
}

/// A settings row: title, optional subtitle, value and chevron, or a
/// trailing widget such as a switch.
class SettingRow extends StatelessWidget {
  const SettingRow({
    super.key,
    required this.title,
    this.icon,
    this.value,
    this.trailing,
    this.onTap,
  });

  final String title;
  final IconData? icon;
  final String? value;
  final Widget? trailing;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final p = DayleafPalette.of(context);
    return InkWell(
      onTap: onTap,
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 56),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(14, 10, 10, 10),
          child: Row(
            children: [
              if (icon != null) ...[
                Icon(icon, size: 20, color: p.ink),
                const SizedBox(width: 12),
              ],
              Expanded(
                flex: 3,
                child: Text(
                  title,
                  style: AppType.sansStyle(
                    15,
                    FontWeight.w600,
                  ).copyWith(color: p.ink),
                ),
              ),
              if (value != null) ...[
                const SizedBox(width: 8),
                // A fixed share of the row, so every chevron lines up.
                Expanded(
                  flex: 2,
                  child: Text(
                    value!,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    textAlign: TextAlign.end,
                    style: AppType.sansStyle(
                      13,
                      FontWeight.w500,
                    ).copyWith(color: p.inkSoft),
                  ),
                ),
              ],
              const SizedBox(width: 8),
              trailing ??
                  (onTap == null
                      ? const SizedBox.shrink()
                      : Icon(Icons.chevron_right_rounded, color: p.ink)),
            ],
          ),
        ),
      ),
    );
  }
}
