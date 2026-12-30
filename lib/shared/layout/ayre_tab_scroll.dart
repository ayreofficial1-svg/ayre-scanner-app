import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'package:ayre_scanner/shared/components/ayre_components.dart'
    show ContentWidth;
import 'package:ayre_scanner/shared/feedback/app_haptics.dart';
import 'package:ayre_scanner/shared/theme/app_theme.dart';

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
    final gutter = AppSpace.gutterOf(context);

    final hasHeader = header != null;
    final padding = EdgeInsetsDirectional.fromSTEB(
      0,
      hasHeader ? 0 : AppSpace.pageTop,
      0,
      bottomPaddingOf(context),
    );
    // The pinned mast and its diagonal are separate slivers. A bouncing
    // offset can pull them apart, and Android's edge stretch warps both.
    // Keep overscroll notifications for RefreshIndicator, even on short tabs.
    final physics = onRefresh != null
        ? const ClampingScrollPhysics(parent: AlwaysScrollableScrollPhysics())
        : hasHeader
        ? const ClampingScrollPhysics()
        : null;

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
    final list = CustomScrollView(
      controller: controller,
      physics: physics,
      scrollBehavior: hasHeader
          ? ScrollConfiguration.of(context).copyWith(overscroll: false)
          : null,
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
                    children: [for (final child in children) gutterWrap(child)],
                  ),
                )
              : SliverList.builder(
                  itemCount: children.length,
                  itemBuilder: (_, index) => gutterWrap(children[index]),
                ),
        ),
      ],
    );

    final body = hasHeader
        ? list
        : ContentWidth(maxWidth: maxWidth, child: list);
    if (onRefresh == null) return body;

    return _TabRefresh(onRefresh: onRefresh!, child: body);
  }
}

/// Keep the same scrollable when motion preferences change. A static label
/// replaces the rotating indicator under reduced motion.
class _TabRefresh extends StatefulWidget {
  const _TabRefresh({required this.onRefresh, required this.child});

  final RefreshCallback onRefresh;
  final Widget child;

  @override
  State<_TabRefresh> createState() => _TabRefreshState();
}

class _TabRefreshState extends State<_TabRefresh> {
  bool _armed = false;
  bool _refreshing = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!MediaQuery.disableAnimationsOf(context)) _armed = false;
  }

  void _status(RefreshIndicatorStatus? status) {
    final armed = status == RefreshIndicatorStatus.armed ||
        status == RefreshIndicatorStatus.snap;
    if (armed != _armed) setState(() => _armed = armed);
  }

  Future<void> _refresh() async {
    // Only an actual pull reaches here. Background fetches stay silent.
    AppHaptics.selection(context);
    setState(() {
      _armed = false;
      _refreshing = true;
    });
    try {
      await widget.onRefresh();
    } finally {
      if (mounted) setState(() => _refreshing = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final still = MediaQuery.disableAnimationsOf(context);
    final top = MediaQuery.paddingOf(context).top + AppSpace.xl;
    return Stack(
      fit: StackFit.expand,
      children: [
        if (still)
          RefreshIndicator.noSpinner(
            onStatusChange: _status,
            onRefresh: _refresh,
            child: widget.child,
          )
        else
          RefreshIndicator(
            color: t.progress,
            backgroundColor: t.surface,
            onRefresh: _refresh,
            edgeOffset: top,
            child: widget.child,
          ),
        if (still && (_armed || _refreshing))
          Positioned(
            top: top,
            left: AppSpace.md,
            right: AppSpace.md,
            child: IgnorePointer(
              child: Center(
                child: Semantics(
                  liveRegion: true,
                  child: DecoratedBox(
                    decoration: AppShape.cardDecoration(t),
                    child: Padding(
                      padding: const EdgeInsets.all(AppSpace.sm),
                      child: Text(
                        _refreshing ? 'Refreshing…' : 'Release to refresh',
                        style: AppTypo.bodyStrong(t),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
      ],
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
    final overlay = AppTheme.overlayStyle(Theme.of(context).brightness);

    Widget statusBar(Color surface) {
      // Change icon tone where black and white have equal contrast.
      final dark = surface.computeLuminance() < 0.179;
      return Positioned(
        left: 0,
        right: 0,
        top: 0,
        height: top,
        child: AnnotatedRegion<SystemUiOverlayStyle>(
          value: overlay.copyWith(
            statusBarIconBrightness: dark ? Brightness.light : Brightness.dark,
            statusBarBrightness: dark ? Brightness.dark : Brightness.light,
          ),
          child: ColoredBox(color: surface),
        ),
      );
    }

    // Reuse the two resting states. Only the last strip of the mast blends.
    final expandedBar = top > 0 ? statusBar(t.mast.fill) : null;
    final collapsedBar = top > 0 ? statusBar(t.background) : null;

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
      maxExtentPrototype: TickerMode(
        enabled: false,
        child: ExcludeFocus(child: ExcludeSemantics(child: mast)),
      ),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final visible = constraints.maxHeight - top;
          final opacity = reduceMotion
              ? (visible > 0 ? 1.0 : 0.0)
              : AppMotion.easeInOut.transform(
                  (visible / AppSpace.s55).clamp(0.0, 1.0).toDouble(),
                );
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
                if (opacity == 1)
                  ?expandedBar
                else if (opacity == 0)
                  ?collapsedBar
                else if (top > 0)
                  statusBar(Color.lerp(t.background, t.mast.fill, opacity)!),
              ],
            ),
          );
        },
      ),
    );
  }
}
