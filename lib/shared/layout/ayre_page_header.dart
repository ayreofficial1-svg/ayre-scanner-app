import 'package:flutter/material.dart';

import 'package:ayre_scanner/shared/animations/pressable_scale.dart';
import 'package:ayre_scanner/shared/components/ayre_components.dart'
    show ContentWidth;
import 'package:ayre_scanner/shared/icons/ayre_icons.dart';
import 'package:ayre_scanner/shared/theme/app_theme.dart';

import 'ayre_tab_host.dart';
import 'responsive.dart';

/// Standard secondary-page header on the flat page base (Settings, Alerts,
/// legal, account, lesson). The back arrow has a full 48-point tap area.
/// The title and actions can wrap independently when text is enlarged.
class AyrePageHeader extends StatelessWidget {
  const AyrePageHeader({
    super.key,
    required this.title,
    this.onBack,
    this.trailing,
    this.showBack = true,
    this.backLabel = 'Back',
    this.backEnabled = true,
  });

  final String title;

  /// Defaults to popping the current route.
  final VoidCallback? onBack;
  final Widget? trailing;
  final bool showBack;
  final String backLabel;
  final bool backEnabled;

  /// Width between the two 48px targets at the smallest header spacing.
  static double compactTitleWidth(BuildContext context, double width) =>
      width -
      2 * (AppSpace.gutterOf(context) + AppSpace.minTarget + AppSpace.s8);

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final top = MediaQuery.paddingOf(context).top;
    final gutter = AppSpace.gutterOf(context);
    final topPad = MediaQuery.sizeOf(context).height < 480
        ? AppSpace.s8
        : (28 - top).clamp(AppSpace.s8, 28.0);

    final VoidCallback? back = !backEnabled
        ? null
        : onBack ??
              () {
                Navigator.maybePop(context);
              };
    final backButton = Semantics(
      button: true,
      label: backLabel,
      onTap: back,
      enabled: backEnabled,
      excludeSemantics: true,
      child: PressableScale(
        onTap: back,
        borderRadius: AppRadius.control,
        child: SizedBox(
          width: AppSpace.minTarget,
          height: AppSpace.minTarget,
          child: Center(
            child: AyreIcon(
              AyreGlyph.back,
              size: 22,
              color: backEnabled ? t.accentInk : t.textDisabled,
            ),
          ),
        ),
      ),
    );
    final style = AppTypo.sectionTitle(t).copyWith(fontSize: 19);
    final heading = Semantics(header: true, child: Text(title, style: style));
    return Padding(
      padding: EdgeInsetsDirectional.fromSTEB(
        showBack ? gutter - AppSpace.s8 : gutter,
        top + topPad,
        gutter,
        6,
      ),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final width = constraints.maxWidth;
          final backWidth = showBack ? AppSpace.minTarget + AppSpace.xs : 0.0;
          final remaining = width - backWidth;
          final word = widestWordWidth(context, title, style);
          final below = word > remaining;
          // Let the rendered action take its natural width. A fixed share
          // of the row wastes space on short actions such as Clear all.
          final leading = Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (showBack) backButton,
              if (!below) ...[
                if (showBack) const SizedBox(width: AppSpace.xs),
                Flexible(child: heading),
              ],
            ],
          );
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              OverflowBar(
                alignment: MainAxisAlignment.spaceBetween,
                spacing: AppSpace.xs,
                overflowAlignment: OverflowBarAlignment.start,
                children: [leading, ?trailing],
              ),
              if (below) heading,
            ],
          );
        },
      ),
    );
  }
}

/// A scrolling secondary route with a shared header and reading width.
class AyrePageScaffold extends StatelessWidget {
  const AyrePageScaffold({
    super.key,
    required this.title,
    required this.children,
    this.trailing,
    this.backEnabled = true,
  });

  final String title;
  final List<Widget> children;
  final Widget? trailing;
  final bool backEnabled;

  @override
  Widget build(BuildContext context) {
    final gutter = AppSpace.gutterOf(context);
    return Scaffold(
      backgroundColor: context.tokens.background,
      body: SafeArea(
        top: false,
        child: ContentWidth(
          child: ListView(
            padding: EdgeInsets.only(bottom: AyreTabHost.clearanceOf(context)),
            keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
            children: [
              AyrePageHeader(
                title: title,
                trailing: trailing,
                backEnabled: backEnabled,
              ),
              Divider(height: 1, thickness: 1, color: context.tokens.hairline),
              Padding(
                padding: EdgeInsets.fromLTRB(
                  gutter,
                  AppSpace.s13,
                  gutter,
                  AppSpace.s21,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: children,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
