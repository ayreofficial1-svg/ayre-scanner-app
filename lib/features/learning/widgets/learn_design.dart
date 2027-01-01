import 'package:flutter/material.dart';

import 'package:ayre_scanner/shared/components/ayre_components.dart'
    show AyreCard, ContentWidth;
import 'package:ayre_scanner/shared/icons/ayre_icons.dart';
import 'package:ayre_scanner/shared/layout/ayre_page_header.dart';
import 'package:ayre_scanner/shared/layout/ayre_tab_host.dart';
import 'package:ayre_scanner/shared/theme/app_theme.dart';

/// Use the same typography, surfaces and mast colours as the product tabs.
@immutable
class LearnColors {
  LearnColors.of(BuildContext context)
    : dark = Theme.of(context).brightness == Brightness.dark,
      _tokens = context.tokens;

  final bool dark;
  final AppThemeTokens _tokens;

  // Painters can share cached drawing commands until the theme actually
  // changes, including each interpolated palette during a theme transition.
  @override
  bool operator ==(Object other) =>
      other is LearnColors && other._tokens == _tokens && other.dark == dark;

  @override
  int get hashCode => Object.hash(_tokens, dark);

  Color get gain => _tokens.positiveText;
  Color get loss => _tokens.negativeText;
  Color get lossSoft => _tokens.negativeSoft;
  Color get paper => _tokens.background;
  Color get surface => _tokens.surface;
  Color get ink => _tokens.textPrimary;
  Color get muted => _tokens.foregroundMuted;
  Color get line => _tokens.hairline;
  Color get fieldBorder => _tokens.fieldBorder;
  Color get focusRing => _tokens.focusRing;
  Color get raised => _tokens.surfaceRaised;
  Color get sunken => _tokens.surfaceSunken;
  Color get track => _tokens.optionTrack;
  Color get sheetOption => _tokens.sheetOption;
  Color get sage => _tokens.accentSoft;
  Color get forest => _tokens.accentInk;
  Color get accent => _tokens.accent;
  Color get onAccent => _tokens.onAccent;
  Color get progress => _tokens.progress;
  Color get link => _tokens.link;
  Color get gold => dark ? _tokens.highlight : _tokens.highlightText;

  WidgetStateProperty<BorderSide> optionFocus({bool selected = false}) =>
      _tokens.optionFocus(selected: selected);

  // Let small accents in the artwork carry colour on dark chapter tiles.
  Color chapterInk(String subject) => switch (subject) {
    _ when dark => ink,
    'risk' || 'safety' => _tokens.neutralText,
    'analysis' || 'derivatives' => _tokens.highlightText,
    _ => _tokens.accentInk,
  };

  Color tint(String subject) => switch (subject) {
    _ when dark => sage,
    'risk' || 'safety' => _tokens.neutralSoft,
    'analysis' || 'derivatives' => _tokens.highlightSoft,
    _ => _tokens.accentSoft,
  };

  TextStyle get pageTitle => AppTypo.pageTitle(_tokens);
  TextStyle get sectionTitle => AppTypo.sectionTitle(_tokens);
  TextStyle get reading => AppTypo.reading(_tokens);
  TextStyle get label => AppTypo.rowLabel(_tokens);
  TextStyle get linkLabel => label.copyWith(
    color: link,
    decoration: dark ? TextDecoration.underline : null,
    decorationColor: link,
  );
  TextStyle get meta => AppTypo.caption(_tokens);
  TextStyle get kicker => meta.copyWith(
    fontWeight: FontWeight.w700,
    letterSpacing: .65,
    color: forest,
  );
}

void showLearnPage(BuildContext context, Widget page) {
  Navigator.of(context).push(terminalRoute<void>(builder: (_) => page));
}

/// The fill changes on save. Only the glyph moves, keeping its tap target
/// fixed. An already bookmarked item opens at rest.
class LearnBookmarkIcon extends StatelessWidget {
  const LearnBookmarkIcon({
    super.key,
    required this.saved,
    required this.color,
  });

  final bool saved;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final icon = AyreIcon(AyreGlyph.bookmark, filled: saved, color: color);
    if (MediaQuery.disableAnimationsOf(context)) return icon;
    return TweenAnimationBuilder<double>(
      tween: Tween(end: saved ? 1 : 0),
      duration: AppMotion.buttonPress,
      curve: AppMotion.easeInOut,
      builder: (_, t, child) =>
          Transform.scale(scale: 1 + .4 * t * (1 - t), child: child),
      child: icon,
    );
  }
}

