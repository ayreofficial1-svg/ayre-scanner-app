import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../theme/app_theme.dart';
import 'ayre_components.dart' show ContentWidth;
import 'ayre_masthead.dart';
import 'ayre_nav_metrics.dart';
import 'ayre_tab_host.dart';

/// The shared scroll frame of the four tabs: pull-to-refresh, a centred
/// reading measure, theme-aware gutters and a bottom padding that always
/// clears the dock and system insets.
///
/// [controller] lets the shell scroll a tab to the top on a re-tap (A2).
/// [onRefresh] may be null for a tab without pull-to-refresh.
class AyreTabScroll extends StatelessWidget {
  const AyreTabScroll({
    super.key,
    required this.children,
    this.onRefresh,
    this.controller,
    this.maxWidth,
    this.eager = false,
    this.header,
    this.compactTitle,
  });

  /// Full-bleed header (a masthead block) laid out as the first scroll item
  /// with no side gutter; the [children] keep the gutter. Lets a mast bleed to
  /// the screen edges without per-screen negative offsets.
  final Widget? header;

  /// The title to show once the full mast has collapsed.
  final String? compactTitle;

  final List<Widget> children;
  final Future<void> Function()? onRefresh;
  final ScrollController? controller;
  final double? maxWidth;

  /// Keeps off-screen notification targets mounted for ensureVisible.
  final bool eager;

  /// Bottom padding of the list: never less than the real system inset or the
  /// dock clearance, plus one medium step of air.
  ///
  /// The dock clearance already includes the system inset, so the two are
  /// never added together.
  static double bottomPaddingOf(BuildContext context) =>
      math.max(
        MediaQuery.paddingOf(context).bottom,
        AyreTabHost.maybeClearanceOf(context) ??
            AyreNavMetrics.clearanceOf(context),
      ) +
      AppSpace.s13;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final gutter = AppSpace.gutterOf(context);

    final hasHeader = header != null;
    final padding = EdgeInsetsDirectional.fromSTEB(
      0,
      hasHeader ? 0 : AppSpace.pageTop,
      0,
      bottomPaddingOf(context),
    );
    final physics = onRefresh == null
        ? null
        : const AlwaysScrollableScrollPhysics();

    // With a full-bleed header the reading measure applies per child, so the
    // mast still reaches both screen edges on wide windows.
    Widget gutterWrap(Widget child) {
      final padded = Padding(
        padding: EdgeInsets.symmetric(horizontal: gutter),
        child: child,
      );
      return hasHeader
          ? SafeArea(
              top: false,
              bottom: false,
              child: ContentWidth(maxWidth: maxWidth, child: padded),
            )
          : padded;
    }

    final frame = header is AyreMastScaffold ? header as AyreMastScaffold : null;
    final mast = frame?.mast ?? header;
    final items = [for (final child in children) gutterWrap(child)];
    final list = CustomScrollView(
      controller: controller,
      physics: physics,
      slivers: [
        if (mast != null)
          if (compactTitle != null)
            _CollapsingMast(mast: mast, title: compactTitle!)
          else
            SliverToBoxAdapter(child: mast),
        if (frame?.overlapChild != null)
          SliverToBoxAdapter(child: frame!.buildOverlap(context)),
        SliverPadding(
          padding: padding,
          sliver: eager
              ? SliverToBoxAdapter(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: items,
                  ),
                )
              : SliverList.list(children: items),
        ),
      ],
    );

    final body = hasHeader
        ? list
        : ContentWidth(maxWidth: maxWidth, child: list);
    if (onRefresh == null) return body;

    return RefreshIndicator(
      color: t.accent,
      backgroundColor: t.surface,
      onRefresh: onRefresh!,
      edgeOffset: MediaQuery.paddingOf(context).top + AppSpace.xl,
      child: body,
    );
  }
}

class _CollapsingMast extends StatelessWidget {
  const _CollapsingMast({required this.mast, required this.title});

  final Widget mast;
  final String title;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final top = MediaQuery.paddingOf(context).top;
    final compactHeight = top + kToolbarHeight;
    final compact = AnnotatedRegion<SystemUiOverlayStyle>(
      value: AppTheme.overlayStyleOver(t.mast.fill, Theme.of(context).brightness),
      child: ColoredBox(
        color: t.mast.fill,
        child: SafeArea(
          bottom: false,
          child: ContentWidth(
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: AppSpace.gutterOf(context)),
              child: Align(
                alignment: AlignmentDirectional.centerStart,
                child: Semantics(
                  header: true,
                  child: Text(
                    title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTypo.sectionTitle(t, color: t.mast.ink),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );

    // Measure the expanded content with its real safe area and text scale.
    // The week picker, for example, can need a second line on small phones.
    return SliverResizingHeader(
      minExtentPrototype: SizedBox(height: compactHeight),
      maxExtentPrototype: ConstrainedBox(
        constraints: BoxConstraints(minHeight: compactHeight + AppSpace.s8),
        // This second copy is for measurement only. It must never receive
        // keyboard focus or appear in screen reader navigation.
        child: ExcludeFocus(child: ExcludeSemantics(child: mast)),
      ),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final remaining = constraints.maxHeight - compactHeight;
          if (remaining <= 0) return compact;
          return ClipRect(
            child: Stack(
              fit: StackFit.expand,
              children: [
                OverflowBox(
                  alignment: Alignment.topCenter,
                  minHeight: 0,
                  maxHeight: double.infinity,
                  child: mast,
                ),
                if (remaining < AppSpace.s8)
                  IgnorePointer(
                    child: ExcludeSemantics(
                      child: Opacity(
                        opacity: 1 - remaining / AppSpace.s8,
                        child: compact,
                      ),
                    ),
                  ),
              ],
            ),
          );
        },
      ),
    );
  }
}
