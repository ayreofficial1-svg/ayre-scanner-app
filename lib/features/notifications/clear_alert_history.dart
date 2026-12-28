import 'package:flutter/material.dart';

import 'package:ayre_scanner/shared/components/ayre_components.dart';
import 'package:ayre_scanner/shared/feedback/app_haptics.dart';
import 'package:ayre_scanner/shared/layout/ayre_sheet.dart';
import 'package:ayre_scanner/shared/theme/app_theme.dart';

import 'notification_log.dart';

Future<bool> confirmClearAlertHistory(BuildContext context) async {
  final log = NotificationLog.instance;
  if (log.entries.isEmpty) return false;

  final confirmed = await showAyreSheet<bool>(
    context: context,
    builder: (sheetContext) => ListenableBuilder(
      listenable: log,
      builder: (_, _) {
        final count = log.entries.length;
        return AyreSheet(
          title: 'Clear alert history?',
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                'This removes $count saved ${count == 1 ? 'alert' : 'alerts'} '
                'from this device. Your settings for future alerts won’t change.',
                style: AppTypo.reading(sheetContext.tokens),
              ),
              const SizedBox(height: AppSpace.s21),
              AyreButton(
                label: 'Cancel',
                kind: AyreButtonKind.outline,
                onPressed: () => Navigator.of(sheetContext).pop(false),
              ),
              const SizedBox(height: AppSpace.s13),
              AyreButton(
                label: 'Clear history',
                kind: AyreButtonKind.destructive,
                onPressed: count == 0
                    ? null
                    : () => Navigator.of(sheetContext).pop(true),
              ),
            ],
          ),
        );
      },
    ),
  );
  if (confirmed != true || !context.mounted || log.entries.isEmpty) {
    return false;
  }

  await log.clear();
  if (context.mounted) AppHaptics.success(context);
  return true;
}
