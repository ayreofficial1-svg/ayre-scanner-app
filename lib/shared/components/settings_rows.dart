import 'package:flutter/material.dart';

import 'package:ayre_scanner/shared/animations/pressable_scale.dart';
import 'package:ayre_scanner/shared/icons/ayre_icons.dart';
import 'package:ayre_scanner/shared/layout/content_layout.dart';
import 'package:ayre_scanner/shared/layout/responsive.dart';
import 'package:ayre_scanner/shared/theme/app_theme.dart';

import 'cards.dart';
import 'chips.dart';

/// A grouped-list row shared by Profile, Settings and Support, so every list in
/// the app uses one row grammar and one disclosure convention: a chevron where
/// the row navigates, a switch where it toggles.
class SettingRow extends StatelessWidget {
  const SettingRow({
    super.key,
    required this.glyph,
    required this.title,
    this.subtitle,
    this.onTap,
    this.trailing,
    this.danger = false,
    this.enabled = true,
    this.toggled,
    this.status,
    this.titleColor,
    this.externalLink = false,
    this.error,
  });

  final AyreGlyph glyph;
  final String title;
  final String? subtitle;
  final VoidCallback? onTap;
  final Widget? trailing;
  final bool danger;
  final bool enabled;
  final bool? toggled;
  final String? status;
  final Color? titleColor;
  final bool externalLink;
  final String? error;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final tone = !enabled
        ? t.textDisabled
        : danger
        ? t.negativeText
        : t.textPrimary;
    final titleStyle = externalLink
        ? AppTypo.rowLabel(t, color: enabled ? t.link : t.textDisabled)
              .copyWith(decoration: TextDecoration.underline)
        : AppTypo.rowLabel(t, color: titleColor ?? tone);
    final accessory =
        trailing ??
        (externalLink
            ? AyreIcon(
                AyreGlyph.external,
                color: enabled ? t.link : t.textDisabled,
              )
            : null);
    final description = error ?? subtitle;
    final accessoryWidth = switch (accessory) {
      AyreChip chip => chip.singleLineWidth(context),
      Text(data: final text?, :final style) ||
      AyreText(data: final text, :final style) => singleLineTextWidth(
        context,
        text,
        style ?? const TextStyle(),
      ),
      _ => null,
    };
    final showChevron = onTap != null && (accessory == null || status != null);

    final row = ConstrainedBox(
      constraints: const BoxConstraints(minHeight: AppSpace.minTarget),
      child: Padding(
        padding: EdgeInsets.symmetric(
          horizontal: AppSpace.gutterOf(context),
          vertical: AppSpace.hairlineRowPadding,
        ),
        child: LayoutBuilder(
          builder: (context, constraints) {
            final tight = constraints.maxWidth < 320 &&
                MediaQuery.textScalerOf(context).scale(15) > 22;
            final iconGap = tight ? AppSpace.s8 : AppSpace.s13;
            final chevronGap = tight ? AppSpace.xxs : AppSpace.s8;
            final available =
                constraints.maxWidth -
                AppShape.iconTileSize -
                iconGap -
                (showChevron ? chevronGap + 18 : 0);
            final stackAccessory =
                accessoryWidth != null &&
                singleLineTextWidth(context, title, titleStyle) +
                        AppSpace.s8 +
                        accessoryWidth >
                    available;
            return Row(
              children: [
                Container(
                  width: AppShape.iconTileSize,
                  height: AppShape.iconTileSize,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: danger ? t.negativeSoft : t.surfaceRaised,
                    borderRadius: AppShape.field,
                  ),
                  child: AyreIcon(glyph, size: 22, color: tone),
                ),
                SizedBox(width: iconGap),
                Expanded(
                  flex: 2,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      AyreText(title, style: titleStyle),
                      if (description != null) ...[
                        const SizedBox(height: AppSpace.xxs),
                        AyreText(
                          description,
                          style: AppTypo.body(
                            t,
                            color: error == null
                                ? t.foregroundMuted
                                : t.negativeText,
                          ),
                        ),
                      ],
                      if (stackAccessory && accessory != null) ...[
                        const SizedBox(height: AppSpace.xxs),
                        accessory,
                      ],
                    ],
                  ),
                ),
                if (accessory != null && !stackAccessory) ...[
                  const SizedBox(width: AppSpace.s8),
                  if (toggled != null || accessory is AyreIcon)
                    accessory
                  else if (accessoryWidth != null)
                    SizedBox(width: accessoryWidth, child: accessory)
                  else
                    Flexible(child: accessory),
                ],
                if (showChevron) ...[
                  SizedBox(width: chevronGap),
                  AyreIcon(
                    AyreGlyph.forward,
                    size: 18,
                    color: t.foregroundMuted,
                  ),
                ],
              ],
            );
          },
        ),
      ),
    );

    if (onTap == null && enabled && toggled == null) return row;

    final action = enabled ? onTap : null;

    return Semantics(
      button: toggled == null && !externalLink,
      link: externalLink,
      liveRegion: error != null,
      enabled: enabled,
      toggled: toggled,
      onTap: action,
      label: [title, ?description, ?status].join(', '),
      excludeSemantics: true,
      child: action == null
          ? row
          : PressableScaleRow(onTap: action, child: row),
    );
  }
}

/// A borderless group of options shared by Profile and Settings.
class RowGroup extends StatelessWidget {
  const RowGroup({
    super.key,
    required this.children,
    this.color,
    this.indent,
    this.notch = false,
  });

  final List<Widget> children;
  final Color? color;
  final bool notch;

  /// Long-form content such as FAQ answers can opt into inset dividers.
  final double? indent;

  @override
  Widget build(BuildContext context) {
    return AyreCard(
      padding: const EdgeInsets.symmetric(vertical: 4),
      radius: AppRadius.control,
      borderColor: AppTheme.transparent,
      notch: notch,
      clip: true,
      color: color,
      child: Column(
        children: [
          for (var i = 0; i < children.length; i++) ...[
            if (i > 0 && indent != null) HairlineDivider(indent: indent!),
            children[i],
          ],
        ],
      ),
    );
  }
}
