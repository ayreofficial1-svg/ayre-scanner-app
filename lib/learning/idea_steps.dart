import '../widgets/ayre_icons.dart';
import 'package:flutter/material.dart';

import 'learn_design.dart';

/// A concrete sequence for the idea page. Each step must make sense aloud
/// without the connectors, animation or colour.
const _sequences = <String, (String, String, String)>{
  'shares': (
    'A business has 100 shares',
    'You own 2 shares',
    'Your stake is 2%',
  ),
  'exchange': ('Buyer offers ₹99', 'Seller wants ₹101', 'The two orders wait'),
  'demat': (
    'Order sent through a broker',
    'Trade confirmed',
    'Shares credited after settlement',
  ),
  'liquidity': (
    '10 shares available at ₹100',
    '20 more at ₹102',
    'Buying all 30 costs ₹3,040 before fees',
  ),
  'trading_day': (
    'Opening auction',
    'Continuous trading',
    'Clearing and settlement',
  ),
  'indices': (
    'Choose a basket of shares',
    'Give each share a weight',
    'Combine their moves',
  ),
  'order_types': (
    'Buy limit of ₹40',
    'Lowest ask is ₹42',
    'Order waits while it stays valid',
  ),
  'volume': (
    '100 shares trade',
    'Another 40 change hands',
    'Total volume is 140 shares',
  ),
  'candlesticks': (
    'Opens at ₹100',
    'Trades between ₹96 and ₹110',
    'Closes at ₹106',
  ),
  'support_trend': (
    'Earlier low near ₹90',
    'Price returns to ₹90',
    'A move below ₹90 is still possible',
  ),
  'holding_styles': (
    'Buy at noon',
    'Keep the shares at the close',
    'Overnight news can affect the next price',
  ),
  'long_short': (
    'Price rises by ₹10',
    'A holder gains ₹10 per share',
    'A short seller owes a share worth ₹10 more',
  ),
  'corporate_actions': (
    'One share worth ₹200',
    'Two-for-one split',
    'Two shares worth ₹100 each if nothing else changes',
  ),
  'bonus_issue': (
    'Two shares at ₹60 each',
    'One extra share for each held',
    'Four shares at ₹30 each before market moves',
  ),
  'dividend': (
    'Ten shares at ₹30 each',
    'A ₹3 dividend per share',
    '₹30 in cash before tax',
  ),
  'market_cap': (
    '100 shares in the company',
    'Each trades at ₹20',
    'Market cap is ₹2,000',
  ),
  'sectors': (
    'Fuel costs ₹2 more per litre',
    'An airline buying 100 litres pays ₹200 more',
    'Another buying 50 litres pays ₹100 more',
  ),
  'news_gaps': (
    'Closes at ₹100',
    'Company releases results overnight',
    'Next trade is at ₹94',
  ),
  'index_investing': (
    'First payment of ₹500 at ₹25 per unit',
    'Second payment of ₹500 at ₹20 per unit',
    'The same ₹500 buys 20 units first and 25 later',
  ),

  'recommendation_card': (
    'Identify the company',
    'Read the published levels',
    'Check the rationale and updates',
  ),
  'rationale': (
    'Claim about sales',
    'Evidence from recent orders',
    'Assumption about future demand',
  ),
  'disclosures': (
    'Find the author and date',
    'Read about financial interests',
    'Compare the evidence with the original filings',
  ),
  'levels': (
    'Your entry price is ₹100',
    'A ₹90 stop means a planned loss of ₹10',
    'A ₹120 exit price means a possible gain of ₹20',
  ),
  'potential_return': (
    'Entry price of ₹100',
    'Planned exit price of ₹120',
    'The difference is ₹20, or 20% of the entry price',
  ),
  'price_path': (
    'Price starts at ₹100',
    'Trades down to ₹89',
    'A close at ₹105 hides that earlier dip',
  ),
  'research_limits': (
    'Estimate assumes steady costs',
    'Supplier raises prices',
    'The estimate needs a fresh look',
  ),
  'weekly_report_card': (
    'Find the entry date',
    'Read the recorded outcome',
    'Compare the exit price with the entry price',
  ),
  'personal_results': (
    'Published entry price of ₹100',
    'Your order fills at ₹105',
    'Selling at ₹110 earns you ₹5 per share before costs',
  ),
  'exit_updates': (
    'Recommendation published',
    'Fresh information arrives',
    'An exit update closes the recommendation',
  ),

  'risk_win_rate': (
    'Two losses of ₹10 each',
    'One gain of ₹20',
    'The three trades balance before costs',
  ),
  'loss_recovery': (
    'Start with ₹100',
    'A 50% loss leaves ₹50',
    'A 100% gain brings it back to ₹100',
  ),
  'absolute_return': (
    '₹500 invested',
    '₹50 gained',
    '₹50 divided by ₹500 gives 10%',
  ),
  'gap_stop': (
    'Stop trigger at ₹90',
    'Market opens at ₹84',
    'Selling at ₹84 adds ₹6 to your planned loss per share',
  ),
  'position_size': (
    'Entry price and stop are ₹5 apart',
    'The example holds 20 shares',
    'Planned risk is ₹100 before gaps and fees',
  ),
  'cost_drag': ('₹40 gain on price', '₹15 in costs', '₹25 remains'),
  'small_sample': (
    'A fair coin lands heads twice',
    'Both observed flips were heads',
    'The next flip still has a 50% chance of heads',
  ),
  'expectancy': (
    'Three gains of ₹10',
    'One loss of ₹22',
    '₹8 total, or ₹2 per trade before costs',
  ),
  'compounding': ('₹1,000 to start', '10% adds ₹100', 'The next 10% adds ₹110'),
  'annualised': (
    '₹1,000 at the start',
    '₹1,210 two years later',
    'Equivalent to 10% compounded each year',
  ),
  'diversification': (
    'Three airlines',
    'One rise in fuel costs',
    'All three can feel the effect',
  ),
  'correlation': (
    'Collect changes over the same dates',
    'Compare how they move together',
    'Check whether the pattern changes over time',
  ),
  'tax_basics': (
    'Identify the transaction',
    'Check the holding period and financial year',
    'Use the rules for that type of income',
  ),

  'fundamentals': (
    'Profit rises',
    'Investors expected a larger increase',
    'The share price can still fall',
  ),
  'results': (
    'Sales rise by ₹200',
    'Costs rise by ₹240',
    'Profit falls by ₹40',
  ),
  'revenue': (
    '₹1,000 in sales',
    '₹850 in total expenses and taxes',
    '₹150 in net profit',
  ),
  'balance_sheet': (
    'Assets of ₹1,000',
    'Less liabilities of ₹400',
    'Equity of ₹600',
  ),
  'cash_flow': (
    'Goods sold on credit',
    'Sale recorded today',
    'Cash collected later',
  ),
  'pe': (
    '₹1,000 of earnings',
    '100 shares give ₹10 of earnings each',
    'At ₹200 a share, P/E is 20',
  ),
  'roe': (
    '₹60 of net profit',
    '₹600 average equity',
    'Return on equity is 10%',
  ),
  'debt': (
    '₹90 operating profit',
    '₹30 interest due',
    'Profit covers interest three times',
  ),

  'behavior_scenarios': (
    'Your entry price is ₹100',
    'You move the stop from ₹95 to ₹90',
    'Your planned loss doubles from ₹5 to ₹10',
  ),
  'confirmation_bias': (
    'Start with a favourite idea',
    'Notice only news that supports it',
    'Miss evidence that challenges it',
  ),
  'averaging_down': (
    'One share at ₹100',
    'Add one at ₹80',
    'Average cost falls to ₹90 but ₹180 is invested',
  ),
  'losing_streak': (
    'A sequence of losses',
    'A feeling that a win is due',
    'Each independent event still has its own odds',
  ),
  'outcome_bias': (
    'A careful decision',
    'An unexpected event',
    'A bad outcome despite sound reasoning',
  ),
  'survivorship': (
    '100 businesses at the start',
    '40 close',
    'Studying only 60 leaves out the closures',
  ),
  'myth_fact': (
    'A confident claim',
    'An assumption hidden inside it',
    'A small example that exposes the assumption',
  ),

  'pretrade_checklist': (
    'Entry price of ₹100 and stop at ₹90',
    'The planned loss is ₹10 per share',
    'An open question is what happens if the next trade is at ₹84',
  ),
  'trade_journal': (
    'You expected ₹500 in sales',
    'The company reported ₹420',
    'Your journal can record what explains the ₹80 difference',
  ),

  'sebi_derivatives': (
    'SEBI profitability study · 20 August 2026',
    'FY26 results after costs',
    '87.7% of the group recorded a loss',
  ),
  'option_label': (
    'Find the share behind the contract',
    'Find the expiry date and the strike price',
    'Read CE for call or PE for put',
  ),
  'futures_options': (
    'Futures price of ₹100',
    'Settlement price of ₹94',
    'The buyer loses ₹6 per unit before fees',
  ),
  'call_put': (
    'Strike of ₹100',
    'The share ends at ₹110',
    'The call pays ₹10 and the put pays ₹0 before premium',
  ),
  'mark_to_market': (
    'A futures buyer starts at ₹100',
    'Day one settles at ₹97',
    'The next change starts from ₹97',
  ),
  'sebi_behaviour': (
    'SEBI trading behaviour study · 20 August 2026',
    'Active each year from FY22 to FY26',
    '65.6% of this group lost money every year',
  ),
  'moneyness': (
    'Call strike of ₹100',
    'Underlying at ₹108',
    'The call has ₹8 of intrinsic value',
  ),
  'option_payoff': (
    'Call strike of ₹100',
    'Buyer pays ₹6 per unit',
    'At expiry ₹106 is break-even before costs',
  ),
  'time_decay': (
    'Premium of ₹10',
    '₹4 of intrinsic value',
    'The other ₹6 is time value',
  ),
  'implied_volatility': (
    'Observe the option price',
    'Enter it into a pricing model',
    'Find the volatility consistent with that price',
  ),
  'leverage_lots': (
    '50 units in a lot',
    'Price moves by ₹1 per unit',
    'The futures position changes by ₹50',
  ),
  'contract_settlement': (
    'Check the contract terms',
    'Identify the expiry date',
    'Distinguish cash settlement from delivery',
  ),

  'scams': (
    'A promise of fixed profits',
    'Pressure to act quickly',
    'Pause and verify independently',
  ),
  'verify_registration': (
    'Find the official register',
    'Match the name and category',
    'Compare the listed contact details',
  ),
  'match_roles': (
    'Analyst publishes research',
    'A reader makes a decision',
    'A broker sends an order to the exchange',
  ),
  'impersonation': (
    'A familiar logo arrives in a message',
    'Look up the official contact separately',
    'Check the request through that channel',
  ),
  'performance_claims': (
    'Three gains of ₹20',
    'One omitted loss of ₹80',
    'The full record shows a ₹20 loss before costs',
  ),
  'complaints': (
    'Keep the documents and dates',
    'Raise the issue with the provider',
    'Check eligibility for SCORES if the issue remains open',
  ),
  'account_safety': (
    'An unexpected approval request',
    'Read the amount and recipient',
    'Decline an unfamiliar request and contact the provider',
  ),
};

