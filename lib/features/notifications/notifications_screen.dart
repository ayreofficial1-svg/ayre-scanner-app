import 'package:flutter/material.dart';

import 'package:ayre_scanner/features/learning/widgets/contextual_learning.dart';
import 'package:ayre_scanner/features/settings/settings_store.dart';
import 'package:ayre_scanner/shared/components/ayre_components.dart';
import 'package:ayre_scanner/shared/feedback/state_views.dart';
import 'package:ayre_scanner/shared/formatting/figure.dart';
import 'package:ayre_scanner/shared/icons/ayre_icons.dart';
import 'package:ayre_scanner/shared/layout/ayre_page_header.dart';
import 'package:ayre_scanner/shared/theme/app_theme.dart';

import 'clear_alert_history.dart';
import 'notification_copy.dart';
import 'notification_log.dart';

class NotificationsScreen extends StatefulWidget {
  const NotificationsScreen({super.key});

  @override
  State<NotificationsScreen> createState() => _NotificationsScreenState();
}

class _NotificationsScreenState extends State<NotificationsScreen> {
  @override
  void initState() {
    super.initState();
    NotificationLog.instance.markAllSeen();
  }

  Future<void> _clear() async {
    if (!await confirmClearAlertHistory(context) || !mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Alert history cleared')),
      snackBarAnimationStyle: AppMotion.snackBarStyleOf(context),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: Listenable.merge([
        NotificationLog.instance,
        SettingsStore.instance,
      ]),
      builder: (context, _) {
        final entries = NotificationLog.instance.entries;
        final today = <Notice>[];
        final earlier = <Notice>[];
        final date = DateUtils.dateOnly(DateTime.now());
        for (final notice in entries) {
          (DateUtils.isSameDay(notice.at.toLocal(), date) ? today : earlier)
              .add(notice);
        }

        return AyrePageScaffold(
          title: 'Alert history',
          trailing: entries.isEmpty
              ? null
              : TextButton(
                  onPressed: _clear,
                  style: TextButton.styleFrom(
                    foregroundColor: context.tokens.link,
                    minimumSize: const Size(48, 48),
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpace.s8,
                    ),
                  ),
                  child: const Text('Clear all', textAlign: TextAlign.center),
                ),
          children: [
            if (entries.isNotEmpty)
              const ContextualLearning(LearnContext.updates),
            if (entries.isEmpty)
              StatePanel.empty(
                headline: 'No alerts yet',
                message: SettingsStore.instance.inAppAlerts
                    ? 'Alerts you receive will appear here.'
                    : 'Alert history is off. Turn it on in Settings to save alerts here.',
                glyph: AyreGlyph.bell,
                pullToRefreshHint: false,
              ),
            if (today.isNotEmpty)
              _NoticeGroup(
                label: 'Today',
                notices: today,
                isToday: true,
              ),
            if (today.isNotEmpty && earlier.isNotEmpty)
              const SizedBox(height: AppSpace.sectionGap),
            if (earlier.isNotEmpty)
              _NoticeGroup(label: 'Earlier', notices: earlier),
          ],
        );
      },
    );
  }
}

class _NoticeGroup extends StatelessWidget {
  const _NoticeGroup({
    required this.label,
    required this.notices,
    this.isToday = false,
  });

  final String label;
  final List<Notice> notices;
  final bool isToday;

  @override
  Widget build(BuildContext context) {
    String timeLabel(DateTime timestamp) => isToday
        ? formatClockShort(timestamp)
        : '${formatDisplayDate(timestamp.toLocal())} · ${formatClockShort(timestamp)}';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SectionLabel(
          label: label,
          eyebrow: true,
          padding: const EdgeInsets.only(bottom: AppSpace.s8),
        ),
        RowGroup(
          notch: isToday,
          children: [
            for (final notice in notices)
              _NoticeRow(notice: notice, time: timeLabel(notice.at)),
          ],
        ),
      ],
    );
  }
}

class _NoticeRow extends StatelessWidget {
  const _NoticeRow({required this.notice, required this.time});

  final Notice notice;
  final String time;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final isExit = notice.kind == NoticeKind.exit;
    final title = switch (notice.kind) {
      NoticeKind.signal ||
      NoticeKind.revised => NotificationCopy.savedSignalTitle(
        notice.title,
        revised: notice.kind == NoticeKind.revised,
      ),
      NoticeKind.exit => NotificationCopy.exitTitle(
        NotificationCopy.exitStock(notice.title),
      ),
      NoticeKind.general => notice.title,
    };
    final body = isExit ? NotificationCopy.exitBody(notice.body) : notice.body;
    final glyph = switch (notice.kind) {
      NoticeKind.signal || NoticeKind.general => AyreGlyph.bell,
      NoticeKind.revised => AyreGlyph.refresh,
      NoticeKind.exit => AyreGlyph.about,
    };

    return Padding(
      padding: EdgeInsets.symmetric(
        horizontal: AppSpace.gutterOf(context),
        vertical: AppSpace.hairlineRowPadding,
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: AppShape.iconTileSize,
            height: AppShape.iconTileSize,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: t.surfaceRaised,
              borderRadius: AppShape.field,
            ),
            child: AyreIcon(glyph, size: 22, color: t.accentInk),
          ),
          const SizedBox(width: AppSpace.s13),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                AyreText(title, style: AppTypo.rowLabel(t)),
                if (body.isNotEmpty) ...[
                  const SizedBox(height: AppSpace.xxs),
                  AyreText(
                    body,
                    style: AppTypo.body(t, color: t.foregroundMuted),
                  ),
                ],
                const SizedBox(height: AppSpace.s8),
                AyreText(
                  time,
                  style: AppTypo.num(
                    fontSize: AppTextScale.notice,
                    fontWeight: FontWeight.w600,
                    height: 1.35,
                    color: t.foregroundSubtle,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
