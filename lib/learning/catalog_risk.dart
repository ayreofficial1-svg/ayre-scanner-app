part of 'learning_catalog.dart';

const _riskGuides = [
  Guide(
    'levels',
    'How much could I gain for each ₹1 at risk?',
    'You buy a share at ₹100. Your stop loss is ₹90 and your target is ₹120.',
    'Measure both distances from your entry. The fall to the stop is your '
        'planned loss. The rise to the target is your potential gain.',
    'A risk-to-reward ratio of 1 to 2 means ₹2 of potential gain for every '
        '₹1 of planned loss.',
    'gap_stop',
    number: 21,
    activityTitle: 'Adjust the entry, stop and target',
    simple:
        'Start at the purchase price. Compare the distance down to the stop '
        'with the distance up to the target.',
    deeper:
        'If you could gain twice what you risk, the app shows Risk ₹1, '
        'Gain ₹2.00. That’s a risk-to-reward ratio of 1 to 2.',
    study: Study.scale(
      'Two distances from ₹100',
      [('Down to ₹90', '₹10 risk'), ('Up to ₹120', '₹20 gain')],
      'Divide both amounts by ₹10 to get a risk-to-reward ratio of 1 to 2 '
          'before costs.',
      values: [10, 20],
    ),
    prediction:
        'Keep the ₹100 entry. If the stop falls from ₹90 to ₹85, what '
        'happens to the planned loss?',
    activity:
        'It grows. You’ve moved the stop loss ₹5 farther away, so your planned '
        'loss rises from ₹10 to ₹15 per share. Try moving the entry instead. '
        'As it moves closer to the target, there’s less to gain and more to '
        'lose if both other prices stay fixed.',
    example:
        'With a ₹100 entry, ₹90 stop loss and ₹120 target, the planned loss is '
        '₹10 and the potential gain is ₹20 per share. Divide both by ₹10. A '
        'risk-to-reward ratio of 1 to 2 means ₹2 of potential gain per ₹1 of '
        'planned loss, before costs.',
    formula: 'Risk = ₹100 − ₹90 = ₹10\nGain = ₹120 − ₹100 = ₹20',
    pitfall:
        'The ratio assumes a sale at the chosen level. If the price jumps past '
        'your stop loss, the actual loss can be larger.',
  ),
  Guide(
    'gap_stop',
    'Why did my share sell below the stop?',
    'You planned to lose ₹10 on a ₹100 share. Your trade confirmation '
        'shows a loss of ₹16.',
    'In this example, a trade at or below ₹90 triggers a sell stop-market '
        'order. It then seeks the best available bids. After a price gap, those '
        'bids can be below ₹90.',
    'The trigger starts the order. The price a buyer pays determines your loss.',
    'order_types',
    number: 22,
    activityTitle: 'Compare three opening prices',
    simple:
        'You can only sell at a price that some buyer is actually willing to '
        'pay.',
    deeper:
        'A market order can match with several buyers, each at a different '
        'price. Your final average price then depends on how many shares each '
        'buyer takes.',
    study: Study.timeline(
      'An overnight gap',
      [
        ('At entry', 'You pay ₹100 and set a stop loss at ₹90.'),
        ('At the close', 'The last trade is at ₹96. The order waits.'),
        (
          'Next morning',
          'The first trade at ₹84 triggers the order. '
              'A buyer takes your share at ₹84.',
        ),
      ],
      'The loss is ₹100 − ₹84 = ₹16 per share, ₹6 more than planned before fees.',
      lead: true,
    ),
    prediction: 'Which opening prices would trigger the ₹90 stop? Try ₹96, ₹90 and ₹84.',
    activity:
        'Open at ₹96. The price is above the stop loss. No sale happens at the '
        'open.\n\n'
        'Open at ₹90. The stop loss triggers. A sale at ₹90 gives the planned ₹10 '
        'loss.\n\n'
        'Open at ₹84. The price has jumped below the trigger. This example '
        'assumes the market order finds a buyer at the open. The lower the '
        'opening fill, the bigger the loss.',
    example:
        'At a ₹90 sale, the loss on a ₹100 purchase would be ₹10. At ₹84 it is '
        '₹100 − ₹84 = ₹16 before fees. The gap added ₹6 per share to the '
        'planned loss.',
    pitfall:
        'If you use a stop loss with a price limit, your order may not sell at all '
        'when the market jumps past that limit. You’d be left holding the '
        'share.',
  ),
  Guide(
    'price_path',
    'Which came first, my stop or my target?',
    'The day’s low was your ₹90 stop loss. Its high was your ₹120 target. '
        'Can you tell how the trade ended?',
    'A daily high and low can hide the order of trades. In this model, the '
        'first exit level reached closes the position. If the price reaches '
        'neither level, you still hold the share.',
    'Use time-stamped trades to check the sequence and your trade '
        'confirmation to check the actual sale.',
    'candlesticks',
    number: 23,
    activityTitle: 'Follow three price paths',
    simple: 'Once you’ve sold, a later rise doesn’t change your result.',
    deeper:
        'Time-stamped trades can reveal which level the market reached first. '
        'Your own trade confirmation shows whether your order filled and at '
        'what price.',
    study: Study.compare(
      'Same daily prices, different exits',
      [
        ('₹90 first', 'Sell at ₹90\nLose ₹10'),
        ('₹120 first', 'Sell at ₹120\nGain ₹20'),
      ],
      'The later move to the other level comes after the sale and leaves '
          'the result unchanged.',
      intro:
          'Buy at the ₹100 open. Both paths touch both levels and close '
          'at ₹105. Assume a sale at the first level, before costs.',
      lead: true,
    ),
    prediction:
        'With a ₹90 stop loss and a ₹120 target, which routes close the trade '
        'and which leave it open?',
    activity:
        'Stop loss first. ₹100 → ₹103 → ₹98 → ₹95 → ₹90. The example closes down '
        '10%.\n\n'
        'Target first. ₹100 → ₹96 → ₹104 → ₹112 → ₹120. It closes up 20%.\n\n'
        'Neither. ₹100 → ₹106 → ₹97 → ₹110 → ₹103. The trade stays open. ₹103 '
        'is the latest price, so there’s no final sale result.',
    example:
        'Both days open at ₹100 and close at ₹105. On day A the path goes to '
        '₹90 then ₹120. On day B it goes to ₹120 then ₹90. Assuming a sale at '
        'the first level touched, A loses ₹10 and B gains ₹20 per share before '
        'charges.',
    pitfall:
        'A trade at your chosen price proves that someone traded there. Your '
        'own order may still have been waiting.',
  ),
  Guide(
    'potential_return',
    'What does a 20% potential return mean?',
    'A recommendation shows 20%. Is that the chance of reaching the target?',
    'Potential return measures the price change from entry to target. Divide '
        'the possible gain by the entry price and express it as a percentage.',
    'The percentage tells you how far the price would have to rise. The '
        'odds of reaching that price are unknown.',
    'levels',
    number: 24,
    activityTitle: 'Move the target',
    simple: 'A 20% target means a ₹20 rise for every ₹100 of entry price.',
    deeper:
        'A ₹20 rise on ₹80 is 25%. Using the ₹100 target as the base would '
        'give 20%, which describes the fall from ₹100 back to ₹80. The '
        'starting price determines the percentage.',
    study: Study.compare(
      'Two buyers, one ₹120 target',
      [('Pay ₹100', '₹20 ÷ ₹100\n20%'), ('Pay ₹110', '₹10 ÷ ₹110\nAbout 9.1%')],
      'Paying ₹10 more leaves half as many rupees to gain, measured '
          'against a larger purchase price.',
    ),
    prediction: 'With a ₹100 entry, which target gives a 10% potential return?',
    activity:
        'Keep the entry at ₹100. A target of ₹110 is 10% higher. A target of '
        '₹120 is 20% higher. Changing the target changes the calculation. It '
        'can’t make a buyer appear at either price.',
    example:
        'A ₹100 entry and ₹120 target give a potential return of 20%. If the '
        'actual purchase costs ₹110, reaching the same target would earn ₹10. '
        'That is ₹10 ÷ ₹110 × 100, about 9.1% before fees.',
    formula: '(Target − entry price) ÷ entry price × 100',
    pitfall:
        'This calculation assumes you can actually trade at both prices, and '
        'it leaves out costs.',
  ),
  Guide(
    'risk_win_rate',
    'Can one win cover two losses?',
    'Of three trades, just one made money. Work out how much it needed '
        'to earn for you to break even.',
    'Your win rate is the percentage of trades that made money. To check '
        'whether you broke even, compare total gains with total losses in rupees.',
    'The larger each win is relative to a loss, the fewer wins it takes '
        'to break even before costs.',
    'expectancy',
    number: 25,
    activityTitle: 'Combine wins and losses',
    simple: 'One big win can pay for two small losses.',
    deeper:
        'Divide the average win by the size of the average loss. With an '
        'average win of ₹12 and an average loss of ₹8, that is ₹1.50 gained '
        'per ₹1 lost. Individual trades can be quite different from those '
        'averages.',
    study: Study.ledger(
      'Three trades before costs',
      [
        ('First loss', '−₹6'),
        ('Second loss', '−₹14'),
        ('One win', '+₹20'),
        ('Overall result', '₹0'),
      ],
      'The ₹20 win covers both losses at a win rate of 1 in 3, or about '
          '33.3%.',
      lead: true,
    ),
    prediction:
        'Each win earns ₹20 and each loss costs ₹10. What is the result of 40 '
        'wins and 60 losses before fees?',
    activity:
        'With ₹20 per win and ₹10 per loss, 40 wins bring in ₹800 and 60 '
        'losses cost ₹600. That leaves ₹200, or ₹2 per trade. Change the '
        'gain for each ₹1 risked. Smaller wins mean you need more of them '
        'to cover the losses.',
    example:
        'Three trades lose ₹6, lose ₹14 and gain ₹20. The average loss is ₹10. '
        'The one win covers both losses, so a win rate of 1 in 3, or about '
        '33.3%, breaks even before costs.',
    formula:
        'Break-even win rate before costs = average loss ÷ (average win + '
        'average loss) × 100\nUse positive amounts for both. With ₹20 wins and '
        '₹10 losses, ₹10 ÷ ₹30 × 100 ≈ 33.3%.',
    pitfall: 'Fees and price gaps can tip this balance into a loss.',
  ),
  Guide(
    'loss_recovery',
    'Why does losing half take a 100% gain to undo?',
    'A fall from ₹100 to ₹50 leaves ₹50 to earn back. That means doubling '
        'what you have left.',
    'Measure the gain you need against the balance after the loss. As '
        'that balance shrinks, each rupee you need to earn back becomes a '
        'larger percentage of it.',
    'Divide the amount lost by the amount left to find the gain needed '
        'to recover.',
    'compounding',
    number: 26,
    activityTitle: 'Find the gain needed to recover',
    simple: 'To turn ₹50 back into ₹100, you have to double it.',
    deeper:
        'It’s tempting to add a loss percentage and a gain percentage '
        'together, as if they started from the same amount. But the second '
        'change starts from the reduced balance. That smaller starting point '
        'is why recovery is steeper.',
    study: Study.scale(
      'What if ₹100 falls to ₹25?',
      [('Balance left', '₹25'), ('Amount to earn back', '₹75')],
      'The missing ₹75 is three times the ₹25 left, so you need a 300% gain.',
      values: [25, 75],
    ),
    prediction:
        'After a 20% loss, would a 20% gain bring the balance back to its '
        'starting point?',
    activity:
        'A 20% loss leaves ₹80. A 20% gain on ₹80 adds ₹16, leaving you '
        'at ₹96. To earn all ₹20 back, you need ₹20 ÷ ₹80 = 25%.',
    example:
        'A fall from ₹100 to ₹25 loses ₹75. To recover, the ₹25 left must earn '
        '₹75. Divide ₹75 by ₹25 and multiply by 100. That’s a 300% gain.',
    formula: 'Gain needed = amount lost ÷ amount left × 100',
    pitfall:
        'A 50% rise on ₹50 adds only ₹25, so you’d be at ₹75, still short of '
        '₹100.',
  ),
  Guide(
    'absolute_return',
    'Can two equal gains give different returns?',
    'You and a friend each made ₹50 over the same month. You put in '
        '₹500 and your friend put in ₹1,000.',
    'Absolute return is the percentage change over the full holding period. '
        'For one purchase and sale with no other payments, divide the gain or '
        'loss by the starting amount and multiply by 100.',
    'Compare percentages over the same period and use each person’s own '
        'starting amount.',
    'annualised',
    number: 27,
    activityTitle: 'Compare the same rupee gain',
    simple: 'Earning ₹50 means more if you started with less.',
    deeper:
        'A percentage on its own hides how much money was involved, unless '
        'you know the starting amount. A rupee figure on its own hides the '
        'size of the change compared with the start. Look at both, over the '
        'same period of time, and treat costs the same way each time.',
    study: Study.compare(
      'One month, two starting amounts',
      [('You', '₹50 ÷ ₹500\n10%'), ('Your friend', '₹50 ÷ ₹1,000\n5%')],
      'The same ₹50 represents twice the return on half the starting amount.',
      lead: true,
    ),
    prediction: 'How small a starting amount would make ₹50 a 50% return?',
    activity:
        'Keep the gain at ₹50 and change the starting amount. With ₹100 it’s '
        'a 50% return, with ₹500 it’s 10%, and with ₹1,000 it’s 5%. The rupee '
        'gain stays exactly the same.',
    example:
        '₹50 earned on ₹500 is 10% (50 ÷ 500). The same ₹50 earned on ₹1,000 '
        'is 5% (50 ÷ 1,000).',
    formula: 'Gain ÷ starting amount × 100',
    pitfall:
        'A 30% return over three years describes all three years together. It '
        'says nothing about the return in any one year.',
  ),
  Guide(
    'position_size',
    'How many shares fit a ₹100 risk budget?',
    'You plan to buy at ₹100 and sell if the price falls to ₹95. Each '
        'share would use ₹5 of your loss budget.',
    'Position size is the number of shares you hold. Divide the loss '
        'budget by the planned loss per share, round down to whole shares '
        'and check that you can pay for them.',
    'Your share count has to fit both your loss budget and the cash '
        'available for the purchase.',
    'gap_stop',
    number: 28,
    activityTitle: 'Change the distance to the stop',
    simple: 'Twice the shares means twice the loss for the same fall in price.',
    deeper:
        'A budget of ₹50 with ₹8 of planned loss per share gives 6.25 shares. '
        'With whole shares, six fit at ₹48. Seven would risk ₹56. The money '
        'needed to buy even six shares can be a separate constraint.',
    study: Study.sequence(
      'Two limits on the purchase',
      [
        ('Set a budget', 'In this example, 1% of ₹10,000 is ₹100.'),
        ('Check the loss', '₹100 ÷ ₹5 allows 20 shares.'),
        ('Check the cash', '20 shares at ₹100 cost ₹2,000.'),
      ],
      'There’s enough cash for 20 shares, and one more would take the '
          'planned loss to ₹105.',
    ),
    prediction:
        'Move the stop to ₹90. How many shares fit the same ₹100 budget?',
    activity:
        'With ₹10,000, a hypothetical 1% budget is ₹100. At ₹100 entry and '
        '₹95 stop loss, 20 shares cost ₹2,000. A ₹110 sale would earn ₹200 before '
        'charges. A ₹90 stop loss instead leaves room for ten shares.\n\n'
        'If the budget can’t cover one share’s planned loss, zero fit. If '
        'cash runs out first, it limits the count. Any unused budget is the '
        'amount left after multiplying the share count by the planned loss '
        'each.',
    example:
        'You enter at ₹100 and set a stop loss at ₹95, so you plan to lose ₹5 per '
        'share. Your loss budget is ₹100. Divide ₹100 by ₹5 and you get 20 '
        'shares, before costs.',
    formula:
        'Risk limit in whole shares = loss budget ÷ planned loss per '
        'share, rounded down',
    pitfall:
        'If the price gaps past your stop loss, your real loss can be bigger than '
        'your budget.',
  ),
  Guide(
    'cost_drag',
    'Where did my gain go?',
    'You bought ten shares at ₹100 each. You expected ₹102 on the sale '
        'but got ₹100.40. Did you keep any of that gain?',
    'Your gross result uses the prices you actually paid and received. '
        'Subtract charges to find your net result. The gap between the '
        'expected and actual sale price is called slippage.',
    'Use actual trade prices and deduct charges once. A small gross gain '
        'can become a net loss.',
    'personal_results',
    number: 29,
    activityTitle: 'Subtract the costs',
    simple: 'What you keep is what you made, minus what you spent.',
    deeper:
        'Slippage is the difference between the expected price and your fill. '
        'Check the fill and charges on the broker’s contract note. If your '
        'calculation already uses the actual fill, subtracting slippage again '
        'would count the same difference twice.',
    study: Study.ledger(
      'The sale at ₹100.40',
      [
        ('Gain per share', '₹100.40 − ₹100'),
        ('Gross gain', '₹0.40 × 10 = ₹4'),
        ('Example charges', '−₹9'),
        ('Net result', '−₹5'),
      ],
      'The lower sale price already accounts for ₹16 of slippage across '
          'ten shares.',
      lead: true,
    ),
    prediction:
        'Start with the expected ₹20 gain and ₹9 in charges. How much '
        'slippage would leave you exactly even?',
    activity:
        'Start with the expected ₹20. Subtract ₹5 brokerage, ₹2 securities '
        'transaction tax (STT), ₹1 goods and services tax (GST) and ₹1 stamp '
        'duty. That leaves ₹11. A worse sale price costs another ₹16 across '
        'the ten shares. You finish ₹5 down.\n\n'
        'Set slippage to ₹11 to break even. '
        'Change the expected sale price or any cost. If total reductions '
        'equal the expected gain, you break even. If they exceed it, the '
        'difference is your loss.',
    example:
        'Ten shares bought at ₹100 sell at ₹100.40 instead of the expected '
        '₹102. The gross gain is ₹0.40 × 10 = ₹4. Subtract ₹9 in example '
        'charges and the net result is a ₹5 loss.',
    pitfall:
        'The charges here are made up. Check your broker’s contract '
        'note for the actual prices and fees.',
  ),
  Guide(
    'small_sample',
    'What can a short winning streak hide?',
    'Four flips of a fair coin, four heads. Has the chance of another '
        'head changed?',
    'The first four flips are a small sample. They show what happened '
        'so far. Each new flip is independent, so the chance of heads is '
        'still 50%.',
    'Check how many observations are behind a percentage. A short streak '
        'can give a misleading impression.',
    'expectancy',
    number: 30,
    activityTitle: 'Compare short and long runs',
    simple: 'With only a few tries, a rare result can look normal.',
    deeper:
        'In this simple model, earlier flips don’t change the next one. '
        'After a streak, it feels as if the opposite result is "due", but '
        'each new flip has the same chances as before.',
    study: Study.timeline(
      'One possible game',
      [
        ('After 4 flips', '4 heads out of 4. You’re ₹4 ahead.'),
        (
          'After 100 flips',
          '50 heads and 50 tails in total. You’re back '
              'where you started.',
        ),
      ],
      'The share of heads changed from 100% to 50% even though the coin '
          'stayed the same.',
      intro: 'Gain ₹1 for heads and lose ₹1 for tails.',
      lead: true,
    ),
    prediction:
        'How much does the share of heads change when you expand '
        'each batch from 10 flips to 100?',
    activity:
        'Start at ₹100. Add ₹1 for heads and subtract ₹1 for tails. Compare '
        'the first ten results with the full hundred in each batch. Look at '
        'the share of heads, the longest run of either side and the first '
        'batch’s running balance. New batches can look quite different with '
        'the same odds.',
    example:
        'A game pays ₹1 for heads and costs ₹1 for tails. Four heads in the '
        'first four tosses give you ₹4 and a 100% win rate. If 50 of the first '
        '100 tosses are heads in total, your win rate is now 50% and the net '
        'result is ₹0.',
    pitfall:
        'A fair coin has fixed odds and every flip is independent. Real '
        'markets are different, because conditions can change.',
  ),
  Guide(
    'expectancy',
    'What does an average result leave out?',
    'A trade can gain ₹20 or lose ₹10. How could its expected result '
        'be a gain of ₹2?',
    'Expectancy is the average per trade implied by a model. Weight each '
        'outcome by its chance and add the results. To find the observed '
        'average instead, divide the actual total by the number of trades.',
    'An average leaves out the order of the wins and losses. The next '
        'trade can turn out very differently.',
    'losing_streak',
    number: 31,
    activityTitle: 'Reorder wins and losses',
    simple:
        'Spread the total gain or loss equally across all your tries, and '
        'that’s the average.',
    deeper:
        'An average over many trades can’t tell you in what order the '
        'results came. Even with exactly the same chances, you can get very '
        'different runs. And real conditions may change between one trade and '
        'the next.',
    study: Study.ledger('Weight each outcome', [
      ('Win · 40%', '0.4 × ₹20 = ₹8'),
      ('Loss · 60%', '0.6 × −₹10 = −₹6'),
      ('Expectancy', '₹8 − ₹6 = ₹2'),
    ], 'No single trade in this model earns exactly ₹2, even before costs.'),
    prediction:
        'Can you change the longest losing streak without changing the total?',
    activity:
        'Same ten trades. A and B each have four ₹20 wins and six ₹10 losses. '
        'Both finish ₹20 ahead. In A all six losses come together. In B the '
        'longest losing run is two. Compare the running totals as each result '
        'arrives.\n\n'
        'Two random sets of 100. Try a 40% chance of winning ₹20 and a 60% '
        'chance of losing ₹10. The expected result is ₹2 per trade, or ₹200 '
        'across 100 before charges. Change the odds or amounts and compare '
        'fresh sets. The actual win counts and longest losing runs can '
        'differ.',
    example:
        'Suppose each trade has a 40% chance of gaining ₹20 and a 60% chance '
        'of losing ₹10. The gain contributes ₹8 on average and the loss takes '
        'away ₹6. That gives an expectancy of ₹2 before costs, even though no '
        'trade in this model earns exactly ₹2.',
    formula:
        'Expectancy = chance of a win × average gain − chance of a loss × '
        'average loss\n0.4 × ₹20 − 0.6 × ₹10 = ₹2',
    pitfall:
        'A positive expectancy still allows a losing run. A short sample '
        'can even end in a loss overall.',
  ),
  Guide(
    'compounding',
    'Why don’t a 20% rise and a 20% fall cancel?',
    'You invest ₹100. After a good month and a bad one, how much is left?',
    'Compounding applies each change to the latest balance. After a rise, '
        'the same percentage fall takes away more rupees than you gained.',
    'Apply each percentage to the balance left by the previous change.',
    'annualised',
    number: 32,
    activityTitle: 'Compare two growth paths',
    simple:
        'You earn or lose money on whatever amount you have at that moment.',
    deeper:
        'If ₹100 rises to ₹150 and then falls to ₹120, the drop from the peak '
        'is ₹30. Divide by the peak of ₹150 to get a 20% drawdown. You can be '
        'ahead overall while still being below your best balance.',
    study: Study.timeline(
      'A new starting point each month',
      [
        ('Month 1', 'Gain 20% of ₹100. Add ₹20 to reach ₹120.'),
        ('Month 2', 'Lose 20% of ₹120. Subtract ₹24 to reach ₹96.'),
      ],
      'The second change costs ₹4 more than the first change earned.',
      lead: true,
    ),
    prediction:
        'After the drop in period 4, will the dashed line regain its '
        'earlier high by period 8?',
    activity:
        'Start both paths at ₹100. Let one grow steadily and give the '
        'other a drop instead of a gain in period four. Compare the balance '
        'just before and after the drop. A 20% drop requires a 25% gain to '
        'regain the old peak.\n\n'
        'Change the drop and the growth rate. Check each period against the '
        'highest balance reached by then. Later gains build on the new, '
        'smaller amount until the balance recovers.',
    example:
        '₹100 grows 20% to ₹120. Losing 20% of ₹120 takes away ₹24, which '
        'leaves you with ₹96, below where you started.',
    pitfall:
        'A fall from an earlier peak is called a drawdown. If you only '
        'measure from your starting amount, you can miss that drop.',
  ),
  Guide(
    'annualised',
    'What does annualised return mean?',
    '₹1,000 grew to ₹1,210 in two years. Is the yearly rate simply half '
        'of that 21% gain?',
    'With no deposits or withdrawals, the annualised return is the steady '
        'yearly rate that would take you from the starting balance to the '
        'final one. Each year’s gains stay invested.',
    'A 10% annualised return compounds to 21% over two years because the '
        'first year’s gain also earns a return.',
    'compounding',
    number: 33,
    activityTitle: 'Track two years of growth',
    scene: (
      "You start with ₹1,000. It grows 10% each year, and you leave the first year’s gain invested.",
      'Move ahead two years',
    ),
    simple:
        'Picture the same rate every year, leading to the same final amount.',
    deeper:
        'If you simply divide a multi-year gain by the number of years, you '
        'miss the effect of compounding. Also check for deposits and '
        'withdrawals. A change in your account balance can include new money '
        'you put in, not only investment gains.',
    study: Study.timeline('Where the extra ₹10 comes from', [
      ('Year 1', '10% of ₹1,000 adds ₹100. You finish with ₹1,100.'),
      ('Year 2', '10% of ₹1,100 adds ₹110. You finish with ₹1,210.'),
    ], 'Year 2 earns ₹10 more because the first ₹100 gain also grows at 10%.'),
    prediction: 'Which year adds more rupees, and by how much?',
    activity:
        'Year two starts with ₹100 more than year one did. That extra ₹100 '
        'earns another ₹10 of its own.',
    example:
        'Start with ₹1,000 and finish two years later at ₹1,210 with no '
        'deposits or withdrawals. Try 10% a year. ₹1,000 grows to ₹1,100, then '
        '₹1,210. The annualised return is 10% even though the total gain is '
        '21%.',
    pitfall:
        'The real years may have included losses along the way, even if the '
        'yearly rate looks smooth.',
  ),
  Guide(
    'diversification',
    'What if all my shares fall together?',
    'Five companies you own all depend on the same big customer. What '
        'happens if that customer cancels its orders?',
    'Diversification spreads money across different sources of risk. A '
        'problem at one company can affect just one holding. A shared risk '
        'can hurt several at once.',
    'Look for a single event that could hurt several holdings, even '
        'when the company names differ.',
    'correlation',
    number: 34,
    activityTitle: 'Compare one holding with five',
    simple: 'Five companies can all depend on one thing.',
    deeper:
        'Putting equal amounts in each company describes how you started. '
        'Each one can still end up with a different gain or loss. And five '
        'companies in the same industry may all react to the same shock.',
    study: Study.scale(
      'Loss across five holdings',
      [('One falls 10%', '₹10 lost'), ('All five fall 10%', '₹50 lost')],
      'One loss takes 2% off the portfolio, while five together take 10%.',
      intro: 'You put ₹100 into each company, ₹500 in total.',
      values: [10, 50],
    ),
    prediction:
        'Try two equal holdings. How much of the ₹500 do you lose when '
        'just one falls 10%?',
    activity:
        'Divide ₹500 equally among one to five holdings. With just one, a 10% '
        'fall costs ₹50. With five, a fall in one costs ₹10. Now let them all '
        'fall together. With two holdings, each starts at ₹250 and loses '
        '₹25 if it falls 10%. When all fall, the loss is ₹50 however you split the '
        '₹500.',
    example:
        'With ₹100 in each of five companies, a 10% fall in one costs ₹10. '
        'That is ₹10 ÷ ₹500 × 100 = 2% of the portfolio. If all five fall 10%, '
        'the loss rises to ₹50, or 10% of the portfolio.',
    pitfall:
        'Even companies that seem unrelated can fall together in a broad '
        'market drop.',
  ),
  Guide(
    'correlation',
    'How closely do my shares move together?',
    'Two shares both average 0% a day this week. Do their best days line up?',
    'Pair the daily returns by date. With positive correlation, higher '
        'returns on one share tend to go with higher returns on the other. '
        'With negative correlation, they tend to go with lower returns.',
    'Compare returns on matching dates. Both the size and the direction '
        'of each move matter.',
    'diversification',
    number: 35,
    activityTitle: 'Compare daily returns',
    simple:
        'Compare each day’s percentage changes for both shares. Do the larger '
        'gains tend to arrive together?',
    deeper:
        'A link you measured during calm months can change during a crisis. '
        'Correlation describes only the period you measured. It can’t '
        'promise how two holdings will behave when conditions change.',
    study: Study.evidence(
      'Look for the opposite move',
      [
        ('Day 1', 'A gains 4%. C loses 2%.'),
        ('Day 2', 'A loses 2%. C gains 1%.'),
        ('Day 3', 'A gains 2%. C loses 1%.'),
        ('Day 4', 'A loses 4%. C gains 2%.'),
      ],
      'When A has its best day, C has its worst. C moves half as far '
          'in the opposite direction each day. This is negative correlation.',
      intro: 'Each percentage is a change from the previous close.',
    ),
    prediction: 'Which share rises and falls with A over these four days?',
    activity:
        'Start with A’s best and worst days. B has its best and worst days '
        'on those dates too. C has them in reverse.\n\n'
        'D moves with A twice and against it twice. For these particular '
        'returns the linear correlation is zero. The sizes of the changes '
        'matter as well as their signs.',
    example:
        'Two shares start at ₹100. Over four days A returns +4%, −2%, +2% '
        'and −4%. C returns −2%, +1%, −1% and +2% on the same dates. Both '
        'average 0% a day, yet C rises on the days A falls. That illustrates '
        'negative correlation in this short sample.',
    pitfall:
        'A few days can illustrate a pattern. Even a relationship seen '
        'over many months can change.',
  ),
  Guide(
    'tax_basics',
    'Why can two gains be taxed differently?',
    'Your records show two gains of ₹30, one from selling a share and '
        'one from a futures trade.',
    'In India, selling shares held as an investment can give rise to a '
        'capital gain. A futures trade carried out as part of a business can '
        'fall under business income. The facts of each transaction matter.',
    'Identify the type of income and the relevant tax year before '
        'looking up a rate.',
    'holding_styles',
    number: 36,
    activityTitle: 'Compare two sources of income',
    simple: 'How you made the money matters as much as how much you made.',
    deeper:
        'Short-term and long-term capital gains are often called STCG and '
        'LTCG. Eligible exchange-traded F&O trading, when it’s carried on as '
        'a business, generally falls under non-speculative business income. '
        'The exact legal conditions and the tax year both matter.',
    study: Study.evidence(
      'Two records to examine',
      [
        (
          'Share bought for ₹100 and sold for ₹130',
          'Check why you held '
              'it and the purchase and sale dates.',
        ),
        (
          '₹30 on a business futures trade',
          'Check the contract and '
              'exchange records to see whether the trade qualifies.',
        ),
      ],
      'The dates help establish the holding period for an investment '
          'share, which matters for short-term or long-term capital gains.',
    ),
    prediction: 'Which income category could apply to each transaction?',
    activity:
        'Investment share. Keep the purchase and sale dates. The holding '
        'period and applicable rules help classify the capital gain.\n\n'
        'Business futures trade. Check whether the contract and exchange '
        'transaction qualify. Business income can involve different '
        'record-keeping and filing requirements.',
    example:
        'You buy an investment share for ₹100 and sell it for ₹130. For this '
        '₹30 gain, keep the two dates to work out the holding period. For a '
        '₹30 gain on a business futures trade, the contract and exchange '
        'records help establish which rules apply.',
    pitfall:
        'The tax year, your own situation and the type of transaction all '
        'matter. Check the official guidance for that year, or ask a '
        'qualified tax professional.',
    checkedOn: '2026-12-16',
    sources: [_shareSales, _taxAct, _taxYear],
  ),
];
