part of 'learning_catalog.dart';

const _researchGuides = [
  Guide(
    'recommendation_card',
    'How do I read a recommendation card?',
    'If the card shows ₹100 but you pay ₹105, what changes?',
    'Check the stock symbol and date. Compare the target and stop loss '
        'with the entry price.',
    'Check the date, read the reason and compare both exits with the price you actually pay.',
    'rationale',
    number: 37,
    opensWithLab: true,
    activityTitle: 'Read the analyst’s plan',
    simple: 'The entry is the analyst’s starting price. Your purchase price can differ.',
    deeper:
        'Check for a newer update. “Revised” means the analyst changed the '
        'original plan. Compare the evidence in the rationale with what has happened since.',
    study: Study.compare('What changes if you pay more?', [
      ('₹100 entry', '₹10 to stop · ₹20 to target'),
      ('₹105 purchase', '₹15 to stop · ₹15 to target'),
    ], 'Paying ₹5 more makes the two distances equal.'),
    prediction: 'What happens to the planned loss if you pay ₹105?',
    activity:
        'DEMO is a fictional stock. Its rationale says repeat orders grew. '
        'The analyst expects customers to return. Compare the two purchase '
        'prices while keeping the ₹90 stop and ₹120 target fixed.',
    example:
        'At ₹100, the gap to the ₹90 stop is ₹10 and the gap to the ₹120 '
        'target is ₹20. Pay ₹105 and both gaps become ₹15 per share before costs.',
    pitfall:
        'A recommendation places no orders. The target may never be reached '
        'and a sale can happen below the stop.',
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
    'Two stocks start at ₹100 on 9 June. Which one closes first?',
    'Subtract the entry price from the exit price to find the change per share.',
    'Count the days from entry to exit. For a percentage return, divide the change per share by the entry price and multiply by 100.',
    'personal_results',
    number: 41,
    opensWithLab: true,
    activityTitle: 'Compare two outcomes',
    simple: 'The outcome tells you which level was reached. The dates tell you how long it took.',
    deeper:
        '“Unclassified” means a result is shown without a confirmed target '
        'or stop loss label. A dash indicates missing data. Use the recorded '
        'exit date even when it differs from the week ending date.',
    study: Study.compare('Two exits from ₹100', [
      ('DEMO · 12 Jun', '₹120 · gain of ₹20'),
      ('SAMPLE · 11 Jun', '₹90 · loss of ₹10'),
    ], 'SAMPLE closed one day earlier. Both returns use the same ₹100 entry.'),
    prediction: 'Which stock closed first? What changed per share?',
    activity:
        'DEMO hit the target after three calendar days. SAMPLE hit the stop '
        'loss after two. Compare the percentage return with the rupee change '
        'for one share and five shares.',
    example:
        'SAMPLE fell from ₹100 to ₹90. The loss was ₹10 per share, or 10%. '
        'Five shares would lose ₹50 on a ₹500 purchase, still 10% before costs.',
    pitfall: 'The report uses recorded prices. Your own sale price and costs can change your result.',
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
