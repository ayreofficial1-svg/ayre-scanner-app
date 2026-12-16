import 'package:flutter/material.dart';

import 'learn_design.dart';
import 'story_choice.dart';

/// Each key is the same stable topic suffix used by the bundled catalogue.
Widget? readingIllustration(String key) => switch (key) {
  'exit_updates' => const _Timeline(
    heading: 'One research idea, two dates',
    example: true,
    steps: [
      (
        Icons.description_outlined,
        '3 June · Active',
        'Example Co. publishes a new store plan. The research note expects '
            'higher sales if the stores open on time.',
      ),
      (
        Icons.event_busy_outlined,
        '10 June · New information',
        'The company delays the openings by six months.',
      ),
      (
        Icons.archive_outlined,
        '10 June · Exit call',
        'The analyst closes the original idea and explains the delay. '
            'The research record changes. Any personal trades have their own records.',
      ),
    ],
  ),
  'rationale' => const _AnnotatedText(
    title: 'A research note, line by line',
    instruction: 'Open each sentence to see its role in the argument.',
    lines: [
      (
        '“The bakery could sell more bread this quarter.”',
        'Claim',
        'Sales growth is the idea being proposed.',
      ),
      (
        '“Last month it signed two new cafés as customers.”',
        'Evidence',
        'The signings are a detail to check against the company’s announcement.',
      ),
      (
        '“Both cafés expect to begin ordering this month.”',
        'Assumption',
        'The sales estimate depends on when orders actually start.',
      ),
      (
        '“If both openings slip to next quarter, the extra sales will have to wait.”',
        'What could weaken the claim',
        'A delay would remove the reason to expect those sales this quarter.',
      ),
    ],
  ),
  'potential_return' => const _DistanceAndChance(),
  'corporate_actions' => const _ShareChanges(),
  'news_gaps' => const _Timeline(
    heading: 'What happens overnight?',
    example: true,
    steps: [
      (Icons.wb_twilight, 'At the close · ₹100', 'The last trade of the session is at ₹100.'),
      (
        Icons.nightlight_outlined,
        'After hours · New results',
        'An unexpected rise in costs changes what some buyers are willing to pay.',
      ),
      (
        Icons.wb_sunny_outlined,
        'Next open · ₹94',
        'The first trade is ₹6 below the close. In this example no one traded '
            'at any of the prices in between.',
      ),
    ],
  ),
  'holding_styles' => const _HoldingPeriods(),
  'indices' => const _MarketMap(),
  'futures_options' => const _Contract(),
  'sebi_derivatives' => const _ResearchFigures(),
  'averaging_down' => const _AverageCost(),
  'losing_streak' => const _SameSequence(),
  'scams' => const _AnnotatedText(
    title: 'A forwarded message',
    instruction: 'Tap each line to reveal a warning sign.',
    lines: [
      (
        '“All my followers earned 20% last month.”',
        'Missing information',
        'A screenshot may show only winners, omit charges or have been edited.',
      ),
      (
        '“Your profit is guaranteed.”',
        'Promise of certainty',
        'The sender cannot control market returns.',
      ),
      (
        '“Only five minutes left to join.”',
        'Time pressure',
        'A deadline leaves less time to check the claim independently.',
      ),
      (
        '“Send the fee to my personal account.”',
        'Payment details',
        'A genuine firm’s name can be copied. Check the payee using contact '
            'details from the official register.',
      ),
    ],
  ),
  'verify_registration' => const _Timeline(
    heading: 'Follow the registration back to its source',
    steps: [
      (
        Icons.manage_search_outlined,
        'Find the official entry',
        'Use the intermediary directory below. Look up both the legal name '
            'and the registration number.',
      ),
      (
        Icons.badge_outlined,
        'Compare the service',
        'Check the current status and category. Research reports and '
            'personal advice are different services.',
      ),
      (
        Icons.contact_phone_outlined,
        'Check who contacted you',
        'Compare phone numbers and email addresses. Use independently listed '
            'contact details to ask about any mismatch.',
      ),
    ],
  ),
  'complaints' => const _Timeline(
    heading: 'Where to take a concern',
    steps: [
      (
        Icons.mail_outline,
        'Start with the provider',
        'Describe what happened and the outcome you seek. Keep your messages, '
            'dates and complaint number.',
      ),
      (
        Icons.assignment_outlined,
        'SCORES · Complaints',
        'If an eligible securities complaint remains unresolved, use SEBI’s '
            'complaint portal to submit it and track replies.',
      ),
      (
        Icons.forum_outlined,
        'SmartODR · Disputes',
        'For an eligible dispute, review the online resolution process, '
            'including its conditions and possible fees.',
      ),
    ],
  ),
  'account_safety' => const _AnnotatedText(
    title: 'What would this request authorise?',
    instruction: 'Open a message to see the action behind it.',
    lines: [
      (
        '“Read me the code that just arrived.”',
        'One-time password',
        'The code may approve a login or transaction. Read the message about '
            'the action and keep the code private.',
      ),
      (
        '“Share your TPIN to update your profile.”',
        'Depository authorisation',
        'A TPIN can authorise a securities transfer. Keep it private and use '
            'the official depository flow for actions you initiate.',
      ),
      (
        '“Enter your UPI PIN to receive a refund.”',
        'Payment approval',
        'Receiving money does not require your UPI PIN. A request to approve '
            'a payment could send money out of your account.',
      ),
    ],
  ),
  'tax_basics' => const _TaxGuide(),
  _ => null,
};

