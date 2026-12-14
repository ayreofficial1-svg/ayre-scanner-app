import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';

import '../theme/app_theme.dart';
import '../widgets/ayre_page_header.dart';
import '../widgets/ayre_sheet.dart';

class _Term {
  const _Term(this.name, this.definition, [this.aliases = const []]);

  final String name;
  final String definition;
  final List<String> aliases;

  Iterable<String> get names => [name, ...aliases];
}

const _terms = [
  _Term('Averaging down', 'Adding to a position after the price has fallen. This lowers average cost per unit and increases the amount exposed.'),
  _Term('Brokerage', 'A fee a broker may charge to handle a trade.'),
  _Term('Call option', 'An option that gives its buyer the right to buy the underlying at the strike under the contract’s rules.', ['call', 'CE']),
  _Term('Candlestick', 'A picture of the open, high, low and close during one period.', ['candlesticks']),
  _Term('Circuit breaker', 'A rule that can temporarily pause trading after a large market-wide price move.', ['circuit', 'circuits']),
  _Term('Compounding', 'Applying each new gain or loss to the most recent balance.'),
  _Term('Corporate action', 'A company event such as a stock split, bonus issue or dividend.', ['corporate actions']),
  _Term('Diversification', 'Spreading exposure across different ideas or assets. Several holdings can still move together.'),
  _Term('Drawdown', 'A fall in value from the highest level already reached.'),
  _Term('Entry', 'The starting price of an example or the actual price at which a position was opened.'),
  _Term('Exit', 'The level used to close the example or the actual price at which a position was closed.'),
  _Term('Expectancy', 'The average outcome implied by the chances and sizes of wins and losses.'),
  _Term('Expiry', 'When a derivative contract ends under its terms.'),
  _Term('Fill', 'An execution of some or all of an order at a specific price.', ['fills', 'filled']),
  _Term('FOMO', 'Fear of missing out. It is the pressure to act because others seem to be getting an opportunity.'),
  _Term('Futures', 'Contracts that create obligations for both sides under agreed terms.'),
  _Term('Gap', 'A jump between price levels with little or no trading between them.', ['gaps']),
  _Term('GTT', 'Good Till Triggered. A broker instruction that can place an order when the specified condition is met.'),
  _Term('GST', 'Goods and services tax. It can apply to some trading services or charges.'),
  _Term('Index', 'A measure that tracks a basket of securities.', ['indices']),
  _Term('Intraday', 'Opening and closing a position during the same trading session.'),
  _Term('Intrinsic value', 'The positive difference, if any, between an option’s strike and underlying price in the direction that gives the option value.'),
  _Term('Investment Adviser', 'A professional who gives investment advice tailored to a client’s circumstances.', ['IA']),
  _Term('Leverage', 'Having market exposure larger than the amount set aside for the position. It magnifies gains and losses relative to that amount.'),
  _Term('Limit order', 'An order with a price boundary. It can remain partly or fully unfilled.'),
  _Term('Lot size', 'The number of units covered by one contract.', ['lot', 'lots']),
  _Term('LTCG', 'Long-term capital gain. What qualifies depends on the asset, holding period and applicable tax rules.'),
  _Term('Margin', 'Money or eligible collateral set aside to support a position.'),
  _Term('Market cap', 'The market value of a company’s outstanding shares.', ['market capitalisation', 'market capitalization']),
  _Term('Market order', 'An order that seeks an available price. The price and availability can change.'),
  _Term('Mark-to-market', 'Updating the value of a position using current market prices.', ['MTM']),
  _Term('Notional exposure', 'The reference value of the underlying units covered by a position.'),
  _Term('OTP', 'A one-time password used to approve a specific action. Keep it private.', ['OTPs']),
  _Term('P/E', 'Price per share divided by earnings per share.'),
  _Term('Payoff', 'The value delivered by a contract under its terms, before subtracting the premium or costs in these examples.'),
  _Term('Potential return', 'The percentage distance from entry to target in a long example. It does not give the chance of reaching the target.'),
  _Term('Premium', 'The amount the option buyer pays for the option contract.'),
  _Term('Put option', 'An option that gives its buyer the right to sell the underlying at the strike under the contract’s rules.', ['put', 'PE']),
  _Term('Rationale', 'The reason and evidence offered for an idea.'),
  _Term('Research Analyst', 'A professional who publishes research about securities.', ['RA']),
  _Term('Resistance', 'An area where a price has tended to stop rising. Price can move through it.'),
  _Term('Risk to reward', 'A comparison of the planned loss and possible gain in an example.', ['risk:reward', 'risk/reward']),
  _Term('ROE', 'Return on equity. It compares a business’s profit with shareholders’ equity.'),
  _Term('SCORES', 'SEBI’s online system for lodging and tracking eligible securities market complaints.'),
  _Term('Settlement', 'Completing a trade by transferring the money and securities.'),
  _Term('Slippage', 'The difference between the expected price and the price an order actually gets.'),
  _Term('SmartODR', 'An online dispute resolution service for eligible securities market disputes.'),
  _Term('Stamp duty', 'A government levy that can apply to a securities transaction.'),
  _Term('STCG', 'Short-term capital gain. The applicable holding period depends on the asset and tax rules.'),
  _Term('STT', 'Securities transaction tax. Whether it applies and how much it is depend on the transaction and current rules.'),
  _Term('Stop', 'A reference level or trigger for a stop order. A trigger does not guarantee an execution price.', ['stop-loss', 'stop loss']),
  _Term('Stop-limit order', 'An order that becomes a limit order when a trigger is reached.', ['SL', 'SL limit']),
  _Term('Stop-market order', 'An order that becomes a market order when a trigger is reached.', ['SL-M']),
  _Term('Strike', 'The contract price used to work out an option’s value at expiry.', ['strike price']),
  _Term('Support', 'An area where a price has tended to stop falling. Price can move through it.'),
  _Term('T+1', 'Settlement one settlement business day after the trade date.'),
  _Term('Time decay', 'The tendency for an option’s time value to shrink as expiry approaches, with other inputs held steady.'),
  _Term('TPIN', 'A security code that can authorise a depository action. Keep it private.', ['TPINs']),
  _Term('Trend', 'The general direction of a series of prices over a period.'),
  _Term('UPI PIN', 'A code that can authorise a payment from your account. Keep it private.', ['UPI PINs']),
  _Term('Win rate', 'The share of trades that end with a gain in the sample being considered.'),
];

