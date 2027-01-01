import 'package:flutter/material.dart';

import 'package:ayre_scanner/features/learning/widgets/contextual_learning.dart';
import 'package:ayre_scanner/features/settings/settings_screen.dart';
import 'package:ayre_scanner/features/settings/settings_store.dart';
import 'package:ayre_scanner/shared/animations/pressable_scale.dart';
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

  static const pickRoute = '/alert-pick';

  @override
  State<NotificationsScreen> createState() => _NotificationsScreenState();
}

class _NotificationsScreenState extends State<NotificationsScreen> {
  // Keep unread markers for this visit even after the bell clears.
  final _seenBeforeVisit = NotificationLog.instance.lastSeen;
  bool _markScheduled = false;

  void _markVisibleAlerts(BuildContext context) {
    final log = NotificationLog.instance;
    final current = ModalRoute.isCurrentOf(context) == true;
    final active = TickerMode.valuesOf(context).enabled;
    if (!current || !active || !log.hasUnread || _markScheduled) return;
    _markScheduled = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _markScheduled = false;
      if (context.mounted &&
          TickerMode.valuesOf(context).enabled &&
          ModalRoute.isCurrentOf(context) == true) {
        log.markAllSeen();
      }
    });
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
        NotificationLog.instance.entriesListenable,
        SettingsStore.instance.inAppAlertsListenable,
      ]),
      builder: (context, _) {
        _markVisibleAlerts(context);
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
            if (entries.isEmpty && !SettingsStore.instance.inAppAlerts)
              Padding(
                padding: const EdgeInsets.only(top: AppSpace.s13),
                child: AyreButton(
                  label: 'Open Settings',
                  glyph: AyreGlyph.sliders,
                  onPressed: () => Navigator.of(context).push(
                    terminalRoute(builder: (_) => const SettingsScreen()),
                  ),
                ),
              ),
            if (today.isNotEmpty)
              _NoticeGroup(
                label: 'Today',
                notices: today,
                isToday: true,
                lastSeen: _seenBeforeVisit,
              ),
            if (today.isNotEmpty && earlier.isNotEmpty)
              const SizedBox(height: AppSpace.sectionGap),
            if (earlier.isNotEmpty)
              _NoticeGroup(
                label: 'Earlier',
                notices: earlier,
                lastSeen: _seenBeforeVisit,
              ),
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
    required this.lastSeen,
    this.isToday = false,
  });

  final String label;
  final List<Notice> notices;
  final DateTime? lastSeen;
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
        RowGroup.account(
          notch: isToday,
          children: [
            for (final notice in notices)
              _NoticeRow(
                notice: notice,
                time: timeLabel(notice.at),
                unread: lastSeen == null || notice.at.isAfter(lastSeen!),
              ),
          ],
        ),
      ],
    );
  }
}

class _NoticeRow extends StatelessWidget {
  const _NoticeRow({
    required this.notice,
    required this.time,
    required this.unread,
  });