class IdeaSteps extends StatelessWidget {
  const IdeaSteps({super.key, required this.topic});

  final String topic;

  @override
  Widget build(BuildContext context) {
    final sequence = _sequences[topic];
    if (sequence == null) return const SizedBox.shrink();
    final c = LearnColors.of(context);
    final steps = [sequence.$1, sequence.$2, sequence.$3];
    final reduced = MediaQuery.disableAnimationsOf(context);
    return LearnCanvas(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (final (index, step) in steps.indexed)
            TweenAnimationBuilder<double>(
              tween: Tween(begin: reduced ? 1 : 0, end: 1),
              duration: reduced
                  ? Duration.zero
                  : const Duration(milliseconds: 780),
              curve: Interval(
                index * .25,
                index * .25 + .50,
                curve: Curves.easeOut,
              ),
              builder: (context, value, child) => Opacity(
                opacity: value,
                child: Transform.translate(
                  offset: Offset(0, 6 * (1 - value)),
                  child: child,
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (index > 0)
                    SizedBox(
                      width: 24,
                      child: AyreIcon(AyreGlyph.down, color: c.muted, size: 18),
                    ),
                  Row(
                    children: [
                      SizedBox(
                        width: 24,
                        child: AyreIcon(
                          index == 2 ? AyreGlyph.check : AyreGlyph.node,
                          size: 17,
                          color: c.forest,
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          step,
                          style: index == 2 ? c.label : c.reading,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}
