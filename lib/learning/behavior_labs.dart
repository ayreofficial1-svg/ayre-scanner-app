import 'package:flutter/material.dart';

import '../theme/app_theme.dart';
import '../widgets/ayre_components.dart';
import 'learning_journal.dart';

Widget? buildBehaviorLab(String key) => switch (key) {
  'behavior_scenarios' => const _ChoiceDeck(
    prompts: _scenarios,
    instructions: 'Read each situation and choose what best explains it.',
  ),
  'pretrade_checklist' => const _PreTradeChecklist(),
  'trade_journal' => const TradeJournalLab(),
  'match_roles' => const _ChoiceDeck(
    prompts: _roles,
    instructions: 'Match each description to the financial professional.',
  ),
  'myth_fact' => const _ChoiceDeck(
    prompts: _myths,
    instructions:
        'Choose Myth or Fact. Swipe or use the buttons to change cards.',
    swipe: true,
  ),
  _ => null,
};

class _Prompt {
  const _Prompt({
    required this.title,
    required this.question,
    required this.options,
    required this.answer,
    required this.explanation,
  });

  final String title;
  final String question;
  final List<String> options;
  final int answer;
  final String explanation;
}

const _scenarios = [
  _Prompt(
    title: 'Price reaches the stop',
    question:
        'An example trade reaches its planned ₹95 stop. The trader wants to '
        'move the stop because taking a loss feels worse than sticking to the '
        'original plan. What is shaping that reaction?',
    options: ['Fear of missing out', 'Loss aversion', 'Overconfidence'],
    answer: 1,
    explanation:
        'Loss aversion is the strong urge to avoid the pain of a loss. Moving '
        'a stop farther away changes how much money is at risk.',
  ),
  _Prompt(
    title: 'Everyone in the chat is excited',
    question:
        'A group chat is full of messages about one stock. A reader feels '
        'rushed to join in even though they cannot explain the idea. What '
        'feeling is driving the rush?',
    options: ['Fear of missing out', 'Sunk cost', 'Loss aversion'],
    answer: 0,
    explanation:
        'Fear of missing out, or FOMO, makes other people’s excitement feel '
        'like a deadline. Excitement gives you no information about the risk.',
  ),
  _Prompt(
    title: 'Two wins in a row',
    question:
        'After two winning examples, a trader becomes sure that the next '
        'one will work too. What are they showing?',
    options: ['Revenge trading', 'Sunk cost', 'Overconfidence'],
    answer: 2,
    explanation:
        'Overconfidence means feeling more certain than the evidence supports. '
        'A short winning streak tells you little about the next outcome.',
  ),
  _Prompt(
    title: 'I have already spent so much time',
    question:
        'The reason for an example trade has changed. The trader keeps the '
        'same view because they spent hours researching it. What is getting '
        'in the way of a fresh look?',
    options: ['Fear of missing out', 'Sunk cost', 'A change in fees'],
    answer: 1,
    explanation:
        'A sunk cost is time or money you have already spent. It cannot be '
        'recovered by ignoring information that changes the idea.',
  ),
  _Prompt(
    title: 'Trying to make a loss back',
    question:
        'After losing money, a trader wants to take a much larger position '
        'just to get back to even. What best describes the motive?',
    options: ['Revenge trading', 'Diversification', 'Sunk cost'],
    answer: 0,
    explanation:
        'Revenge trading is chasing a quick recovery after a loss. Increasing '
        'the size adds risk, regardless of how much was lost earlier.',
  ),
  _Prompt(
    title: 'Removing a stop',
    question:
        'A trader cancels an example stop without replacing it. What changed '
        'in their plan?',
    options: [
      'The original stop still triggers',
      'The position now has a guaranteed fill',
      'The original stop order is gone',
    ],
    answer: 2,
    explanation:
        'A cancelled stop no longer triggers. A different stop level changes '
        'the planned risk. Even an active stop may fill at a different price.',
  ),
];

const _roleOptions = [
  'Stockbroker',
  'Research analyst (RA)',
  'Investment adviser (IA)',
  'Portfolio manager',
];

