import 'lesson_models.dart';

// Stable order within a lesson keeps each card’s review schedule attached to
// the same idea. Add new cards at the end of that lesson’s list.
const practiceQuestions = <String, List<LessonQuestion>>{
  'shares': [
    LessonQuestion(
      'You hold 2 of a company’s 100 equal shares. How much do you own?',
      ['0.2%', '20%', '2%'],
      2,
      'Two divided by 100 gives you two parts in every hundred.',
    ),
    LessonQuestion(
      'You buy an existing share from another investor for ₹80. Who gets the sale price before fees?',
      ['The company', 'The seller', 'The exchange'],
      1,
      'The company receives money when it sells new shares. This trade changes owners.',
    ),
    LessonQuestion(
      'You saw the last trade at ₹90. Now the cheapest seller wants ₹95. What could lift the next trade to ₹95?',
      [
        'A buyer accepts the ₹95 ask',
        'The seller posts ₹95 but nobody trades',
        'The last ₹90 trade is still on screen',
      ],
      0,
      'An asking price records what someone wants. It takes a match to set a new trade price.',
    ),
  ],
  'exchange': [
    LessonQuestion(
      'Buyers offer up to ₹99 and sellers want at least ₹101. What trades between them right now?',
      ['Nothing', 'At the ₹100 midpoint', 'At the ₹99 bid'],
      0,
      'Neither side has accepted a price the other allows.',
    ),
    LessonQuestion(
      'Who brings compatible buy and sell orders together?',
      ['The share issuer', 'The exchange', 'The depository'],
      1,
      'Brokers send orders to the exchange, which matches them.',
    ),
    LessonQuestion(
      'How can the best offer disappear without a trade?',
      [
        'A buyer accepted the offer',
        'The seller cancelled the order',
        'The exchange filled part of the order',
      ],
      1,
      'A seller can withdraw a waiting order before anyone accepts it.',
    ),
  ],
  'demat': [
    LessonQuestion(
      'You want to send a buy order. Which account do you use?',
      ['Demat account', 'Trading account', 'Savings account alone'],
      1,
      'Your broker receives instructions through your trading account.',
    ),
    LessonQuestion(
      'Your broker shows an order as open. What does this establish?',
      [
        'At least some of it still awaits a match',
        'You already own the full quantity',
        'Delivery is complete',
      ],
      0,
      'Submitting an order, getting a fill and receiving shares are separate steps.',
    ),
    LessonQuestion(
      'A settled purchase puts 10 more shares where?',
      [
        'In the list of open orders',
        'In your bank balance',
        'In your demat holdings',
      ],
      2,
      'A demat account records the shares you hold electronically.',
    ),
  ],
  'liquidity': [
    LessonQuestion(
      'The best bid is ₹98 and the best ask is ₹101. What is the spread?',
      ['₹1.50', '₹3', '₹99.50'],
      1,
      'Subtract the highest buy offer from the lowest sell offer.',
    ),
    LessonQuestion(
      '10 shares are available at ₹100 and the next 10 at ₹102. What is the average for all 20?',
      ['₹101', '₹100', '₹102'],
      0,
      'The first 10 cost ₹1,000 and the rest cost ₹1,020. Divide ₹2,020 by 20.',
    ),
    LessonQuestion(
      'Two shares have a ₹1 spread. Which would be easier to buy in bulk at the current ask?',
      [
        'The one with fewer units for sale there',
        'The one with more units for sale there',
        'Both must be equally easy',
      ],
      1,
      'A narrow gap between prices leaves out how much is available at each price.',
    ),
  ],
  'trading_day': [
    LessonQuestion(
      'What does T mean in a T+1 example?',
      [
        'The day the order was first entered',
        'The trade date',
        'The day shares arrive',
      ],
      1,
      'The clock starts when a trade takes place. An unfilled order starts no settlement.',
    ),
    LessonQuestion(
      'A market-wide circuit breaker activates during trading. What can it do?',
      [
        'Reverse the day’s earlier trades',
        'Pause trading in the session',
        'Set the final settlement price',
      ],
      1,
      'The pause affects trading while the session is in progress.',
    ),
    LessonQuestion(
      'What changes hands at settlement of a share purchase for delivery?',
      [
        'Money and shares',
        'Only the order instructions',
        'Only the contract note',
      ],
      0,
      'Matching fixes the deal. Settlement completes the transfer.',
    ),
  ],
  'order_types': [
    LessonQuestion(
      'You will pay no more than ₹40 per share. Which order sets that ceiling?',
      [
        'Market buy after seeing ₹40',
        'Buy limit at ₹40',
        'Buy stop-market with a ₹40 trigger',
      ],
      1,
      'A buy limit can fill at ₹40 or less. If nobody sells there, it can wait.',
    ),
    LessonQuestion(
      'What usually happens when an SL-M order reaches its trigger?',
      [
        'It becomes a limit order at the trigger',
        'It fills at the last price before the trigger',
        'It becomes a market order',
      ],
      2,
      'The trigger releases the market order. The next available price can differ.',
    ),
    LessonQuestion(
      'A GTT triggers a ₹100 buy limit. The lowest ask is ₹102. What happens now?',
      [
        'It buys at ₹102',
        'It buys at the ₹101 midpoint',
        'It can wait for a seller at ₹100 or less',
      ],
      2,
      'The trigger sends the order. The limit still caps what you can pay.',
    ),
  ],
  'volume': [
    LessonQuestion(
      'One buyer receives 20 shares from one seller. What volume does that trade add?',
      ['40 shares', '1 share', '20 shares'],
      2,
      'Each share changes hands once. Counting both sides would double it.',
    ),
    LessonQuestion(
      '800 shares trade between ₹99 and ₹101. Another day, 200 trade between ₹94 and ₹106. Which day is busier by volume?',
      ['The second', 'The first', 'Both are equally busy'],
      1,
      'Volume counts the units traded. The second day has the wider price range.',
    ),
    LessonQuestion(
      'Which history shows more variation in daily returns?',
      ['+4%, −4%, +3%', '+1%, +1%, +1%', '−1%, 0%, +1%'],
      0,
      'Larger swings in returns mean higher volatility over this period.',
    ),
  ],
  'candlesticks': [
    LessonQuestion(
      'A candle opens at ₹100, peaks at ₹110 and closes at ₹104. What prices bound its body?',
      ['₹100 and ₹110', '₹100 and ₹104', '₹104 and ₹110'],
      1,
      'The thick body joins the opening and closing prices.',
    ),
    LessonQuestion(
      'The candle’s body ends at ₹105 and its upper wick reaches ₹109. What was the high?',
      ['₹105', '₹109', '₹107'],
      1,
      'The top of the wick records the highest traded price in the period.',
    ),
    LessonQuestion(
      'Two candles share the same open, high, low and close. What can still differ?',
      [
        'The height of the body on the same scale',
        'Which extreme came first',
        'The distance between high and low',
      ],
      1,
      'A candle compresses the path into four prices and loses their order.',
    ),
  ],
  'support_trend': [
    LessonQuestion(
      'A share bounced near ₹90 twice. What does support near ₹90 mean?',
      [
        'Falls have reversed there before',
        'A buy order waits there permanently',
        '₹90 is the exchange’s lower price limit',
      ],
      0,
      'A support area describes past behaviour. A later fall can cross it.',
    ),
    LessonQuestion(
      'Prices close at ₹100, ₹104, ₹102 and ₹108. What can the overall trend show?',
      [
        'A decline because one close fell',
        'A rise despite a dip',
        'No trend unless every day rises',
      ],
      1,
      'A trend describes the general direction across the chosen period.',
    ),
    LessonQuestion(
      'One chart shows a rise and another shows a fall for the same share. How could both make sense?',
      [
        'They cover different time windows',
        'One price axis starts higher, reversing the trend',
        'One chart uses rupees and the other uses paise',
      ],
      0,
      'A recent rise can sit inside a longer fall. Changing the scale alone does not turn a rise into a fall.',
    ),
  ],
  'news_gaps': [
    LessonQuestion(
      'A company releases results overnight. Where can that first show up in trading?',
      [
        'In a revised previous closing trade',
        'In a different opening price',
        'Only in the next closing price',
      ],
      1,
      'Buyers and sellers can change what they will accept before the next session.',
    ),
    LessonQuestion(
      'A share closes at ₹100 and first trades at ₹94. What does that gap tell you?',
      [
        'Every price in between traded',
        'A sell order at ₹97 must have filled',
        'The next trade was ₹6 lower',
      ],
      2,
      'A price can jump over levels with no trade at them.',
    ),
    LessonQuestion(
      'A headline says profit doubled. Which source best shows exactly what the company reported?',
      [
        'Its original results filing',
        'The next opening price',
        'A summary of analyst estimates',
      ],
      0,
      'The filing gives the actual figures, period and comparisons behind the headline.',
    ),
  ],
  'holding_styles': [
    LessonQuestion(
      'You buy shares at 10 am. When would you have to sell them for this to be an intraday trade?',
      [
        'At the next morning’s open',
        'Any time before the trade settles',
        'Before the same trading session ends',
      ],
      2,
      'An intraday trade starts and ends in one session. Holding overnight takes you into a new session.',
    ),
    LessonQuestion(
      'What does delivery tell you about a purchase?',
      [
        'You must hold for at least a year',
        'You can sell only during the closing auction',
        'Shares transfer at settlement',
      ],
      2,
      'Delivery describes how the deal settles. The holding period is a different question.',
    ),
    LessonQuestion(
      'A share is held overnight. Which risk can appear before the next trade?',
      [
        'Yesterday’s closing price must trade first',
        'News can lead to a gap at the open',
        'The first price must stay within yesterday’s range',
      ],
      1,
      'New information can change available prices while trading is closed.',
    ),
  ],
  'long_short': [
    LessonQuestion(
      'You buy one share at ₹100. It now trades at ₹107. How has its value changed?',
      ['It fell ₹7', 'It stays at ₹100 until you sell', 'It rose ₹7'],
      2,
      'The share you own is worth ₹7 more at that price. The cash you get when you sell depends on the actual sale price and costs.',
    ),
    LessonQuestion(
      'A short sale at ₹100 is bought back at ₹92. What is the result before costs?',
      ['₹8 loss', '₹8 gain', '₹92 gain'],
      1,
      'You receive ₹100 and pay ₹92 to close the short.',
    ),
    LessonQuestion(
      'You sell short at ₹100 and the price rises to ₹120. Why is the position down ₹20 per share?',
      [
        'A higher price lowers the original sale amount',
        'Buying back now would cost ₹20 more',
        'The buyer owes you ₹20 less',
      ],
      1,
      'A short position loses when it becomes more expensive to buy back.',
    ),
  ],
  'corporate_actions': [
    LessonQuestion(
      'One ₹100 share is split into two equal shares. What is the adjusted price per share before the market moves?',
      ['₹100', '₹200', '₹50'],
      2,
      'The same ₹100 value is divided across two units.',
    ),
    LessonQuestion(
      'Your 10 of 100 shares become 20 of 200 after a split. What fraction do you own?',
      ['20%', '5%', '10%'],
      2,
      'Your share count and the company’s share count both doubled.',
    ),
    LessonQuestion(
      'An old chart drops by half on a split date. What detail matters first?',
      [
        'The number of orders that day',
        'The company’s dividend yield alone',
        'Whether the chart adjusts for the split',
      ],
      2,
      'An unadjusted chart can put the old and new prices per unit side by side.',
    ),
  ],
  'bonus_issue': [
    LessonQuestion(
      'You qualify for one bonus share for every two held. You own 12. How many extra shares do you receive?',
      ['6', '12', '18'],
      0,
      'There are six pairs. Your new total is 18 shares including the original 12.',
    ),
    LessonQuestion(
      'A one-for-one bonus doubles everyone’s share count. What happens to your percentage ownership?',
      ['It doubles', 'It halves', 'It stays the same'],
      2,
      'Both your count and the total count grow in the same proportion.',
    ),
    LessonQuestion(
      'Why might 10 shares at ₹100 become 20 at an adjusted ₹50 after a bonus issue?',
      [
        'The company paid ₹50 cash per share',
        'The company’s market value must have halved',
        'The same value is spread over more shares',
      ],
      2,
      'Both holdings add up to ₹1,000 before any market move.',
    ),
  ],
  'dividend': [
    LessonQuestion(
      'You qualify for ₹3 per share on 10 shares. What is the cash amount before tax?',
      ['₹30', '₹13', '₹3'],
      0,
      'Multiply the dividend per share by the number of eligible shares.',
    ),
    LessonQuestion(
      'Which corporate action here pays cash to eligible owners?',
      ['A one-for-one bonus', 'A cash dividend', 'A two-for-one split'],
      1,
      'A split or bonus changes the number of shares. A cash dividend pays money out.',
    ),
    LessonQuestion(
      'A ₹100 share goes to ₹97 and you receive a ₹3 dividend. What is your combined value before taxes and costs?',
      ['₹103', '₹97', '₹100'],
      2,
      'Add the cash to the new share value to see both parts.',
    ),
  ],
  'indices': [
    LessonQuestion(
      'What is the Nifty 50 an example of?',
      ['An index fund', 'An index', 'An exchange'],
      1,
      'It tracks a basket. A fund can aim to follow it, and an exchange matches orders.',
    ),
    LessonQuestion(
      'A basket is 75% A and 25% B. A rises 4% while B falls 4%. What happens overall?',
      ['Unchanged', 'Up 2%', 'Down 2%'],
      1,
      'A contributes three percentage points and B takes away one.',
    ),
    LessonQuestion(
      'A share falls on a day its index rises. What could explain this?',
      [
        'A member’s price must match its index',
        'That share must have left the index',
        'Other members gained enough to outweigh it',
      ],
      2,
      'An index combines the moves of many shares using their weights.',
    ),
  ],
  'market_cap': [
    LessonQuestion(
      'A company has 1,000 shares outstanding at ₹20 each. What is its market cap?',
      ['₹20,000', '₹2,000', '₹20'],
      0,
      'One share costs ₹20. Multiply that price by all 1,000 shares.',
    ),
    LessonQuestion(
      'Which company has the larger market cap?',
      ['2,000 shares at ₹60', '1,000 shares at ₹100', 'They are equal'],
      0,
      'The first is worth ₹1,20,000 on the market and the second ₹1,00,000.',
    ),
    LessonQuestion(
      'A split doubles the shares and halves the price. What happens to market cap before other changes?',
      ['It doubles', 'It stays the same', 'It halves'],
      1,
      'Twice as many shares at half the price give the same product.',
    ),
  ],
  'sectors': [
    LessonQuestion(
      'What puts two companies in the same sector?',
      [
        'They run a similar kind of business',
        'They have similar market caps',
        'They are in the same share index',
      ],
      0,
      'Two banks can serve different customers and still belong to the same sector.',
    ),
    LessonQuestion(
      'You hold shares in five banks. What change could affect all five directly?',
      [
        'A new rule for all bank loans',
        'A big loan default at one bank',
        'A rights issue by one bank',
      ],
      0,
      'The rule applies to the whole sector. The loan loss and new issue start at individual banks.',
    ),
    LessonQuestion(
      'Two banks are in the same sector. Can one earn more and owe less than the other?',
      [
        'Yes, they can have different debts and profits',
        'Only if one changes sector',
        'Only if both have the same share price',
      ],
      0,
      'A sector groups firms by their work. Each one has its own finances.',
    ),
  ],
  'index_investing': [
    LessonQuestion(
      'What does an index fund aim to do?',
      [
        'Keep its unit price fixed',
        'Beat every company in the index',
        'Follow a chosen index',
      ],
      2,
      'The index supplies the benchmark the fund tries to track.',
    ),
    LessonQuestion(
      'A SIP invests ₹500 at ₹25 per unit, then ₹500 at ₹20 per unit. How many units in total before costs?',
      ['40', '50', '45'],
      2,
      'The same payment buys 20 units first and 25 later.',
    ),
    LessonQuestion(
      'Why can a fund’s return fall a little short of the index it follows?',
      [
        'Fund costs and tracking differences',
        'The payment schedule fixes returns',
        'An index fund holds only the largest member',
      ],
      0,
      'Expenses and imperfect matching can leave a gap.',
    ),
  ],
  'levels': [
    LessonQuestion(
      'Your entry price is ₹100, stop ₹90 and planned exit price ₹120. Where do you start measuring both moves?',
      ['₹90', '₹100', '₹120'],
      1,
      'Both the possible gain and planned loss are measured from where you get in.',
    ),
    LessonQuestion(
      'You keep a ₹100 entry price and move the stop from ₹90 to ₹85. What is the new planned loss per share?',
      ['₹5', '₹10', '₹15'],
      2,
      'Subtract ₹85 from ₹100. Moving the stop down added ₹5 to the original ₹10 risk.',
    ),
    LessonQuestion(
      'What does a planned exit price of ₹120 tell you?',
      [
        'The price a seller has accepted already',
        'Where the plan aims to get out if it goes well',
        'The likeliest price next week',
      ],
      1,
      'A plan can name a price even if the market never reaches it.',
    ),
  ],
  'potential_return': [
    LessonQuestion(
      'A recommendation shows 15% potential return. What does that number measure?',
      [
        'The percentage move to the planned exit price',
        'The chance of reaching that price',
        'The expected gain after charges',
      ],
      0,
      'Only two prices go into this calculation. They give no odds of success.',
    ),
    LessonQuestion(
      'The entry price is ₹80 and planned exit price ₹100. What is the potential return?',
      ['20%', '25%', '80%'],
      1,
      'The gain is ₹20. Divide by the ₹80 starting price.',
    ),
    LessonQuestion(
      'You read ₹100 to ₹110 but buy at ₹105 and sell at ₹110. What did you gain per share before costs?',
      ['₹10', '₹15', '₹5'],
      2,
      'Your own fills are ₹5 apart even though the published prices are ₹10 apart.',
    ),
  ],
  'price_path': [
    LessonQuestion(
      'With a ₹90 stop and ₹120 planned exit price, the path stays between ₹94 and ₹115. Which level is touched?',
      ['Neither', 'The stop', 'The planned exit price'],
      0,
      'Both ends of the price range stay inside the two levels.',
    ),
    LessonQuestion(
      'The example closes at the first level reached. It touches ₹90, then rebounds to ₹120. Which price closes it?',
      ['₹120', '₹90', '₹105'],
      1,
      'The first touch closes this example. The later rebound comes after it has ended.',
    ),
    LessonQuestion(
      'A fictional path touches ₹120. What can you conclude about a real order at that price?',
      [
        'It filled in full',
        'It filled before any other seller',
        'You still need its fill record',
      ],
      2,
      'A price touch in a model says nothing about the quantity matched on a real order.',
    ),
  ],
  'gap_stop': [
    LessonQuestion(
      'A sell stop-market triggers at the open after a gap past ₹90. The best bid is ₹84. Where could one share fill?',
      ['₹84', 'Exactly ₹90', 'Halfway at ₹87'],
      0,
      'Once triggered, the order seeks an available buyer. Prices in the gap may never trade.',
    ),
    LessonQuestion(
      'A sell stop-limit triggers with a limit of ₹89. Buyers offer at most ₹85. What can happen?',
      [
        'The sale waits',
        'The sale fills at ₹85',
        'The trigger converts it to a market order',
      ],
      0,
      'The limit blocks a sale below ₹89 even after the trigger fires.',
    ),
    LessonQuestion(
      'You bought at ₹100, planned a stop at ₹90 and sold at ₹84. How much did you lose before fees?',
      ['₹10', '₹6', '₹16'],
      2,
      'The actual sale was ₹16 below your entry price. The gap added ₹6 to the planned loss.',
    ),
  ],
  'recommendation_card': [
    LessonQuestion(
      'Which part of a recommendation explains why the analyst published it?',
      ['The rationale', 'The price levels', 'The duration'],
      0,
      'The rationale gives reasons you can compare with the evidence.',
    ),
    LessonQuestion(
      'What does the symbol on a recommendation identify?',
      [
        'The order placed for you',
        'The listed security',
        'The analyst’s registration',
      ],
      1,
      'A symbol is a short code used for a security on an exchange.',
    ),
    LessonQuestion(
      'What does Date added tell you on a recommendation?',
      [
        'When the recommendation was published',
        'When your purchase settled',
        'When the planned exit price expires',
      ],
      0,
      'Use the publication date to see how current the research is.',
    ),
  ],
  'weekly_report_card': [
    LessonQuestion(
      'Why include a stop outcome alongside a gain in a Weekly Report?',
      [
        'Both outcomes belong in the record',
        'A stop cancels a losing result',
        'Only a gain counts as a closed recommendation',
      ],
      0,
      'Leaving losses out can give a misleading picture of past results.',
    ),
    LessonQuestion(
      'A report shows a ₹10 gain from ₹200. What is the percentage return before costs?',
      ['5%', '10%', '4.76%'],
      0,
      'The ₹10 change is one twentieth of the ₹200 entry price.',
    ),
    LessonQuestion(
      'What does duration measure in the report?',
      [
        'Time between the reported start and end dates',
        'Time until your broker settles a trade',
        'How long the stock might take to rise again',
      ],
      0,
      'Duration describes how long that published recommendation was open.',
    ),
  ],
  'exit_updates': [
    LessonQuestion(
      'A recommendation gets an update. What has changed?',
      [
        'The published research',
        'Your broker’s open orders',
        'Your demat holdings',
      ],
      0,
      'Research can change while your account stays exactly as it was.',
    ),
    LessonQuestion(
      'Where can you confirm whether your own sale filled?',
      [
        'An exit update',
        'Your broker’s trade record',
        'The reported exit price',
      ],
      1,
      'The broker records matched trades. A research update closes the published recommendation.',
    ),
    LessonQuestion(
      'Which details tell you which of two updates came later?',
      [
        'The change in exit price',
        'The percentage gain',
        'The publication dates and times',
      ],
      2,
      'Prices can move either way. Check when the analyst published each update.',
    ),
  ],
  'rationale': [
    LessonQuestion(
      'An analyst expects profit to rise because rent will fall. What would weaken this reason most directly?',
      [
        'Sales stay at the level assumed',
        'A new lease raises rent',
        'The share price rises for one day',
      ],
      1,
      'The claim depends on lower rent. The new lease breaks that assumption.',
    ),
    LessonQuestion(
      'Which reason is easier to check?',
      [
        'The business looks stronger',
        'The filing shows sales rose from ₹100 to ₹120',
        'The market seems optimistic',
      ],
      1,
      'A named source and numbers give you a concrete claim to check.',
    ),
    LessonQuestion(
      'A forecast assumes costs will stay flat. Why compare its date with the latest results?',
      [
        'The report must use the latest figures',
        'The newest estimate always tracks actual profit',
        'A later rise in costs could weaken the forecast',
      ],
      2,
      'A report written before costs rose could still be using the old figures.',
    ),
  ],
  'research_limits': [
    LessonQuestion(
      'A report projects ₹30 profit next year. What kind of number is it?',
      [
        'A confirmed profit already booked',
        'An estimate based on assumptions',
        'A minimum payment to shareholders',
      ],
      1,
      'The year has yet to play out. Costs and sales can turn out differently.',
    ),
    LessonQuestion(
      'What information would you need beyond a general report to judge whether it fits your situation?',
      [
        'The report’s publication time alone',
        'The highest price shown on its chart',
        'Your own goals and ability to bear losses',
      ],
      2,
      'An analyst can discuss a company without knowing your financial needs.',
    ),
    LessonQuestion(
      'A sales forecast turns out right. What could still leave profit below forecast?',
      [
        'Higher costs',
        'A lower cost per item with all else equal',
        'The forecast being published early',
      ],
      0,
      'Profit depends on costs as well as sales.',
    ),
  ],
  'disclosures': [
    LessonQuestion(
      'An analyst owns shares in a company they cover. Why might the report mention that?',
      [
        'It shows how well the share fits your needs',
        'The analyst has a financial interest',
        'It verifies the forecast against actual results',
      ],
      1,
      'Knowing about a stake helps you weigh a possible conflict of interest.',
    ),
    LessonQuestion(
      'A company paid a research firm for other services. What follows from that alone?',
      [
        'There is a relationship to consider',
        'Every estimate must be wrong',
        'The company approved every figure',
      ],
      0,
      'A tie can influence judgement. Check the evidence behind the numbers.',
    ),
    LessonQuestion(
      'Where would you look for the basis of a sales estimate after reading a disclosure?',
      [
        'Only the registration number',
        'Only the list of other clients',
        'The assumptions and original filings',
      ],
      2,
      'The disclosure gives context. The forecast still needs support from evidence.',
    ),
  ],
  'personal_results': [
    LessonQuestion(
      'A report uses ₹100 and ₹110. You paid ₹102 and received ₹108. What is your gain per share before costs?',
      ['₹10', '₹8', '₹6'],
      2,
      'Your own entry and exit prices determine your result.',
    ),
    LessonQuestion(
      'You gain ₹5 per share on 20 shares and pay ₹12 in total costs. What remains?',
      ['₹88', '₹100', '₹76'],
      0,
      'Start with ₹100 from the shares and deduct the ₹12 once.',
    ),
    LessonQuestion(
      'Two people read the same recommendation and trade at different times. Why might their returns differ?',
      [
        'The available prices changed',
        'The published entry price applies to both',
        'Equal quantities force equal returns',
      ],
      0,
      'Each order can match at a different price and incur different costs.',
    ),
  ],
  'risk_win_rate': [
    LessonQuestion(
      'Each win gains ₹20 and each loss costs ₹10. What win rate breaks even before costs?',
      ['About 33%', 'About 67%', '50%'],
      0,
      'One ₹20 win balances two ₹10 losses. That’s one win in three.',
    ),
    LessonQuestion(
      'A strategy just breaks even before fees. With the same gross win and loss amounts, what happens to the win rate needed after fees?',
      ['It falls', 'It stays the same', 'It rises'],
      2,
      'Fees reduce the money each win adds and increase the cost of each loss.',
    ),
    LessonQuestion(
      'You planned ₹20 wins and ₹10 losses. Your actual averages are ₹12 and ₹8. What was the actual average gain per ₹1 lost?',
      ['₹2', '₹0.67', '₹1.50'],
      2,
      'Divide the actual ₹12 average win by the ₹8 average loss.',
    ),
  ],
  'loss_recovery': [
    LessonQuestion(
      'You lose half of ₹100. What gain on the money left restores ₹100?',
      ['50%', '25%', '100%'],
      2,
      'You have ₹50 left and need ₹50 more. That means doubling it.',
    ),
    LessonQuestion(
      '₹100 falls by 10%, then rises by 10%. Where do you finish?',
      ['₹100', '₹101', '₹99'],
      2,
      'The rise is 10% of ₹90, which adds only ₹9.',
    ),
    LessonQuestion(
      'Your balance falls from ₹100 to ₹25. What gain would bring it back?',
      ['300%', '75%', '400%'],
      0,
      'The missing ₹75 is three times the ₹25 left. The final balance would be four times the starting balance of the recovery.',
    ),
  ],
  'absolute_return': [
    LessonQuestion(
      '₹200 grows to ₹230. What is the return over the whole period?',
      ['15%', '30%', '13%'],
      0,
      'The gain is ₹30. Divide it by the starting ₹200.',
    ),
    LessonQuestion(
      'Both investments gain ₹10. Which has the larger percentage gain?',
      [
        'The one starting at ₹50',
        'The one starting at ₹100',
        'Both gain the same percentage',
      ],
      0,
      '₹10 is 20% of ₹50 and 10% of ₹100.',
    ),
    LessonQuestion(
      'A holding gains 30% over three years. What does its absolute return tell you?',
      [
        'It gained 30% across all three years',
        'It gained 30% each year',
        'It gained exactly 10% in each year',
      ],
      0,
      'The total change leaves out the path between the start and end dates.',
    ),
  ],
  'position_size': [
    LessonQuestion(
      'A ₹100 risk budget allows 20 shares with a ₹5 stop distance. If the distance doubles, what fits now?',
      ['20 shares', '40 shares', '10 shares'],
      2,
      'Each share now uses ₹10 of the same ₹100 budget.',
    ),
    LessonQuestion(
      'The budget is ₹50 and planned loss is ₹8 per share. How many whole shares fit at most?',
      ['6', '7', '8'],
      0,
      'Six use ₹48. Seven would use ₹56 and exceed the example budget.',
    ),
    LessonQuestion(
      'A stop was set ₹5 below entry. What could push the actual loss beyond ₹5 per share before fees?',
      [
        'A smaller order quantity alone',
        'A fill exactly at the stop',
        'A downward gap past the stop',
      ],
      2,
      'After a gap, the next buyer may offer less than the stop price.',
    ),
  ],
  'cost_drag': [
    LessonQuestion(
      'A trade gains ₹40 before costs. Charges total ₹12. What is the net result?',
      ['₹28 gain', '₹52 gain', '₹40 gain'],
      0,
      'Subtract all charges from the gross gain to find what remains.',
    ),
    LessonQuestion(
      'You expected to pay ₹100 and your order filled at ₹102. What is the slippage per share?',
      ['₹2 better', '₹2 worse', '₹0 if brokerage is free'],
      1,
      'You paid ₹2 more than expected. That price difference is separate from fees.',
    ),
    LessonQuestion(
      'Where can you check the actual fees on your trade?',
      [
        'The recommendation’s entry price',
        'The exchange’s last traded price',
        'The broker’s contract note and statement',
      ],
      2,
      'Your own records connect the charges to the orders that actually traded.',
    ),
  ],
  'small_sample': [
    LessonQuestion(
      'A fair coin lands heads three times. What has that run shown?',
      [
        'The coin now favours heads',
        'A streak can occur by chance',
        'The next toss must balance the run',
      ],
      1,
      'A short run alone gives little evidence of a lasting change.',
    ),
    LessonQuestion(
      'After three heads, what is the chance of tails on the next independent toss of a fair coin?',
      ['75%', '50%', '25%'],
      1,
      'The coin has no memory of earlier results in this model.',
    ),
    LessonQuestion(
      'Two wins in two trades give a 100% observed win rate. What does that establish?',
      [
        'The next trade must follow the same pattern',
        'Both trades in this sample won',
        'The true win rate is exactly 100%',
      ],
      1,
      'The figure describes only the two trades observed so far.',
    ),
  ],
  'expectancy': [
    LessonQuestion(
      'Half the trades gain ₹20 and half lose ₹10. What is the average result before costs?',
      ['₹10 gain', '₹5 gain', '₹15 gain'],
      1,
      'One pair gains ₹10 overall. Divide by two for the average per trade.',
    ),
    LessonQuestion(
      'A model has a positive average. How can it still show four losses in a row?',
      [
        'A positive average rules out a streak',
        'Each loss must be followed by a win',
        'The average leaves the order of outcomes open',
      ],
      2,
      'The average combines amounts and frequencies across many outcomes.',
    ),
    LessonQuestion(
      'What changes when you run the same random model twice?',
      [
        'The order and count of wins can differ',
        'The input chance rises after losses',
        'The size of each win must double',
      ],
      0,
      'Each run samples new outcomes even when all settings stay fixed.',
    ),
  ],
  'compounding': [
    LessonQuestion(
      '₹100 rises 10% twice. Where do you end?',
      ['₹120', '₹122', '₹121'],
      2,
      'The second rise adds ₹11 because it starts from ₹110.',
    ),
    LessonQuestion(
      'Your balance goes ₹100, ₹150, ₹120. What is the drawdown at the end?',
      ['30%', '0%', '20%'],
      2,
      'Measure the ₹30 fall from the ₹150 peak, even though you are above ₹100.',
    ),
    LessonQuestion(
      'Which path has the deeper drawdown?',
      [
        '₹100 → ₹110 → ₹120',
        '₹100 → ₹80 → ₹120',
        'Both end at ₹120, so both are equal',
      ],
      1,
      'The drop from ₹100 to ₹80 is a 20% drawdown. The other path rises at both steps.',
    ),
  ],
  'annualised': [
    LessonQuestion(
      'What steady yearly rate turns ₹100 into ₹121 over two years?',
      ['10.5%', '10%', '21%'],
      1,
      '₹100 grows to ₹110 in year one and to ₹121 in year two at 10%.',
    ),
    LessonQuestion(
      'An investment returned 8% annualised over five years. Could it have lost money in year two?',
      [
        'Yes, gains in other years could make up for it',
        'No, each year must have gained exactly 8%',
        'No, 8% is the smallest gain across the five years',
      ],
      0,
      'The annualised rate links the start and the finish. It leaves out the changes in between.',
    ),
    LessonQuestion(
      '₹100 becomes ₹120 in one year in A and two years in B. Which has a higher annualised return?',
      ['B', 'A', 'Both are equal'],
      1,
      'The same total gain took less time in A.',
    ),
  ],
  'diversification': [
    LessonQuestion(
      'Five holdings start at ₹100 each. One falls 10% and the others stay flat. What is the portfolio loss?',
      ['10%', '5%', '2%'],
      2,
      'The loss is ₹10 out of the ₹500 total.',
    ),
    LessonQuestion(
      'All five equal holdings fall 10%. What happens to the total?',
      ['It falls 10%', 'It falls 2%', 'It falls 50%'],
      0,
      'A shared move affects the whole amount, even when it is divided equally.',
    ),
    LessonQuestion(
      'What can spreading money across unrelated companies reduce?',
      [
        'The impact of a setback at one company',
        'Every loss in a market-wide decline',
        'The fee per trade by itself',
      ],
      0,
      'A problem confined to one company affects only its share of the total.',
    ),
  ],
  'correlation': [
    LessonQuestion(
      'Two shares often gain and lose together. What might their returns show?',
      [
        'Negative correlation',
        'Zero correlation by definition',
        'Positive correlation',
      ],
      2,
      'Returns that tend to move together are positively related.',
    ),
    LessonQuestion(
      'Two holdings usually move in opposite directions. What does this mean for the next day?',
      [
        'They could still both fall',
        'One must rise if the other falls',
        'Their gains and losses must cancel exactly',
      ],
      0,
      'A historical tendency can change and says little about the size of the next move.',
    ),
    LessonQuestion(
      'Two shares have a similar average return. What else do you need to judge how closely they move together?',
      [
        'Only their current prices',
        'Only the two starting prices',
        'Their changes over matching dates',
      ],
      2,
      'Two averages can hide very different patterns from day to day.',
    ),
  ],
  'tax_basics': [
    LessonQuestion(
      'Which dates help distinguish a short-term gain from a long-term gain on investment shares?',
      [
        'Dividend payment dates',
        'Purchase and sale dates',
        'The company’s reporting dates',
      ],
      1,
      'The rules for that asset and tax year determine how the holding period is used.',
    ),
    LessonQuestion(
      'Why keep derivatives records separate from investment share sales?',
      [
        'Every gain on an exchange has the same tax treatment',
        'The broker’s net balance sets the tax category',
        'The rules can put them in different income categories',
      ],
      2,
      'How you earned the amount matters. Classification depends on the transaction and applicable rules.',
    ),
    LessonQuestion(
      'An article quotes a tax rate. What should you check before applying it?',
      [
        'Only the amount of profit',
        'The asset, tax year and current official rules',
        'Only the trading platform used',
      ],
      1,
      'A rate from another year or type of transaction may not apply.',
    ),
  ],
  'fundamentals': [
    LessonQuestion(
      'You compare a bakery’s sales, expenses and debts across three years. Which approach is this?',
      [
        'Technical analysis',
        'A comparison of daily trading volume',
        'Fundamental analysis',
      ],
      2,
      'You are looking at how the business earns and spends money.',
    ),
    LessonQuestion(
      'Which source is especially useful in technical analysis?',
      [
        'The notes on long-term loans',
        'A chart of share prices and volumes',
        'An inventory list',
      ],
      1,
      'Technical analysis looks for patterns in past market activity.',
    ),
    LessonQuestion(
      'Sales grew while the share price fell. How can both be true?',
      [
        'The price chart must show sales growth',
        'Sales growth fixes the next share price',
        'The business figures and market expectations can change differently',
      ],
      2,
      'A price can already reflect hopes of higher growth than the company achieved.',
    ),
  ],
  'results': [
    LessonQuestion(
      'Your shop always sells more in December. Which quarter would give the fairest comparison with this October to December?',
      [
        'This July to September',
        'This January to March',
        'Last October to December',
      ],
      2,
      'Matching the months helps both periods include the same busy season.',
    ),
    LessonQuestion(
      'A report says profit rose 50%, from ₹2 to ₹3. What was the rupee increase?',
      ['₹1', '₹1.50', '₹2'],
      0,
      'The large percentage starts from a small ₹2 base.',
    ),
    LessonQuestion(
      'A business reports a one-time gain on selling land. What is worth asking about next year?',
      [
        'Whether the land gain will repeat automatically',
        'Whether every cash inflow is a sale',
        'How much profit came from regular sales',
      ],
      2,
      'A one-off transaction can lift today’s profit without raising the income the business usually earns.',
    ),
  ],
  'revenue': [
    LessonQuestion(
      'A bakery sells 10 cakes at ₹50 each. What is revenue before expenses?',
      ['₹50', '₹5', '₹500'],
      2,
      'Multiply the selling price by the quantity sold.',
    ),
    LessonQuestion(
      'Sales are ₹500 and expenses including tax are ₹420. What is net profit?',
      ['₹500', '₹420', '₹80'],
      2,
      'Subtract the costs from sales to see what is left in this example.',
    ),
    LessonQuestion(
      'Sales rise by ₹100 but costs rise by ₹120. What happens to profit if everything else stays the same?',
      ['Up ₹20', 'Up ₹100', 'Down ₹20'],
      2,
      'Extra costs exceed the extra sales by ₹20.',
    ),
  ],
  'balance_sheet': [
    LessonQuestion(
      'You open a bakery’s balance sheet. What can it tell you about the bakery on the date shown?',
      [
        'How much it sold during the year',
        'How much cash came in during the year',
        'What it owned and owed on that date',
      ],
      2,
      'A balance sheet captures amounts at one point in time. Sales and cash movements cover a period.',
    ),
    LessonQuestion(
      'A shop has ₹800 of assets and owes ₹350. How much equity is on its books?',
      ['₹1,150', '₹350', '₹450'],
      2,
      'Subtract what the shop owes from what it owns.',
    ),
    LessonQuestion(
      'A shop borrows ₹100 in cash. What changes immediately, before spending or interest?',
      [
        'Assets and liabilities both rise by ₹100',
        'Profit rises by ₹100',
        'Equity rises by ₹100',
      ],
      0,
      'The cash is an asset and the obligation to repay it is a liability.',
    ),
  ],
  'cash_flow': [
    LessonQuestion(
      'A customer receives goods and a ₹500 invoice in March and pays in April. When does the cash arrive?',
      ['April', 'March', 'Half in each month'],
      0,
      'The business can record a sale before its customer pays.',
    ),
    LessonQuestion(
      'A firm receives a ₹1,000 loan. Why can cash rise without a sale?',
      [
        'Borrowing brings in cash and creates a debt',
        'A loan is part of sales',
        'Every deposit is profit',
      ],
      0,
      'The firm must repay the money even though its bank balance grew.',
    ),
    LessonQuestion(
      'Profit rises while customers take longer to pay. Which figure helps explain why cash is tight?',
      [
        'Unpaid customer invoices',
        'Cash sales already collected',
        'The company’s market cap',
      ],
      0,
      'A sale can count towards profit before the customer pays the bill.',
    ),
  ],
  'pe': [
    LessonQuestion(
      'A share costs ₹200 and earns ₹10 per share each year. What is its P/E?',
      ['5', '2', '20'],
      2,
      '₹200 divided by ₹10 means you pay ₹20 for each ₹1 of annual earnings.',
    ),
    LessonQuestion(
      'A company earns ₹500 for ordinary shareholders with 100 shares all year. What is basic EPS?',
      ['₹50', '₹0.20', '₹5'],
      2,
      'Divide the profit for ordinary shareholders by the average share count.',
    ),
    LessonQuestion(
      'A company’s annual earnings per share are zero. What happens to its usual P/E calculation?',
      [
        'It equals zero',
        'It equals the share price',
        'It has no defined value',
      ],
      2,
      'The formula would divide by zero. A normal positive P/E comparison won’t work.',
    ),
  ],
  'roe': [
    LessonQuestion(
      'Profit is ₹15 and average owners’ equity is ₹100. What is ROE?',
      ['6.7%', '15%', '115%'],
      1,
      'The company earned ₹15 per ₹100 of average equity.',
    ),
    LessonQuestion(
      'Two firms earn ₹10. Which has the higher ROE?',
      [
        'The one with ₹100 average equity',
        'The one with ₹50 average equity',
        'Both have the same ROE',
      ],
      1,
      'The same ₹10 is 20% of ₹50 and 10% of ₹100.',
    ),
    LessonQuestion(
      'Why look at debt alongside a high ROE?',
      [
        'Borrowing can help a small equity base support a larger business',
        'ROE already includes every repayment date',
        'Higher ROE proves debt is low',
      ],
      0,
      'A business relying on borrowing can show a high return on owners’ equity and still face large debt payments.',
    ),
  ],
  'debt': [
    LessonQuestion(
      'A business owes ₹500 at 10% simple interest for one year. What is the interest alone?',
      ['₹50', '₹550', '₹5'],
      0,
      'Ten per cent of ₹500 is ₹50. The ₹500 principal is separate.',
    ),
    LessonQuestion(
      'What helps a company pay a loan instalment due tomorrow?',
      [
        'A sale on credit due next month',
        'Cash available by tomorrow',
        'A higher quoted share price alone',
      ],
      1,
      'The lender needs payment on time. A future receipt can arrive too late.',
    ),
    LessonQuestion(
      'A company repays ₹100 of loan principal from cash. What changes?',
      [
        'Cash and debt both fall ₹100',
        'Revenue rises ₹100',
        'The entire ₹100 is interest expense',
      ],
      0,
      'Repaying the amount borrowed reduces what the business owes and the cash it holds.',
    ),
  ],
  'behavior_scenarios': [
    LessonQuestion(
      'Friends post gains. You want to join in before you miss your chance. What feeling is driving that rush?',
      [
        'Fear of missing out',
        'Reluctance to accept a loss',
        'Pressure to recover money already spent',
      ],
      0,
      'Seeing other people gain can make waiting feel like a loss, even before you’ve looked at the risks.',
    ),
    LessonQuestion(
      'Which thought gives too much weight to a sunk cost?',
      [
        'The new report weakens my reasoning',
        'The latest costs change the calculation',
        'I spent hours on this so I must keep going',
      ],
      2,
      'Time already spent can’t be recovered by continuing.',
    ),
    LessonQuestion(
      'A ₹100 entry price stays fixed. You move your stop from ₹95 to ₹90 because a loss feels painful. What happens to planned risk per share?',
      ['It doubles', 'It halves', 'It stays ₹5'],
      0,
      'The gap to the stop widens from ₹5 to ₹10.',
    ),
  ],
  'confirmation_bias': [
    LessonQuestion(
      'You read only reports that agree with your view. Which bias is this?',
      ['Recency bias', 'Confirmation bias', 'Outcome bias'],
      1,
      'You choose evidence by whether it supports your existing belief.',
    ),
    LessonQuestion(
      'A single good week outweighs a poor year in your memory. What can explain that?',
      ['Survivorship bias', 'Recency bias', 'Loss aversion'],
      1,
      'What just happened can feel more important because it is easy to recall.',
    ),
    LessonQuestion(
      'Which question checks a belief that sales will rise?',
      [
        'What evidence would weaken this forecast?',
        'How many people agree with me?',
        'Which headline sounds most confident?',
      ],
      0,
      'A belief is easier to evaluate if you can describe what would change your mind.',
    ),
  ],
  'averaging_down': [
    LessonQuestion(
      'You buy one share at ₹100 and another at ₹80. What is your average cost?',
      ['₹80', '₹90', '₹180'],
      1,
      'Divide the ₹180 spent by the two shares.',
    ),
    LessonQuestion(
      'You now hold two shares instead of one. What does a further ₹10 drop per share do?',
      [
        'Cuts the total value by ₹10',
        'Leaves the total unchanged',
        'Cuts the total value by ₹20',
      ],
      2,
      'Each of the two shares loses ₹10 of value.',
    ),
    LessonQuestion(
      'The original sales forecast has weakened. What does a lower average purchase price change by itself?',
      [
        'The company’s sales forecast',
        'Your cost per share',
        'The strength of the original evidence',
      ],
      1,
      'A purchase changes your holdings. The company’s results need a separate review.',
    ),
  ],
  'losing_streak': [
    LessonQuestion(
      'You’ve lost three times in a row. In a game with independent rounds, how does that change your next chance of winning?',
      [
        'It rises to balance the losses',
        'It stays the same',
        'It falls because the run may continue',
      ],
      1,
      'In this game, the next round starts with the same odds. Real market conditions can change.',
    ),
    LessonQuestion(
      'Which comparison could help explain a string of losses?',
      [
        'Only the most recent loss',
        'Planned prices against actual fills and costs',
        'Only the best earlier gain',
      ],
      1,
      'Repeated differences in prices or costs can add up across a run.',
    ),
    LessonQuestion(
      'Three losses cost ₹5, ₹10 and ₹25. What does a count of three leave out?',
      [
        'Which side of zero each result was on',
        'The ₹40 total and the different loss sizes',
        'How many trades lost money',
      ],
      1,
      'The last loss cost more than the first two together.',
    ),
  ],
  'outcome_bias': [
    LessonQuestion(
      'You skip a cost check and gain ₹50. What does that gain prove?',
      [
        'Skipping costs improves decisions',
        'The original estimate was accurate',
        'This trade ended ahead',
      ],
      2,
      'A favourable outcome can happen even when the review missed something.',
    ),
    LessonQuestion(
      'Which record helps you judge a decision fairly after a loss?',
      [
        'Only the loss amount',
        'The news published the next day',
        'What you knew when you made it',
      ],
      2,
      'Later facts can make a choice look obvious in hindsight.',
    ),
    LessonQuestion(
      'Two people follow the same process but get different results. Why review the process separately?',
      [
        'Chance can affect the outcome',
        'The larger gain proves better reasoning',
        'Identical reasoning must produce identical fills',
      ],
      0,
      'Outcomes combine the choice with events outside the person’s control.',
    ),
  ],
  'survivorship': [
    LessonQuestion(
      'A study looks only at funds still open today. Which funds could that leave out?',
      [
        'Funds that lost money but stayed open',
        'Funds that closed during the period',
        'Funds that changed price during the period',
      ],
      1,
      'If a closed fund had large losses, leaving it out can make the group look stronger.',
    ),
    LessonQuestion(
      '100 shops opened and 40 closed. You study the rest. How many shops inform the result?',
      ['60', '100', '40'],
      0,
      'The figures cover just the 60 businesses left.',
    ),
    LessonQuestion(
      'What would help answer how all the original businesses did?',
      [
        'Include those that closed and their outcomes',
        'Choose only the oldest survivors',
        'Average the current winners again',
      ],
      0,
      'Begin with the group that started and account for who dropped out.',
    ),
  ],
  'myth_fact': [
    LessonQuestion(
      'A ₹90 stop triggers when a share opens at ₹84. Can you still receive less than ₹90?',
      [
        'No, the stop locks in ₹90',
        'Yes, a buyer may offer less than ₹90',
        'Only if the stop was moved down by hand',
      ],
      1,
      'A gap can skip prices. The stop can trigger an order even when no buyer is offering ₹90.',
    ),
    LessonQuestion(
      'A message guarantees gains from share trading. What makes that claim suspect?',
      [
        'A registration number removes risk',
        'Real market outcomes remain uncertain',
        'A long winning record fixes future returns',
      ],
      1,
      'Even a genuine past gain cannot lock in a future market result.',
    ),
    LessonQuestion(
      'A chart shows four recent wins. What would help put them in context?',
      [
        'The average size of those four wins',
        'All outcomes and costs for the period',
        'The percentage gain on the best trade',
      ],
      1,
      'Selected wins can hide losses. Fees can also change the result.',
    ),
  ],
  'pretrade_checklist': [
    LessonQuestion(
      'You’ve ticked every row on a checklist. What do those ticks tell you about your plan?',
      [
        'Every risk has been measured',
        'You’ve reviewed each prompt',
        'Your estimate of the gain has been verified',
      ],
      1,
      'The ticks record what you checked. Prices and costs can still turn out differently.',
    ),
    LessonQuestion(
      'A possible ₹20 gain comes with ₹8 in total costs. Why include them in the review?',
      [
        'The possible gain grows to ₹28',
        'Only ₹12 would remain in that example',
        'The costs matter only on losing trades',
      ],
      1,
      'Charges use part of a gain and can deepen a loss.',
    ),
    LessonQuestion(
      'Which note describes something that could weaken a sales forecast?',
      [
        'The report has many readers',
        'The last forecast worked',
        'The customer cancels its largest order',
      ],
      2,
      'A cancelled order directly affects the revenue assumption.',
    ),
  ],
  'trade_journal': [
    LessonQuestion(
      'What detail helps you understand a past decision alongside the result?',
      [
        'The reason and how you felt at the time',
        'Only the final gain',
        'Only the highest price reached later',
      ],
      0,
      'A short note preserves what you knew and what influenced you.',
    ),
    LessonQuestion(
      'Why compare several entries rather than only the latest one?',
      [
        'More notes remove uncertainty',
        'The last entry cancels earlier losses',
        'Repeated habits can be easier to spot',
      ],
      2,
      'One choice can be unusual. A group of entries can show a pattern.',
    ),
    LessonQuestion(
      'Which detail should stay out of a learning journal?',
      [
        'The assumed entry price',
        'A note about pressure to act',
        'A private account code',
      ],
      2,
      'You can review a decision without recording a password, PIN or approval code.',
    ),
  ],
  'futures_options': [
    LessonQuestion(
      'Who has obligations under a futures contract that stays open until expiry?',
      ['Both sides', 'Only the seller', 'Only the buyer'],
      0,
      'Futures bind buyer and seller under the contract’s settlement rules.',
    ),
    LessonQuestion(
      'A futures buyer covers 20 units. The futures price rises by ₹2. What is the gain before costs?',
      ['₹2', '₹20', '₹40'],
      2,
      'A ₹2 change applies to each of the 20 units.',
    ),
    LessonQuestion(
      'What tells you whether an open contract settles in cash or by delivery?',
      [
        'The last change in price',
        'The exchange’s contract specifications',
        'The size of the original margin',
      ],
      1,
      'The product’s rules specify how obligations are settled.',
    ),
  ],
  'call_put': [
    LessonQuestion(
      'Which right does a call buyer receive in a simple share example?',
      [
        'Sell at the strike price',
        'Buy at the strike price',
        'Collect a fixed return',
      ],
      1,
      'A call becomes valuable at expiry when the share ends above the strike.',
    ),
    LessonQuestion(
      'What right does the buyer of a put on a share receive?',
      [
        'Buy at the strike price',
        'Sell at the strike price',
        'Sell at the current market price plus the premium',
      ],
      1,
      'The right to sell at the strike has value at expiry when the share ends below it.',
    ),
    LessonQuestion(
      'Where does the booking-fee comparison for buying an option fall short?',
      [
        'The option seller takes on a matching obligation',
        'Both parties can walk away on the same terms',
        'The buyer gets the fee back at expiry',
      ],
      0,
      'The buyer pays for a right. The seller can owe money or delivery under the contract.',
    ),
  ],
  'option_label': [
    LessonQuestion(
      'A contract label reads SEP 100 CE. What does 100 represent?',
      [
        'The premium paid',
        'The strike price',
        'The number of units in one lot',
      ],
      1,
      'The strike is the price used to work out the contract’s payoff.',
    ),
    LessonQuestion(
      'What does PE mean on an option ticket?',
      ['Price-to-earnings ratio', 'Call option', 'Put option'],
      2,
      'In a contract label, PE marks a put. The valuation ratio is written P/E in these lessons.',
    ),
    LessonQuestion(
      'Where can you confirm the exact expiry date and lot size for a contract?',
      [
        'Its current exchange specification',
        'The month abbreviation alone',
        'The price chart for the share',
      ],
      0,
      'A short label leaves out important contract details that can change.',
    ),
  ],
  'moneyness': [
    LessonQuestion(
      'A share is at ₹110. What is the intrinsic value per unit of a ₹100 call?',
      ['₹10', '₹0', '₹110'],
      0,
      'The right to buy at ₹100 has a ₹10 advantage at today’s price.',
    ),
    LessonQuestion(
      'A share is at ₹92. What is the intrinsic value of a ₹100 put?',
      ['₹0', '−₹8', '₹8'],
      2,
      'The right to sell at ₹100 is worth ₹8 more than the current price.',
    ),
    LessonQuestion(
      'The share and strike are both ₹100. How much intrinsic value does a call have?',
      ['₹100', '₹0', 'The whole premium'],
      1,
      'There’s no price advantage now. Before expiry the option can still have time value.',
    ),
  ],
  'option_payoff': [
    LessonQuestion(
      'A ₹100 call ends at a share price of ₹115. The premium was ₹6. What is the buyer’s profit per unit before fees?',
      ['₹15', '₹9', '₹21'],
      1,
      'Subtract the ₹6 premium from the ₹15 payoff.',
    ),
    LessonQuestion(
      'A ₹100 call costs ₹5. The share ends at ₹103. What is the buyer’s result per unit before fees?',
      ['₹3 gain', '₹2 loss', '₹5 loss'],
      1,
      'The payoff is positive at ₹3, but it covers only part of the ₹5 paid.',
    ),
    LessonQuestion(
      'A ₹100 put costs ₹4. What share price at expiry breaks even before fees?',
      ['₹96', '₹104', '₹100'],
      0,
      'At ₹96 the right to sell for ₹100 is worth ₹4, exactly the premium.',
    ),
  ],
  'time_decay': [
    LessonQuestion(
      'An option reaches expiry. Which part of its value can still be left?',
      ['Intrinsic value, if any', 'Time value alone', 'The original premium'],
      0,
      'There’s no time left for another price move. Only a price advantage at expiry can still have value.',
    ),
    LessonQuestion(
      'Can the premium rise while time passes?',
      [
        'Yes, a favourable price move can outweigh decay',
        'No, the full premium must fall daily',
        'Only if the strike changes',
      ],
      0,
      'Time is one influence. Changes in the underlying price or volatility can matter more.',
    ),
    LessonQuestion(
      'What does a simple time-decay curve keep steady to isolate time?',
      [
        'The number of days left',
        'The underlying price and volatility',
        'The premium itself',
      ],
      1,
      'When other inputs stay fixed, you can see the effect of approaching expiry.',
    ),
  ],
  'implied_volatility': [
    LessonQuestion(
      'Two calls have the same strike and expiry. In the same model, which premium implies greater volatility if everything else stays fixed?',
      ['The lower premium', 'The higher premium', 'Both imply the same amount'],
      1,
      'The model needs more possible movement to explain the higher price.',
    ),
    LessonQuestion(
      'Implied volatility goes up before results. What does that tell you about direction?',
      [
        'The share must rise',
        'It leaves the direction open',
        'The share must fall',
      ],
      1,
      'A larger possible move can go either way.',
    ),
    LessonQuestion(
      'Why can realised volatility differ from implied volatility?',
      [
        'Both are calculated only from past prices',
        'Actual returns can differ from what the option price suggested',
        'The option premium fixes future daily changes',
      ],
      1,
      'One number comes from a pricing model. The other comes from actual price moves.',
    ),
  ],
  'leverage_lots': [
    LessonQuestion(
      'A futures lot covers 25 units at ₹100 each. What is its notional exposure?',
      ['₹2,500', '₹100', '₹25'],
      0,
      'Multiply the price by all 25 units covered.',
    ),
    LessonQuestion(
      '₹200 of margin supports ₹1,000 of exposure. A 10% adverse move on that full exposure costs how much before fees?',
      ['₹20', '₹100', '₹200'],
      1,
      'The move applies to ₹1,000. Margin is money set aside and can be smaller than the loss.',
    ),
    LessonQuestion(
      'Where can you check a current lot size?',
      [
        'The exchange’s specification for that contract',
        'A previous month’s example',
        'The amount deposited as margin',
      ],
      0,
      'The units per lot can change by product and contract date.',
    ),
  ],
  'mark_to_market': [
    LessonQuestion(
      'A futures settlement price rises from ₹100 to ₹103. What does a long position of 10 units gain that day before fees?',
      ['₹30', '₹3', '₹1,030'],
      0,
      'Mark-to-market applies the ₹3 change to all 10 units.',
    ),
    LessonQuestion(
      'Yesterday’s settlement price was ₹105. Today’s is ₹102. From which price do you measure today’s move on an existing position?',
      [
        '₹105',
        'The original ₹100 entry price',
        'Today’s ₹102 settlement price',
      ],
      0,
      'After the earlier change was settled, the last settlement price becomes the next starting point.',
    ),
    LessonQuestion(
      'Why might a futures position have a payment due before expiry?',
      [
        'The contract must already have expired',
        'Margin guarantees there will be no payment',
        'Daily settlement can collect losses while it stays open',
      ],
      2,
      'The daily change can move money between the parties before the contract ends.',
    ),
  ],
  'contract_settlement': [
    LessonQuestion(
      'What changes hands in a cash-settled contract at expiry?',
      [
        'The full basket of shares',
        'The amount due under its rules',
        'The original margin as a fixed payoff',
      ],
      1,
      'Cash settlement uses the final contract value to work out what is owed.',
    ),
    LessonQuestion(
      'A share call requires physical delivery when exercised. What might the buyer need?',
      [
        'Money to pay for the shares',
        'Only the original premium in all cases',
        'The seller’s shares in advance',
      ],
      0,
      'The premium bought the right. Taking delivery can require paying the strike for all units.',
    ),
    LessonQuestion(
      'Why check expiry rules for the exact product?',
      [
        'Every option settles by cash',
        'Every future delivers the actual shares',
        'The duties and deadlines can differ',
      ],
      2,
      'A similar-looking label can cover a different settlement method.',
    ),
  ],
  'sebi_derivatives': [
    LessonQuestion(
      'SEBI reports what percentage of individual traders lost money. Whose results count towards that percentage?',
      [
        'Every separate trade they made',
        'All the traders covered for that period',
        'All shareholders in India',
      ],
      1,
      'For a percentage of people, count each person in the study group once. The number of trades can be much larger.',
    ),
    LessonQuestion(
      'Why check whether a study reports losses after costs?',
      [
        'Costs affect only losing trades',
        'Charges can turn a small gross gain into a loss',
        'Gross and net results always match',
      ],
      1,
      'A ₹10 gross gain with ₹12 in costs leaves a ₹2 net loss.',
    ),
    LessonQuestion(
      'A historical group had a high loss rate. What can you infer about one person’s next trade?',
      [
        'That person has exactly the group’s loss rate',
        'The next result must balance earlier losses',
        'The study alone can’t give that trade’s odds',
      ],
      2,
      'The result describes a defined group in a past period.',
    ),
  ],
  'sebi_behaviour': [
    LessonQuestion(
      'A study follows people active in every year of a period. Who can be missing?',
      [
        'Someone who stopped after year one',
        'Someone who traded every year',
        'Everyone who had a losing year',
      ],
      0,
      'Activity in every year is a filter. People who left early fall outside that group.',
    ),
    LessonQuestion(
      'Which result meets the description “profitable every year”?',
      [
        'A gain in each separate year',
        'A net gain over the whole period with one losing year',
        'A gain in the final year alone',
      ],
      0,
      'A large gain can offset an earlier loss overall while leaving that year negative.',
    ),
    LessonQuestion(
      'Why compare the groups before comparing two loss percentages?',
      [
        'The higher number always covers more people',
        'A longer study always has a lower loss rate',
        'The studies may include different people and dates',
      ],
      2,
      'A change in who qualifies can change the reported share even if individual behaviour is unchanged.',
    ),
  ],
  'scams': [
    LessonQuestion(
      'A message says “Join our group today for a guaranteed ₹500 a day from share trades.” What is the warning sign?',
      [
        'The promise of a fixed daily profit',
        'The use of a daily amount in rupees',
        'The lack of a percentage figure',
      ],
      0,
      'The word “guaranteed” makes an uncertain market outcome sound certain. Changing the units would leave that promise in place.',
    ),
    LessonQuestion(
      'A forwarded message gives a registration number. What can help verify the sender?',
      [
        'Check only that the number looks familiar',
        'Use the verification link in the same message',
        'Compare the name, role and contact details independently',
      ],
      2,
      'A genuine number can be copied into a fake message.',
    ),
    LessonQuestion(
      'Why is a profit screenshot weak evidence of a track record?',
      [
        'It may hide losses or be edited',
        'One date covers the whole record',
        'A visible logo proves the figures',
      ],
      0,
      'A single image leaves out how the example was selected and what else happened.',
    ),
  ],
  'verify_registration': [
    LessonQuestion(
      'A number matches a real registration. What else needs to match the offer?',
      [
        'Legal name, role, status and contact details',
        'Only the registration number’s format',
        'Only the city in the address',
      ],
      0,
      'A copied number can point to a genuine person with a different role or phone number.',
    ),
    LessonQuestion(
      'Where can you start an independent registration check?',
      [
        'A link sent by the caller',
        'A forwarded copy of a certificate',
        'SEBI’s official register of intermediaries',
      ],
      2,
      'Open the register independently. A link from the sender can lead to a page they control.',
    ),
    LessonQuestion(
      'What can a current registration establish?',
      [
        'The recorded identity and registered role',
        'The quality of every recommendation',
        'That the person contacting you owns the number',
      ],
      0,
      'The register describes a regulated role. Verify the contact separately and evaluate the research on its merits.',
    ),
  ],
  'match_roles': [
    LessonQuestion(
      'Who normally sends your order to an exchange?',
      [
        'A stock broker',
        'A research analyst publishing a report',
        'The company whose shares you buy',
      ],
      0,
      'The broker handles your trading instructions.',
    ),
    LessonQuestion(
      'Who provides investment advice tailored to a client’s finances and goals?',
      [
        'A research analyst writing a public report',
        'An exchange matching orders',
        'An investment adviser',
      ],
      2,
      'Personal advice takes the client’s situation into account.',
    ),
    LessonQuestion(
      'Who manages investments under a portfolio management agreement?',
      [
        'A portfolio manager',
        'A depository recording the shares',
        'A broker handling only execution',
      ],
      0,
      'The manager’s responsibilities depend on the client agreement.',
    ),
  ],
  'impersonation': [
    LessonQuestion(
      'A message uses a real firm’s logo but a different phone number. How could you verify who sent it?',
      [
        'Match the logo to an older report',
        'Contact the firm using independently found official details',
        'Call the number in the message',
      ],
      1,
      'A copied logo and a new contact number can direct you back to the impersonator.',
    ),
    LessonQuestion(
      'Which is a sign of a possible phishing attempt?',
      [
        'An unexpected link asks you to sign in urgently',
        'An official statement lists an old trade',
        'A report lists a date and source',
      ],
      0,
      'A fake sign-in page can imitate a real firm and collect private information.',
    ),
    LessonQuestion(
      'A suspicious page shows a padlock. What does that alone establish about the firm behind it?',
      [
        'The firm has the right registration',
        'The payment account belongs to that firm',
        'It doesn’t establish the firm’s identity',
      ],
      2,
      'A protected connection can still lead to the wrong website.',
    ),
  ],
  'performance_claims': [
    LessonQuestion(
      'A post shows five wins. If those are all the wins for the month, what other number do you need to work out the win rate?',
      [
        'The total rupees gained',
        'The average size of each win',
        'The total number of trades that month',
      ],
      2,
      'Five wins out of five and five wins out of 50 tell different stories.',
    ),
    LessonQuestion(
      'A record shows ₹100 gross profit and ₹120 costs. What is the net result?',
      ['₹100 gain', '₹20 loss', '₹220 gain'],
      1,
      'Costs exceed the gross gain by ₹20.',
    ),
    LessonQuestion(
      'Why compare performance over matching dates?',
      [
        'Equal dates guarantee equal risk',
        'Different periods can include very different market moves',
        'A shorter period is always more reliable',
      ],
      1,
      'Matching the dates makes the comparison fairer, though the risks may still differ.',
    ),
  ],
  'complaints': [
    LessonQuestion(
      'For a routine service complaint about your broker, who would you normally approach first?',
      [
        'The exchange’s arbitration panel',
        'The broker’s grievance team',
        'The company whose shares you bought',
      ],
      1,
      'Raise the issue with the service provider and keep the reference and replies.',
    ),
    LessonQuestion(
      'What can SCORES help you do?',
      [
        'Amend a trade in your demat statement',
        'Set up a new broker account',
        'Lodge and track an eligible unresolved market complaint',
      ],
      2,
      'The portal keeps a record of the complaint and the response.',
    ),
    LessonQuestion(
      'What can SmartODR offer in an eligible dispute?',
      [
        'A record of the broker’s registration',
        'A revised contract note issued by the platform',
        'Online help to resolve the dispute',
      ],
      2,
      'Its process can include a neutral person helping both sides work towards a solution.',
    ),
  ],
  'account_safety': [
    LessonQuestion(
      'You started a login and receive an OTP. Where should you enter it once you’ve checked the request?',
      [
        'On a page linked by an unexpected text',
        'Only in the official sign-in screen you opened',
        'In a chat with someone claiming to be support',
      ],
      1,
      'A one-time code can authorise an action. Keep it private.',
    ),
    LessonQuestion(
      'Someone asks you to enter a UPI PIN to receive a refund. Why pause?',
      [
        'Entering it can send money from your account',
        'Every incoming refund needs a PIN',
        'It only confirms the sender’s identity',
      ],
      0,
      'You don’t need a UPI PIN just to receive money.',
    ),
    LessonQuestion(
      'A caller asks for your TPIN to fix a failed transfer. What is the safer response?',
      [
        'Read it to the caller after they quote your name',
        'Keep it private and contact official support independently',
        'Forward it to the caller’s chat account',
      ],
      1,
      'A TPIN can approve actions involving your holdings. A familiar name does not verify a caller.',
    ),
  ],
};
