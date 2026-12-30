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
    final grouped = _AccountRows.of(context);
    final tile = grouped ? 40.0 : AppShape.iconTileSize;
    final tone = !enabled
        ? t.textDisabled
        : danger
        ? t.negativeText
        : t.textPrimary;
    final titleStyle = externalLink
        ? AppTypo.rowLabel(
            t,
            color: enabled ? t.link : t.textDisabled,
          ).copyWith(decoration: TextDecoration.underline)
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
      AyreText(
        data: final text,
        :final style,
      ) => singleLineTextWidth(context, text, style ?? const TextStyle()),
      _ => null,
    };
    final showChevron = onTap != null && (accessory == null || status != null);

    final row = ConstrainedBox(
      constraints: const BoxConstraints(minHeight: AppSpace.minTarget),
      child: Padding(
        padding: EdgeInsets.symmetric(
          horizontal: grouped ? AppSpace.md : AppSpace.gutterOf(context),
          vertical: grouped ? AppSpace.sm : AppSpace.hairlineRowPadding,
        ),
        child: LayoutBuilder(
          builder: (context, constraints) {
            final tight =
                constraints.maxWidth < 320 &&
                MediaQuery.textScalerOf(context).scale(15) > 22;
            final iconGap = tight
                ? AppSpace.s8
                : grouped
                ? AppSpace.sm
                : AppSpace.s13;
            final chevronGap = tight ? AppSpace.xxs : AppSpace.s8;
            final available =
                constraints.maxWidth -
                tile -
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
                  width: tile,
                  height: tile,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: danger
                        ? t.negativeSoft
                        : grouped
                        ? t.accentSoft
                        : t.surfaceRaised,
                    borderRadius: grouped
                        ? BorderRadius.circular(11)
                        : AppShape.field,
                  ),
                  child: AyreIcon(
                    glyph,
                    size: grouped ? 20 : 22,
                    color: grouped && enabled && !danger ? t.accentInk : tone,
                  ),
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
                        SizedBox(height: grouped ? 3 : AppSpace.xxs),
                        AyreText(
                          description,
                          style: grouped
                              ? AppTypo.caption(
                                  t,
                                  color: error == null
                                      ? t.foregroundMuted
                                      : t.negativeText,
                                ).copyWith(height: 1.45)
                              : AppTypo.body(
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

/// The same section heading anchors Profile, Settings and their detail pages.
class AccountGroupLabel extends StatelessWidget {
  const AccountGroupLabel(this.label, {super.key});
  final String label;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    return Semantics(
      header: true,
      child: Padding(
        padding: const EdgeInsets.only(bottom: AppSpace.s8),
        child: Align(
          alignment: AlignmentDirectional.centerStart,
          child: AyreText(
            label.toUpperCase(),
            style: AppTypo.label(t, color: t.sectionInk),
          ),
        ),
      ),
    );
  }
}

/// Applies only to the account-style groups, including rows built by
/// listenable builders. Other menus and the testing controls keep their style.
class _AccountRows extends InheritedWidget {
  const _AccountRows({required super.child, required this.enabled});
  final bool enabled;

  static bool of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<_AccountRows>()?.enabled ??
      false;

  @override
  bool updateShouldNotify(_AccountRows oldWidget) =>
      enabled != oldWidget.enabled;
}

class RowGroup extends StatelessWidget {
  const RowGroup({
    super.key,
    required this.children,
    this.color,
    this.indent,
    this.notch = false,
  }) : _account = false;

  const RowGroup.account({
    super.key,
    required this.children,
    this.color,
    this.indent,
    this.notch = false,
  }) : _account = true;

  /// Retain a standalone control's existing typography and tile dimensions.
  static Widget standardRow(Widget child) =>
      _AccountRows(enabled: false, child: child);

  final bool _account;
  final List<Widget> children;
  final Color? color;
  final bool notch;

  /// Long-form content such as FAQ answers can opt into inset dividers.
  final double? indent;

  @override
  Widget build(BuildContext context) {
    if (_account) {
      final inset = indent ?? AppSpace.md;
      return AyreCard(
        color: color,
        notch: notch,
        padding: EdgeInsets.zero,
        child: _AccountRows(
          enabled: true,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (final (i, child) in children.indexed) ...[
                if (i > 0)
                  Divider(
                    height: 1,
                    thickness: 1,
                    indent: inset,
                    endIndent: inset,
                    color: context.tokens.hairline,
                  ),
                child,
              ],
            ],
          ),
        ),
      );
    }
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