/// A compact forward action shared by lessons and flashcards. Keep the
/// painted button small while retaining the full Material touch target.
class LearnNextButton extends StatelessWidget {
  const LearnNextButton({
    super.key,
    required this.label,
    required this.onPressed,
  });

  final String label;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final c = LearnColors.of(context);
    return FilledButton(
      onPressed: onPressed,
      style: FilledButton.styleFrom(
        minimumSize: const Size(88, 38),
        visualDensity: VisualDensity.standard,
        tapTargetSize: MaterialTapTargetSize.padded,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        textStyle: c.label.copyWith(fontSize: 15, fontWeight: FontWeight.w700),
      ),
      child: Text(label, textAlign: TextAlign.center),
    );
  }
}

class LearnPage extends StatelessWidget {
  const LearnPage({
    super.key,
    required this.title,
    required this.child,
    this.actions = const [],
    this.header,
    this.fixedControls = false,
  });

  final String title;
  final Widget child;
  final List<Widget> actions;
  final Widget? header;

  /// Lists scroll behind the wave. The lesson reader keeps its step controls
  /// above it, so it reserves the same space outside its scrolling body.
  final bool fixedControls;

  static double bottomInsetOf(BuildContext context) =>
      AyreTabHost.clearanceOf(context);

  @override
  Widget build(BuildContext context) {
    final dock = bottomInsetOf(context);
    return Scaffold(
      backgroundColor: context.tokens.background,
      body: SafeArea(
        top: false,
        minimum: EdgeInsets.only(bottom: fixedControls ? dock : 0),
        child: ContentWidth(
          child: LayoutBuilder(
            builder: (context, bounds) {
              final available = fixedControls
                  ? bounds.maxHeight
                  : (bounds.maxHeight - dock).clamp(0.0, bounds.maxHeight);
              return Column(
                children: [
                  // Allow long titles and enlarged actions to scroll while
                  // keeping the lesson body reachable.
                  ConstrainedBox(
                    constraints: BoxConstraints(
                      maxHeight: available * .4,
                    ),
                    child: SingleChildScrollView(
                      primary: false,
                      child: header ?? AyrePageHeader(
                        title: title,
                        trailing: switch (actions) {
                          [] => null,
                          [final action] => action,
                          _ => Wrap(
                            alignment: WrapAlignment.end,
                            spacing: AppSpace.s8,
                            children: actions,
                          ),
                        },
                      ),
                    ),
                  ),
                  Divider(
                    height: 1,
                    thickness: 1,
                    color: context.tokens.hairline,
                  ),
                  Expanded(child: child),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}

class LearnFieldError extends StatelessWidget {
  const LearnFieldError(this.message, {super.key});

  final String message;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    return Semantics(
      liveRegion: true,
      child: Row(
        children: [
          Icon(Icons.error_outline, size: 18, color: t.negativeText),
          const SizedBox(width: AppSpace.s8),
          Expanded(
            child: AyreText(
              message,
              style: AppTypo.body(t, color: t.negativeText),
            ),
          ),
        ],
      ),
    );
  }
}

class LearnList extends StatelessWidget {
  const LearnList({super.key, required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final gutter = AppSpace.gutterOf(context);
    return ListView.builder(
      padding: EdgeInsets.fromLTRB(
        gutter,
        children.firstOrNull is LearnHeading ? 0 : 16,
        gutter,
        36 + LearnPage.bottomInsetOf(context),
      ),
      keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
      itemCount: children.length,
      itemBuilder: (context, index) => children[index],
    );
  }
}

class LearnHeading extends StatelessWidget {
  const LearnHeading(
    this.text, {
    super.key,
    this.action,
    this.onTap,
    this.first = false,
  });

  final bool first;

  final String text;
  final String? action;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      child: Padding(
        padding: EdgeInsets.only(top: first ? 0 : 20, bottom: 8),
        child: Wrap(
          alignment: WrapAlignment.spaceBetween,
          crossAxisAlignment: WrapCrossAlignment.center,
          spacing: 12,
          children: [
            Semantics(
              header: true,
              child: AyreText(
                text,
                style: LearnColors.of(context).sectionTitle,
              ),
            ),
            if (action != null)
              TextButton(
                onPressed: onTap,
                style: TextButton.styleFrom(
                  minimumSize: const Size(48, 48),
                  foregroundColor: LearnColors.of(context).link,
                ),
                child: Text(action!, style: LearnColors.of(context).linkLabel),
              ),
          ],
        ),
      ),
    );
  }
}

/// A shared surface for the learning paths and the menus in Learn.
class LearnMenu extends StatelessWidget {
  const LearnMenu({super.key, required this.children, this.color});

  final List<Widget> children;
  final Color? color;

  @override
  Widget build(BuildContext context) => AyreCard(
    color: color,
    padding: const EdgeInsets.symmetric(horizontal: AppSpace.s13),
    child: Column(
      children: [
        for (final (index, row) in children.indexed) ...[
          if (index > 0)
            Divider(
              indent: AppShape.iconTileSize + AppSpace.s13,
              color: context.tokens.hairline,
              height: 1,
            ),
          row,
        ],
      ],
    ),
  );
}

class LearnSymbolTile extends StatelessWidget {
  const LearnSymbolTile(this.glyph, {super.key});
  final AyreGlyph glyph;

  @override
  Widget build(BuildContext context) {
    final c = LearnColors.of(context);
    return Container(
      width: 44,
      height: 44,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: c.dark ? c.raised : c.tint('market'),
        borderRadius: AppShape.field,
      ),
      child: AyreIcon(glyph, color: c.forest, size: 23),
    );
  }
}

/// Let previews wrap when readers enlarge the app's type.
class LearnRow extends StatelessWidget {
  const LearnRow({
    super.key,
    required this.title,
    required this.onTap,
    this.leading,
    this.subtitle,
    this.trailing,
    this.external = false,
    this.divider = true,
  });

  final String title;
  final String? subtitle;
  final Widget? leading;
  final Widget? trailing;
  final bool external;
  final bool divider;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = LearnColors.of(context);
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        focusColor: c.sage,
        highlightColor: c.raised,
        borderRadius: AppShape.field,
        child: Builder(
          builder: (context) {
            final focused =
                Focus.maybeOf(context)?.hasFocus == true &&
                FocusManager.instance.highlightMode ==
                    FocusHighlightMode.traditional;
            return Container(
              foregroundDecoration: focused
                  ? BoxDecoration(
                      border: Border.all(color: c.focusRing, width: 2),
                      borderRadius: AppShape.field,
                    )
                  : null,
              constraints: const BoxConstraints(minHeight: 56),
              decoration: divider
                  ? BoxDecoration(
                      border: Border(bottom: BorderSide(color: c.line)),
                    )
                  : null,
              padding: const EdgeInsets.symmetric(vertical: 13),
              child: Row(
                children: [
                  if (leading != null) ...[leading!, const SizedBox(width: 13)],
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        AyreText(
                          title,
                          style: external ? c.linkLabel : c.label,
                        ),
                        if (subtitle != null) ...[
                          const SizedBox(height: 4),
                          AyreText(subtitle!, style: c.meta),
                        ],
                      ],
                    ),
                  ),
                  const SizedBox(width: AppSpace.s13),
                  trailing ??
                      AyreIcon(AyreGlyph.forward, color: c.muted, size: 20),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}

/// A single disclosure pattern for controls, notes and privacy details.
/// Hidden controls keep their values without receiving focus or touch events.
class LearnDisclosure extends StatefulWidget {
  const LearnDisclosure({
    super.key,
    required this.title,
    required this.child,
    this.subtitle,
    this.leading,
  });

  final String title;
  final String? subtitle;
  final Widget? leading;
  final Widget child;

  @override
  State<LearnDisclosure> createState() => _LearnDisclosureState();
}

class _LearnDisclosureState extends State<LearnDisclosure> {
  bool _expanded = false;
  bool _opened = false;

  @override
  Widget build(BuildContext context) {
    final c = LearnColors.of(context);
    final duration = MediaQuery.disableAnimationsOf(context)
        ? Duration.zero
        : AppMotion.controlChange;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Semantics(
          expanded: _expanded,
          child: LearnRow(
            title: widget.title,
            subtitle: widget.subtitle,
            leading: widget.leading,
            trailing: AnimatedRotation(
              duration: duration,
              curve: AppMotion.easeInOut,
              turns: _expanded ? .5 : 0,
              child: AyreIcon(AyreGlyph.down, color: c.forest),
            ),
            onTap: () => setState(() {
              _opened = true;
              _expanded = !_expanded;
            }),
          ),
        ),
        if (_opened)
          ExcludeSemantics(
            excluding: !_expanded,
            child: ExcludeFocus(
              excluding: !_expanded,
              child: IgnorePointer(
                ignoring: !_expanded,
                child: ClipRect(
                  child: AnimatedAlign(
                    alignment: Alignment.topCenter,
                    heightFactor: _expanded ? 1 : 0,
                    curve: AppMotion.ease,
                    duration: duration,
                    child: TickerMode(
                      enabled: _expanded,
                      child: Padding(
                        padding: const EdgeInsets.only(top: 12),
                        child: SizedBox(
                          width: double.infinity,
                          child: widget.child,
                        ),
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
