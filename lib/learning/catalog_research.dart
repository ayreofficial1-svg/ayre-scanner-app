part of 'learning_catalog.dart';

const _researchGuides = [
  Guide(
    'recommendation_card',
    'How do I read a recommendation card?',
    'Which prices describe the analyst’s plan, and which reflect your own trades?',
    'Check the stock symbol and publication date. Entry is the analyst’s '
        'starting price. The stop loss marks a planned exit if the price falls, '
        'and the target is a price the analyst thinks it could reach. Look for '
        'the evidence in the rationale and check for later updates.',
    'Read the prices, the reason and the date together.',
    'rationale',
    number: 37,
    activityTitle: 'Read a sample recommendation',
    simple:
        'The three prices describe a plan. Nothing has been bought for you.',
    deeper:
        'It’s easy to look at a big percentage and skip the reasoning. But '
        'check what evidence the card is based on, and when the analyst '
        'published it. A newer update can change how you should read the '
        'original card.',
    study: Study.compare(
      'Same plan, two purchase prices',
      [
        ('Entry at ₹100', '₹10 to stop\n₹20 to target'),
        ('Fill at ₹105', '₹15 to stop\n₹15 to target'),
      ],
      'Paying ₹5 more makes the two distances equal. The original card still shows ₹2 of potential gain for each ₹1 of planned loss.',
      intro: 'DEMO has a ₹90 stop loss and a ₹120 target. Compare one share before costs.',
    ),
    prediction:
        'Which prices does the dial compare, and what evidence supports the '
        'analyst’s target?',
    activity:
        'DEMO · Sample. DEMO is a made-up stock symbol. Look for the '
        'publication date on a current recommendation. “Revised” means '
        'the analyst changed the recommendation after publication.\n\n'
        'Entry price · ₹100. This is the starting price the analyst uses to '
        'compare the possible outcomes. A buyer may get a different price.\n\n'
        'Stop loss · ₹90. The analyst has identified this level as a '
        'point to exit if the price falls. It’s ₹10 below entry. The level '
        'doesn’t place a sell order or cap your loss at ₹10.\n\n'
        'Target · ₹120. The analyst thinks the stock could reach this '
        'price. It’s ₹20 above entry. The price could fall instead.\n\n'
        'Rationale. The analyst points to a rise in repeat orders. The sales '
        'forecast assumes customers will keep coming back. Fewer repeat '
        'orders would weaken the case for the recommendation.\n\n'
        'Risk ₹1, Gain ₹2.00. The entry is ₹10 above the stop loss '
        'and ₹20 below the target. It sits one third of the way from ₹90 to '
        '₹120. The dial compares those two distances. It can’t predict which '
        'price, if either, the stock will reach.',
    example:
        'A ₹100 entry is ₹10 above the ₹90 stop loss and ₹20 below the ₹120 '
        'target. That gives ₹2 of potential gain per ₹1 of planned loss. At an '
        'actual purchase price of ₹105, those distances would both be ₹15 '
        'before costs.',
    pitfall:
        'Opening a recommendation doesn’t place any order in your account. '
        'And a recommendation never assures a return. Investments based on it '
        'are still subject to market risk.',
    sources: [_researchAnalysts, _researchRules],
  ),
  Guide(
    'rationale',
    'What makes a recommendation worth a closer look?',
    'A report says a bakery could sell more bread. What is that claim based '
        'on?',
    'The reason behind a recommendation is called its rationale. A good way '
        'to read it is to separate what has already happened from what still '
        'needs to happen for the recommendation to work.',
    'Separate the evidence from the assumption and identify what would change '
        'the forecast.',
    'research_limits',
    number: 38,
    activityTitle: 'Find the assumptions',
    simple: 'What has to happen for this forecast to come true?',
    deeper:
        'Saying the same claim in a more confident tone adds no new evidence. '
        'A specific claim is easier to check than a vague one. Look for '
        'information that points the other way, and for anything that has '
        'changed since the statement was published.',
    study: Study.evidence(
      'A bakery signs two cafés',
      [
        ('Confirmed', 'Each café signed up for ₹500 of bread a month.'),
        ('Assumed', 'Both cafés will start ordering this month.'),
        ('Forecast', 'Two orders would add ₹1,000 in monthly sales.'),
      ],
      'If only one café opens on time, the bakery adds ₹500 in sales this month.',
      lead: true,
    ),
    prediction:
        'What happens to this month’s extra sales if both cafés delay their '
        'orders?',
    activity:
        'Forecast. “The bakery could sell more bread this quarter.” This is '
        'the analyst’s estimate of future sales.\n\n'
        'Evidence. “Two new cafés signed supply agreements last month.” Look '
        'for the date and details in the bakery’s announcement.\n\n'
        'Assumption. “Both cafés will start ordering this month.” The '
        'forecast depends on when those orders actually begin.\n\n'
        'What could change the conclusion? If both openings move to next '
        'quarter and orders wait until then, the bakery gets none of those '
        'extra sales this month.',
    example:
        'Two cafés sign up for ₹500 of bread each month. The forecast includes '
        '₹1,000 of new monthly sales. If only one café opens on time, the '
        'bakery adds ₹500 in sales that month. Check the opening dates to see whether '
        'the forecast still holds.',
    pitfall:
        'A signed agreement on its own doesn’t tell you when the orders will '
        'actually begin.',
  ),
  Guide(
    'disclosures',
    'Who wrote this report, and what’s in it for them?',
    'Start with the author and date, then read the disclosure. It lists '
        'interests or relationships that could affect the analyst’s judgement.',
    'A disclosure lists relationships or interests that could influence '
        'the analyst. Check who wrote the report and when. Compare the '
        'evidence for the forecast with the company’s own filings.',
    'Check the author, the date and any ties, alongside the evidence.',
    'verify_registration',
    number: 39,
    activityTitle: 'Spot a possible conflict',
    scene: (
      'An analyst predicts a bakery’s sales will double. The bakery paid the analyst ₹5,000 for other work last year.',
      'Look at the relationship',
    ),
    simple: 'Who wrote it, and who pays them?',
    deeper:
        'SEBI requires disclosures about financial interests and material '
        'conflicts. Its rules also ask whether ownership reached 1% at the '
        'previous month-end and whether the company paid the analyst or its '
        'associates in the past 12 months. A smaller holding can still be a '
        'financial interest.',
    study: Study.evidence(
      'Two questions for the reader',
      [
        (
          'Who benefits?',
          'The ₹5,000 payment gives the analyst a possible incentive to favour the bakery.',
        ),
        (
          'What supports the claim?',
          'Check confirmed orders against earlier sales. Are there enough orders for sales to double?',
        ),
      ],
      'The payment is evidence of a relationship. The sales forecast needs its own evidence.',
    ),
    prediction: 'Can the payment tell you whether the forecast is right?',
    activity:
        'The payment creates a possible incentive to favour the bakery. The '
        'forecast needs separate evidence, such as confirmed orders.',
    example:
        'The bakery paid the analyst ₹5,000 for another service last year. The '
        'analyst now predicts sales will double. The payment belongs in the '
        'disclosure. To assess the forecast, compare the new orders with the '
        'bakery’s previous sales.',
    pitfall:
        'SEBI registration confirms the analyst’s status. It gives no '
        'assurance that a forecast will come true.',
    sources: [_disclosures],
  ),
  Guide(
    'research_limits',
    'Can careful research still turn out wrong?',
    'A company loses a customer after a report is published.',
    'A forecast is an estimate based on what was known at the time. '
        'Find the assumption that changed, then update the number it affects.',
    'Check what a forecast depends on, and when it was written.',
    'rationale',
    number: 40,
    activityTitle: 'Update a sales forecast',
    scene: (
      'You expect sales of ₹1,000. Then a customer cancels a ₹200 order.',
      'Remove the order',
    ),
    simple: 'New facts can change the answer.',
    deeper:
        'An analyst can explain a company well without knowing your personal '
        'finances. Read the assumptions, evidence, publication date and any '
        'later updates together, as one record.',
    study: Study.compare(
      'Two separate forecasts',
      [
        ('Sales after cancellation', '₹1,000 − ₹200\n₹800 in sales'),
        ('Profit if costs rise', '₹1,000 − ₹900\n₹100 profit'),
      ],
      'Only the first change cuts sales. The second halves expected profit from ₹200 to ₹100.',
      intro:
          'Start with ₹1,000 in sales and ₹800 in costs. What if the customer '
          'stays but supplies cost ₹100 more instead?',
    ),
    prediction: 'What is the revised sales forecast?',
    activity:
        'That leaves ₹800, if all the other orders go ahead. The old forecast '
        'had assumed this customer would pay.',
    example:
        'The forecast assumes ₹1,000 in sales and ₹800 in costs, leaving ₹200 '
        'profit. Sales reach ₹1,000, but supplies cost ₹100 more than '
        'expected. Profit is only ₹100. The sales forecast was accurate while '
        'the cost assumption failed.',
    pitfall:
        'Even a correct calculation can rest on an assumption that later '
        'changes. That is why a research report can never assure a return.',
  ),
  Guide(
    'weekly_report_card',
    'How do I read a weekly report?',
    'How long did it take to reach the target, and what did the price move mean?',
    'Each row follows one published recommendation. Duration runs from the '
        'entry date to the recorded outcome. Compare gains and losses using '
        'the entry price in each row.',
    'Always look at the dates, prices and quantity behind each result.',
    'personal_results',
    number: 41,
    activityTitle: 'Read two reported results',
    simple: 'The report uses the prices in its own record.',
    deeper:
        'A useful report shows losses as well as gains. The same rupee change '
        'can mean a different percentage return on a different entry price. '
        'Before you compare how long two recommendations took, check their '
        'recorded start and end dates.',
    study: Study.timeline(
      'One row in a fictional report',
      [
        ('9 Jun · Entry', 'The reference price is ₹200 per share.'),
        (
          '12 Jun · Target reached',
          'The price reaches ₹210 after three calendar days.',
        ),
      ],
      'The ₹10 change is 5% of ₹200. Five shares would gain ₹50 before charges, still 5%.',
      lead: true,
    ),
    prediction:
        'Which stock reached its exit first? How much did it move per share?',
    activity:
        'Symbol and action. DEMO and SAMPLE stand for fictional stocks. In an '
        'illustrative option label such as “BUY SEP 3850 CE”, the parts '
        'represent the action, expiry month, strike of 3,850 and option type. '
        'CE identifies a call.\n\n'
        'DEMO · Target hit. The stock goes from ₹100 on 9 Jun to the '
        '₹120 target on 12 Jun, three calendar days later. The price moved '
        'up ₹20 per share, or 20% of the ₹100 entry.\n\n'
        'SAMPLE · Stop loss hit. The stock goes from ₹100 on 9 Jun to the ₹90 '
        'stop loss on 11 Jun, two calendar days later. The price moved '
        'down ₹10 per share, or 10%. These two rows explain the calculation '
        'using fictional prices. They don’t represent the analyst’s past '
        'performance or any investor’s trades.',
    example:
        'A sample row starts at ₹200 on 9 Jun and ends at ₹210 on 12 Jun. The '
        'duration is three calendar days. The ₹10 gain gives ₹10 ÷ ₹200 × 100 '
        '= 5% before charges. Five shares would gain ₹50, still 5% of their '
        'starting value.',
    pitfall:
        'The report may show that a price level was touched, but your own '
        'order may not have been filled at that level.',
  ),
  Guide(
    'personal_results',
    'Why is my result different from the report?',
    'A matching exit price can hide two different returns.',
    'For a purchase, subtract the price you paid from the sale price. '
        'Divide that gain by what you paid and multiply by 100 to get the '
        'percentage return before charges.',
    'Use the prices you received, multiply the change by your quantity and '
        'subtract your costs.',
    'weekly_report_card',
    number: 42,
    activityTitle: 'Compare two entry prices',
    scene: (
      'The report records a move from ₹100 to ₹110. You bought at ₹105 and sold at ₹110.',
      'Compare gains before costs',
    ),
    simple: 'What you paid affects what you made.',
    deeper:
        'If you gain ₹5 per share on 20 shares, the gross gain is ₹100. With '
        '₹12 of charges, you keep ₹88. To understand your whole account, '
        'include the money you left uninvested and your other holdings too.',
    study: Study.scale(
      'Return before charges',
      [('Report · ₹10 on ₹100', '10%'), ('Your fill · ₹5 on ₹105', '4.76%')],
      'Your entry is ₹5 higher. You earn half as many rupees per share and divide that gain by a larger starting price.',
      values: [10, 4.76],
    ),
    prediction: 'What happens to your gain when your entry price is higher?',
    activity:
        'You gain ₹5 on the ₹105 you paid. The report shows a gain of ₹10 on '
        '₹100. Both the gain and the starting amount are different.',
    example:
        'The report shows ₹100 to ₹110, which is a 10% gain. But you bought '
        'at ₹105 instead. Selling at ₹110 gives you ₹5 per share (₹110 − '
        '₹105). As a percentage of what you paid, that’s ₹5 ÷ ₹105, or about '
        '4.76%, before costs.',
    pitfall:
        'A report can’t see the prices your broker actually filled your '
        'order at, or the charges you paid.',
  ),
  Guide(
    'exit_updates',
    'What does an exit update change?',
    'Investee closes a recommendation. What happens to the shares in your account?',
    'An exit update closes the analyst’s recommendation. To find out whether '
        'you sold any shares, check your filled orders with your broker.',
    'A closed recommendation doesn’t change what you own.',
    'weekly_report_card',
    number: 43,
    activityTitle: 'Follow an exit update',
    simple: 'The report can close while you still own the share.',
    deeper:
        'A notice can arrive while the original card still feels fresh in '
        'your mind, so compare the dates and the company symbol. Your '
        'broker’s records are the place to check whether any of your own '
        'orders were actually filled.',
    study: Study.compare(
      'One share, two records',
      [
        ('Analyst’s report', '₹110 exit\n+₹10 recorded'),
        ('Your account', '₹98 now\n−₹2 on paper'),
      ],
      'Only the report has an exit price. You still hold the share.',
      intro: 'Both start at ₹100. After the update, the market price falls to ₹98.',
      lead: true,
    ),
    prediction: 'Which event changed the analyst’s view of future sales?',
    activity:
        '3 Jun · Published. In this fictional recommendation, the entry price '
        'is ₹100. The analyst expects higher sales if the company opens new '
        'shops on schedule.\n\n'
        '10 Jun · New information. The company postpones the openings by six '
        'months.\n\n'
        '10 Jun · Exit update. The delay weakens the case for higher sales. '
        'The analyst closes the recommendation at a reference price of ₹110. '
        'In this example you haven’t placed a sell order, so you still own '
        'the share.',
    example:
        'The report closes at ₹110 after a ₹100 entry, a reference gain of '
        '₹10. You also paid ₹100, but still hold the share at ₹98. Your '
        'holding is ₹2 below cost, and you have yet to sell it.',
    pitfall: 'A notification can reach you after the price has already moved.',
  ),
];
