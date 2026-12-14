import 'dart:async';

import 'package:flutter/material.dart';

import '../learning/learning_catalog.dart';
import '../services/push_service.dart';
import '../theme/app_theme.dart';
import '../widgets/ayre_components.dart';
import '../widgets/ayre_page_header.dart';
import 'lesson_screen.dart';

class DailyConceptScreen extends StatefulWidget {
  const DailyConceptScreen({super.key});

  @override
  State<DailyConceptScreen> createState() => _DailyConceptScreenState();
}

class _DailyConceptScreenState extends State<DailyConceptScreen>
    with WidgetsBindingObserver {
  static const _concepts = [
    ('potential_return', 'A distance, not a prediction',
      'Illustrative example: a move from ₹100 to ₹110 is 10%. That number tells you how far apart the prices are. It tells you nothing about how likely the move is.'),
    ('gap_stop', 'A stop and a fill are different',
      'A stop is a trigger. A fill is the price you actually get. If the next available price is far past the trigger, a stop-market order can fill at a worse price.'),
    ('loss_recovery', 'Recovering a loss',
      'Illustrative example: ₹100 falls to ₹50. You now need to earn ₹50 on ₹50 to return to the start. That is a 100% gain after a 50% loss.'),
    ('cost_drag', 'Gross and net results',
      'Gross profit is what the calculation shows before charges. Net profit is what remains after costs. Small gross gains can disappear when costs are included.'),
    ('small_sample', 'A streak can happen by chance',
      'Illustrative example: three heads in a row is possible with a fair coin. A short run gives you little evidence about whether a process has changed.'),
    ('trading_day', 'Trading and settlement',
      'Making a trade and completing the exchange of cash and shares are different events. T+1 describes a settlement cycle that finishes on the next settlement business day.'),
    ('order_types', 'Price limits affect execution',
      'A limit order sets a price boundary. If no matching order is available within that boundary, some or all of your order can remain unfilled.'),
    ('candlesticks', 'Four prices in one candle',
      'A candle shows the open, high, low and close for a period. It gives a useful summary, though it does not tell you the exact order in which the price moved.'),
    ('leverage_lots', 'Exposure and margin',
      'Margin is the amount set aside to support a position. Notional exposure is the value of the underlying units in the contract. The two amounts can be quite different.'),
    ('time_decay', 'What time adds to a premium',
      'Time value can shrink as an option approaches expiry. Other factors, like the underlying price and expected volatility, can move the premium in either direction.'),
    ('rationale', 'Find the assumption',
      'A rationale explains the thinking behind an idea. Ask which assumption the idea depends on, and what evidence would change that view.'),
    ('diversification', 'Different names can move together',
      'Spreading exposure across several ideas can reduce the effect of a single loss. If they share the same risk, they can still fall together.'),
    ('verify_registration', 'Check who you are dealing with',
      'Look up the name and registration number in SEBI’s official register. Compare the category and contact details with the service you were offered.'),
    ('account_safety', 'One-time codes authorise actions',
      'A support caller does not need your OTP or PIN. Use the official app or website for the action you started and read what the screen says you are approving.'),
  ];

  TimeOfDay? _time;
  bool _loading = true;
  bool _busy = false;
  String? _message;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    unawaited(_load());
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed && !_busy) unawaited(_load());
  }

  Future<void> _load() async {
    final time = await PushService.instance.getDailyReminderTime();
    if (mounted && !_busy) {
      setState(() {
        _time = time;
        _loading = false;
      });
    }
  }

  Future<void> _chooseTime() async {
    final time = await showTimePicker(
      context: context,
      initialTime: _time ?? const TimeOfDay(hour: 19, minute: 0),
    );
    if (!mounted || time == null || _busy) return;
    setState(() => _busy = true);
    final saved = await PushService.instance.setDailyReminderTime(time);
    if (!mounted) return;
    setState(() {
      _busy = false;
      if (saved) _time = time;
      _message = saved
          ? 'Daily reminder saved.'
          : 'Could not save the reminder. Check notification permissions and try again.';
    });
  }

  Future<void> _cancel() async {
    if (_busy) return;
    setState(() => _busy = true);
    final cancelled = await PushService.instance.cancelDailyReminder();
    if (!mounted) return;
    setState(() {
      _busy = false;
      if (cancelled) _time = null;
      _message = cancelled
          ? 'Daily reminder turned off.'
          : 'Could not turn off the reminder. Try again.';
    });
  }

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final day = DateTime.utc(now.year, now.month, now.day)
        .difference(DateTime.utc(2026))
        .inDays;
    final (key, title, summary) = _concepts[day % _concepts.length];
    final lesson = bundledLesson(key);
    final t = context.tokens;
    final time = _time;
    final available = PushService.instance.dailyReminderAvailable;

    return AyrePageScaffold(
      title: 'Daily concept',
      children: [
        AyreCard(
          padding: const EdgeInsets.all(AppSpace.cardPadding),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text('Today’s one-minute lesson', style: AppTypo.meta(t)),
              const SizedBox(height: AppSpace.xs),
              Text(title, style: AppTypo.sectionTitle(t)),
              const SizedBox(height: AppSpace.s13),
              Text(summary, style: AppTypo.reading(t)),
              if (lesson != null) ...[
                const SizedBox(height: AppSpace.s13),
                AyreButton(
                  label: 'Explore the full lesson',
                  onPressed: () => Navigator.of(context).push(
                    terminalRoute(builder: (_) => LessonScreen(course: lesson)),
                  ),
                ),
              ],
            ],
          ),
        ),
        if (available) ...[
          const SizedBox(height: AppSpace.sectionGap),
          Text('Daily reminder', style: AppTypo.sectionTitle(t)),
          const SizedBox(height: AppSpace.xs),
          Text(
            time == null
                ? 'Pick a time to get a reminder on this device.'
                : 'Scheduled around ${time.format(context)} local time.',
            style: AppTypo.body(t),
          ),
          const SizedBox(height: AppSpace.s13),
          AyreButton(
            label: time == null ? 'Set a reminder' : 'Change time',
            kind: AyreButtonKind.outline,
            onPressed: _busy || _loading ? null : _chooseTime,
          ),
          if (time != null)
            TextButton(
              onPressed: _busy ? null : _cancel,
              child: const Text('Turn off reminder'),
            ),
          if (_message case final message?)
            Semantics(liveRegion: true, child: Text(message, style: AppTypo.body(t))),
        ],
      ],
    );
  }
}