class _Timeline extends StatelessWidget {
  const _Timeline({
    required this.heading,
    required this.steps,
    this.example = false,
  });

  final String heading;
  final List<(IconData, String, String)> steps;
  final bool example;

  @override
  Widget build(BuildContext context) {
    final c = LearnColors.of(context);
    return LearnCanvas(
      caption: example ? 'Illustrative example' : null,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(heading, style: c.title(22)),
          const SizedBox(height: 20),
          for (final (index, step) in steps.indexed)
            Stack(
              children: [
                if (index < steps.length - 1)
                  PositionedDirectional(
                    start: 15,
                    top: 33,
                    bottom: 0,
                    child: Container(width: 2, color: c.line),
                  ),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    CircleAvatar(
                      radius: 16,
                      backgroundColor: c.sage,
                      child: Icon(step.$1, size: 18, color: c.forest),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Padding(
                        padding: EdgeInsets.only(
                          bottom: index == steps.length - 1 ? 0 : 20,
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(step.$2, style: c.label),
                            const SizedBox(height: 5),
                            Text(step.$3, style: c.reading),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
        ],
      ),
    );
  }
}

class _AnnotatedText extends StatelessWidget {
  const _AnnotatedText({
    required this.title,
    required this.instruction,
    required this.lines,
  });

  final String title;
  final String instruction;
  final List<(String, String, String)> lines;

  @override
  Widget build(BuildContext context) {
    final c = LearnColors.of(context);
    return LearnCanvas(
      caption: 'Illustrative example',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(title, style: c.title(22)),
          const SizedBox(height: 8),
          Text(instruction, style: c.meta),
          const SizedBox(height: 12),
          for (final (sentence, label, explanation) in lines)
            ExpansionTile(
              tilePadding: EdgeInsets.zero,
              childrenPadding: const EdgeInsets.only(bottom: 16),
              title: Text(sentence, style: c.reading),
              expandedCrossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label, style: c.label),
                const SizedBox(height: 4),
                Text(explanation, style: c.reading),
              ],
            ),
        ],
      ),
    );
  }
}

class _DistanceAndChance extends StatelessWidget {
  const _DistanceAndChance();

