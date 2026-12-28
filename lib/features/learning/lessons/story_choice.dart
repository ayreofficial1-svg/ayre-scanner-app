import 'package:flutter/material.dart';

import 'package:ayre_scanner/features/learning/widgets/learn_design.dart';
import 'package:ayre_scanner/shared/icons/ayre_icons.dart';
import 'package:ayre_scanner/shared/theme/app_theme.dart';

class StoryChoice extends StatelessWidget {
  const StoryChoice({
    super.key,
    required this.label,
    required this.selected,
    required this.onTap,
    this.idleColor,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;
  final Color? idleColor;

  @override
  Widget build(BuildContext context) {
    final c = LearnColors.of(context);
    final ink = selected ? c.onAccent : c.ink;
    final duration = MediaQuery.disableAnimationsOf(context)
        ? Duration.zero
        : AppMotion.buttonPress;
    return Semantics(
      button: true,
      selected: selected,
      child: Material(
        color: selected ? c.accent : idleColor ?? c.track,
        borderRadius: AppShape.field,
        child: InkWell(
          borderRadius: AppShape.field,
          focusColor: ink.withValues(alpha: .15),
          onTap: onTap,
          child: Container(
            constraints: const BoxConstraints(minWidth: 48, minHeight: 48),
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Reserve the marker's width so toggling a choice doesn't
                // push the next one to a new row under the learner's finger.
                AnimatedScale(
                  scale: selected ? 1 : 0,
                  duration: duration,
                  curve: AppMotion.ease,
                  child: Padding(
                    padding: const EdgeInsetsDirectional.only(end: 6),
                    child: AyreIcon(AyreGlyph.check, size: 16, color: ink),
                  ),
                ),
                Flexible(
                  child: AyreText(
                    label,
                    style: c.label.copyWith(color: ink),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