const _roles = [
  _Prompt(
    title: 'Research and reports',
    question: 'Who publishes research and recommendations about securities?',
    options: _roleOptions,
    answer: 1,
    explanation:
        'A research analyst publishes research and recommendations. '
        'Investee offers general research for readers with different needs.',
  ),
  _Prompt(
    title: 'An order on an exchange',
    question: 'Who can place orders in the market on a client’s instructions?',
    options: _roleOptions,
    answer: 0,
    explanation:
        'A stockbroker provides access to an exchange and executes client orders.',
  ),
  _Prompt(
    title: 'Advice for an individual',
    question:
        'Who provides personal investment advice after considering a client’s '
        'goals, finances and comfort with risk?',
    options: _roleOptions,
    answer: 2,
    explanation:
        'An investment adviser offers advice shaped around the individual '
        'client’s circumstances.',
  ),
  _Prompt(
    title: 'Managing a portfolio',
    question:
        'Who manages a client’s investment portfolio under a service agreement?',
    options: _roleOptions,
    answer: 3,
    explanation:
        'A portfolio manager manages investments within an agreed service. '
        'The agreement sets out who makes decisions and who places orders.',
  ),
];

const _mythOptions = ['Myth', 'Fact'];

const _myths = [
  _Prompt(
    title: 'Potential return',
    question: 'A potential return figure tells me how much I will earn.',
    options: _mythOptions,
    answer: 0,
    explanation:
        'Potential return measures the distance from the example entry to '
        'the exit. A real price can take a different path.',
  ),
  _Prompt(
    title: 'Stop orders',
    question: 'A stop order can fill at a different price from its trigger.',
    options: _mythOptions,
    answer: 1,
    explanation:
        'The trigger starts the order process. Gaps, low trading activity '
        'and the order type can affect if and where the order fills.',
  ),
  _Prompt(
    title: 'Loss and recovery',
    question: 'After a 50% loss, a 50% gain brings the money back.',
    options: _mythOptions,
    answer: 0,
    explanation:
        'In an illustrative example, ₹100 falls to ₹50. A 50% gain adds ₹25. '
        'Getting from ₹50 to ₹100 takes a 100% gain.',
  ),
  _Prompt(
    title: 'Fees and returns',
    question: 'Costs can turn a small gain before fees into a loss.',
    options: _mythOptions,
    answer: 1,
    explanation:
        'Fees and slippage reduce what you keep. If they add up to more '
        'than the gain, the result after costs is a loss.',
  ),
  _Prompt(
    title: 'Guaranteed claims',
    question:
        'A guaranteed-profit promise in a chat group proves a tip is safe.',
    options: _mythOptions,
    answer: 0,
    explanation:
        'A promise in a message gives you no proof of safety. Registration '
        'can be checked against SEBI’s directory. Market returns can vary.',
  ),
];

class _ChoiceDeck extends StatefulWidget {
  const _ChoiceDeck({
    required this.prompts,
    required this.instructions,
    this.swipe = false,
  });

  final List<_Prompt> prompts;
  final String instructions;
  final bool swipe;

  @override
  State<_ChoiceDeck> createState() => _ChoiceDeckState();
}

class _ChoiceDeckState extends State<_ChoiceDeck> {
  final _answers = <int, int>{};
  int _index = 0;
  double _dragDistance = 0;

  void _move(int direction) {
    final next = _index + direction;
    if (next >= 0 && next < widget.prompts.length) {
      setState(() => _index = next);
    }
  }