  @override
  Widget build(BuildContext context) {
    final c = LearnColors.of(context);
    return LearnCanvas(
      caption: 'Illustrative example · Before fees and taxes',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text('How far?', style: c.title(23)),
          const SizedBox(height: 12),
          LearnBars(items: [
            (label: 'Entry', value: 100.0, display: '₹100', color: c.muted),
            (label: 'Target', value: 110.0, display: '₹110', color: c.forest),
          ]),
          const SizedBox(height: 8),
          Text('₹10 ÷ ₹100 = 10%', style: c.label),
          const SizedBox(height: 24),
          Text('How likely?', style: c.title(23)),
          const SizedBox(height: 12),
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: [
              for (var i = 0; i < 10; i++)
                Icon(Icons.help_outline, color: c.muted, size: 20),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            'Imagine watching ten similar ideas. These two prices cannot '
            'tell us how many would reach the target.',
            style: c.reading,
          ),
        ],
      ),
    );
  }
}

class _ShareChanges extends StatefulWidget {
  const _ShareChanges();

  @override
  State<_ShareChanges> createState() => _ShareChangesState();
}

class _ShareChangesState extends State<_ShareChanges> {
  static const _changes = [
    ('Split', 4, 60, 'Each share splits into two.'),
    ('Bonus', 3, 80, 'One extra share is issued for every two held.'),
    ('Dividend', 2, 110, 'Each share pays ₹10 in cash.'),
  ];
  int _selected = 0;

  @override
  Widget build(BuildContext context) {
    final c = LearnColors.of(context);
    final (name, quantity, price, text) = _changes[_selected];
    return LearnCanvas(
      caption: 'Illustrative example · Theoretical adjustments only. '
          'Market moves and taxes are excluded.',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text('Two shares worth ₹120 each', style: c.title(22)),
          const SizedBox(height: 12),
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: [
              for (final (i, change) in _changes.indexed)
                StoryChoice(
                  label: change.$1,
                  selected: i == _selected,
                  onTap: () => setState(() => _selected = i),
                ),
            ],
          ),
          const SizedBox(height: 8),
          Text(text, style: c.reading),
          const SizedBox(height: 12),
          LearnPlayback(
            key: ValueKey(name),
            duration: const Duration(seconds: 2),
            builder: (context, progress) {
              final after = progress >= .5;
              final dividend = after && quantity == 2;
              return Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  SizedBox(
                    height: 64,
                    child: CustomPaint(
                      painter: _SharePainter(progress, quantity, c),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    after
                        ? '$quantity × ₹$price${dividend ? ' + ₹20 cash' : ''} = ₹240'
                        : '2 × ₹120 = ₹240',
                    style: c.label,
                  ),
                ],
              );
            },
          ),
        ],
      ),
    );
  }
}

/// The width represents ₹240 throughout. The gold strip is the cash dividend.
class _SharePainter extends CustomPainter {
  const _SharePainter(this.progress, this.count, this.colors);

  final double progress;
  final int count;
  final LearnColors colors;

  @override
  void paint(Canvas canvas, Size size) {
    final pen = Paint()..color = colors.forest;
    final width = size.width;
    final height = size.height;
    final cash = count == 2 ? width * progress / 12 : 0.0;
    final shares = width - cash;
    canvas.drawRect(Rect.fromLTWH(0, 0, shares, height), pen);
    if (cash > 0) {
      pen.color = colors.gold;
      canvas.drawRect(Rect.fromLTWH(shares, 0, cash, height), pen);
    }
    pen
      ..color = colors.surface
      ..strokeWidth = 3;
    if (count == 3) {
      final left = width * (.5 - progress / 6);
      canvas.drawLine(Offset(left, 0), Offset(left, height), pen);
      canvas.drawLine(Offset(width - left, 0), Offset(width - left, height), pen);
    } else {
      canvas.drawLine(Offset(shares / 2, 0), Offset(shares / 2, height), pen);
      if (count == 4) {
        for (final x in [width / 4, 3 * width / 4]) {
          canvas.drawLine(Offset(x, 0), Offset(x, height * progress), pen);
        }
      }
    }
  }

  @override
  bool shouldRepaint(_SharePainter oldDelegate) =>
      progress != oldDelegate.progress ||
      count != oldDelegate.count ||
      colors.dark != oldDelegate.colors.dark;
}

class _HoldingPeriods extends StatelessWidget {
  const _HoldingPeriods();