final _termsByName = {
  for (final term in _terms)
    for (final name in term.names) name.toLowerCase(): term,
};
final _termPattern = RegExp(
  r'(?<![A-Za-z0-9])(?:' +
      (_termsByName.keys.toList()..sort((a, b) => b.length.compareTo(a.length)))
          .map(RegExp.escape)
          .join('|') +
      r')(?![A-Za-z0-9])',
  caseSensitive: false,
);

Future<void> _showDefinition(BuildContext context, _Term term) async {
  await showAyreSheet<void>(
    context: context,
    builder: (context) => AyreSheet(
      title: term.name,
      child: Text(term.definition, style: AppTypo.reading(context.tokens)),
    ),
  );
}

class LessonText extends StatefulWidget {
  const LessonText({super.key, required this.text});

  final String text;

  @override
  State<LessonText> createState() => _LessonTextState();
}

class _LessonTextState extends State<LessonText> {
  final _recognizers = <TapGestureRecognizer>[];
  late List<InlineSpan> _spans;

  @override
  void initState() {
    super.initState();
    _setText();
  }

  @override
  void didUpdateWidget(LessonText oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.text != widget.text) _setText();
  }

  void _clearRecognizers() {
    for (final recognizer in _recognizers) {
      recognizer.dispose();
    }
    _recognizers.clear();
  }

  void _setText() {
    _clearRecognizers();
    _spans = [];
    final text = widget.text;
    var start = 0;
    for (final match in _termPattern.allMatches(text)) {
      final word = match.group(0)!;
      final term = _termsByName[word.toLowerCase()]!;
      if (match.start > start) {
        _spans.add(TextSpan(text: text.substring(start, match.start)));
      }
      final recognizer = TapGestureRecognizer()
        ..onTap = () => _showDefinition(context, term);
      _recognizers.add(recognizer);
      _spans.add(
        TextSpan(
          text: word,
          recognizer: recognizer,
          style: const TextStyle(
            decoration: TextDecoration.underline,
            fontWeight: FontWeight.w700,
          ),
        ),
      );
      start = match.end;
    }
    if (start < text.length) _spans.add(TextSpan(text: text.substring(start)));
  }

  @override
  void dispose() {
    _clearRecognizers();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) =>
      Text.rich(TextSpan(children: _spans), style: AppTypo.reading(context.tokens));
}

class GlossaryScreen extends StatefulWidget {
  const GlossaryScreen({super.key});

  @override
  State<GlossaryScreen> createState() => _GlossaryScreenState();
}

class _GlossaryScreenState extends State<GlossaryScreen> {
  String _query = '';

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final results = _terms.where(
      (term) =>
          term.names.any((name) => name.toLowerCase().contains(_query)) ||
          term.definition.toLowerCase().contains(_query),
    );

    return AyrePageScaffold(
      title: 'Glossary',
      children: [
        TextField(
          decoration: const InputDecoration(
            labelText: 'Search terms',
            prefixIcon: Icon(Icons.search),
          ),
          textInputAction: TextInputAction.search,
          onChanged: (query) => setState(() => _query = query.trim().toLowerCase()),
        ),
        const SizedBox(height: AppSpace.s13),
        if (results.isEmpty)
          Text('No terms match that search.', style: AppTypo.body(t)),
        for (final term in results)
          ListTile(
            title: Text(term.name, style: AppTypo.rowLabel(t)),
            subtitle: Text(term.definition, style: AppTypo.body(t)),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => _showDefinition(context, term),
          ),
      ],
    );
  }
}
