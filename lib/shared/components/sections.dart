import 'package:flutter/material.dart';

import 'package:ayre_scanner/shared/animations/pressable_scale.dart';
import 'package:ayre_scanner/shared/icons/ayre_icons.dart';
import 'package:ayre_scanner/shared/icons/finance_icons.dart';
import 'package:ayre_scanner/shared/layout/ayre_sheet.dart';
import 'package:ayre_scanner/shared/theme/app_theme.dart';

import 'buttons.dart';

/// A section header (D-2): sentence-case, 17 sp, primary text — the real third
/// level between the page title and content. Has room for a trailing control
/// (a freshness stamp, a sort affordance).
///
/// [subtitle] is an optional one-line description shown directly under the
/// heading. Left null, the header looks exactly as it always has.
///
/// [info] is an optional plain-language explanation of what the section shows.
/// When given, a small, quiet "i" icon sits right after the heading text and
/// opens the explanation in a sheet when tapped. Left null, no icon is drawn.
class SectionLabel extends StatelessWidget {
  const SectionLabel({
    super.key,
    required this.label,
    this.trailing,
    this.subtitle,
    this.info,
    this.eyebrow = false,
    this.padding = const EdgeInsets.only(bottom: AppSpace.sectionLabelBelow),
  });

  final String label;
  final Widget? trailing;
  final String? subtitle;
  final String? info;

  /// The 12/800 tracked uppercase group label instead of the 21/800 section
  /// title.
  final bool eyebrow;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;

    final heading = Semantics(
      header: true,
      child: AyreText(
        eyebrow ? label.toUpperCase() : label,
        style: eyebrow ? AppTypo.label(t) : AppTypo.sectionTitle(t),
      ),
    );

    // The heading and (when present) its description share one left column,
    // so a tall trailing control such as a "See all" link sits beside the pair
    // instead of pushing the description away from its heading.
    final titleBlock = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        if (info == null)
          heading
        else
          // The "i" icon rides on the heading's right-hand side. It lives with
          // the heading rather than in the trailing slot so it can never crowd
          // a "See all" link that sits at the far edge of the row.
          Row(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Flexible(child: heading),
              SectionInfoButton(title: label, message: info!),
            ],
          ),
        if (subtitle != null) ...[
          const SizedBox(height: AppSpace.xxs),
          AyreText(subtitle!, style: AppTypo.subtitle(t).copyWith(fontSize: 14)),
        ],
      ],
    );

    return Padding(
      padding: padding,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Expanded(flex: 3, child: titleBlock),
          if (trailing != null) ...[
            const SizedBox(width: AppSpace.sm),
            // Flex rather than a bare child: a non-flex Row child gets
            // unbounded width, which breaks any trailing widget that lays out
            // its own flexible children (the segmented control, for one).
            Flexible(
              flex: 2,
              child: Align(alignment: Alignment.centerRight, child: trailing!),
            ),
          ],
        ],
      ),
    );
  }
}

/// The small "i in a circle" beside a section heading.
///
/// Deliberately quiet: a 16pt outline in the muted foreground tone, no fill,
/// no shadow. The visual stays small but the hit area is the full 48×48
/// minimum target. Tapping it opens a bottom sheet with [message] — a short,
/// everyday-language explanation of what the section shows.
class SectionInfoButton extends StatelessWidget {
  const SectionInfoButton({
    super.key,
    required this.title,
    required this.message,
    this.strongTerms = const [],
    this.onLearnMore,
  });

  /// The section's name, used as the sheet's heading and the screen-reader
  /// label.
  final String title;

  /// The explanation shown in the sheet.
  final String message;
  final List<String> strongTerms;
  final VoidCallback? onLearnMore;

  static const double _glyphSize = 20;

  void _open(BuildContext context) {
    showSectionInfo(
      context: context,
      title: title,
      message: message,
      strongTerms: strongTerms,
      onLearnMore: onLearnMore,
    );
  }

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    return Semantics(
      button: true,
      label: 'About $title',
      onTap: () => _open(context),
      excludeSemantics: true,
      child: PressableScale(
        onTap: () => _open(context),
        borderRadius: AppRadius.control,
        scale: 0.92,
        child: SizedBox(
          width: AppSpace.minTarget,
          height: AppSpace.minTarget,
          child: Center(
            child: FinanceIcon(
              FinanceGlyph.info,
              size: _glyphSize,
              color: t.foregroundMuted,
            ),
          ),
        ),
      ),
    );
  }
}

/// Dismiss before navigating, including when the lesson is on another tab.
Future<void> showSectionInfo({
  required BuildContext context,
  required String title,
  required String message,
  List<String> strongTerms = const [],
  VoidCallback? onLearnMore,
  String actionLabel = 'Learn more',
}) async {
  final follow = await showAyreSheet<bool>(
    context: context,
    builder: (_) => _SectionInfoSheet(
      title: title,
      message: message,
      strongTerms: strongTerms,
      actionLabel: onLearnMore == null ? null : actionLabel,
    ),
  );
  if (follow == true && context.mounted) onLearnMore?.call();
}

class _SectionInfoSheet extends StatelessWidget {
  const _SectionInfoSheet({
    required this.title,
    required this.message,
    required this.strongTerms,
    this.actionLabel,
  });

  final String title;
  final String message;
  final List<String> strongTerms;
  final String? actionLabel;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final linked = actionLabel != null;
    final paragraphs = message.split('\n\n');

    Widget paragraph(int index, String text) {
      final term = index < strongTerms.length ? strongTerms[index] : '';
      final start = text.indexOf(term);
      if (term.isEmpty || start < 0) {
        return AyreText(text, style: AppTypo.reading(t));
      }
      return Text.rich(
        TextSpan(
          style: AppTypo.reading(t),
          children: [
            TextSpan(text: text.substring(0, start)),
            TextSpan(
              text: term,
              style: AppTypo.reading(t).copyWith(fontWeight: FontWeight.w700),
            ),
            TextSpan(text: text.substring(start + term.length)),
          ],
        ),
      );
    }

    return AyreSheet(
      title: linked ? null : title,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (linked) ...[
            Row(
              children: [
                Expanded(
                  child: Semantics(
                    header: true,
                    child: AyreText(title, style: AppTypo.sectionTitle(t)),
                  ),
                ),
                IconButton(
                  tooltip: MaterialLocalizations.of(context).closeButtonTooltip,
                  icon: AyreIcon(AyreGlyph.close, color: t.foregroundMuted),
                  onPressed: () => Navigator.of(context).pop(),
                ),
              ],
            ),
            const SizedBox(height: AppSpace.xs),
          ],
          if (paragraphs.length == 1)
            AyreText(message, style: AppTypo.reading(t))
          else
            for (final (index, text) in paragraphs.indexed) ...[
              if (index > 0) const SizedBox(height: AppSpace.sm),
              paragraph(index, text),
            ],
          SizedBox(height: linked ? AppSpace.md : AppSpace.xl),
          AyreButton(
            label: actionLabel ?? 'Got it',
            glyph: linked ? AyreGlyph.forward : null,
            onPressed: () => Navigator.of(context).pop(linked),
          ),
        ],
      ),
    );
  }
}
