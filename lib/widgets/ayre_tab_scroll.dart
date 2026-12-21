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
    this.leadingSlivers,
    this.header,
  });

  /// Full-bleed header (a masthead block) laid out as the first scroll item
  /// with no side gutter; the [children] keep the gutter. Lets a mast bleed to
  /// the screen edges without per-screen negative offsets.
  final Widget? header;

  final List<Widget> children;
  final Future<void> Function()? onRefresh;
  final ScrollController? controller;
  final double? maxWidth;

  /// Keeps off-screen notification targets mounted for ensureVisible.
  final bool eager;

  /// Full slivers before the trailing box children, using the same gutters.
  final List<Widget> Function(Widget Function(Widget) wrap)? leadingSlivers;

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
        if (mast != null) _ScrollingMast(mast: mast),
        if (frame?.overlapChild != null)
          SliverToBoxAdapter(child: frame!.buildOverlap(context)),
        if (leadingSlivers != null) ...leadingSlivers!(gutterWrap),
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
      color: t.progress,
      backgroundColor: t.surface,
      onRefresh: onRefresh!,
      edgeOffset: MediaQuery.paddingOf(context).top + AppSpace.xl,
      child: body,
    );
  }
}

/// Scroll the whole tab header away, reserving only the status bar inset.
/// Measure the mast so long names and wrapping week pickers fit as usual.
class _ScrollingMast extends StatelessWidget {
  const _ScrollingMast({required this.mast});

  final Widget mast;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final top = MediaQuery.paddingOf(context).top;
    final reduceMotion = MediaQuery.disableAnimationsOf(context);
    final brightness = Theme.of(context).brightness;

    // Keep the heading and controls at their natural size. As the sliver's
    // visible height decreases its bottom edge moves with the feed, taking
    // the entire mast with it. Only the clip and fade depend on scroll.
    final content = OverflowBox(
      alignment: Alignment.bottomCenter,
      minHeight: 0,
      maxHeight: double.infinity,
      child: RepaintBoundary(child: mast),
    );
    return SliverResizingHeader(
      minExtentPrototype: SizedBox(height: top),
      maxExtentPrototype: ExcludeFocus(child: ExcludeSemantics(child: mast)),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final visible = constraints.maxHeight - top;
          final opacity = reduceMotion
              ? (visible > 0 ? 1.0 : 0.0)
              : AppMotion.easeInOut.transform(
                  (visible / AppSpace.s55).clamp(0.0, 1.0).toDouble(),
                );
          final surface = Color.lerp(t.background, t.mast.fill, opacity)!;
          // Switch icon tones where black and white have equal contrast,
          // including intermediate colours as the last sliver fades out.
          final darkSurface = surface.computeLuminance() < 0.179;
          return ClipRect(
            child: Stack(
              fit: StackFit.expand,
              children: [
                if (visible > 0) content,
                if (opacity < 1 && visible > 0)
                  IgnorePointer(
                    child: ColoredBox(
                      color: t.background.withValues(alpha: 1 - opacity),
                    ),
                  ),
                if (top > 0)
                  Positioned(
                    left: 0,
                    right: 0,
                    top: 0,
                    height: top,
                    child: AnnotatedRegion<SystemUiOverlayStyle>(
                      value: AppTheme.overlayStyle(brightness).copyWith(
                        statusBarIconBrightness:
                            darkSurface ? Brightness.light : Brightness.dark,
                        statusBarBrightness:
                            darkSurface ? Brightness.dark : Brightness.light,
                      ),
                      child: ColoredBox(color: surface),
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