  @override
  Widget build(BuildContext context) {
    final c = LearnColors.of(context);
    return LearnCanvas(
      caption: 'Illustrative example · Delivery describes how shares settle. '
          'A swing or positional holding can involve delivery.',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text('From the same starting day', style: c.title(22)),
          const SizedBox(height: 16),
          LearnBars(items: [
            (label: 'Intraday', value: 1.0, display: 'Within day 1', color: c.forest),
            (label: 'Swing', value: 5.0, display: '5 sessions', color: c.gold),
            (label: 'Positional', value: 30.0, display: '30 sessions', color: c.muted),
          ]),
          const SizedBox(height: 12),
          Text('The labels have flexible time ranges.', style: c.reading),
        ],
      ),
    );
  }
}

class _MarketMap extends StatelessWidget {
  const _MarketMap();

  @override
  Widget build(BuildContext context) {
    final c = LearnColors.of(context);
    Widget sector(int top, int bottom, Color color) => Expanded(
      flex: top + bottom,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(flex: top, child: ColoredBox(color: color)),
          const SizedBox(height: 3),
          Expanded(
            flex: bottom,
            child: ColoredBox(color: color.withValues(alpha: .58)),
          ),
        ],
      ),
    );
    return LearnCanvas(
      caption: 'Illustrative example · A simple market-cap basket. '
          'Actual indices can follow other weighting rules.',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text('A market worth ₹100 crore', style: c.title(22)),
          const SizedBox(height: 12),
          SizedBox(
            height: 140,
            child: Row(
              textDirection: TextDirection.ltr,
              children: [
                sector(40, 20, c.forest),
                const SizedBox(width: 5),
                sector(30, 10, c.gold),
              ],
            ),
          ),
          const SizedBox(height: 12),
          Text('Left · Banking, 60%', style: c.label),
          Text('Bank A ₹40 crore above Bank B ₹20 crore.', style: c.reading),
          const SizedBox(height: 8),
          Text('Right · Energy, 40%', style: c.label),
          Text('Power Co ₹30 crore above Wind Co ₹10 crore.', style: c.reading),
        ],
      ),
    );
  }
}

class _Contract extends StatefulWidget {
  const _Contract();

  @override
  State<_Contract> createState() => _ContractState();
}

class _ContractState extends State<_Contract> {
  bool _call = false;

  @override
  Widget build(BuildContext context) {
    final c = LearnColors.of(context);
    return LearnCanvas(
      caption: 'Illustrative example · One unit at ₹100. For simplicity, '
          'assume delivery and ignore fees and the option premium.',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text('Two sides of a contract', style: c.title(22)),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              StoryChoice(
                label: 'Future',
                selected: !_call,
                onTap: () => setState(() => _call = false),
              ),
              StoryChoice(
                label: 'Call option',
                selected: _call,
                onTap: () => setState(() => _call = true),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Icon(Icons.person_outline, color: c.forest, size: 32),
              const SizedBox(width: 8),
              Expanded(child: Text('Buyer', style: c.label)),
            ],
          ),
          Text(
            _call
                ? 'Has the right to buy at ₹100 at expiry.'
                : 'Has an obligation to buy at ₹100 at expiry.',
            style: c.reading,
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Icon(Icons.swap_vert, color: c.muted, size: 32),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  _call ? 'Transfer if exercised' : 'Agreed transfer',
                  style: c.meta,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Icon(Icons.person_outline, color: c.forest, size: 32),
              const SizedBox(width: 8),
              Expanded(child: Text('Seller', style: c.label)),
            ],
          ),
          Text(
            _call
                ? 'Must sell at ₹100 if the buyer’s right is exercised '
                    'and the seller is assigned.'
                : 'Has an obligation to sell at ₹100 at expiry.',
            style: c.reading,
          ),
        ],
      ),
    );
  }
}

class _ResearchFigures extends StatelessWidget {
  const _ResearchFigures();

