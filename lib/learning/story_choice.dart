import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../widgets/ayre_icons.dart';
import 'learn_design.dart';

class StoryChoice extends StatelessWidget {
  const StoryChoice({
    super.key,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = LearnColors.of(context);
    final duration = MediaQuery.disableAnimationsOf(context)
        ? Duration.zero
        : const Duration(milliseconds: 150);
    return Semantics(
      button: true,
      selected: selected,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(14),
          onTap: () {
            if (duration != Duration.zero) HapticFeedback.selectionClick();
            onTap();
          },
          child: AnimatedContainer(
            duration: duration,
            constraints: const BoxConstraints(minWidth: 48, minHeight: 48),
            padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 8),
            decoration: BoxDecoration(
              color: selected ? c.sage : Colors.transparent,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: selected ? c.forest : c.line),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Reserve the marker's width so toggling a choice doesn't
                // push the next one to a new row under the learner's finger.
                AnimatedOpacity(
                  opacity: selected ? 1 : 0,
                  duration: duration,
                  child: Padding(
                    padding: const EdgeInsetsDirectional.only(end: 6),
                    child: AyreIcon(AyreGlyph.check, size: 16, color: c.forest),
                  ),
                ),
                Flexible(
                  child: Text(label, style: c.label.copyWith(fontSize: 14)),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
