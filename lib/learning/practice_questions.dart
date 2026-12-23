import 'lesson_models.dart';

// Stable order within a lesson keeps each card’s review schedule attached to
// the same idea. Add new cards at the end of that lesson’s list.
const practiceQuestions = <String, List<LessonQuestion>>{
  'shares': [
    LessonQuestion(
      'A company has 200 equal shares. You own 4. What percentage do you own?',
      ['0.2%', '20%', '2%'],
      2,
      'Four shares out of 200 give you 4 ÷ 200 = 0.02. Multiply by 100 to '
      'express your stake as 2%.',
    ),
    LessonQuestion(
      'You buy a share that another investor already owns, and you pay ₹80 '
      'for it. Who receives that ₹80 (before any fees)?',
      ['The company', 'The seller', 'The exchange'],
      1,
      'The existing owner transfers the share to you. The company would '
      'receive the proceeds if it issued the share directly to you.',
    ),
    LessonQuestion(
      'You own 5 of 100 equal shares. The company issues 400 more to other '
      'people. What percentage do you own now?',
      ['1%', '5%', '25%'],
      0,
      'The total rises to 500 shares. You still own 5, so your stake falls '
      'from 5% to 5 ÷ 500 = 1%.',
    ),
  ],
  'exchange': [
    LessonQuestion(
      'Buyers are offering up to ₹99, and sellers want at least ₹101. What '
      'trades between them right now?',
      ['Nothing', 'A trade at the ₹100 midpoint', 'A trade at the ₹99 bid'],
      0,
      'The highest bid is ₹2 below the lowest ask. Neither order allows a '
      'trade at ₹100.',
    ),
    LessonQuestion(
      'Who brings matching buy and sell orders together?',
      ['The company that issued the shares', 'The exchange', 'The depository'],
      1,
      'Your broker sends the order to the exchange for matching. A depository '
      'keeps records of share ownership.',
    ),
    LessonQuestion(
      'The best offer on the screen vanishes, but no trade happened. How can '
      'that be?',
      [
        'A buyer accepted the offer',
        'The seller cancelled the order',
        'The exchange filled part of the order',
      ],
      1,
      'A seller can cancel an unmatched order. A full or partial fill would '
      'have produced a trade.',
    ),
  ],
  'liquidity': [
    LessonQuestion(
      'The best bid is ₹98 and the best ask is ₹101. What is the spread?',
      ['₹1.50', '₹3', '₹99.50'],
      1,
      'Subtract the highest bid from the lowest ask. The gap is ₹101 − ₹98 = '
      '₹3.',
    ),
    LessonQuestion(
      '10 shares are available at ₹100, and the next 10 at ₹102. If you buy '
      'all 20, what’s your average price per share?',
      ['₹101', '₹100', '₹102'],
      0,
      'The first 10 shares cost ₹1,000 and the next 10 cost ₹1,020, so you '
      'pay ₹2,020 in total. Divide that by 20 shares and you get ₹101 each.',
    ),
    LessonQuestion(
      'Two shares both have a ₹1 spread. If you wanted to buy a large '
      'quantity at the current ask, which one would be easier?',
      [
        'The one with fewer shares for sale at that price',
        'The one with more shares for sale at that price',
        'Both would be equally easy',
      ],
      1,
      'The spread measures the price gap. To fill a large order at the ask, '
      'you also need enough shares available at that price.',
    ),
  ],
  'volume': [
    LessonQuestion(
      'One buyer gets 20 shares from one seller. How much volume does that '
      'trade add?',
      ['40 shares', '1 share', '20 shares'],
      2,
      'Each share changes hands once, so volume goes up by 20. Counting the '
      'buyer’s side and the seller’s side separately would wrongly double '
      'it to 40.',
    ),
    LessonQuestion(
      'On one day, 800 shares trade between ₹99 and ₹101. On another day, 200 '
      'shares trade between ₹94 and ₹106. Which day is busier by volume?',
      ['The second', 'The first', 'Both are equally busy'],
      1,
      'Volume is simply how many shares traded, and 800 is more than 200. The '
      'second day had a wider price range, but a wide range doesn’t mean '
      'more trading.',
    ),
    LessonQuestion(
      'Which set of daily returns shows the most variation?',
      ['+4%, −4%, +3%', '+1%, +1%, +1%', '−1%, 0%, +1%'],
      0,
      'These returns span 8 percentage points, from −4% to +4%. The other two '
      'sets stay closer to their averages.',
    ),
  ],
  'demat': [
    LessonQuestion(
      'You want to place an order to buy a share. Which account do you use to '
      'send it?',
      ['Demat account', 'Trading account', 'Savings account on its own'],
      1,
      'You give your broker instructions through your trading account. The '
      'demat account is where the shares are kept afterwards.',
    ),
    LessonQuestion(
      'Your broker shows your order as "open". What does that tell you for '
      'sure?',
      [
        'At least part of it is still waiting for a match',
        'You already own the full quantity',
        'The shares have already been delivered to you',
      ],
      0,
      'Placing an order, getting it filled and receiving the shares are three '
      'separate steps. "Open" only tells you the order hasn’t been '
      'completely matched yet.',
    ),
    LessonQuestion(
      'A purchase of 10 shares has settled. Where do those 10 extra shares '
      'show up?',
      [
        'In your list of open orders',
        'In your bank balance',
        'In your demat holdings',
      ],
      2,
      'After settlement, your demat account records ownership of those '
      'shares. Your trading account records the order.',
    ),
  ],
  'match_roles': [
    LessonQuestion(
      'Who normally sends your order to an exchange?',
      [
        'A stock broker',
        'A research analyst publishing a report',
        'The company whose shares you’re buying',
      ],
      0,
      'The broker handles your trading instructions and passes them on to the '
      'exchange.',
    ),
    LessonQuestion(
      'Who gives investment advice that’s tailored to a client’s finances '
      'and goals?',
      [
        'A research analyst writing a public report',
        'An exchange that matches orders',
        'An investment adviser',
      ],
      2,
      'Personal advice takes the client’s own situation into account. A '
      'public report is written for everyone.',
    ),
    LessonQuestion(
      'Who manages investments under a portfolio management agreement?',
      [
        'A portfolio manager',
        'A depository that records the shares',
        'A broker who only carries out orders',
      ],
      0,
      'A portfolio manager looks after the investments, and exactly what '
      'they’re responsible for depends on the agreement with the client.',
    ),
  ],
  'order_types': [
    LessonQuestion(
      'You’re willing to pay at most ₹40 per share. Which order sets that '
      'upper limit?',
      [
        'A market buy placed after you see ₹40',
        'A buy limit at ₹40',
        'A buy stop-market with a ₹40 trigger',
      ],
      1,
      'The limit is the most you agree to pay. If the lowest ask stays above '
      '₹40, the order can remain unfilled.',
    ),
    LessonQuestion(
      'An SL-M (stop loss market) order reaches its trigger price. What '
      'usually happens next?',
      [
        'It turns into a limit order at the trigger price',
        'It fills at the last price before the trigger',
        'It turns into a market order',
      ],
      2,
      'Reaching the trigger releases a market order, which buys or sells at '
      'the next available price. That price can be different from the trigger '
      'price.',
    ),
    LessonQuestion(
      'A GTT (good-till-triggered order) fires off a buy limit order at ₹100. '
      'The lowest seller is asking ₹102. What happens now?',
      [
        'It buys at ₹102',
        'It buys at the ₹101 midpoint',
        'It can wait for a seller at ₹100 or lower',
      ],
      2,
      'The trigger only sends your order out. Your ₹100 limit still caps what '
      'you’re willing to pay, so it won’t buy at ₹102 and may have to wait.',
    ),
  ],
  'trading_day': [
    LessonQuestion(
      'In an example like "T+1", what does the T stand for?',
      [
        'The day the order was first placed',
        'The trade date',
        'The day the shares arrive',
      ],
      1,
      'The settlement clock starts on the day a trade actually happens. An '
      'order that never gets filled doesn’t start any settlement at all.',
    ),
    LessonQuestion(
      'A market-wide circuit breaker is triggered. What can it do?',
      [
        'Cancel all earlier trades',
        'Halt trading across the market',
        'Set the final settlement price',
      ],
      1,
      'The length of a market-wide halt can depend on the size of the index '
      'move and when it happens. Earlier trades still stand.',
    ),
    LessonQuestion(
      'You buy shares for delivery. What changes hands when the purchase '
      'settles?',
      [
        'The money and the shares',
        'Only the order instructions',
        'Only the contract note',
      ],
      0,
      'A match sets the terms of the trade. Settlement completes the transfer '
      'of money and shares.',
    ),
  ],
  'long_short': [
    LessonQuestion(
      'You buy one share at ₹100, and it now trades at ₹107. How has its '
      'value changed?',
      [
        'It has fallen by ₹7',
        'It stays at ₹100 until you sell',
        'It has risen by ₹7',
      ],
      2,
      '₹107 − ₹100 = ₹7. The change is in the value of the holding. The cash '
      'result depends on your sale price and costs.',
    ),
    LessonQuestion(
      'You sell short at ₹100 and later buy back at ₹92. What’s the result '
      'before costs?',
      ['A ₹8 loss', 'A ₹8 gain', 'A ₹92 gain'],
      1,
      'Selling short brings in ₹100. Buying back the share costs ₹92, leaving '
      '₹8 before costs.',
    ),
    LessonQuestion(
      'You sell short at ₹100 and the price climbs to ₹120. Why is your '
      'position down ₹20 per share?',
      [
        'A higher price reduces the amount you originally sold for',
        'Buying back now would cost ₹20 more',
        'The buyer now owes you ₹20 less',
      ],
      1,
      'Closing the short would cost ₹120 against ₹100 received. The extra ₹20 '
      'is the loss before costs.',
    ),
  ],
  'holding_styles': [
    LessonQuestion(
      'You buy shares at 10 am. By when would you have to sell them for this '
      'to count as an intraday trade?',
      [
        'At the next morning’s open',
        'Any time before the trade settles',
        'Before the same trading session ends',
      ],
      2,
      'An intraday trade starts and finishes within one trading session. If '
      'you hold overnight, you’ve moved into a new session.',
    ),
    LessonQuestion(
      'What does "delivery" tell you about a purchase?',
      [
        'You must hold it for at least a year',
        'You can sell only during the closing auction',
        'The shares are transferred to you when the trade settles',
      ],
      2,
      'Delivery describes how you receive the shares. You could hold them for '
      'very different lengths of time.',
    ),
    LessonQuestion(
      'You hold a share overnight. What risk can show up before the next '
      'trade?',
      [
        'Yesterday’s closing price has to trade first',
        'News can cause a gap at the open',
        'The first price has to stay inside yesterday’s range',
      ],
      1,
      'News may change what buyers and sellers will accept while the market '
      'is closed. The next trade can happen well away from the previous '
      'close.',
    ),
  ],
  'candlesticks': [
    LessonQuestion(
      'A candle opens at ₹100, reaches a high of ₹110 and closes at ₹104. '
      'Which two prices mark the ends of its body?',
      ['₹100 and ₹110', '₹100 and ₹104', '₹104 and ₹110'],
      1,
      'The thick body of a candle connects the opening price and the closing '
      'price. The ₹110 high is shown by the thin wick above it.',
    ),
    LessonQuestion(
      'A candle’s body ends at ₹105 and its upper wick reaches ₹109. What '
      'was the highest price in that period?',
      ['₹105', '₹109', '₹107'],
      1,
      'The tip of the upper wick shows the highest price traded in that '
      'period. The body only shows where it opened and closed.',
    ),
    LessonQuestion(
      'Two candles have exactly the same open, high, low and close. What '
      'could still be different between them?',
      [
        'How tall the body is, on the same scale',
        'Which of the high or the low happened first',
        'The distance between the high and the low',
      ],
      1,
      'An open of ₹100 and a close of ₹102 can fit a rise followed by a dip, '
      'or a dip followed by a rise. The candle leaves out that sequence.',
    ),
  ],
  'support_trend': [
    LessonQuestion(
      'A share has bounced back up near ₹90 twice. What does "support near '
      '₹90" mean?',
      [
        'Falls have turned around there before',
        'A buy order is waiting there for good',
        '₹90 is the lowest price the exchange allows',
      ],
      0,
      'A support area describes what the price has done in the past. It '
      'isn’t a promise, and a later fall can break straight through it.',
    ),
    LessonQuestion(
      'A share closes at ₹100, ₹104, ₹102 and ₹108 on four days. What can the '
      'overall trend show?',
      [
        'A decline, because one close fell',
        'A rise, even with a dip along the way',
        'No trend unless every day goes up',
      ],
      1,
      'The closes make an overall gain of ₹8. The dip from ₹104 to ₹102 is '
      'part of that upward move.',
    ),
    LessonQuestion(
      'One chart of a share shows a rise, and another chart of the same share '
      'shows a fall. How could both be correct?',
      [
        'They cover different time periods',
        'One chart’s price axis starts higher, which flips the trend',
        'One chart uses rupees and the other uses paise',
      ],
      0,
      'A recent rise can sit inside a longer fall, so charts covering '
      'different periods can tell different stories. Changing the scale on '
      'its own can’t turn a rise into a fall.',
    ),
  ],
  'news_gaps': [
    LessonQuestion(
      'A company announces its results overnight. Where could that first show '
      'up in trading?',
      [
        'In a corrected closing price from the day before',
        'In a different opening price',
        'Only in the next day’s closing price',
      ],
      1,
      'Buyers and sellers may revise their orders before the next session. '
      'The previous closing price stays on record.',
    ),
    LessonQuestion(
      'A share closes at ₹100 and its first trade the next morning is at ₹94. '
      'What does that gap tell you?',
      [
        'Every price in between traded',
        'A sell order at ₹97 must have been filled',
        'The next trade happened ₹6 lower',
      ],
      2,
      'The price can jump straight over levels where no trade ever happened. '
      'All the gap tells you is that the new trade was ₹6 below the old close.',
    ),
    LessonQuestion(
      'A headline says a company’s profit doubled. Which source shows '
      'exactly what the company reported?',
      [
        'Its original results filing',
        'The next day’s opening price',
        'A summary of analysts’ estimates',
      ],
      0,
      'The original filing gives the reporting period, figures and comparison '
      'behind the headline.',
    ),
  ],
  'indices': [
    LessonQuestion(
      'What kind of thing is the Nifty 50?',
      ['An index fund', 'An index', 'An exchange'],
      1,
      'The Nifty 50 tracks a basket of shares. An index fund can follow that '
      'basket, and an exchange matches trades.',
    ),
    LessonQuestion(
      'A basket is 75% share A and 25% share B. A rises 4% while B falls 4%. '
      'What happens to the basket overall?',
      ['It’s unchanged', 'It’s up 2%', 'It’s down 2%'],
      1,
      'A’s rise adds 3 percentage points (75% of 4%), and B’s fall takes '
      'away 1 point (25% of 4%). That leaves a net rise of 2%.',
    ),
    LessonQuestion(
      'A share falls on a day when its index goes up. What could explain that?',
      [
        'A member’s price always has to match its index',
        'That share must have left the index',
        'Other members rose enough to outweigh it',
      ],
      2,
      'An index blends the moves of many shares according to their weights. '
      'So one share can fall while the others gain more than enough to lift '
      'the whole index.',
    ),
  ],
  'market_cap': [
    LessonQuestion(
      'A company has 1,000 shares in total, each priced at ₹20. What’s its '
      'market cap?',
      ['₹20,000', '₹2,000', '₹20'],
      0,
      'Market cap is price per share times shares outstanding. Here, ₹20 × '
      '1,000 = ₹20,000.',
    ),
    LessonQuestion(
      'Which company has the bigger market cap?',
      ['2,000 shares at ₹60', '1,000 shares at ₹100', 'They are equal'],
      0,
      'Compare both totals. 2,000 × ₹60 = ₹1,20,000, while 1,000 × ₹100 = '
      '₹1,00,000. The lower-priced share has the larger market cap.',
    ),
    LessonQuestion(
      'A split doubles the number of shares and halves the price. What '
      'happens to market cap, before any other changes?',
      ['It doubles', 'It stays the same', 'It halves'],
      1,
      'Twice as many shares at half the price gives the same total, so market '
      'cap doesn’t change.',
    ),
  ],
  'sectors': [
    LessonQuestion(
      'What puts two companies in the same sector?',
      [
        'They run a similar kind of business',
        'They have similar market caps',
        'They’re both part of the same share index',
      ],
      0,
      'A sector is a group of companies doing similar work. Two banks can '
      'serve different customers and still belong to the same sector.',
    ),
    LessonQuestion(
      'You own shares in five banks. Which change could affect all five '
      'directly?',
      [
        'A new rule about loans for every bank',
        'A big loan default at one bank',
        'A rights issue by one bank',
      ],
      0,
      'A new rule applies to the whole banking sector, so every bank feels '
      'it. A big loan loss or a new share issue starts at one particular bank.',
    ),
    LessonQuestion(
      'Two banks are in the same sector. Can one earn more and owe less than '
      'the other?',
      [
        'Yes, they can have different debts and profits',
        'Only if one of them changes sector',
        'Only if both have the same share price',
      ],
      0,
      'Sector describes the type of business. Each bank has its own income, '
      'costs and outstanding debts.',
    ),
  ],
  'index_investing': [
    LessonQuestion(
      'What is an index fund trying to do?',
      [
        'Keep its unit price from changing',
        'Beat every company in the index',
        'Follow a chosen index',
      ],
      2,
      'The index is the benchmark, and the fund tries to track it as closely '
      'as it can. It isn’t trying to beat the companies in it, and its price '
      'still moves.',
    ),
    LessonQuestion(
      'A SIP invests ₹500 at ₹25 per unit, then another ₹500 at ₹20 per unit. '
      'How many units do you have in total, before costs?',
      ['40', '50', '45'],
      2,
      'The same ₹500 buys 20 units at ₹25 and 25 units at ₹20, so you end up '
      'with 20 + 25 = 45 units. The cheaper price buys you more units.',
    ),
    LessonQuestion(
      'Why might a fund’s return end up a little lower than the index it '
      'follows?',
      [
        'Fund costs and small tracking differences',
        'The payment schedule fixes the return',
        'An index fund holds only the biggest company in the index',
      ],
      0,
      'Expenses reduce the return left for investors. Small differences in '
      'holdings or trade timing can also affect tracking.',
    ),
  ],
  'corporate_actions': [
    LessonQuestion(
      'One ₹100 share is split into two equal shares. What’s the adjusted '
      'price per share, before the market moves?',
      ['₹100', '₹200', '₹50'],
      2,
      'The same ₹100 of value is now shared between two shares, so each is '
      'worth ₹50.',
    ),
    LessonQuestion(
      'You own 10 out of a company’s 100 shares. After a split, you own 20 '
      'out of 200. What fraction of the company do you own?',
      ['20%', '5%', '10%'],
      2,
      'Both counts double, so the fraction stays constant. 20 ÷ 200 equals 10 '
      '÷ 100.',
    ),
    LessonQuestion(
      'An old chart shows the price dropping by half on a split date. What '
      'should you check first?',
      [
        'How many orders there were that day',
        'The company’s dividend yield on its own',
        'Whether the chart has been adjusted for the split',
      ],
      2,
      'A chart that hasn’t been adjusted puts the old price per share and '
      'the new price per share side by side, so it can look like a crash when '
      'it isn’t.',
    ),
  ],
  'bonus_issue': [
    LessonQuestion(
      'You qualify for one bonus share for every two you hold, and you own '
      '12. How many extra shares do you get?',
      ['6', '12', '18'],
      0,
      'Twelve shares make six pairs. Each pair brings one extra share, giving '
      'you 6 new shares and 18 in total.',
    ),
    LessonQuestion(
      'A one-for-one bonus doubles everyone’s share count. What happens to '
      'the percentage of the company you own?',
      ['It doubles', 'It halves', 'It stays the same'],
      2,
      'Both your share count and the company’s total double. The fraction you '
      'own stays the same.',
    ),
    LessonQuestion(
      'Why might 10 shares at ₹100 become 20 shares at an adjusted ₹50 after '
      'a bonus issue?',
      [
        'The company paid ₹50 in cash per share',
        'The company’s market value must have halved',
        'The same value is now spread over more shares',
      ],
      2,
      'Both holdings total ₹1,000. The adjusted price divides that value '
      'across 20 shares instead of 10.',
    ),
  ],
  'dividend': [
    LessonQuestion(
      'You qualify for a dividend of ₹3 per share, and you hold 10 shares. '
      'How much cash do you get before tax?',
      ['₹30', '₹13', '₹3'],
      0,
      'Each eligible share pays ₹3. Ten such payments give 10 × ₹3 = ₹30.',
    ),
    LessonQuestion(
      'Which of these corporate actions pays cash to eligible owners?',
      ['A one-for-one bonus', 'A cash dividend', 'A two-for-one split'],
      1,
      'A split or a bonus only changes how many shares you hold. A cash '
      'dividend is the one that actually pays you money.',
    ),
    LessonQuestion(
      'A ₹100 share drops to ₹97, and you receive a ₹3 dividend. What’s your '
      'combined value before taxes and costs?',
      ['₹103', '₹97', '₹100'],
      2,
      'Count both parts of your holding. The share is worth ₹97 and you have '
      '₹3 in cash, adding up to ₹100.',
    ),
  ],
  'levels': [
    LessonQuestion(
      'You enter at ₹100, with a stop loss at ₹90 and a target of ₹120. Which '
      'price is the starting point for both comparisons?',
      ['₹90', '₹100', '₹120'],
      1,
      'Compare each level with the entry price. The planned loss is ₹100 − '
      '₹90 = ₹10, and the possible gain is ₹120 − ₹100 = ₹20.',
    ),
    LessonQuestion(
      'You keep your ₹100 entry price but move your stop loss from ₹90 down to '
      '₹85. What’s the new planned loss per share?',
      ['₹5', '₹10', '₹15'],
      2,
      '₹100 − ₹85 = ₹15. Moving the stop loss lower added ₹5 to the original ₹10 '
      'of risk.',
    ),
    LessonQuestion(
      'What does a target of ₹120 tell you?',
      [
        'A seller has already agreed to that price',
        'Where the plan aims to get out if things go well',
        'The most likely price for next week',
      ],
      1,
      'A target names a possible exit price. The market may never reach it, '
      'and a trade there still requires a match.',
    ),
  ],
  'gap_stop': [
    LessonQuestion(
      'A sell stop-market order triggers at the open after the price gaps '
      'down past ₹90. The best buyer is offering ₹84. Where could one share '
      'fill?',
      ['₹84', 'Exactly ₹90', 'Halfway, at ₹87'],
      0,
      'After the trigger, a market sell order can match the best available '
      'bid. Here the bid is ₹84, even though the trigger was ₹90.',
    ),
    LessonQuestion(
      'A sell stop-limit order triggers, with a limit of ₹89. Buyers are '
      'offering ₹85 at most. What can happen?',
      [
        'The sale waits',
        'The sale fills at ₹85',
        'The trigger turns it into a market order',
      ],
      0,
      'A ₹89 sell limit rules out matching at ₹85. The order can remain '
      'unfilled unless a buyer bids at least ₹89 while it is active.',
    ),
    LessonQuestion(
      'You bought at ₹100, planned a stop loss at ₹90, and ended up selling at '
      '₹84. How much did you lose, before fees?',
      ['₹10', '₹6', '₹16'],
      2,
      'You actually sold ₹16 below your entry price (₹100 − ₹84). The gap '
      'added ₹6 on top of the ₹10 loss you’d planned for.',
    ),
  ],
  'price_path': [
    LessonQuestion(
      'Your stop loss is ₹90 and your target is ₹120. The price path '
      'stays between ₹94 and ₹115. Which level does it touch?',
      ['Neither', 'The stop loss', 'The target'],
      0,
      'The lowest point, ₹94, stays above the stop. The highest point, ₹115, '
      'stays below the target.',
    ),
    LessonQuestion(
      'In this example, the trade closes at the first level the price '
      'reaches. The price touches ₹90, and later bounces back to ₹120. Which '
      'price closes it?',
      ['₹120', '₹90', '₹105'],
      1,
      'The first level touched closes the example, and that was ₹90. The '
      'bounce to ₹120 happens after it’s already over.',
    ),
    LessonQuestion(
      'In a made-up price path, the price touches ₹120. What can you conclude '
      'about a real order at that price?',
      [
        'It was filled in full',
        'It was filled before any other seller’s order',
        'You still need the record of what actually filled',
      ],
      2,
      'A touch in a model says nothing about the quantity that traded for '
      'you. Your broker’s trade record shows any shares that actually filled.',
    ),
  ],
  'potential_return': [
    LessonQuestion(
      'A recommendation shows a "15% potential return". What does that number '
      'measure?',
      [
        'The percentage move from the entry price to the target',
        'The chance of reaching that price',
        'The gain you can expect after charges',
      ],
      0,
      'The potential return compares the target with the entry price before '
      'costs. It gives no probability of reaching the target.',
    ),
    LessonQuestion(
      'The entry price is ₹80 and the target is ₹100. What’s the '
      'potential return?',
      ['20%', '25%', '80%'],
      1,
      'The possible gain is ₹100 − ₹80 = ₹20. Divide by the entry price, so '
      '₹20 ÷ ₹80 = 25%.',
    ),
    LessonQuestion(
      'A recommendation says ₹100 to ₹110, but you actually buy at ₹105 and '
      'sell at ₹110. What did you gain per share, before costs?',
      ['₹10', '₹15', '₹5'],
      2,
      'Use the two prices you actually received. ₹110 − ₹105 = ₹5, even '
      'though the published gap is ₹10.',
    ),
  ],
  'risk_win_rate': [
    LessonQuestion(
      'Each win earns ₹20 and each loss costs ₹10. What win rate lets you '
      'break even, before costs?',
      ['About 33%', 'About 67%', '50%'],
      0,
      'One ₹20 win cancels out two ₹10 losses, so you only need one win in '
      'every three trades, which is about 33%.',
    ),
    LessonQuestion(
      'A strategy exactly breaks even before fees. If the wins and losses '
      'stay the same size, what happens to the win rate you need once fees '
      'are counted?',
      ['It falls', 'It stays the same', 'It rises'],
      2,
      'Fees make each win smaller and each loss bigger, so you have to win '
      'more often just to break even.',
    ),
    LessonQuestion(
      'You planned for ₹20 wins and ₹10 losses. Your actual average win was '
      '₹12 and average loss ₹8. How large was the average win per ₹1 of '
      'average loss?',
      ['₹2', '₹0.67', '₹1.50'],
      2,
      'The actual ratio uses the average amounts, ₹12 ÷ ₹8 = 1.5. The total '
      'result would also depend on how often each occurred.',
    ),
  ],
  'loss_recovery': [
    LessonQuestion(
      'You lose half of your ₹100. What gain on the money you have left gets '
      'you back to ₹100?',
      ['50%', '25%', '100%'],
      2,
      'You have ₹50 left and need ₹50 more, which means doubling it. That’s '
      'a 100% gain. A 50% gain would only take you to ₹75.',
    ),
    LessonQuestion(
      '₹100 falls by 10%, then rises by 10%. Where do you end up?',
      ['₹100', '₹101', '₹99'],
      2,
      'After the fall you have ₹90. The 10% rise is 10% of ₹90, which is only '
      '₹9, so you end at ₹99. The rise is measured on a smaller amount.',
    ),
    LessonQuestion(
      'Your balance falls from ₹100 to ₹25. What gain would bring it back to '
      '₹100?',
      ['300%', '75%', '400%'],
      0,
      'Recovering ₹75 on a base of ₹25 requires a gain of ₹75 ÷ ₹25 = 300%. '
      'The final ₹100 includes the ₹25 you still had.',
    ),
  ],
  'absolute_return': [
    LessonQuestion(
      '₹200 grows to ₹230. What’s the return over the whole period?',
      ['15%', '30%', '13%'],
      0,
      'The gain is ₹30. Divide it by the ₹200 you started with and you get '
      '15%.',
    ),
    LessonQuestion(
      'Two investments each gain ₹10. Which one has the bigger percentage '
      'gain?',
      [
        'The one that started at ₹50',
        'The one that started at ₹100',
        'Both gain the same percentage',
      ],
      0,
      '₹10 is 20% of ₹50 but only 10% of ₹100. The same rupee gain is a '
      'bigger percentage on a smaller starting amount.',
    ),
    LessonQuestion(
      'A holding gains 30% over three years. What does its absolute return '
      'tell you?',
      [
        'It gained 30% in total across the three years',
        'It gained 30% every year',
        'It gained exactly 10% in each year',
      ],
      0,
      'Absolute return is just the total change from start to end. It says '
      'nothing about what happened along the way.',
    ),
  ],
  'position_size': [
    LessonQuestion(
      'A ₹100 risk budget allows 20 shares when the stop loss is ₹5 away. If the '
      'distance doubles, how many shares fit now?',
      ['20 shares', '40 shares', '10 shares'],
      2,
      'The new planned loss per share is ₹10. The same ₹100 risk budget now '
      'covers ₹100 ÷ ₹10 = 10 shares.',
    ),
    LessonQuestion(
      'Your risk budget is ₹50 and your planned loss is ₹8 per share. How '
      'many whole shares fit that risk budget?',
      ['6', '7', '8'],
      0,
      'Six shares risk a planned ₹48. A seventh takes that to ₹56, over the '
      '₹50 limit.',
    ),
    LessonQuestion(
      'You set a stop loss ₹5 below your entry price. What could push your actual '
      'loss beyond ₹5 per share, before fees?',
      [
        'Buying a smaller quantity on its own',
        'A fill exactly at the stop loss',
        'A downward gap past the stop loss',
      ],
      2,
      'A gap can leave no buyers at the stop price. Selling below it '
      'increases the loss on each share.',
    ),
  ],
  'cost_drag': [
    LessonQuestion(
      'A trade gains ₹40 before costs, and charges add up to ₹12. What’s the '
      'net result?',
      ['A ₹28 gain', 'A ₹52 gain', 'A ₹40 gain'],
      0,
      'Subtract the charges once from the gross gain. ₹40 − ₹12 = ₹28.',
    ),
    LessonQuestion(
      'You expected to pay ₹100, but your order filled at ₹102. What’s the '
      'slippage per share?',
      ['₹2 better', '₹2 worse', '₹0 if brokerage is free'],
      1,
      'You paid ₹2 more than you expected, so that’s ₹2 worse. This price '
      'difference is separate from fees, so free brokerage doesn’t remove it.',
    ),
    LessonQuestion(
      'Where can you check the actual fees on your trade?',
      [
        'The entry price on the recommendation',
        'The exchange’s last traded price',
        'Your broker’s contract note and statement',
      ],
      2,
      'Your own records tie the charges to the orders that actually traded. A '
      'recommendation or a market price can’t tell you what you paid.',
    ),
  ],
  'small_sample': [
    LessonQuestion(
      'A fair coin lands heads three times in a row. What has that shown?',
      [
        'The coin now favours heads',
        'A streak like that can happen by chance',
        'The next toss has to even things out with tails',
      ],
      1,
      'Three independent tosses have eight equally likely outcomes. One is '
      'three heads, so even a fair coin has a one-in-eight chance of this run.',
    ),
    LessonQuestion(
      'After three heads, what’s the chance of tails on the next toss of a '
      'fair coin?',
      ['75%', '50%', '25%'],
      1,
      'Independent tosses have the same chance each time. The preceding heads '
      'leave the chance of tails at one in two.',
    ),
    LessonQuestion(
      'You win two trades out of two, which gives a 100% observed win rate. '
      'What does that show?',
      [
        'The next trade must follow the same pattern',
        'Both trades in this sample won',
        'The true win rate is exactly 100%',
      ],
      1,
      'The figure only describes the two trades you’ve seen so far. It '
      'can’t tell you what the next trade will do or what your long-run win '
      'rate is.',
    ),
  ],
  'expectancy': [
    LessonQuestion(
      'Half of your trades gain ₹20 and half lose ₹10. What’s the average '
      'result per trade, before costs?',
      ['A ₹10 gain', 'A ₹5 gain', 'A ₹15 gain'],
      1,
      'One winning trade and one losing trade together make ₹10 (₹20 − ₹10). '
      'Split that over the two trades and the average is ₹5 each.',
    ),
    LessonQuestion(
      'A model has a positive average result. How can it still show four '
      'losses in a row?',
      [
        'A positive average rules out losing streaks',
        'Every loss has to be followed by a win',
        'The average doesn’t say what order the results come in',
      ],
      2,
      'The average blends the sizes and frequencies of many outcomes '
      'together. It doesn’t promise that they’ll arrive in a neat order.',
    ),
    LessonQuestion(
      'What changes when you run the same random model twice?',
      [
        'The order and number of wins can be different',
        'The chance of winning rises after losses',
        'The size of each win has to double',
      ],
      0,
      'Each run draws fresh random outcomes, even when every setting stays '
      'the same. The chances and the win sizes don’t change.',
    ),
  ],
  'compounding': [
    LessonQuestion(
      '₹100 rises 10%, and then rises 10% again. Where do you end up?',
      ['₹120', '₹122', '₹121'],
      2,
      'After the first rise you have ₹110. The second 10% is measured on '
      '₹110, so it adds ₹11, not ₹10. That gives ₹121.',
    ),
    LessonQuestion(
      'Your balance goes ₹100, then ₹150, then ₹120. What’s the drawdown at '
      'the end?',
      ['30%', '0%', '20%'],
      2,
      'The fall is ₹30 from a peak of ₹150. Dividing by the peak gives ₹30 ÷ '
      '₹150 = 20%, even though you are above ₹100.',
    ),
    LessonQuestion(
      'Which path has the deeper drawdown?',
      [
        '₹100 → ₹110 → ₹120',
        '₹100 → ₹80 → ₹120',
        'Both end at ₹120, so they’re equal',
      ],
      1,
      'The drop from ₹100 to ₹80 is a 20% drawdown. The other path goes up at '
      'every step, so it never falls. Ending at the same value doesn’t mean '
      'the ride was the same.',
    ),
  ],
  'annualised': [
    LessonQuestion(
      'What steady yearly rate turns ₹100 into ₹121 over two years?',
      ['10.5%', '10%', '21%'],
      1,
      'At 10% a year, ₹100 grows to ₹110 in year one and ₹121 in year two. '
      'The 10.5% option comes from simply halving the 21% total, which '
      'ignores growth on growth.',
    ),
    LessonQuestion(
      'An investment returned 8% annualised over five years. Could it have '
      'lost money in year two?',
      [
        'Yes, gains in the other years could have made up for it',
        'No, every year must have gained exactly 8%',
        'No, 8% is the smallest gain of any of the five years',
      ],
      0,
      'An annualised rate only connects the start to the finish. It doesn’t '
      'tell you what happened in between.',
    ),
    LessonQuestion(
      'In investment A, ₹100 becomes ₹120 in one year. In investment B, it '
      'takes two years. Which has the higher annualised return?',
      ['B', 'A', 'Both are equal'],
      1,
      'Both made the same total gain, but A did it in less time, so its '
      'yearly rate is higher.',
    ),
  ],
  'diversification': [
    LessonQuestion(
      'Five holdings start at ₹100 each. One falls 10% and the other four '
      'stay flat. What’s the loss on the whole portfolio?',
      ['10%', '5%', '2%'],
      2,
      'The loss is ₹10 out of a total of ₹500, which is 2%. The 10% fall only '
      'hit one-fifth of your money.',
    ),
    LessonQuestion(
      'All five equal holdings fall 10%. What happens to the total?',
      ['It falls 10%', 'It falls 2%', 'It falls 50%'],
      0,
      'Each holding retains 90% of its value. The combined portfolio '
      'therefore retains 90% too.',
    ),
    LessonQuestion(
      'What can spreading your money across unrelated companies reduce?',
      [
        'The impact of a setback at one company',
        'Every loss in a market-wide fall',
        'The fee for each trade, by itself',
      ],
      0,
      'If a problem hits only one company, it only affects that company’s '
      'share of your total. Spreading out can’t protect you from a fall that '
      'hits the whole market.',
    ),
  ],
  'correlation': [
    LessonQuestion(
      'Over many weeks, two shares tend to have above-average returns '
      'together and below-average returns together. What does this suggest?',
      [
        'Negative correlation',
        'Zero correlation, by definition',
        'Positive correlation',
      ],
      2,
      'On the same dates, both returns tend to be high together and low '
      'together. That pattern suggests a positive relationship.',
    ),
    LessonQuestion(
      'Two holdings usually move in opposite directions. What does that mean '
      'for tomorrow?',
      [
        'They could still both fall',
        'One must rise if the other falls',
        'Their gains and losses must cancel out exactly',
      ],
      0,
      'Historical correlation describes a pattern across many observations. '
      'It cannot rule out both holdings falling on any particular day.',
    ),
    LessonQuestion(
      'Two shares have a similar average return. What else do you need to '
      'judge how closely they move together?',
      [
        'Just their current prices',
        'Just the prices they started at',
        'Their changes on matching dates',
      ],
      2,
      'Similar averages can hide very different patterns. Compare both '
      'returns over each matching period.',
    ),
  ],
  'tax_basics': [
    LessonQuestion(
      'Which dates help you tell a short-term gain from a long-term gain on '
      'investment shares?',
      [
        'Dividend payment dates',
        'Purchase and sale dates',
        'The company’s reporting dates',
      ],
      1,
      'The time between when you bought and when you sold is the holding '
      'period. How that period is used depends on the rules for that type of '
      'asset and tax year.',
    ),
    LessonQuestion(
      'Why keep your derivatives records separate from your investment share '
      'sales?',
      [
        'Every gain on an exchange is taxed the same way',
        'Your broker’s net balance decides the tax category',
        'The rules can put them in different income categories',
      ],
      2,
      'How you earned the money matters for tax. The category depends on the '
      'kind of transaction and the rules that apply to it, so they aren’t '
      'all treated alike.',
    ),
    LessonQuestion(
      'An article quotes a tax rate. What should you check before using it?',
      [
        'Only the amount of profit',
        'The type of asset, the tax year and the current official rules',
        'Only the trading platform you used',
      ],
      1,
      'A rate that applied in another year, or to a different kind of '
      'transaction, may not apply to you.',
    ),
  ],
  'recommendation_card': [
    LessonQuestion(
      'Which part of a recommendation explains why the analyst published it?',
      ['The rationale', 'The price levels', 'The duration'],
      0,
      'The rationale identifies the assumptions you can check. The price '
      'levels and duration describe the plan.',
    ),
    LessonQuestion(
      'What does the symbol on a recommendation tell you?',
      [
        'The order that’s been placed for you',
        'Which listed security it’s about',
        'The analyst’s registration',
      ],
      1,
      'A symbol is a short code that an exchange uses to name a particular '
      'security. It isn’t an order and it isn’t an analyst ID.',
    ),
    LessonQuestion(
      'A recommendation says “Published 3 June”. Why compare that date with '
      'the company’s latest results?',
      [
        'The results may have come out after the research',
        'It shows when your purchase settled',
        'It gives the exact day the target expires',
      ],
      0,
      'The date helps you spot newer information. Results released after '
      'publication could change the original assumptions.',
    ),
  ],
  'rationale': [
    LessonQuestion(
      'An analyst expects a company’s profit to rise because its rent will '
      'fall. What would most directly weaken that reason?',
      [
        'Sales stay at the level the analyst assumed',
        'A new lease raises the rent',
        'The share price goes up for one day',
      ],
      1,
      'The whole argument depends on lower rent. A new lease that raises rent '
      'breaks that assumption. Steady sales and a one-day price rise don’t '
      'touch it.',
    ),
    LessonQuestion(
      'Which reason is easier to check?',
      [
        'The business looks stronger',
        'The filing shows sales rose from ₹100 to ₹120',
        'The market seems optimistic',
      ],
      1,
      'You can verify the amounts and the dates in the filing. An impression '
      'such as “looks stronger” has no stated measure to check.',
    ),
    LessonQuestion(
      'A forecast assumes costs will stay flat. Why compare the report’s '
      'date with the latest results?',
      [
        'The report is required to use the latest figures',
        'The newest estimate always matches actual profit',
        'Costs may have risen since, which could weaken the forecast',
      ],
      2,
      'A report written before costs went up could still be using the old '
      'figures. Checking its date against the latest results shows you '
      'whether that happened.',
    ),
  ],
  'disclosures': [
    LessonQuestion(
      'An analyst owns shares in a company they write about. Why might the '
      'report mention that?',
      [
        'It shows how well the share fits your needs',
        'The analyst has a financial interest',
        'It confirms the forecast against actual results',
      ],
      1,
      'Owning shares creates a possible conflict of interest. The forecast '
      'still needs evidence to support it.',
    ),
    LessonQuestion(
      'A company has paid a research analyst for other services. What follows '
      'from that on its own?',
      [
        'There’s a relationship worth keeping in mind',
        'Every estimate must be wrong',
        'The company approved every figure',
      ],
      0,
      'A business tie can influence someone’s judgement, but it doesn’t '
      'make their work wrong. So check the evidence behind the numbers '
      'yourself.',
    ),
    LessonQuestion(
      'After reading a disclosure, where would you look for the basis of a '
      'sales estimate?',
      [
        'Only the registration number',
        'Only the list of the analyst’s other clients',
        'The assumptions and the original filings',
      ],
      2,
      'The disclosure gives you context about the analyst, but the forecast '
      'itself still needs evidence behind it. That evidence is in the '
      'assumptions and the company’s filings.',
    ),
  ],
  'research_limits': [
    LessonQuestion(
      'A report projects a profit of ₹30 next year. What kind of number is '
      'that?',
      [
        'A confirmed profit that’s already been booked',
        'An estimate based on assumptions',
        'A minimum payment to shareholders',
      ],
      1,
      'The profit projection depends on future sales and costs. Either can '
      'turn out differently from the assumptions.',
    ),
    LessonQuestion(
      'Besides a general report, what would you need to know to judge whether '
      'it suits your situation?',
      [
        'Just the time the report was published',
        'Just the highest price shown on its chart',
        'Your own goals and how much loss you can handle',
      ],
      2,
      'A general report may never consider your time horizon, financial '
      'commitments or ability to absorb a loss.',
    ),
    LessonQuestion(
      'A company’s sales forecast turns out to be right. What could still '
      'leave its profit below the forecast?',
      [
        'Higher costs',
        'A lower cost per item, with everything else the same',
        'The forecast having been published early',
      ],
      0,
      'The same sales leave less profit when expenses exceed the forecast. '
      'For example, ₹10 of extra costs reduces profit by ₹10, all else equal.',
    ),
  ],
  'weekly_report_card': [
    LessonQuestion(
      'Why should a weekly report show a stop loss outcome as well as a gain?',
      [
        'Both kinds of outcome belong in the record',
        'A stop loss cancels out a losing result',
        'Only a gain counts as a closed recommendation',
      ],
      0,
      'Omitting stopped-out recommendations would make the record look better '
      'by leaving out losses.',
    ),
    LessonQuestion(
      'A report shows a gain of ₹10 on an entry price of ₹200. What’s the '
      'percentage return before costs?',
      ['5%', '10%', '4.76%'],
      0,
      '₹10 is one twentieth of the ₹200 entry price, which is 5%. The 4.76% '
      'option comes from dividing by ₹210 instead of the starting price.',
    ),
    LessonQuestion(
      'What does "duration" measure in the report?',
      [
        'The time between the reported start date and end date',
        'The time until your broker settles a trade',
        'How long the stock might take to rise again',
      ],
      0,
      'Use the two dates in that row to measure how long the recommendation '
      'stayed open. Settlement follows a separate timetable.',
    ),
  ],
  'personal_results': [
    LessonQuestion(
      'A report uses prices of ₹100 and ₹110. You actually paid ₹102 and '
      'received ₹108. What’s your gain per share before costs?',
      ['₹10', '₹8', '₹6'],
      2,
      'Use your own prices. ₹108 − ₹102 = ₹6, while the report uses a '
      'different pair of prices.',
    ),
    LessonQuestion(
      'You gain ₹5 per share on 20 shares and pay ₹12 in total costs. How '
      'much is left?',
      ['₹88', '₹100', '₹76'],
      0,
      'The gross gain is ₹5 × 20 = ₹100. Subtract the total costs once to get '
      '₹100 − ₹12 = ₹88.',
    ),
    LessonQuestion(
      'Two people read the same recommendation but trade at different times. '
      'Why might their returns differ?',
      [
        'The prices available to them changed',
        'The published entry price applies to both of them',
        'Buying equal quantities forces equal returns',
      ],
      0,
      'Each order can match at a different price and carry different costs. '
      'The published entry price is a reference, not a price both people are '
      'guaranteed to get.',
    ),
  ],
  'exit_updates': [
    LessonQuestion(
      'An analyst posts an exit update. What does the update itself change?',
      [
        'The published research',
        'Your broker’s open orders',
        'Your demat holdings',
      ],
      0,
      'An exit update closes the published recommendation. It sends no '
      'instruction to your broker to sell your shares.',
    ),
    LessonQuestion(
      'Where can you confirm whether your own sale actually filled?',
      [
        'An exit update',
        'Your broker’s trade record',
        'The reported exit price',
      ],
      1,
      'The broker records each matched sale, including its price and '
      'quantity. A research update only records the analyst’s decision.',
    ),
    LessonQuestion(
      'Which details tell you which of two updates came later?',
      [
        'The change in the exit price',
        'The percentage gain',
        'The publication dates and times',
      ],
      2,
      'Use the publication timestamps to put the updates in order. Prices can '
      'move in either direction between updates.',
    ),
  ],
  'fundamentals': [
    LessonQuestion(
      'You compare a bakery’s sales, expenses and debts over three years. '
      'What approach is this?',
      [
        'Technical analysis',
        'A comparison of daily trading volume',
        'Fundamental analysis',
      ],
      2,
      'You’re studying how the business earns and spends money, which is '
      'what fundamental analysis is about. Technical analysis looks at price '
      'charts instead.',
    ),
    LessonQuestion(
      'Which source is especially useful in technical analysis?',
      [
        'The notes on long-term loans',
        'A chart of share prices and volumes',
        'An inventory list',
      ],
      1,
      'Technical analysis looks for patterns in past market activity, and a '
      'price and volume chart shows exactly that. Loan notes and inventory '
      'lists describe the business itself.',
    ),
    LessonQuestion(
      'A company’s sales grew, but its share price fell. How can both be '
      'true?',
      [
        'The price chart must show sales growth',
        'Sales growth fixes where the share price goes next',
        'The business figures and what the market expects can change in '
        'different ways',
      ],
      2,
      'A price can already include hopes of higher growth than the company '
      'actually delivered. So good results can still come with a falling '
      'price.',
    ),
  ],
  'revenue': [
    LessonQuestion(
      'A bakery sells 10 cakes at ₹50 each. What’s its revenue before '
      'expenses?',
      ['₹50', '₹5', '₹500'],
      2,
      'Multiply the quantity sold by the price per cake. Revenue is 10 × ₹50 '
      '= ₹500.',
    ),
    LessonQuestion(
      'Sales are ₹500 and expenses, including tax, are ₹420. What’s the net '
      'profit?',
      ['₹500', '₹420', '₹80'],
      2,
      'Net profit is what remains after expenses and tax. ₹500 − ₹420 = ₹80.',
    ),
    LessonQuestion(
      'Sales go up by ₹100, but costs go up by ₹120. If nothing else changes, '
      'what happens to profit?',
      ['It goes up by ₹20', 'It goes up by ₹100', 'It goes down by ₹20'],
      2,
      'The extra costs are ₹20 more than the extra sales, so profit drops by '
      '₹20.',
    ),
  ],
  'results': [
    LessonQuestion(
      'Your shop always sells more in December. Which quarter gives the '
      'fairest comparison for this year’s October to December?',
      [
        'This July to September',
        'This January to March',
        'Last year’s October to December',
      ],
      2,
      'Both quarters include the December peak. Using the same months reduces '
      'the effect of normal seasonal changes.',
    ),
    LessonQuestion(
      'A report says profit rose 50%, from ₹2 to ₹3. How many rupees did it '
      'go up by?',
      ['₹1', '₹1.50', '₹2'],
      0,
      '₹3 − ₹2 = ₹1. The big-sounding 50% comes from starting with a very '
      'small ₹2.',
    ),
    LessonQuestion(
      'A business reports a one-time gain from selling land. What’s worth '
      'asking about for next year?',
      [
        'Whether the land gain will repeat by itself',
        'Whether every cash inflow is a sale',
        'How much profit came from its regular sales',
      ],
      2,
      'A one-off sale can lift this year’s profit without raising the income '
      'the business normally earns. Regular sales show you what’s more '
      'likely to continue.',
    ),
  ],
  'balance_sheet': [
    LessonQuestion(
      'You open a bakery’s balance sheet. What can it tell you about the '
      'bakery on the date shown?',
      [
        'How much it sold during the year',
        'How much cash came in during the year',
        'What it owned and what it owed on that date',
      ],
      2,
      'A balance sheet is a snapshot of one moment in time. Sales and cash '
      'movements cover a whole period, so they’re found in other statements.',
    ),
    LessonQuestion(
      'A shop has ₹800 of assets and owes ₹350. How much equity does it have '
      'on its books?',
      ['₹1,150', '₹350', '₹450'],
      2,
      'Subtract liabilities from assets. The owners’ equity is ₹800 − ₹350 = '
      '₹450.',
    ),
    LessonQuestion(
      'A shop borrows ₹100 in cash. What changes straight away, before it '
      'spends anything or pays interest?',
      [
        'Assets and liabilities both go up by ₹100',
        'Profit goes up by ₹100',
        'Equity goes up by ₹100',
      ],
      0,
      'The shop gains ₹100 in cash and owes ₹100 more. Those changes cancel '
      'in assets minus liabilities, leaving equity unchanged.',
    ),
  ],
  'cash_flow': [
    LessonQuestion(
      'A customer receives goods and a ₹500 invoice in March, and pays in '
      'April. When does the cash arrive?',
      ['April', 'March', 'Half in each month'],
      0,
      'The business can record the sale in March, but the money only arrives '
      'when the customer pays.',
    ),
    LessonQuestion(
      'A firm receives a ₹1,000 loan. Why can its cash go up without any sale?',
      [
        'Borrowing brings in cash and creates a debt',
        'A loan counts as part of sales',
        'Every deposit is profit',
      ],
      0,
      'The bank balance grows, but the firm has to pay that money back. So '
      'it’s cash coming in, not income earned.',
    ),
    LessonQuestion(
      'Profit is rising, but customers are taking longer to pay. Which figure '
      'helps explain why cash is tight?',
      [
        'Unpaid customer invoices',
        'Cash sales already collected',
        'The company’s market cap',
      ],
      0,
      'A credit sale can add to revenue before payment arrives. Unpaid '
      'invoices show how much cash the business is still waiting to collect.',
    ),
  ],
  'pe': [
    LessonQuestion(
      'A share costs ₹200 and earns ₹10 per share each year. What’s its P/E?',
      ['5', '2', '20'],
      2,
      'Divide the share price by annual earnings per share. ₹200 ÷ ₹10 = 20, '
      'so investors are paying ₹20 per ₹1 of annual earnings.',
    ),
    LessonQuestion(
      'A company earns ₹500 for its ordinary shareholders and has 100 shares '
      'all year. What’s the basic EPS (earnings per share)?',
      ['₹50', '₹0.20', '₹5'],
      2,
      'Basic EPS uses profit available to ordinary shareholders and the '
      'weighted average share count. With 100 shares all year, ₹500 ÷ 100 = '
      '₹5.',
    ),
    LessonQuestion(
      'A company’s earnings per share for the year are zero. What happens to '
      'its usual P/E calculation?',
      [
        'It equals zero',
        'It equals the share price',
        'It has no defined value',
      ],
      2,
      'The formula would mean dividing by zero, which can’t be done. So the '
      'usual positive P/E comparison doesn’t work.',
    ),
  ],
  'roe': [
    LessonQuestion(
      'Profit is ₹15, and the owners’ average equity is ₹100. What’s the '
      'ROE (return on equity)?',
      ['6.7%', '15%', '115%'],
      1,
      'Divide profit by average equity, then express the fraction as a '
      'percentage. ₹15 ÷ ₹100 = 0.15, or 15%.',
    ),
    LessonQuestion(
      'Two firms each earn ₹10. Which has the higher ROE?',
      [
        'The one with ₹100 of average equity',
        'The one with ₹50 of average equity',
        'Both have the same ROE',
      ],
      1,
      'The same ₹10 is 20% of ₹50 but only 10% of ₹100. Less equity behind '
      'the same profit means a higher return on it.',
    ),
    LessonQuestion(
      'Why look at debt alongside a high ROE?',
      [
        'Borrowing can let a small equity base support a bigger business',
        'ROE already includes every repayment date',
        'A higher ROE proves debt is low',
      ],
      0,
      'A smaller equity base can raise ROE even if profit stays flat. The '
      'company may still owe interest and principal on its loans.',
    ),
  ],
  'debt': [
    LessonQuestion(
      'A business owes ₹500 at 10% simple interest for one year. What’s the '
      'interest alone?',
      ['₹50', '₹550', '₹5'],
      0,
      'The interest alone is ₹500 × 10% = ₹50. Repaying the ₹500 principal as '
      'well would take ₹550.',
    ),
    LessonQuestion(
      'What helps a company pay a loan instalment due tomorrow?',
      [
        'A sale on credit that’s due next month',
        'Cash it has available by tomorrow',
        'A higher quoted share price on its own',
      ],
      1,
      'A future payment from a customer may arrive too late for an instalment '
      'due tomorrow. The business needs funds available by the due date.',
    ),
    LessonQuestion(
      'A company repays ₹100 of the loan principal out of its cash. What '
      'changes?',
      [
        'Cash and debt both go down by ₹100',
        'Revenue goes up by ₹100',
        'All ₹100 counts as interest expense',
      ],
      0,
      'Principal is the borrowed amount. Repaying ₹100 uses ₹100 in cash and '
      'reduces the outstanding loan by the same amount.',
    ),
  ],
  'behavior_scenarios': [
    LessonQuestion(
      'Your friends are posting gains, and you want to jump in before you '
      'miss out. What feeling is driving that rush?',
      [
        'Fear of missing out',
        'Not wanting to accept a loss',
        'Pressure to win back money you’ve already spent',
      ],
      0,
      'Seeing other people gain can make waiting feel like a loss in itself, '
      'even before you’ve looked at the risks.',
    ),
    LessonQuestion(
      'Which thought gives too much weight to a sunk cost (money or time '
      'already spent)?',
      [
        '"The new report weakens my reasoning."',
        '"The latest costs change the calculation."',
        '"I spent hours on this, so I have to keep going."',
      ],
      2,
      'Hours already spent cannot be recovered. The latest costs and new '
      'evidence can still affect the decision ahead.',
    ),
    LessonQuestion(
      'Your entry price stays at ₹100. You move your stop loss from ₹95 to ₹90 '
      'because a loss feels painful. What happens to your planned risk per '
      'share?',
      ['It doubles', 'It halves', 'It stays at ₹5'],
      0,
      'The planned loss grows from ₹100 − ₹95 = ₹5 to ₹100 − ₹90 = ₹10 per '
      'share. A fill below the stop could make the actual loss larger.',
    ),
  ],
  'confirmation_bias': [
    LessonQuestion(
      'You only read reports that agree with your view. Which bias is this?',
      ['Recency bias', 'Confirmation bias', 'Outcome bias'],
      1,
      'Choosing only supportive reports filters out evidence that could '
      'challenge your existing view.',
    ),
    LessonQuestion(
      'One good week outweighs a poor year in your memory. What could explain '
      'that?',
      ['Survivorship bias', 'Recency bias', 'Loss aversion'],
      1,
      'Recent events can feel more important simply because they are easier '
      'to recall. Comparing the same measures over the full year helps reveal '
      'the pattern.',
    ),
    LessonQuestion(
      'Which question helps you test a belief that sales will rise?',
      [
        '"What evidence would weaken this forecast?"',
        '"How many people agree with me?"',
        '"Which headline sounds the most confident?"',
      ],
      0,
      'Naming evidence that could change your mind makes the forecast '
      'testable. For example, a cancelled order could weaken projected sales.',
    ),
  ],
  'averaging_down': [
    LessonQuestion(
      'You buy one share at ₹100, and another at ₹80. What’s your average '
      'cost per share?',
      ['₹80', '₹90', '₹180'],
      1,
      'The total cost is ₹100 + ₹80 = ₹180. Spread over two shares, that is '
      '₹180 ÷ 2 = ₹90 each.',
    ),
    LessonQuestion(
      'You now hold two shares instead of one. What does a further ₹10 drop '
      'per share do?',
      [
        'Reduces your total value by ₹10',
        'Leaves your total value unchanged',
        'Reduces your total value by ₹20',
      ],
      2,
      'Each of your two shares loses ₹10 of value, so you lose ₹20 in total. '
      'Holding more shares means each price drop hurts more.',
    ),
    LessonQuestion(
      'The original sales forecast has weakened. What does a lower average '
      'purchase price change, by itself?',
      [
        'The company’s sales forecast',
        'Your cost per share',
        'How strong the original evidence was',
      ],
      1,
      'Buying more changes what you hold and what it cost you. The company’s '
      'results are a separate matter and need their own review.',
    ),
  ],
  'losing_streak': [
    LessonQuestion(
      'You’ve lost three times in a row. In a game where each round is '
      'independent, how does that change your chance of winning the next one?',
      [
        'It rises to even out the losses',
        'It stays the same',
        'It falls because the run may keep going',
      ],
      1,
      'The game treats rounds as independent, so earlier losses have no '
      'effect on the next round. Real market conditions may change.',
    ),
    LessonQuestion(
      'Which comparison could help explain a string of losses?',
      [
        'Only the most recent loss',
        'The prices you planned against the prices you actually got, plus '
        'costs',
        'Only your best earlier gain',
      ],
      1,
      'If your actual prices or costs keep being a little worse than planned, '
      'those small gaps can add up over a run of trades.',
    ),
    LessonQuestion(
      'Three losses cost ₹5, ₹10 and ₹25. What does just counting "three '
      'losses" leave out?',
      [
        'Which side of zero each result was on',
        'The ₹40 total and how different the loss sizes were',
        'How many trades lost money',
      ],
      1,
      'A count of three hides the total and the sizes. The last loss alone '
      '(₹25) cost more than the first two together (₹15).',
    ),
  ],
  'outcome_bias': [
    LessonQuestion(
      'You skip checking the costs, and the trade makes ₹50. What does that '
      'gain prove?',
      [
        'Skipping the cost check improves decisions',
        'Your original estimate was accurate',
        'This one trade ended ahead',
      ],
      2,
      'A gain can occur even when the review missed an important cost. Assess '
      'the decision using what was knowable at the time.',
    ),
    LessonQuestion(
      'Which record helps you judge a decision fairly after a loss?',
      [
        'Only the amount you lost',
        'The news published the next day',
        'What you knew at the time you made it',
      ],
      2,
      'Facts that come out later can make a choice look obvious in hindsight. '
      'It’s fairer to judge it by what you knew back then.',
    ),
    LessonQuestion(
      'Two people follow the same process but get different results. Why '
      'review the process separately from the results?',
      [
        'Chance can affect the outcome',
        'The bigger gain proves better reasoning',
        'Identical reasoning must give identical fills',
      ],
      0,
      'An outcome mixes the person’s decision with events they can’t '
      'control. So a different result doesn’t mean a different quality of '
      'thinking.',
    ),
  ],
  'survivorship': [
    LessonQuestion(
      'A study looks only at funds that are still open today. Which funds '
      'could it be leaving out?',
      [
        'Funds that lost money but stayed open',
        'Funds that closed during the period',
        'Funds whose price changed during the period',
      ],
      1,
      'If a closed fund had big losses, leaving it out can make the whole '
      'group look stronger than it really was. Funds that lost money but '
      'stayed open are still in the study.',
    ),
    LessonQuestion(
      '100 shops opened, and 40 have closed. You study only the ones that are '
      'left. How many shops does your result actually cover?',
      ['60', '100', '40'],
      0,
      'The sample covers 100 − 40 = 60 shops. The missing 40 could change a '
      'conclusion about how the original group performed.',
    ),
    LessonQuestion(
      'What would help you answer how all the original businesses did?',
      [
        'Include the ones that closed, and how they turned out',
        'Pick only the oldest survivors',
        'Average the current winners again',
      ],
      0,
      'Start from the whole group that began, and count the ones that dropped '
      'out too. Looking again at only the survivors repeats the same mistake.',
    ),
  ],
  'myth_fact': [
    LessonQuestion(
      'A sell stop-market order triggers at the open after a gap from ₹92 to '
      '₹84. Could the sale happen below its ₹90 trigger?',
      [
        'No, the stop loss locks in ₹90',
        'Yes, a buyer might only offer less than ₹90',
        'Only if you moved the stop loss down yourself',
      ],
      1,
      'A stop-market order becomes a market order after it triggers. A gap '
      'can leave the best available buyer well below ₹90.',
    ),
    LessonQuestion(
      'A message guarantees you’ll make money trading shares. What makes '
      'that claim suspicious?',
      [
        'A registration number removes all risk',
        'Real market results are always uncertain',
        'A long winning record fixes future returns',
      ],
      1,
      'Even a real past gain can’t lock in what the market does next. Nobody '
      'can honestly guarantee gains.',
    ),
    LessonQuestion(
      'A chart shows four recent wins. What would help you put them in '
      'context?',
      [
        'The average size of those four wins',
        'All the results and costs for the period',
        'The percentage gain on the best trade',
      ],
      1,
      'Picking out only the wins can hide losses, and fees can change the '
      'picture too. You need the complete record to judge it fairly.',
    ),
  ],
  'pretrade_checklist': [
    LessonQuestion(
      'You’ve ticked every row on a checklist. What do the ticks tell you '
      'about your plan?',
      [
        'Every risk has been measured',
        'You’ve gone through each prompt',
        'Your estimate of the gain has been verified',
      ],
      1,
      'The ticks only show what you’ve looked at. Prices and costs can still '
      'turn out differently from what you expected.',
    ),
    LessonQuestion(
      'A possible gain of ₹20 comes with ₹8 in total costs. Why include the '
      'costs in your review?',
      [
        'The possible gain grows to ₹28',
        'Only ₹12 would be left in that example',
        'Costs matter only on losing trades',
      ],
      1,
      'Subtract the full costs to get ₹20 − ₹8 = ₹12. The same costs would '
      'also increase a gross loss.',
    ),
    LessonQuestion(
      'Which note describes something that could weaken a sales forecast?',
      [
        'The report has many readers',
        'The last forecast worked out',
        'The customer cancels its largest order',
      ],
      2,
      'Cancelling the order removes sales the forecast counted on. The number '
      'of readers tells you nothing about that order.',
    ),
  ],
  'trade_journal': [
    LessonQuestion(
      'Which detail helps you understand a past decision, alongside the '
      'result?',
      [
        'The reason, and how you felt at the time',
        'Only the final gain',
        'Only the highest price reached later',
      ],
      0,
      'A short note keeps what you knew and what was influencing you. The '
      'result alone can’t show that.',
    ),
    LessonQuestion(
      'Why compare several journal entries rather than just the latest one?',
      [
        'More notes remove uncertainty',
        'The latest entry cancels earlier losses',
        'Repeated habits are easier to spot',
      ],
      2,
      'One choice can be a one-off, but a group of entries can show a '
      'pattern. More notes help you learn, but they don’t remove uncertainty.',
    ),
    LessonQuestion(
      'Which detail should stay out of a learning journal?',
      [
        'The entry price you assumed',
        'A note about feeling pressure to act',
        'A private account code',
      ],
      2,
      'You can review a decision without writing down a password, PIN or '
      'approval code. Keep those private.',
    ),
  ],
  'futures_options': [
    LessonQuestion(
      'Who has obligations under a futures contract that’s still open at '
      'expiry?',
      ['Both sides', 'Only the seller', 'Only the buyer'],
      0,
      'A futures contract ties both the buyer and the seller to the '
      'contract’s settlement rules.',
    ),
    LessonQuestion(
      'A futures buyer holds a contract covering 20 units, and the futures '
      'price goes up by ₹2. What’s the gain before costs?',
      ['₹2', '₹20', '₹40'],
      2,
      'The ₹2 change applies to each of the 20 units, so the gain is 20 × ₹2 '
      '= ₹40.',
    ),
    LessonQuestion(
      'What tells you whether an open contract settles in cash or by delivery '
      'of the shares?',
      [
        'The most recent price change',
        'The exchange’s contract specifications',
        'The size of the original margin',
      ],
      1,
      'Each product has its own rules that say how obligations are settled. '
      'Prices and margin don’t decide that.',
    ),
  ],
  'mark_to_market': [
    LessonQuestion(
      'A futures settlement price rises from ₹100 to ₹103. How much does a '
      'long position of 10 units gain that day, before fees?',
      ['₹30', '₹3', '₹1,030'],
      0,
      'The settlement price rose ₹3 per unit. Across 10 units, that gives a '
      'daily gain of ₹3 × 10 = ₹30.',
    ),
    LessonQuestion(
      'Yesterday’s settlement price was ₹105, and today’s is ₹102. For an '
      'existing position, which price do you measure today’s move from?',
      [
        '₹105',
        'The original ₹100 entry price',
        'Today’s ₹102 settlement price',
      ],
      0,
      'Earlier changes have already been settled. Today the price falls from '
      '₹105 to ₹102, a ₹3 decline per unit.',
    ),
    LessonQuestion(
      'Why might a futures position have a payment due before expiry?',
      [
        'The contract must already have expired',
        'Margin guarantees there will be no payment',
        'Daily settlement can collect losses while the position is still open',
      ],
      2,
      'The daily change can move money between the two sides before the '
      'contract ends. Margin doesn’t stop that.',
    ),
  ],
  'call_put': [
    LessonQuestion(
      'In a simple share example, what right does the buyer of a call get?',
      [
        'To sell at the strike price',
        'To buy at the strike price',
        'To collect a fixed return',
      ],
      1,
      'At expiry a buyer benefits from the right to buy below the market '
      'price when the share finishes above the strike. The premium still '
      'affects profit.',
    ),
    LessonQuestion(
      'What right does the buyer of a put on a share get?',
      [
        'To buy at the strike price',
        'To sell at the strike price',
        'To sell at the current market price plus the premium',
      ],
      1,
      'At expiry the right to sell above the market price has value when the '
      'share finishes below the strike. The premium still affects profit.',
    ),
    LessonQuestion(
      'Where does the booking-fee comparison for buying an option fall short?',
      [
        'The option seller takes on a matching obligation',
        'Both sides can walk away on the same terms',
        'The buyer gets the fee back at expiry',
      ],
      0,
      'The buyer pays for a right, like a booking fee. But the seller can end '
      'up owing money or delivery under the contract, which a simple booking '
      'fee doesn’t capture.',
    ),
  ],
  'option_label': [
    LessonQuestion(
      'A contract label reads "SEP 100 CE". What does the 100 stand for?',
      [
        'The premium paid',
        'The strike price',
        'The number of units in one lot',
      ],
      1,
      'The strike is the price used to work out the contract’s payoff. The '
      'premium and lot size are shown separately.',
    ),
    LessonQuestion(
      'What does "PE" mean on an option ticket?',
      ['Price-to-earnings ratio', 'A call option', 'A put option'],
      2,
      'In a contract label, PE marks a put. The valuation ratio is written as '
      'P/E in these lessons, so they’re easy to tell apart.',
    ),
    LessonQuestion(
      'Where can you confirm the exact expiry date and lot size for a '
      'contract?',
      [
        'Its current exchange specification',
        'The month abbreviation alone',
        'The share’s price chart',
      ],
      0,
      'A short label leaves out important contract details, and those details '
      'can change. The exchange’s specification has the current ones.',
    ),
  ],
  'moneyness': [
    LessonQuestion(
      'A share is at ₹110. What’s the intrinsic value per unit of a ₹100 '
      'call?',
      ['₹10', '₹0', '₹110'],
      0,
      'A ₹100 strike lets the buyer pay ₹10 less than the ₹110 market price. '
      'The call’s intrinsic value is ₹110 − ₹100 = ₹10.',
    ),
    LessonQuestion(
      'A share is at ₹92. What’s the intrinsic value of a ₹100 put?',
      ['₹0', '−₹8', '₹8'],
      2,
      'The right to sell at ₹100 has an ₹8 advantage over selling at ₹92. For '
      'a put, subtract the share price from the strike and use zero if '
      'negative.',
    ),
    LessonQuestion(
      'The share price and the strike are both ₹100. How much intrinsic value '
      'does a call have?',
      ['₹100', '₹0', 'The whole premium'],
      1,
      'Equal share and strike prices mean the call is at the money. Its '
      'intrinsic value is zero, though there may be time value before expiry.',
    ),
  ],
  'option_payoff': [
    LessonQuestion(
      'A ₹100 call ends with the share at ₹115, and the premium was ₹6. '
      'What’s the buyer’s profit per unit before fees?',
      ['₹15', '₹9', '₹21'],
      1,
      'The payoff is ₹115 − ₹100 = ₹15 per unit. After subtracting the ₹6 '
      'premium, the buyer gains ₹9.',
    ),
    LessonQuestion(
      'A ₹100 call costs ₹5, and the share ends at ₹103. What’s the buyer’s '
      'result per unit before fees?',
      ['A ₹3 gain', 'A ₹2 loss', 'A ₹5 loss'],
      1,
      'The call has ₹103 − ₹100 = ₹3 of value at expiry. That recovers only '
      '₹3 of the ₹5 premium, leaving a ₹2 loss.',
    ),
    LessonQuestion(
      'A ₹100 put costs ₹4. At what share price at expiry do you break even, '
      'before fees?',
      ['₹96', '₹104', '₹100'],
      0,
      'At ₹96, the right to sell for ₹100 is worth ₹4. That exactly covers '
      'the ₹4 premium paid for the put.',
    ),
  ],
  'time_decay': [
    LessonQuestion(
      'An option has reached expiry. Which part of its value can still be '
      'left?',
      [
        'Intrinsic value, if there is any',
        'Time value alone',
        'The original premium',
      ],
      0,
      'There’s no time left for the price to move any further. Only a real '
      'price advantage at expiry can still be worth something.',
    ),
    LessonQuestion(
      'Can an option’s premium go up while time passes?',
      [
        'Yes, a favourable price move can outweigh the decay',
        'No, the full premium has to fall every day',
        'Only if the strike changes',
      ],
      0,
      'Time passing is only one influence. Changes in the underlying price or '
      'in volatility can matter more.',
    ),
    LessonQuestion(
      'To isolate the effect of time, what does a simple time-decay curve '
      'keep steady?',
      [
        'The number of days left',
        'The underlying price and the volatility',
        'The premium itself',
      ],
      1,
      'Keeping all other inputs fixed lets you see how the model’s premium '
      'changes as the time left to expiry shrinks.',
    ),
  ],
  'implied_volatility': [
    LessonQuestion(
      'Compare two quotes for the same call at the same instant. In the same '
      'model, with all other inputs fixed, which quote implies more '
      'volatility?',
      [
        'The lower premium',
        'The higher premium',
        'Both point to the same amount',
      ],
      1,
      'With the other inputs held fixed, the pricing model needs greater '
      'volatility to produce a higher call premium.',
    ),
    LessonQuestion(
      'Implied volatility goes up before a company’s results. What does that '
      'tell you about the direction of the price?',
      [
        'The share must rise',
        'It leaves the direction open',
        'The share must fall',
      ],
      1,
      'Larger swings can be upward or downward. A rise in implied volatility '
      'alone gives no direction.',
    ),
    LessonQuestion(
      'Why can realised volatility be different from implied volatility?',
      [
        'Both are worked out only from past prices',
        'Actual price moves can differ from what the option price suggested',
        'The option premium fixes the daily changes in advance',
      ],
      1,
      'Implied volatility comes from the option premium and a model. Realised '
      'volatility uses returns observed over the period, which may differ '
      'from expectations.',
    ),
  ],
  'leverage_lots': [
    LessonQuestion(
      'A futures lot covers 25 units at ₹100 each. What’s its notional '
      'exposure (the full value it controls)?',
      ['₹2,500', '₹100', '₹25'],
      0,
      'Multiply the price by all 25 units: 25 × ₹100 = ₹2,500.',
    ),
    LessonQuestion(
      '₹200 of margin supports ₹1,000 of exposure. A 10% move against you on '
      'that whole exposure costs how much, before fees?',
      ['₹20', '₹100', '₹200'],
      1,
      'The move applies to the full ₹1,000 exposure, so 10% costs ₹100. That '
      'uses half of the ₹200 margin in this example.',
    ),
    LessonQuestion(
      'Where can you check the current lot size?',
      [
        'The exchange’s specification for that contract',
        'An example from a previous month',
        'The amount you deposited as margin',
      ],
      0,
      'The number of units in a lot can change from one product and contract '
      'date to another, so look at the current specification.',
    ),
  ],
  'contract_settlement': [
    LessonQuestion(
      'What changes hands at expiry in a cash-settled contract?',
      [
        'The full basket of shares',
        'The amount due under its rules',
        'The original margin, as a fixed payoff',
      ],
      1,
      'Cash settlement uses the final value of the contract to work out '
      'what’s owed, and only that money moves. No shares change hands.',
    ),
    LessonQuestion(
      'A share call requires physical delivery when it’s exercised. What '
      'might the buyer need?',
      [
        'Money to pay for the shares',
        'Only the original premium, in every case',
        'The seller’s shares, handed over in advance',
      ],
      0,
      'The premium buys the right. Taking delivery also requires paying the '
      'strike price for each share in the contract.',
    ),
    LessonQuestion(
      'Why should you check the expiry rules for the exact product?',
      [
        'Every option settles in cash',
        'Every future delivers the actual shares',
        'The duties and deadlines can be different',
      ],
      2,
      'A cash settlement may require paying a difference. Physical delivery '
      'can require funds for all the shares or delivery of those shares.',
    ),
  ],
  'sebi_derivatives': [
    LessonQuestion(
      'SEBI reports what percentage of individual traders lost money. Whose '
      'results count towards that percentage?',
      [
        'Every separate trade they made',
        'All the traders covered in that period',
        'All shareholders in India',
      ],
      1,
      'When you give a percentage of people, you count each person in the '
      'study group once. The number of trades can be far bigger than the '
      'number of people.',
    ),
    LessonQuestion(
      'Why check whether a study reports losses after costs?',
      [
        'Costs affect only the losing trades',
        'Charges can turn a small gross gain into a loss',
        'Gross and net results always match',
      ],
      1,
      'A ₹10 gain before costs, with ₹12 of costs, is a ₹2 loss in the end.',
    ),
    LessonQuestion(
      'A group of traders in the past had a high loss rate. What can you say '
      'about one person’s next trade?',
      [
        'That person has exactly the group’s loss rate',
        'The next result has to make up for earlier losses',
        'The study alone can’t tell you the odds for that trade',
      ],
      2,
      'The result describes a particular group in a past period. It isn’t a '
      'prediction for any one person.',
    ),
  ],
  'sebi_behaviour': [
    LessonQuestion(
      'A study follows people who were active in every year of a period. Who '
      'could be missing from it?',
      [
        'Someone who stopped after the first year',
        'Someone who traded every year',
        'Everyone who had a losing year',
      ],
      0,
      'Being active every year is a filter. People who left early fall '
      'outside that group.',
    ),
    LessonQuestion(
      'Which result fits the description "profitable every year"?',
      [
        'A gain in each separate year',
        'A net gain over the whole period, with one losing year',
        'A gain in the final year alone',
      ],
      0,
      'A ₹100 gain in one year and a ₹20 loss in the next leave an ₹80 gain '
      'overall. The second year still fails the “every year” condition.',
    ),
    LessonQuestion(
      'Why compare the groups before comparing two loss percentages?',
      [
        'The bigger number always covers more people',
        'A longer study always has a lower loss rate',
        'The studies may include different people and different dates',
      ],
      2,
      'If the rules for who’s included change, the reported share can change '
      'too, even when nobody’s behaviour has changed.',
    ),
  ],
  'scams': [
    LessonQuestion(
      'A message says, "Join our group today for a guaranteed ₹500 a day from '
      'share trades." What’s the warning sign?',
      [
        'The promise of a fixed daily profit',
        'The daily amount being in rupees',
        'There’s no percentage figure',
      ],
      0,
      'A fixed daily profit promise hides the risk that share prices may '
      'fall. A guaranteed monthly amount would raise the same concern.',
    ),
    LessonQuestion(
      'A forwarded message gives a registration number. What can help you '
      'verify who sent it?',
      [
        'Check only that the number looks familiar',
        'Use the verification link in the same message',
        'Check the name, role and contact details independently',
      ],
      2,
      'A scammer can copy a real registration number. Use the regulator’s '
      'register and contact the firm through details obtained independently.',
    ),
    LessonQuestion(
      'Why is a profit screenshot weak evidence of a track record?',
      [
        'It may hide losses, or it may be edited',
        'One date covers the entire record',
        'A visible logo proves the figures',
      ],
      0,
      'A single image doesn’t show how the example was picked or what else '
      'happened. A logo is easy to copy, so it doesn’t prove anything.',
    ),
  ],
  'verify_registration': [
    LessonQuestion(
      'A number matches a real registration. What else needs to match the '
      'offer?',
      [
        'The legal name, role, status and contact details',
        'Only the format of the registration number',
        'Only the city in the address',
      ],
      0,
      'A copied number can lead to a genuine person who has a different role '
      'or a different phone number from whoever is contacting you.',
    ),
    LessonQuestion(
      'Where can you start an independent registration check?',
      [
        'A link sent by the caller',
        'A forwarded copy of a certificate',
        'SEBI’s official register of intermediaries',
      ],
      2,
      'Open the register yourself. A link from the sender could lead to a '
      'page that they control.',
    ),
    LessonQuestion(
      'What can a current registration tell you?',
      [
        'The recorded identity and registered role',
        'How good each recommendation is',
        'That the person contacting you really owns the number',
      ],
      0,
      'The register describes a regulated role. You still need to check the '
      'contact separately, and judge the research on its own merits.',
    ),
  ],
  'impersonation': [
    LessonQuestion(
      'A message uses a real firm’s logo but a different phone number. How '
      'could you check who really sent it?',
      [
        'Match the logo against an older report',
        'Contact the firm using official details you found yourself',
        'Call the number in the message',
      ],
      1,
      'A copied logo and a new phone number can lead you straight back to the '
      'impersonator. Use contact details you looked up independently.',
    ),
    LessonQuestion(
      'Which is a sign of a possible phishing attempt?',
      [
        'An unexpected link asking you to sign in urgently',
        'An official statement listing an old trade',
        'A report that shows a date and a source',
      ],
      0,
      'A fake sign-in page can look just like a real firm’s and collect your '
      'private information.',
    ),
    LessonQuestion(
      'Your browser shows an encrypted HTTPS connection. What does that alone '
      'tell you about the firm behind the site?',
      [
        'The firm has the right registration',
        'The payment account belongs to that firm',
        'It doesn’t tell you who the firm is',
      ],
      2,
      'HTTPS encrypts the connection to that address. Scammers can also use '
      'HTTPS, so check the web address against an independent official '
      'source.',
    ),
  ],
  'performance_claims': [
    LessonQuestion(
      'A post shows five wins. If those are all the wins for the month, what '
      'other number do you need to work out the win rate?',
      [
        'The total rupees gained',
        'The average size of each win',
        'The total number of trades that month',
      ],
      2,
      'Five wins out of five trades is 100%. Five out of 50 is 10%. The '
      'number of wins is identical, while the total trades differ.',
    ),
    LessonQuestion(
      'A record shows ₹100 of profit before costs and ₹120 of costs. What’s '
      'the net result?',
      ['A ₹100 gain', 'A ₹20 loss', 'A ₹220 gain'],
      1,
      'Net profit is gross profit minus costs. ₹100 − ₹120 = −₹20, a ₹20 '
      'loss.',
    ),
    LessonQuestion(
      'Why compare performance over matching dates?',
      [
        'Equal dates guarantee equal risk',
        'Different periods can include very different market moves',
        'A shorter period is always more reliable',
      ],
      1,
      'Matching the dates makes the comparison fairer, though the risks may '
      'still differ.',
    ),
  ],
  'complaints': [
    LessonQuestion(
      'You have a routine service complaint about your broker. Who would you '
      'normally approach first?',
      [
        'The exchange’s arbitration panel',
        'The broker’s grievance team',
        'The company whose shares you bought',
      ],
      1,
      'Start by raising it with the service provider itself, and keep the '
      'reference number and their replies.',
    ),
    LessonQuestion(
      'What can SCORES help you do?',
      [
        'Change a trade in your demat statement',
        'Open a new broker account',
        'Lodge and follow an eligible, unresolved market complaint',
      ],
      2,
      'The portal keeps a record of your complaint and the response to it.',
    ),
    LessonQuestion(
      'What can SMART ODR offer in an eligible dispute?',
      [
        'A record of the broker’s registration',
        'A revised contract note issued by the platform',
        'Online help to resolve the dispute',
      ],
      2,
      'Its process can include a neutral person who helps both sides work '
      'towards a solution.',
    ),
  ],
  'account_safety': [
    LessonQuestion(
      'You started a login and got an OTP. Once you’ve checked the request '
      'is yours, where should you enter it?',
      [
        'On a page linked by an unexpected text message',
        'Only on the official sign-in screen you opened yourself',
        'In a chat with someone claiming to be support',
      ],
      1,
      'A one-time code can approve an action, so keep it private and only '
      'type it into the screen you opened yourself.',
    ),
    LessonQuestion(
      'Someone asks you to enter your UPI PIN so you can receive a refund. '
      'Why should you pause?',
      [
        'Entering it can send money out of your account',
        'Every incoming refund needs a PIN',
        'It only confirms the sender’s identity',
      ],
      0,
      'You don’t need a UPI PIN just to receive money. Entering it is how '
      'you pay.',
    ),
    LessonQuestion(
      'A caller asks for your TPIN to fix a failed transfer. What’s the '
      'safer response?',
      [
        'Read it out once they quote your name',
        'Keep it private and contact official support yourself',
        'Forward it to the caller’s chat account',
      ],
      1,
      'A TPIN can approve actions involving your holdings. Knowing your name '
      'doesn’t prove who a caller is.',
    ),
  ],
};