  @override
  Widget build(BuildContext context) {
    final c = LearnColors.of(context);
    return LearnCanvas(
      caption: 'SEBI · India · August 2026. Both charts use a 0–100% scale. '
          'Each study counts a different group of individual traders.',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text('Net losses in each financial year', style: c.title(22)),
          const SizedBox(height: 8),
          Text(
            'Share of individuals in SEBI’s equity derivatives analysis '
            'who lost money after costs.',
            style: c.reading,
          ),
          const SizedBox(height: 16),
          Semantics(
            image: true,
            label: 'FY26. Around 88 of every 100 traders in this study lost money after costs.',
            child: SizedBox(
              height: 122,
              child: TweenAnimationBuilder<double>(
                tween: Tween(begin: 0, end: 1),
                duration: MediaQuery.disableAnimationsOf(context)
                    ? Duration.zero : const Duration(milliseconds: 900),
                curve: Curves.easeOut,
                builder: (_, t, _) => CustomPaint(
                  painter: _StudyDots(c.loss, c.muted, (t * 88).round()),
                ),
              ),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'FY26 · About 88 in 100 lost money. Filled dots show the rounded share of traders with net losses.',
            style: c.meta,
          ),
          const SizedBox(height: 20),
          LearnBars(scale: 100, items: [
            (label: 'FY25', value: 90.9, display: '90.9%', color: c.loss),
            (label: 'FY26', value: 87.7, display: '87.7%', color: c.loss),
          ]),
          const SizedBox(height: 24),
          Text('Active in all five years', style: c.title(22)),
          const SizedBox(height: 8),
          Text(
            'A separate study followed traders active in every year '
            'from FY22 through FY26.',
            style: c.reading,
          ),
          const SizedBox(height: 16),
          LearnBars(scale: 100, items: [
            (
              label: 'Lost money every year',
              value: 65.6,
              display: '65.6%',
              color: c.loss,
            ),
            (
              label: 'Made a profit every year',
              value: 0.5,
              display: '0.5%',
              color: c.gain,
            ),
          ]),
          const SizedBox(height: 12),
          Text(
            'The rest of the group had other combinations of results.',
            style: c.meta,
          ),
        ],
      ),
    );
  }
}

class _AverageCost extends StatefulWidget {
  const _AverageCost();

  @override
  State<_AverageCost> createState() => _AverageCostState();
}

class _AverageCostState extends State<_AverageCost> {
  int _extra = 10;

  @override
  Widget build(BuildContext context) {
    final c = LearnColors.of(context);
    final quantity = 10 + _extra;
    final spent = 1000 + _extra * 80;
    final average = spent / quantity;
    final value = quantity * 80;
    return LearnCanvas(
      caption: 'Illustrative example · The price stays at ₹80 throughout '
          'the comparison. Costs are excluded.',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text('10 shares bought at ₹100 each', style: c.title(22)),
          const SizedBox(height: 16),
          Text('Average cost per share', style: c.label),
          const SizedBox(height: 8),
          LearnBars(scale: 100, items: [
            (label: 'Before', value: 100.0, display: '₹100', color: c.muted),
            (
              label: 'After',
              value: average,
              display: '₹${average.toStringAsFixed(2)}',
              color: c.forest,
            ),
          ]),
          const SizedBox(height: 20),
          Text('Market value at ₹80 per share', style: c.label),
          const SizedBox(height: 8),
          LearnBars(scale: 2400, items: [
            (label: 'Before', value: 800.0, display: '₹800', color: c.muted),
            (
              label: 'After',
              value: value.toDouble(),
              display: '₹$value',
              color: c.gold,
            ),
          ]),
          const SizedBox(height: 20),
          Text('Extra shares at ₹80 each · $_extra', style: c.label),
          Semantics(
            label: 'Number of extra shares at ₹80',
            child: Slider(
              value: _extra.toDouble(),
              max: 20,
              divisions: 20,
              semanticFormatterCallback: (value) => '${value.round()} shares',
              onChanged: (value) => setState(() => _extra = value.round()),
            ),
          ),
          Semantics(
            liveRegion: true,
            child: Text(
              '₹$spent spent for $quantity shares, now worth ₹$value. '
              'The original ₹200 loss remains. A further ₹1 drop would '
              'reduce the value by ₹$quantity.',
              style: c.reading,
            ),
          ),
        ],
      ),
    );
  }
}

