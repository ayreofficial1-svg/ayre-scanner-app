import 'package:flutter/material.dart';

import 'package:ayre_scanner/shared/components/ayre_components.dart';
import 'package:ayre_scanner/shared/icons/ayre_icons.dart';
import 'package:ayre_scanner/shared/layout/ayre_sheet.dart';
import 'package:ayre_scanner/shared/theme/app_theme.dart';

Future<bool> confirmLearningChange(
  BuildContext context, {
  required String title,
  required String message,
  required String action,
  String cancel = 'Cancel',
  Widget? preview,
}) async {
  final confirmed = await showAyreSheet<bool>(
    context: context,
    useRootNavigator: true,
    builder: (sheet) => AyreSheet(
      title: title,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AyreText(message, style: AppTypo.reading(sheet.tokens)),
          if (preview != null) ...[
            const SizedBox(height: AppSpace.s13),
            preview,
          ],
          const SizedBox(height: AppSpace.s13),
          AyreButton(
            label: cancel,
            kind: AyreButtonKind.outline,
            onPressed: () => Navigator.pop(sheet, false),
          ),
          const SizedBox(height: AppSpace.s8),
          AyreButton(
            label: action,
            kind: AyreButtonKind.destructive,
            onPressed: () => Navigator.pop(sheet, true),
          ),
        ],
      ),
    ),
  );
  return confirmed == true;
}

Future<bool> confirmDiscardDraft(BuildContext context) => confirmLearningChange(
  context,
  title: 'Discard changes?',
  message: 'Your latest changes haven’t been saved on this device.',
  action: 'Discard changes',
  cancel: 'Keep editing',
);

/// Keep the field label visible above long drafts and the input itself
/// labelled for assistive technology, even when the keyboard is up.
class LearningField extends StatelessWidget {
  const LearningField({super.key, required this.label, required this.child});

  final String label;
  final Widget child;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      ExcludeSemantics(
        child: Text(label, style: AppTypo.rowLabel(context.tokens)),
      ),
      const SizedBox(height: AppSpace.s8),
      Semantics(label: label, child: child),
    ],
  );
}

/// Keep a close control within reach even on a long, non-draggable editor.
class LearningEditorHeader extends StatelessWidget {
  const LearningEditorHeader({
    super.key,
    required this.title,
    required this.onClose,
  });

  final String title;
  final VoidCallback? onClose;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: AppSpace.s13),
    child: Row(
      children: [
        Expanded(
          child: Semantics(
            header: true,
            child: Text(title, style: AppTypo.sectionTitle(context.tokens)),
          ),
        ),
        const SizedBox(width: AppSpace.s8),
        IconButton(
          tooltip: MaterialLocalizations.of(context).closeButtonTooltip,
          style: IconButton.styleFrom(
            minimumSize: const Size.square(AppSpace.minTarget),
          ),
          onPressed: onClose,
          icon: const AyreIcon(AyreGlyph.close),
        ),
      ],
    ),
  );
}
