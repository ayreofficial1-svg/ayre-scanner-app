import 'learning_catalog.dart';
import 'lesson_models.dart';

class DailyConcept {
  const DailyConcept(this.topic, this.headline, this.example);

  final String topic;
  final String headline;
  final String? example;
}

const _features = [
  DailyConcept(
    'loss_recovery',
    'Why losing half changes the maths',
    'A ₹1,000 balance falls to ₹500. The loss was 50%. A 50% gain now '
    'adds just ₹250. To reach the starting point, that ₹500 has to double.',
  ),
  DailyConcept(
    'candlesticks',
    'What a candle leaves out',
    'A share opens at ₹100 and closes at ₹105. It trades as high as ₹108 '
    'and as low as ₹98. Did it visit ₹108 first? The same candle could '
    'describe either sequence.',
  ),
  DailyConcept(
    'potential_return',
    'The two questions behind 10%',
    'An idea shows ₹100 at entry and ₹110 at the target. That puts the '
    'target 10% above entry. How often will it reach that price? The two '
    'numbers alone leave that question open.',
  ),
  DailyConcept(
    'shares',
    'Two shares, a smaller slice',
    'A small company has 100 equal shares. Asha owns two, giving her 2%. '
    'The company issues another 100 shares to other investors. Asha still '
    'holds two shares, now just 1% of the company.',
  ),
  DailyConcept(
    'compounding',
    'When the second 10% earns more',
    'A 10% gain turns ₹1,000 into ₹1,100. Another 10% adds ₹110, including '
    '₹10 earned on the previous gain. The balance is now ₹1,210 before costs.',
  ),
  DailyConcept(
    'gap_stop',
    'The price that never traded',
    'A share closes at ₹102 with a stop-market trigger at ₹98. The next '
    'morning it opens at ₹92. A trigger can activate the order then, even '
    'if nobody is offering ₹98. A fill might be at ₹92 or lower.',
  ),
  DailyConcept(
    'cost_drag',
    'The small gain that vanished',
    'A trade shows ₹40 of profit before costs. Charges of ₹25 and a ₹20 '
    'difference between the expected and actual fills take ₹45 off that '
    'estimate. The result is a ₹5 loss.',
  ),
  DailyConcept(
    'diversification',
    'Five companies, one supplier',
    'Imagine five factories that all depend on a single power supplier. '
    'A machine failure at one factory affects one holding. An outage at '
    'the supplier can affect all five.',
  ),
  DailyConcept(
    'leverage_lots',
    'How a small move reaches the whole lot',
    'A fictional futures contract covers 50 units at ₹100 each. Its full '
    'value is ₹5,000. Even with a ₹1,000 margin deposit, a ₹2 fall per '
    'unit costs the buyer ₹100 before fees.',
  ),
  DailyConcept(
    'time_decay',
    'A price stands still. A premium changes.',
    'A call has a ₹100 strike and the share is also at ₹100. With a month '
    'left, there is still time for it to rise. If it ends at ₹100, that '
    'opportunity has passed and the option expires with no value.',
  ),
  DailyConcept(
    'trading_day',
    'A trade has two dates',
    'A trade matches on Monday. In a T+1 example with Tuesday as the next '
    'settlement business day, cash and shares change hands on Tuesday. '
    'A holiday can move the second date.',
  ),
  DailyConcept(
    'order_types',
    'Why an order can wait',
    'A buyer sets a limit of ₹100. The lowest asking price is ₹101. '
    'Unless a matching seller offers ₹100 or less, this order stays '
    'unfilled while it is open.',
  ),
  DailyConcept(
    'rationale',
    'Find the hidden “if”',
    'A report expects a bakery to double its output after opening a new '
    'kitchen. One detail matters more than it first appears. The new ovens '
    'must arrive on time. A shipping delay changes the argument.',
  ),
  DailyConcept(
    'verify_registration',
    'A real number on a fake profile',
    'A stranger copies the registration number of a research analyst into '
    'a message. The number appears in SEBI’s directory, yet the contact '
    'details differ. The person who sent the message still needs verification.',
  ),
  DailyConcept(
    'small_sample',
    'How surprising are three heads?',
    'A fair coin can land heads on the first three flips. That specific '
    'run has a one-in-eight chance. The next independent flip still has '
    'a one-in-two chance of landing heads.',
  ),
  DailyConcept(
    'volume',
    'A busy day with a quiet price',
    'Thousands of shares change hands close to ₹100. On a different day '
    'only a few trade, yet the price swings from ₹100 to ₹108 and back. '
    'More activity can go with smaller moves.',
  ),
  DailyConcept(
    'corporate_actions',
    'Twice as many shares by morning',
    'Ten shares at ₹200 each are worth ₹2,000. A two-for-one split gives '
    'the holder twenty shares at an adjusted ₹100 each. With no other '
    'price changes, the total stays at ₹2,000.',
  ),
  DailyConcept(
    'balance_sheet',
    'Where the money for an oven came from',
    'A new bakery buys an oven for ₹60,000 using a ₹40,000 loan and '
    '₹20,000 from its owners. On day one, that oven is the entire business. '
    'Its value equals the loan plus the owners’ stake.',
  ),
  DailyConcept(
    'pe',
    'Two ₹150 shares, two different multiples',
    'One company earns ₹10 per share over the year. At ₹150 its price is '
    '15 times those earnings. A second company earns ₹5 per share. The '
    'same price puts it at 30 times earnings.',
  ),
  DailyConcept(
    'roe',
    'A higher ratio on the same profit',
    'Two businesses each earn ₹10 lakh in a year. One has average equity '
    'of ₹100 lakh, the other ₹50 lakh. Their returns on equity are 10% '
    'and 20%, even with identical profits.',
  ),
  DailyConcept(
    'liquidity',
    'How many shares are there at that price?',
    'The lowest offer is ₹80 for five shares. The next ten shares cost ₹83 '
    'each. If a market order for fifteen shares fills at those prices, '
    'the average is ₹82 per share before fees.',
  ),
  DailyConcept(
    'news_gaps',
    'Between the close and the next opening',
    'A company announces a delay after the market closes at ₹120. '
    'By the next session, buyers and sellers agree on ₹110. A chart '
    'can show a ₹10 jump down without a trade at every price in between.',
  ),
  DailyConcept(
    'behavior_scenarios',
    'When a small loss feels too big',
    'Asha starts at ₹100 with a stop at ₹90. As the price slips to ₹92, '
    'she considers shifting it to ₹85. That change increases the planned '
    'loss per share from ₹10 to ₹15. Actual fills may differ.',
  ),
  DailyConcept(
    'correlation',
    'Why two lines can move together',
    'Two airlines face the same rise in fuel costs. Their share prices '
    'may react together. Later, a delay affects just one carrier. The '
    'relationship can look different depending on the dates compared.',
  ),
  DailyConcept(
    'personal_results',
    'One report, two outcomes',
    'A report records a move from ₹100 to ₹110, a gain of ₹10 per share. '
    'A reader’s actual fills at ₹102 and ₹109 leave a ₹7 gain before '
    'charges. Both records can be accurate.',
  ),
  DailyConcept(
    'cash_flow',
    'A sale today, cash next month',
    'A bakery delivers a ₹5,000 order on credit. It earns the sale today '
    'but will collect payment next month. Its flour supplier needs paying '
    'tomorrow. A profitable order can leave a temporary cash shortage.',
  ),
  DailyConcept(
    'implied_volatility',
    'What a more expensive option can tell us',
    'A share stays at ₹100 while an option on it becomes more expensive. '
    'With the other inputs fixed, a pricing model can explain the higher '
    'premium by assuming larger possible moves in either direction.',
  ),
  DailyConcept(
    'account_safety',
    'Read what the screen is asking',
    'A caller promises a refund. The phone shows a payment request and '
    'asks for a UPI PIN. Approving it can send money out of the account. '
    'Receiving a refund does not require sharing a PIN or code.',
  ),
  DailyConcept(
    'performance_claims',
    'The results outside the screenshot',
    'A screenshot shows three gains of ₹100 each. The full record also '
    'contains two losses of ₹180 each. Including all five changes a visible '
    '₹300 gain to a ₹60 loss before costs.',
  ),
  DailyConcept(
    'absolute_return',
    'How much is a ₹500 gain worth?',
    'Over one year, a ₹500 gain on ₹5,000 is 10%. The same gain on ₹25,000 '
    'is 2%. The rupee amount is identical, while the money committed '
    'differs fivefold.',
  ),
  DailyConcept(
    'annualised',
    'A two-year gain in one yearly figure',
    '₹100 grows to ₹121 over two years without deposits or withdrawals. '
    'An even 10% each year would turn ₹100 into ₹110 and then ₹121. '
    'The actual first year could have looked very different.',
  ),
  DailyConcept(
    'expectancy',
    'What an average can hide',
    'Imagine independent rounds with a 60% chance of gaining ₹10 and a '
    '40% chance of losing ₹10. The average implied gain is ₹2 per round. '
    'Any single round still ends in a ₹10 gain or a ₹10 loss.',
  ),
  DailyConcept(
    'support_trend',
    'When a familiar floor gives way',
    'A price rebounds twice near ₹90. On its third visit it falls through '
    'to ₹86. The same past trades are still on the chart, even though '
    'the bounce did not repeat.',
  ),
  DailyConcept(
    'indices',
    'One company can move a whole index',
    'A company with half the weight in a fictional index rises 4%. '
    'The other half falls 2%. Together, the index gains 1%.',
  ),
  DailyConcept(
    'holding_styles',
    'The difference a night makes',
    'Asha opens and closes a position on Monday. Dev holds the same share '
    'until Tuesday. Only Dev’s result includes the overnight price change.',
  ),
  DailyConcept(
    'recommendation_card',
    'Read the date beside the idea',
    'A research card describes a business before it announces a factory '
    'closure. The date helps you see which facts were known at publication.',
  ),
  DailyConcept(
    'levels',
    'Three prices tell one story',
    'From an entry of ₹100, a stop at ₹95 is ₹5 below. A target at ₹112 '
    'is ₹12 above. Those distances describe the original plan before '
    'costs and differences in execution.',
  ),
  DailyConcept(
    'risk_win_rate',
    'One win can offset two losses',
    'Three fictional outcomes are −₹100, −₹100 and +₹200. Only one is a '
    'win, yet the total before costs is zero. Changing the size of the '
    'win changes the break-even rate.',
  ),
  DailyConcept(
    'price_path',
    'Two paths to the same close',
    'A share opens and closes at ₹100. On one day it dips to ₹88 first. '
    'On another it stays above ₹95. Only the first path crosses ₹90.',
  ),
  DailyConcept(
    'exit_updates',
    'What a closing update records',
    'A company delays a launch. The research desk closes its earlier '
    'idea and posts an update. The message describes the desk’s decision. '
    'Any personal transaction has a separate record.',
  ),
  DailyConcept(
    'weekly_report_card',
    'Look beyond a single row',
    'A weekly report shows one gain of ₹8 per share and one loss of ₹12 '
    'per share. Reading only the gain misses half the outcomes.',
  ),
  DailyConcept(
    'position_size',
    'One rupee, multiplied',
    'At ₹100 per share, a planned stop of ₹97 puts ₹3 between the two '
    'levels. Across 20 shares the gap represents ₹60. Across 100 shares '
    'it represents ₹300 before costs and any difference in fills.',
  ),
  DailyConcept(
    'averaging_down',
    'A lower average and a bigger holding',
    'Ten shares bought at ₹100 cost ₹1,000. Another ten at ₹80 reduce '
    'the average cost to ₹90. The total spent has climbed to ₹1,800.',
  ),
  DailyConcept(
    'losing_streak',
    'Three losses can have different causes',
    'Three ideas fall together after a fuel price increase. Each business '
    'uses the same fuel. The three results may reflect a shared exposure.',
  ),
  DailyConcept(
    'myth_fact',
    'What a recent run leaves out',
    'A screenshot shows the last four winning outcomes. The four before '
    'them all lost money. Moving the start date changes the story.',
  ),
  DailyConcept(
    'futures_options',
    'Who has a choice at expiry?',
    'Imagine two contracts for the same asset. A futures contract commits '
    'both parties to settle. A call option gives its buyer a right to buy '
    'under the terms of the contract.',
  ),
  DailyConcept(
    'option_label',
    'Four pieces of a contract label',
    'In BUY SEP 3850 CE, BUY records the side, SEP indicates September, '
    '3850 is the strike and CE describes a call. The short label leaves '
    'out the exact expiry date and the premium.',
  ),
  DailyConcept(
    'option_payoff',
    'A valuable option can still lose money',
    'A call with a ₹100 strike costs ₹6. At expiry the share is ₹104. '
    'The call is worth ₹4, leaving the buyer down ₹2 per unit before costs.',
  ),
  DailyConcept(
    'scams',
    'The pressure of an artificial deadline',
    'A chat promises a fixed profit and gives readers five minutes to '
    'transfer money. The time pressure leaves little room to check who '
    'is behind the message.',
  ),
  DailyConcept(
    'match_roles',
    'From a report to an order',
    'A research analyst publishes an industry report. At a different '
    'company, a broker handles a client order. Each provides a distinct '
    'service even when both mention the same shares.',
  ),
  DailyConcept(
    'complaints',
    'A useful trail of dates',
    'A reader records the day a charge appeared, the date they contacted '
    'the provider and the reply. The complaint reference connects those '
    'details if the issue needs further attention.',
  ),
  DailyConcept(
    'tax_basics',
    'The right year matters',
    'A reader finds a tax summary from three years ago. Before applying '
    'it to a recent transaction, they check the type of income and the '
    'official rules for the relevant year.',
  ),
];