  void _finishSwipe(TextDirection direction) {
    if (_dragDistance.abs() < 36) return;
    final forward = direction == TextDirection.ltr
        ? _dragDistance < 0
        : _dragDistance > 0;
    _move(forward ? 1 : -1);
  }

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final prompt = widget.prompts[_index];
    final selected = _answers[_index];
    final total = widget.prompts.length;
    final card = InkPanel(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text('Card ${_index + 1} of $total', style: AppTypo.meta(t)),
          const SizedBox(height: AppSpace.xs),
          Text(prompt.title, style: AppTypo.sectionTitle(t)),
          const SizedBox(height: AppSpace.xs),
          Text(prompt.question, style: AppTypo.reading(t)),
          const SizedBox(height: AppSpace.s13),
          for (var i = 0; i < prompt.options.length; i++) ...[
            if (i > 0) const SizedBox(height: AppSpace.xxs),
            Semantics(
              selected: selected == i,
              child: AyreButton(
                label: prompt.options[i],
                kind: selected == i
                    ? AyreButtonKind.primary
                    : AyreButtonKind.outline,
                onPressed: () => setState(() => _answers[_index] = i),
              ),
            ),
          ],
          if (selected != null) ...[
            const SizedBox(height: AppSpace.s13),
            Semantics(
              liveRegion: true,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    selected == prompt.answer
                        ? 'That’s right'
                        : 'Answer · ${prompt.options[prompt.answer]}',
                    style: AppTypo.bodyStrong(t),
                  ),
                  const SizedBox(height: AppSpace.xxs),
                  Text(prompt.explanation, style: AppTypo.body(t)),
                ],
              ),
            ),
          ],
        ],
      ),
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(widget.instructions, style: AppTypo.body(t)),
        const SizedBox(height: AppSpace.s13),
        if (widget.swipe)
          GestureDetector(
            behavior: HitTestBehavior.opaque,
            onHorizontalDragStart: (_) => _dragDistance = 0,
            onHorizontalDragUpdate: (details) =>
                _dragDistance += details.delta.dx,
            onHorizontalDragEnd: (_) =>
                _finishSwipe(Directionality.of(context)),
            child: card,
          )
        else
          card,
        const SizedBox(height: AppSpace.xs),
        Wrap(
          alignment: WrapAlignment.spaceBetween,
          spacing: AppSpace.xs,
          runSpacing: AppSpace.xxs,
          children: [
            TextButton(
              onPressed: _index > 0 ? () => _move(-1) : null,
              child: const Text('Previous card'),
            ),
            if (_index < total - 1)
              TextButton(
                onPressed: () => _move(1),
                child: const Text('Next card'),
              )
            else
              TextButton(
                onPressed: () => setState(() {
                  _answers.clear();
                  _index = 0;
                }),
                child: const Text('Start again'),
              ),
          ],
        ),
      ],
    );
  }
}

class _PreTradeChecklist extends StatefulWidget {
  const _PreTradeChecklist();

  @override
  State<_PreTradeChecklist> createState() => _PreTradeChecklistState();
}

class _PreTradeChecklistState extends State<_PreTradeChecklist> {
  static const _items = [
    'I can explain the idea and what would change my mind.',
    'I understand the order type and how it may fill.',
    'I know the planned amount at risk and what a price gap could change.',
    'I have included fees and the difference between planned and actual prices.',
    'I have considered upcoming events and other positions that may move together.',
    'I know whether excitement or the urge to recover a loss is affecting me.',
  ];

  final _checked = <int>{};

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    return InkPanel(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            'Use these questions to review an example trade plan.',
            style: AppTypo.body(t),
          ),
          const SizedBox(height: AppSpace.xs),
          for (final (i, item) in _items.indexed)
            CheckboxListTile(
              contentPadding: EdgeInsets.zero,
              title: Text(item, style: AppTypo.reading(t)),
              controlAffinity: ListTileControlAffinity.leading,
              value: _checked.contains(i),
              onChanged: (checked) => setState(() {
                if (checked == true) {
                  _checked.add(i);
                } else {
                  _checked.remove(i);
                }
              }),
            ),
          const HairlineDivider(),
          const SizedBox(height: AppSpace.xs),
          Semantics(
            liveRegion: true,
            child: Text(
              '${_checked.length} of ${_items.length} reviewed',
              style: AppTypo.bodyStrong(t),
            ),
          ),
          if (_checked.isNotEmpty)
            Align(
              alignment: AlignmentDirectional.centerStart,
              child: TextButton(
                onPressed: () => setState(_checked.clear),
                child: const Text('Reset checklist'),
              ),
            ),
        ],
      ),
    );
  }
}