class _SameSequence extends StatefulWidget {
  const _SameSequence();

  @override
  State<_SameSequence> createState() => _SameSequenceState();
}

class _SameSequenceState extends State<_SameSequence> {
  static const _views = [
    (
      'Chance',
      'In a model with independent outcomes, several losses can '
          'cluster together even when each trade has the same odds.',
    ),
    (
      'Conditions',
      'A change in the market could affect several similar ideas. '
          'Compare the circumstances around all three losses.',
    ),
    (
      'Decisions',
      'Larger positions or unexpected costs could have affected the '
          'results. Compare the records with the original assumptions.',
    ),
  ];

  int _index = 0;

  @override
  Widget build(BuildContext context) {
    final c = LearnColors.of(context);
    return LearnCanvas(
      caption: 'Illustrative example · The sequence alone cannot tell us '
          'which explanation fits.',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text('Three losses, several explanations', style: c.title(22)),
          const SizedBox(height: 16),
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: [
              for (final gain in [true, false, false, false, true])
                Icon(
                  gain ? Icons.add_circle_outline : Icons.remove_circle_outline,
                  color: gain ? c.gain : c.loss,
                  semanticLabel: gain ? 'Win' : 'Loss',
                  size: 32,
                ),
            ],
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: [
              for (final (index, view) in _views.indexed)
                StoryChoice(
                  label: view.$1,
                  selected: _index == index,
                  onTap: () => setState(() => _index = index),
                ),
            ],
          ),
          const SizedBox(height: 12),
          Semantics(
            liveRegion: true,
            child: Text(_views[_index].$2, style: c.reading),
          ),
        ],
      ),
    );
  }
}

class _TaxGuide extends StatelessWidget {
  const _TaxGuide();

  @override
  Widget build(BuildContext context) {
    final c = LearnColors.of(context);
    return LearnCanvas(
      caption: 'India · Check the official guidance for the relevant tax year. '
          'The treatment depends on the facts of each case.',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text('Where did the income come from?', style: c.title(22)),
          const SizedBox(height: 16),
          Text('Shares held as investments', style: c.label),
          Text('For a gain on sale, check the holding period that applies.', style: c.reading),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsetsDirectional.only(start: 12),
            decoration: BoxDecoration(
              border: BorderDirectional(start: BorderSide(color: c.forest, width: 2)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('STCG', style: c.label),
                Text('Gain on a short-term capital asset', style: c.reading),
                const SizedBox(height: 8),
                Text('LTCG', style: c.label),
                Text('Gain on a long-term capital asset', style: c.reading),
              ],
            ),
          ),
          const SizedBox(height: 20),
          Text('Eligible exchange-traded F&O', style: c.label),
          Text(
            'Generally treated as business income. Different filing '
            'and record-keeping rules may apply.',
            style: c.reading,
          ),
        ],
      ),
    );
  }
}

class _StudyDots extends CustomPainter {
  const _StudyDots(this.loss, this.outline, this.count);

  final int count;

  final Color loss;
  final Color outline;

  @override
  void paint(Canvas canvas, Size size) {
    final dx = size.width / 10;
    final dy = size.height / 10;
    final radius = (dx < dy ? dx : dy) * .36;
    final filled = Paint()..color = loss;
    final hollow = Paint()
      ..color = outline
      ..style = PaintingStyle.stroke;
    for (var i = 0; i < 100; i++) {
      final center = Offset((i % 10 + .5) * dx, (i ~/ 10 + .5) * dy);
      canvas.drawCircle(center, radius, i < count ? filled : hollow);
    }
  }

  @override
  bool shouldRepaint(_StudyDots oldDelegate) =>
      oldDelegate.count != count || oldDelegate.loss != loss || oldDelegate.outline != outline;
}