// Spread each subject evenly around the full cycle. The midpoint of each
// lesson's slot keeps shorter paths interleaved right through the final week.
List<DailyConcept> _buildRotation() {
  final byKey = {for (final guide in guides) guide.key: guide};
  final featured = {for (final concept in _features) concept.topic: concept};
  final slots = <({double position, int subject, DailyConcept concept})>[];
  for (final (index, subject) in subjects.indexed) {
    final topics = subject.order.where((key) => !toolKeys.contains(key)).toList();
    for (final (i, key) in topics.indexed) {
      final guide = byKey[key]!;
      slots.add((
        position: (i + 0.5) / topics.length,
        subject: index,
        concept: featured[key] ?? DailyConcept(key, guide.hook, guide.example),
      ));
    }
  }
  slots.sort((a, b) {
    final order = a.position.compareTo(b.position);
    return order == 0 ? a.subject.compareTo(b.subject) : order;
  });
  return List<DailyConcept>.unmodifiable(slots.map((slot) => slot.concept));
}

final dailyConcepts = _buildRotation();

// Flutter and the native reminder use the local calendar date represented as
// a day number, so crossing a daylight-saving boundary never changes the topic.
final dailyStartDay = _dayNumber(DateTime.utc(2026, 12, 14)) -
    dailyConcepts.indexWhere((c) => c.topic == 'loss_recovery');

int _dayNumber(DateTime day) =>
    DateTime.utc(day.year, day.month, day.day).millisecondsSinceEpoch ~/
    Duration.millisecondsPerDay;

DailyConcept conceptFor(DateTime day) {
  final today = _dayNumber(day);
  return dailyConcepts[(today - dailyStartDay) % dailyConcepts.length];
}