  final bool unread;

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
    // The shared copy normalizes old titles to "Event · Company · Ticker".
    // Keep team messages and grouped announcements intact.
    final parts = notice.kind == NoticeKind.general
        ? [title]
        : title.split(' · ');
    final hasStock = parts.length > 1;
    final company = hasStock ? parts[1] : title;
    final ticker = parts.skip(2).join(' · ');
    final event = switch (notice.kind) {
      NoticeKind.signal => 'New pick',
      NoticeKind.revised => 'Revised pick',
      NoticeKind.exit => 'Exit update',
      NoticeKind.general => '',
    };
    final body = isExit
        ? NotificationCopy.savedExitBody(notice.body)
        : notice.body;
    final key = notice.signalKey;
    final canOpen =
        key != null &&
        key.isNotEmpty &&
        (notice.kind == NoticeKind.signal || notice.kind == NoticeKind.revised);
    final row = Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpace.md,
        vertical: AppSpace.s13,
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Wrap(
                  crossAxisAlignment: WrapCrossAlignment.center,
                  spacing: AppSpace.s8,
                  runSpacing: AppSpace.xxs,
                  children: [
                    AyreText(company, style: AppTypo.sectionHeading(t)),
                    if (ticker.isNotEmpty)
                      AyreText(ticker, style: AppTypo.meta(t)),
                  ],
                ),
                if (hasStock || unread) ...[
                  const SizedBox(height: AppSpace.xxs),
                  Wrap(
                    alignment: WrapAlignment.spaceBetween,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    spacing: AppSpace.s8,
                    runSpacing: AppSpace.xxs,
                    children: [
                      if (hasStock) AyreText(event, style: AppTypo.rowLabel(t)),
                      if (unread)
                        const AyreChip(
                          label: 'Unread',
                          tone: ChipTone.badge,
                          dot: true,
                          uppercase: false,
                        ),
                    ],
                  ),
                ],
                if (isExit && body.isNotEmpty) ...[
                  const SizedBox(height: AppSpace.s8),
                  _ExitResult(body),
                ] else if (body.isNotEmpty) ...[
                  const SizedBox(height: AppSpace.xxs),
                  AyreText(
                    body,
                    style: AppTypo.body(t, color: t.foregroundMuted),
                  ),
                ],
                const SizedBox(height: AppSpace.xxs),
                AyreText(time, style: AppTypo.meta(t)),
              ],
            ),
          ),
          if (canOpen) ...[
            const SizedBox(width: AppSpace.s8),
            AyreIcon(AyreGlyph.forward, size: 18, color: t.link),
          ],
        ],
      ),
    );
    if (!canOpen) return row;
    return Semantics(
      button: true,
      hint: 'Open recommendation',
      child: PressableScale(
        onTap: () => Navigator.of(context).pushNamed<void>(
          NotificationsScreen.pickRoute,
          arguments: key,
        ),
        borderRadius: AppRadius.control,
        child: row,
      ),
    );
  }
}

/// Only split the standard local exit copy. Keep earlier or custom push
/// messages intact, including any extra instructions.
class _ExitResult extends StatelessWidget {
  const _ExitResult(this.body);

  final String body;
  static final _amount = RegExp(
    r'^(Target hit|Stop loss hit|Gain|Loss|No change) ((?:[↑↓] )?[+−<]?₹[\d,]+(?:\.\d+)?)\.?$',
  );

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final match = _amount.firstMatch(body);
    final (glyph, color, fill) = switch (match?[1]) {
      'Target hit' => (AyreGlyph.target, t.positiveText, t.positiveSoft),
      'Gain' => (AyreGlyph.trendUp, t.positiveText, t.positiveSoft),
      'Stop loss hit' => (AyreGlyph.shield, t.negativeText, t.negativeSoft),
      'Loss' => (AyreGlyph.trendDown, t.negativeText, t.negativeSoft),
      _ => (AyreGlyph.about, t.textPrimary, t.surfaceRaised),
    };
    return DecoratedBox(
      decoration: BoxDecoration(color: fill, borderRadius: AppShape.field),
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpace.sm,
          vertical: AppSpace.s8,
        ),
        child: Wrap(
          alignment: WrapAlignment.spaceBetween,
          crossAxisAlignment: WrapCrossAlignment.center,
          spacing: AppSpace.s8,
          runSpacing: AppSpace.xxs,
          children: [
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                AyreIcon(glyph, size: 18, color: color),
                const SizedBox(width: AppSpace.s8),
                Flexible(
                  child: AyreText(
                    match?[1] ?? body,
                    style: AppTypo.bodyStrong(t, color: color),
                  ),
                ),
              ],
            ),
            if (match != null)
              AyreText(match[2]!, style: AppTypo.sectionHeading(t, color: color)),
          ],
        ),
      ),
    );
  }
}
