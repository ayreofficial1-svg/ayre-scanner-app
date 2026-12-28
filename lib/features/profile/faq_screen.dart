import 'package:flutter/material.dart';

import 'package:ayre_scanner/features/legal/legal_content.dart';
import 'package:ayre_scanner/shared/animations/pressable_scale.dart';
import 'package:ayre_scanner/shared/components/ayre_components.dart';
import 'package:ayre_scanner/shared/icons/ayre_icons.dart';
import 'package:ayre_scanner/shared/layout/ayre_page_header.dart';
import 'package:ayre_scanner/shared/theme/app_theme.dart';

/// FAQ. Questions and answers live in `lib/features/legal/legal_content.dart`
/// ([kLegalFaqs]); this screen only lays them out as expandable rows.
class FaqScreen extends StatelessWidget {
  const FaqScreen({super.key});

  Map<String, List<LegalFaq>> _topics() {
    final groups = <String, List<LegalFaq>>{};
    var topic = 'General';
    for (final entry in kLegalFaqs) {
      topic = entry.topic ?? topic;
      (groups[topic] ??= []).add(entry);
    }
    return groups;
  }

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    return AyrePageScaffold(
      title: 'FAQ',
      children: [
        Text(
          'Answers to the questions we hear most often.',
          style: AppTypo.reading(t),
        ),
        for (final group in _topics().entries) ...[
          const SizedBox(height: AppSpace.sectionGap),
          SectionLabel(label: group.key, eyebrow: true),
          RowGroup(
            indent: AppSpace.gutterOf(context),
            children: [for (final entry in group.value) _FaqTile(entry: entry)],
          ),
        ],
      ],
    );
  }
}

/// One expandable question; tapping reveals or hides the answer.
class _FaqTile extends StatefulWidget {
  const _FaqTile({required this.entry});

  final LegalFaq entry;

  @override
  State<_FaqTile> createState() => _FaqTileState();
}

class _FaqTileState extends State<_FaqTile> {
  bool _open = false;
  bool _closing = false;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final reduced = MediaQuery.disableAnimationsOf(context);
    void toggle() => setState(() {
      _closing = _open && !reduced;
      _open = !_open;
    });

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Semantics(
          label: widget.entry.question,
          button: true,
          expanded: _open,
          onTap: toggle,
          excludeSemantics: true,
          child: PressableScaleRow(
            onTap: toggle,
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: AppSpace.minTarget),
              child: Padding(
                padding: EdgeInsets.symmetric(
                  horizontal: AppSpace.gutterOf(context),
                  vertical: AppSpace.hairlineRowPadding,
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: AyreText(
                        widget.entry.question,
                        style: AppTypo.rowLabel(t),
                      ),
                    ),
                    const SizedBox(width: AppSpace.s13),
                    AnimatedRotation(
                      turns: _open ? 0.75 : 0.25,
                      duration: reduced ? Duration.zero : AppMotion.expand,
                      curve: AppMotion.easeInOut,
                      child: AyreIcon(
                        AyreGlyph.forward,
                        size: 16,
                        color: t.foregroundMuted,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
        // Keep long answers out of layout and semantics until first opened.
        // A single height transition can reverse cleanly on a second tap.
        if (_open || _closing)
          ExcludeSemantics(
            excluding: !_open,
            child: ClipRect(
              child: TweenAnimationBuilder<double>(
                tween: Tween(begin: 0, end: _open ? 1 : 0),
                duration: reduced ? Duration.zero : AppMotion.expand,
                curve: AppMotion.easeInOut,
                onEnd: () {
                  if (_closing) setState(() => _closing = false);
                },
                builder: (_, factor, child) => Align(
                  alignment: Alignment.topCenter,
                  heightFactor: reduced ? (_open ? 1 : 0) : factor,
                  child: child,
                ),
                child: Padding(
                  padding: EdgeInsets.fromLTRB(
                    AppSpace.gutterOf(context),
                    0,
                    AppSpace.gutterOf(context),
                    AppSpace.s13,
                  ),
                  child: AyreText(widget.entry.answer, style: AppTypo.reading(t)),
                ),
              ),
            ),
          ),
      ],
    );
  }
}
