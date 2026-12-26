part of 'learning_catalog.dart';

const _foundationsGuides = [
  Guide(
    'shares',
    'How much of a company do I own?',
    'You pay ₹100 for two shares in a bakery. To find your stake, you '
        'need one more number.',
    'A share is a unit of ownership. For equal shares, divide the number '
        'you own by the total number of shares. Multiply by 100 to get your '
        'percentage of the company.',
    'If you keep the same shares while the company issues more to others, your '
        'percentage falls.',
    'corporate_actions',
    number: 1,
    activityTitle: 'Change the share count',
    simple:
        'Holding two of 100 shares gives you twice the stake of holding two of '
        '200.',
    deeper:
        'When you buy an existing share, the seller receives your payment and '
        'the total share count stays the same. When the company sells newly '
        'issued shares, it receives the money and the total grows.',
    study: Study.scale(
      'Your share of the bakery',
      [('2 of 100 shares', '2%'), ('2 of 200 shares', '1%')],
      'You still own two shares, but your percentage has halved.',
      intro:
          'The bakery starts with 100 shares, then issues 100 more to others.',
      values: [2, 1],
    ),
    prediction:
        'Keep your two shares. What percentage will you own if the total '
        'reaches 500?',
    activity:
        'Keep your two shares and raise the total from 100 to 200, then 500. '
        'The filled part of the first dot shows your two shares. Your stake '
        'falls from 2% to 1% to 0.4%.',
    example:
        'Two shares at ₹50 each cost ₹100. With 100 equal shares in all, you '
        'own 2%. The bakery then sells another 100 shares to other people. You '
        'still hold two, but 2 ÷ 200 × 100 gives you just 1% of the business.',
    pitfall:
        'A smaller ownership percentage alone can’t tell you what your stake '
        'is worth. You also need the current price per share.',
    sources: [_securities, _orders],
  ),
  Guide(
    'exchange',
    'What changes the last traded price?',
    'A share last traded at ₹100. You offer ₹99, and the cheapest seller '
        'wants ₹101. Has the last traded price changed?',
    'A broker sends orders to the stock exchange. The exchange matches '
        'buyers and sellers when their prices allow a trade. Each match '
        'updates the last traded price.',
    'A quote shows a price someone offers. A trade records a price someone '
        'accepted.',
    'order_types',
    number: 2,
    activityTitle: 'Match a bid to an offer',
    simple:
        'An offer is a possibility. The last traded price records what '
        'actually happened.',
    deeper:
        'A seller can withdraw an offer before anyone accepts it. If a ₹101 '
        'offer disappears while the last trade stays at ₹100, look at the next '
        'available offer to see what a buyer could pay now.',
    study: Study.timeline(
      'Follow the next trade',
      [
        ('Your bid', '₹99 falls ₹2 short of the seller’s ₹101 offer.'),
        (
          'While you wait',
          'No trade takes place. The last price stays at ₹100.',
        ),
        ('Another buyer', 'Someone accepts the offer and trades at ₹101.'),
      ],
      'The last traded price rises to ₹101 even though your bid never changed.',
      lead: true,
    ),
    prediction: 'Try again with a seller asking ₹101. How high must you bid for a match?',
    activity:
        'At ₹99 you’re ₹2 short. At ₹101 or even ₹103, your order can match '
        'the waiting seller at ₹101. Your bid sets the most you’ll pay.',
    example:
        'The last trade was at ₹100. Your ₹99 bid and a seller’s ₹101 offer '
        'can’t match. A new buyer accepts the ₹101 offer. The last traded '
        'price rises to ₹101 even though you never changed your bid.',
    pitfall:
        'The midpoint between ₹99 and ₹101 is ₹100. The exchange can’t use '
        'that midpoint to match these orders because it’s outside both limits.',
    sources: [_securities],
  ),
  Guide(
    'liquidity',
    'How much can I buy at the price I see?',
    'A price quote tells you what someone will accept. How many shares '
        'will they sell at that price?',
    'The best bid is the highest price a buyer offers. The best ask is the '
        'lowest price a seller asks. The difference is the spread. To judge '
        'liquidity, also check the quantity available at each price.',
    'Liquidity means how easily you can trade the quantity you want without '
        'moving far from the price you see.',
    'order_types',
    number: 3,
    activityTitle: 'Buy across two prices',
    scene: (
      'You want 30 shares. Sellers offer 10 at ₹100 and 20 at ₹102.',
      'Calculate the total',
    ),
    simple: 'The price on your screen may be for only a few shares.',
    deeper:
        'If the best bid is ₹98 and the ask is ₹101, the spread is ₹3. Two '
        'shares can have that same spread with very different quantities for '
        'sale. Look at the quantities beside each price to estimate the cost '
        'of a larger order.',
    study: Study.ledger(
      'Your purchase of 30 shares',
      [
        ('10 at ₹100', '₹1,000'),
        ('20 at ₹102', '₹2,040'),
        ('Total before fees', '₹3,040'),
      ],
      'Only 10 shares were available at ₹100, so your average price is '
          '₹3,040 ÷ 30, or about ₹101.33 per share.',
    ),
    prediction: 'Can you buy all 30 at ₹100? Estimate the total before fees.',
    activity:
        'Only the first 10 shares cost ₹100 each. The other 20 cost more, so '
        'the average price rises to about ₹101.33 per share.',
    example:
        'A purchase of 30 shares uses two offers. The first 10 cost ₹100 each, '
        'or ₹1,000. The next 20 cost ₹102 each, or ₹2,040. Divide the total '
        '₹3,040 by 30 to get an average of about ₹101.33 per share before '
        'fees.',
    pitfall:
        'Even a tiny gap between bid and ask can hide the fact that very few '
        'shares are available at those prices.',
    sources: [_orders],
  ),
  Guide(
    'volume',
    'Does a busy day mean big price swings?',
    'On Monday, four times as many shares traded as on Tuesday. '
        'Which day had the wider price range?',
    'Volume counts each share once per trade, even though every trade has '
        'a buyer and a seller. The day’s price range is the high minus the low.',
    'Volume counts shares. The range measures the gap between the high and '
        'low. Volatility describes variation over time.',
    'candlesticks',
    number: 4,
    activityTitle: 'Compare volume and price range',
    simple:
        'A thousand shares can be traded and the price can stay exactly where '
        'it was.',
    deeper:
        'Compare three daily returns of +1%, 0% and −1% with +6%, 0% and −6%. '
        'Both average zero, but the second set varies more. That’s the idea '
        'behind volatility.',
    study: Study.compare(
      'Two days in the same share',
      [
        ('Monday', '800 shares\n₹99 to ₹101'),
        ('Tuesday', '200 shares\n₹94 to ₹106'),
      ],
      'More shares traded on Monday, but Tuesday’s ₹12 range was '
          'six times Monday’s ₹2 range.',
      lead: true,
    ),
    prediction:
        'Set Monday’s volume to 200. Do equal volumes mean equal price ranges?',
    activity:
        'Keep Tuesday at 200 shares and change Monday’s volume. Above 200, '
        'Monday is busier. Below 200, Tuesday is busier. At 200 they tie. '
        'Tuesday still has the wider range in every case.',
    example:
        'On Monday, 800 shares trade and the price stays between ₹99 and '
        '₹101, a range of ₹2. On Tuesday only 200 shares trade, but the price '
        'ranges from ₹94 to ₹106, a range of ₹12. Monday was busier. Tuesday '
        'had the bigger swing.',
    pitfall:
        'One wide range tells you little about volatility, which describes '
        'how much returns vary over many periods.',
  ),
  Guide(
    'demat',
    'Where do my shares go after I buy?',
    'Your broker says “Order placed”. Why are your holdings still empty?',
    'Your trading account lets you send an order through a broker. A '
        'trade happens when the exchange matches your order, in full or in part. '
        'At settlement, payment and shares change hands.',
    'Your trading account sends the order. Your demat account holds the '
        'shares.',
    'trading_day',
    number: 5,
    activityTitle: 'Follow a partial fill',
    simple:
        'An order for three shares can leave you holding only two if the third '
        'never trades.',
    deeper:
        'An open order can be completely unfilled or partly filled. Read the '
        'traded quantity and pending quantity separately. After settlement, '
        'compare the traded quantity with the change in your holdings.',
    study: Study.timeline(
      'An order for three shares',
      [
        (
          'Order placed',
          'Your broker receives a request for three shares at ₹50 each.',
        ),
        (
          'Partly filled',
          'Two trade at ₹50. One is still waiting for a match.',
        ),
        (
          'Settled',
          'You pay ₹100 before fees. Your demat account records two shares.',
        ),
      ],
      'You pay only for the shares that traded. The unmatched part can expire.',
    ),
    prediction: 'If only one share trades, how many are still waiting?',
    activity:
        'Change the number matched from zero to three. At ₹50 each, the '
        'possible purchases are ₹0, ₹50, ₹100 and ₹150 before fees. Subtract '
        'the number matched from three to see how many are still waiting '
        'while the order is open.',
    example:
        'You order three shares at ₹50 each. Only two match, so the purchase '
        'costs ₹100 before fees. After settlement your demat balance increases '
        'by two shares. If the order expires without another match, you never '
        'pay for the third share.',
    pitfall:
        'An order receipt only tells you that your broker got your request. '
        'The trade confirmation tells you what actually matched.',
    checkedOn: '2026-12-16',
    sources: [_securities, _settlement],
  ),
  Guide(
    'match_roles',
    'Who does what in a trading app?',
    'One app shows you research and lets you place orders. Does the same '
        'person do both jobs?',
    'A research analyst explains a recommendation. An investment adviser '
        'considers your finances and goals before giving personal advice. '
        'A stockbroker sends your orders to the exchange.',
    'Identify who wrote the research, who gave personal advice and who placed '
        'the order.',
    'verify_registration',
    number: 6,
    activityTitle: 'Match each role to its job',
    simple: 'Writing a report and placing an order are two separate jobs.',
    deeper:
        'A portfolio manager looks after investments under an agreement. The '
        'agreement specifies which decisions the manager can make for you. A '
        'research subscription alone gives an analyst no authority to trade on '
        'your behalf.',
    study: Study.evidence(
      'A report and a trade confirmation',
      [
        (
          'Analyst’s report',
          'The analyst describes a share at ₹100. Reading the report leaves your holdings unchanged.',
        ),
        (
          'Broker’s confirmation',
          'You order two shares. The broker confirms both traded at ₹101 each.',
        ),
      ],
      'Your purchase costs 2 × ₹101, or ₹202 before charges.',
      lead: true,
    ),
    prediction:
        'Who would ask about your savings and goals before offering personal '
        'advice?',
    activity:
        'Research Analyst (RA). The analyst studies the company or market and '
        'explains the evidence, assumptions and risks behind a stock '
        'recommendation.\n\n'
        'Investment Adviser (IA). An adviser considers your finances, goals '
        'and the risks you can bear before giving you personalised investment '
        'advice.\n\n'
        'Stockbroker. The broker sends your order and tells you whether all, '
        'some or none of it traded.\n\n'
        'Portfolio manager. Your agreement sets out who makes decisions and '
        'how the manager looks after your investments.',
    example:
        'A report describes a share at ₹100. Reading it leaves your holdings '
        'unchanged. If you later order two shares through a broker and both '
        'trade at ₹101, the purchase costs ₹202 before charges.',
    pitfall:
        'One firm may offer several services. Check the provider and '
        'registration for the particular service you’re using.',
    checkedOn: '2026-12-16',
    sources: [_researchRoles, _sebiRegistration],
  ),
  Guide(
    'order_types',
    'Why did my order have to wait?',
    'You want five shares and will pay up to ₹40 each. The lowest offer '
        'is ₹42. How can you keep your price limit?',
    'A market order tries to trade at the best available prices. A buy '
        'limit sets the most you’ll pay per share. A sell limit sets the least '
        'you’ll accept. The quantity that trades is called a fill.',
    'A limit sets the price you’ll accept. Check the filled quantity to find '
        'out how much actually traded.',
    'liquidity',
    number: 7,
    activityTitle: 'Compare order types',
    simple:
        'You can ask for the best price available now, or you can name the '
        'most you’re willing to pay.',
    deeper:
        'A stop loss order activates when the market reaches or crosses its '
        'trigger. A stop-limit sends a limit order. A stop-market seeks the '
        'best available prices. With good till triggered (GTT), the broker '
        'watches for your condition and then submits the specified order. '
        'Availability varies by broker and security.',
    study: Study.sequence(
      'One order can fill in parts',
      [
        (
          'Set the limit',
          'You bid ₹40 for five shares. The ₹42 offer is too high.',
        ),
        (
          'Check the fill',
          'A seller offers two shares at ₹40. You pay ₹80 before fees.',
        ),
        ('Count what’s left', 'Three shares are still waiting for a match.'),
      ],
      'Your limit controls the price, and the available quantity determines the fill.',
    ),
    prediction:
        'Try buying one share at a ₹42 ask. Which order can fill immediately?',
    activity:
        'A one-share purchase. Suppose the lowest ask is ₹42. In this '
        'example, a market order buys at ₹42 and a ₹40 limit order waits. If '
        'the lowest ask falls to ₹39, either order could buy at ₹39.\n\n'
        'Compare three sell orders. Assume the first trade equals the best '
        'bid. Above ₹95, none triggers. At ₹95 or below, SL and this broker’s '
        'GTT send a sell limit of ₹94. A bid of ₹95 or ₹94 works. At ₹92 they '
        'wait. SL-M can take the available ₹92 bid.',
    example:
        'You place a limit order for five shares at ₹40. While the lowest '
        'offer is ₹42, the order waits. A seller then accepts your ₹40 bid for '
        'two shares. That fill costs ₹80 before fees. Three shares are still '
        'unfilled.',
    pitfall:
        'A trigger activates an order. A sell limit of ₹94 can still wait '
        'after a ₹95 trigger if the best buyer offers only ₹92.',
    sources: [_orders],
  ),
  Guide(
    'trading_day',
    'When will my shares arrive?',
    'You buy five shares on Friday. Does T+1 mean Saturday?',
    'Clearing works out who owes cash and who owes shares. Settlement '
        'transfers them. In T+1, T is the trade date and +1 means the next '
        'business day open for settlement.',
    'T is the day you trade, and T+1 is the next business day on which '
        'settlement happens.',
    'demat',
    number: 8,
    activityTitle: 'Trace a trade to settlement',
    simple:
        'You agree on the sale first. The money and the shares change hands '
        'later.',
    deeper:
        'The trading day has a few stages. Before the market opens, there’s '
        'a pre-open session that helps find a fair opening price. During '
        'trading, circuit breakers can pause the market. After the trade, '
        'settlement happens on whichever cycle applies to that trade.',
    study: Study.timeline(
      'A Friday trade with a Monday holiday',
      [
        ('Friday · T', 'You buy five shares at ₹80 each, or ₹400 before fees.'),
        ('Weekend', 'Saturday and Sunday are closed for settlement.'),
        ('Monday', 'A settlement holiday means the count still waits.'),
        (
          'Tuesday · T+1',
          'Settlement reopens. You receive the shares and the seller receives ₹400.',
        ),
      ],
      'In a week when Monday is open, the same Friday trade would settle on Monday.',
      lead: true,
    ),
    prediction: 'Which stage fixes the price of the trade, and when do the shares move?',
    activity:
        'Pre-open. The exchange collects buy and sell orders to work out an '
        'opening price.\n\n'
        'Regular session. Two orders match for five shares at ₹80 each.\n\n'
        'Possible pause. A market-wide circuit breaker can halt trading. A '
        'price band limits the permitted prices for an individual share.\n\n'
        'Close. The regular session ends and the exchange calculates the '
        'closing price.\n\n'
        'T+1. The buyer receives five shares and the seller receives ₹400 '
        'before costs. If Monday is a holiday, Tuesday could be the next '
        'settlement day.',
    example:
        'A Friday trade for five shares at ₹80 creates a ₹400 purchase before '
        'fees. On T+1, skip the weekend. If Monday is open for settlement, the '
        'transfer happens then. If Monday is a holiday and Tuesday is open, it '
        'moves to Tuesday.',
    pitfall:
        'Holidays can push the date back. Some eligible trades can use an '
        'optional same-day cycle called T+0.',
    checkedOn: '2026-12-16',
    sources: [_settlement, _sameDay],
  ),
  Guide(
    'long_short',
    'Who gains when the price rises?',
    'One person owns a share. Another owes a share. The same ₹10 rise '
        'affects them in opposite ways.',
    'Buying and holding a share gives you a long position. Selling a share '
        'you don’t own creates a short position. Here the short seller borrows '
        'a share, sells it and later buys one back to return it.',
    'A price rise helps the person who is long and hurts the person who is '
        'short.',
    'holding_styles',
    number: 9,
    activityTitle: 'Compare long and short positions',
    simple:
        'A higher price helps you if you own a share and hurts you if you owe '
        'one.',
    deeper:
        'A long position bought entirely with cash can lose the amount paid if '
        'the price falls to zero. A short seller could face a buyback price '
        'many times the original sale price. Borrowing charges can add to that '
        'cost.',
    study: Study.compare(
      'A ₹10 price rise',
      [
        ('Long · buy first', '₹110 − ₹100\n+₹10'),
        ('Short · sell first', '₹100 − ₹110\n−₹10'),
      ],
      'The long position gains ₹10, while the short seller must spend '
          '₹10 more to buy back the share.',
      intro:
          'Both positions open at ₹100 and close at ₹110. We leave out costs.',
    ),
    prediction:
        'What happens to each position if the price falls to ₹90 instead?',
    activity:
        'Move the price either side of ₹100. At ₹90 the long side is down ₹10 '
        'and the short side is up ₹10. At ₹100 both are even before costs. '
        'Above ₹100 their positions reverse.',
    example:
        'Say you buy a share at ₹100 and it rises to ₹110. You’re ahead by '
        '₹10. Now imagine someone who sold a share short at ₹100. To buy it '
        'back at ₹110, they pay ₹10 more than they received, before fees.',
    pitfall:
        'Selling short carries delivery obligations. A seller must arrange to '
        'deliver the shares on time, even if buying them back has become '
        'costly.',
    sources: [_shortSelling],
  ),
  Guide(
    'holding_styles',
    'What changes when I hold a share overnight?',
    'You pay ₹100 for a share. It closes at ₹103. Is the ₹3 gain yours to keep?',
    'An intraday trade opens and closes within one trading day. In a delivery '
        'purchase, you take ownership of the shares at settlement. Holding them '
        'overnight exposes you to a gap between the closing price and the next '
        'opening price.',
    'Holding a share overnight means you take on the risk of a gap.',
    'trading_day',
    number: 10,
    activityTitle: 'Compare holding periods',
    simple:
        'You can keep holding after the market opens. Your shares may already '
        'be worth more or less than at yesterday’s close.',
    deeper:
        'A swing trade may last a few sessions. A positional trade may last '
        'weeks or longer. Both can span nights when new information changes '
        'what buyers and sellers are willing to pay.',
    study: Study.compare(
      'One purchase, two choices',
      [
        ('Sell at the close', '₹103 − ₹100\n+₹3'),
        ('Hold until morning', '₹96 − ₹100\n−₹4'),
      ],
      'The sale earns ₹3 before costs. If you held on, the share is '
          'worth ₹4 less than you paid.',
      intro: 'Overnight news takes the opening price down to ₹96.',
      lead: true,
    ),
    prediction:
        'Which of these three holding periods avoids the overnight gap?',
    activity:
        'Compare three timelines. The intraday example ends within one '
        'session, the swing example spans five sessions and the positional '
        'example spans thirty. The longer two cross several nights. Actual '
        'holding times vary.',
    example:
        'You buy at ₹100 and the share closes at ₹103. A sale at ₹103 earns ₹3 '
        'before costs. If you hold and the next open is ₹96, the overnight gap '
        'is ₹7 down. Your holding is now worth ₹4 less than you paid.',
    pitfall:
        'The overnight gap is ₹7 down from the ₹103 close. Your loss is '
        '₹4 because your own starting point was ₹100.',
  ),
  Guide(
    'candlesticks',
    'What can one candle on a chart tell me?',
    'A share opened at ₹100 and closed at ₹106. Did it hit the high or '
        'the low first?',
    'A candlestick summarises one period, such as a day. Its body connects the '
        'opening and closing prices. Thin lines called wicks extend to the high '
        'and low. If the open or close is already at an extreme, that end needs no '
        'wick.',
    'Read the body first to see where the day started and finished. Then read '
        'the wicks to see the full range.',
    'price_path',
    number: 11,
    activityTitle: 'Build a candle',
    simple: 'The thick part shows where trading started and where it ended.',
    deeper:
        'A long wick tells you the price touched that level at some point. It '
        'doesn’t tell you how long the price stayed there, or whether the '
        'high or the low came first. The body only links the opening price '
        'and the closing price.',
    study: Study.evidence(
      'Two paths make the same candle',
      [
        ('High first', '₹100 → ₹110 → ₹96 → ₹106'),
        ('Low first', '₹100 → ₹96 → ₹110 → ₹106'),
      ],
      'Both candles have a ₹6 body and a ₹14 range, with a ₹4 wick at each end.',
    ),
    prediction:
        'What happens to the body if you bring the close down to the open?',
    activity:
        'Set the close equal to the open and the body becomes a flat line. '
        'Move the close below the open to make a down candle.\n\n'
        'Bring the high to the top of the body and the upper wick disappears. '
        'Try the same with the low, then replay the two possible paths.',
    example:
        'Compare two paths. One goes ₹100 → ₹110 → ₹96 → ₹106. The other goes '
        '₹100 → ₹96 → ₹110 → ₹106. Both make the same candle with a ₹6 body '
        'and a ₹14 range. Only the order of the moves changed.',
    pitfall:
        'A wick can record a single brief trade. Its length tells you nothing '
        'about how long the price stayed there.',
  ),
  Guide(
    'support_trend',
    'Why do chart lines change when I zoom out?',
    'Two readers draw different lines on the same share chart. Which '
        'prices did each of them use?',
    'Support is an area where earlier declines paused. Resistance is an '
        'area where earlier rises stalled. A trend describes the overall '
        'direction during the time you chose.',
    'Check which dates and turning points support a line before drawing '
        'conclusions from it.',
    'news_gaps',
    number: 12,
    activityTitle: 'Compare two chart ranges',
    simple: 'A line on an old chart can’t tell you where a fall will stop.',
    deeper:
        'Four closes of ₹100, ₹104, ₹102 and ₹108 show a rise of ₹8 overall. '
        'Looking only at the second and third closes shows a ₹2 fall. Check '
        'the dates before comparing trend lines.',
    study: Study.evidence('Marking the same price history', [
      (
        'Recent turns',
        'The latest two lows are ₹98 and ₹101. One reader marks support near ₹98.',
      ),
      (
        'Wider range',
        'An earlier low of ₹92 comes into view. The other reader marks that level.',
      ),
    ], 'Each line reflects a choice about which lows to include.'),
    prediction:
        'Compare both ranges, then reveal the next two prices. '
        'Does either support line hold?',
    activity:
        'Compare the recent turns with the wider view. The recent lows suggest '
        'support near ₹98. Including older lows moves it towards ₹92. The two '
        'views also put resistance at different prices.\n\nReveal ₹113 and '
        '₹88. Which of your lines did the new prices cross?',
    example:
        'The price bounced at ₹99 and again at ₹101. A line at ₹100 roughly '
        'marks that area. But the next price could still fall to ₹96, '
        'straight through the line.',
    pitfall:
        'A past turning point gives no guarantee that the next fall '
        'will stop there.',
  ),
  Guide(
    'news_gaps',
    'How can a price jump overnight?',
    'The bakery reports higher costs after trading ends. Could the next '
        'trade happen at a much lower price?',
    'News can change what buyers and sellers are willing to accept while '
        'the market is closed. The jump from the previous close to the next '
        'opening price is called an overnight gap.',
    'When new orders meet, a price can skip over many levels without trading '
        'at any of them.',
    'gap_stop',
    number: 13,
    activityTitle: 'Follow an overnight gap',
    simple:
        'If nobody trades in between, the price can skip straight to a new '
        'level.',
    deeper:
        'A headline often leaves out the details and assumptions in the '
        'company’s actual filing. The opening price comes from many buyers '
        'and sellers at once, so one announcement may explain only part of '
        'the move.',
    study: Study.ledger(
      'Measuring a gap down',
      [
        ('Previous close', '₹100'),
        ('Next open', '₹94'),
        ('Change', '₹94 − ₹100 = −₹6'),
        ('Percentage change', '−₹6 ÷ ₹100 × 100 = −6%'),
      ],
      'The gap is measured from the previous close, so ₹6 here means a 6% drop.',
    ),
    prediction: 'Look for a trade at ₹97. Did anyone have to pay that price?',
    activity:
        'At the close, the last trade in this example is ₹100. After hours, '
        'the bakery reports an unexpected rise in costs. Some buyers lower '
        'their offers. At the next open, a buyer and seller agree at ₹94. No '
        'trade took place at ₹97.',
    example:
        'The first trade at ₹94 is ₹6 below yesterday’s ₹100 close. Divide ₹6 '
        'by ₹100 to get a 6% gap down. A buyer waiting for the first trade at '
        '₹97 may never see one.',
    pitfall:
        'Check the company’s filing to see what it actually reported. Even an '
        'accurate headline can leave out details that affected orders.',
  ),
  Guide(
    'indices',
    'Why did my share fall when the index went up?',
    'In a basket worth ₹100, one share rises 10% and another falls 10%. '
        'Will the moves cancel out?',
    'An index such as the Nifty 50 tracks a basket of shares using set rules. '
        'Each company’s weight tells you how much its return counts. A 1% move in '
        'a company with twice the weight has twice the effect.',
    'The bigger a company’s weight in the index, the more its price move '
        'matters to the index.',
    'diversification',
    number: 14,
    activityTitle: 'Change the index weights',
    simple:
        'When one company counts for much more, it can pull the whole group '
        'up on its own.',
    deeper:
        'To work out how an index moved, you take each company’s return, '
        'multiply it by that company’s share of the basket, and add them up. '
        'Also, a price index can be different from a total return index, '
        'which includes dividends too.',
    study: Study.ledger(
      'Inside a ₹100 basket',
      [
        ('A · ₹80 rises 10%', '+₹8'),
        ('B · ₹20 falls 10%', '−₹2'),
        ('Basket change', '+₹6'),
      ],
      'Company A carries 80% of the weight, so its gain lifts the whole '
          'basket to ₹106 even as B falls.',
      lead: true,
    ),
    prediction: 'Find the weight for A that leaves the basket at exactly ₹100.',
    activity:
        'Start with ₹100. At 50% in each company, the ₹5 gain and ₹5 loss '
        'cancel out. Give A more than half and the group rises. Give B more '
        'than half and it falls.',
    example:
        'Imagine a ₹100 basket. Of that, ₹80 is in company A, which rises '
        '10%, so it gains ₹8. The other ₹20 is in company B, which falls 10%, '
        'so it loses ₹2. The gain of ₹8 is bigger than the loss of ₹2, so the '
        'basket goes up by ₹6 even though B fell.',
    pitfall:
        'An index can rise even when most of its shares fall. A few large '
        'gains in heavily weighted companies can outweigh many small losses.',
  ),
  Guide(
    'market_cap',
    'How do I compare company sizes?',
    'A share in company A costs ₹20. A share in B costs ₹50. Which company '
        'has the higher market value?',
    'Market capitalisation, or market cap, measures the market value of a '
        'company’s outstanding shares. For one class of shares, multiply the '
        'price of one share by the total number of shares.',
    'To compare company sizes, multiply the price by the number of shares. '
        'Don’t compare share prices alone.',
    'indices',
    number: 15,
    activityTitle: 'Compare company values',
    simple: 'Count all the shares, then multiply by the price of one.',
    deeper:
        'A split can double the number of shares and halve the adjusted price. '
        'The two changes cancel in the multiplication, so the split alone '
        'leaves market cap unchanged.',
    study: Study.compare('Count the shares in each company', [
      ('A · 100 shares', '100 × ₹20\n₹2,000'),
      ('B · 20 shares', '20 × ₹50\n₹1,000'),
    ], 'A has the lower share price and twice the market cap.'),
    prediction: 'How many ₹50 shares would give B the same market cap as A?',
    activity:
        'Change B’s share count. With fewer than 40 shares it’s smaller by '
        'market cap. At 40 it matches A because 40 × ₹50 = ₹2,000. Above 40 '
        'it’s larger.',
    example:
        'Company A has 100 shares priced at ₹20, so its market cap is ₹2,000 '
        '(100 × ₹20). Company B has 20 shares priced at ₹50, so its market '
        'cap is ₹1,000 (20 × ₹50). Even though B’s share price is higher, A '
        'is the larger company by market value.',
    formula: 'Market cap = price per share × number of shares outstanding',
    pitfall:
        'Market cap measures the market value of the shares only. What the '
        'company owes also matters when you want to value the whole business.',
  ),
  Guide(
    'sectors',
    'Why can the same news affect a whole sector?',
    'Fuel goes up by ₹2 a litre. Will two airlines see the same increase '
        'in their bills?',
    'A sector groups businesses that do similar work. They may share costs '
        'or depend on similar customers. A change in a shared cost can affect '
        'each business differently.',
    'A shared cost can affect several companies, but each by a different '
        'amount.',
    'correlation',
    number: 16,
    activityTitle: 'Compare two fuel bills',
    simple: 'Businesses that do similar work can run into the same problem.',
    deeper:
        'Two airlines may have bought fuel in advance in different quantities '
        'and at different prices. So the same change can hit their costs at '
        'different times and by different amounts.',
    study: Study.scale(
      'Extra cost at ₹2 more per litre',
      [('Airline A · 100 litres', '₹200'), ('Airline B · 50 litres', '₹100')],
      'A buys twice as much fuel, so the increase costs it twice as much.',
      values: [200, 100],
      lead: true,
    ),
    prediction: 'Raise the extra cost to ₹4 a litre. How much more will each airline pay?',
    activity:
        'Compare the bills as the extra cost per litre changes. At zero '
        'neither bill rises. At ₹4 per litre, A pays ₹400 extra and B pays '
        '₹200 extra. A uses twice as many litres throughout.',
    example:
        'Fuel becomes ₹2 more expensive per litre. An airline that uses 100 '
        'litres pays ₹200 more (₹2 × 100). Another airline that uses 50 '
        'litres pays ₹100 more (₹2 × 50). Same news, different bills.',
    pitfall:
        'Different contracts, or different ticket prices, can soften the '
        'impact for one company more than the other.',
  ),
  Guide(
    'index_investing',
    'What does a regular fund payment buy?',
    'You put ₹500 into an index fund each month. Will you always get '
        'the same number of units?',
    'An index fund aims to track an index by holding a similar basket in '
        'similar proportions. A systematic investment plan (SIP) invests a fixed '
        'amount on a schedule. Divide each payment by the unit price on that '
        'date to see how many units it buys.',
    'The fund decides what you own, and the SIP decides when your money goes '
        'in.',
    'indices',
    number: 17,
    activityTitle: 'Compare two fund purchases',
    scene: (
      'You put in ₹500 each time. The price per unit falls from ₹25 to ₹20.',
      'Compare the two purchases',
    ),
    simple: 'A fixed amount buys more units when each unit costs less.',
    deeper:
        'At each purchase, divide the amount invested by the price per unit. '
        'To find your average cost later, divide everything you paid by the '
        'total units bought. A simple average of the two prices gives each '
        'purchase equal weight even when you bought different quantities.',
    study: Study.ledger(
      'Two payments of ₹500',
      [
        ('First · ₹500 ÷ ₹25', '20 units'),
        ('Second · ₹500 ÷ ₹20', '25 units'),
        ('Total for ₹1,000', '45 units'),
      ],
      'The second payment buys five more units, bringing the average cost '
          'to ₹1,000 ÷ 45, or about ₹22.22 per unit before charges.',
    ),
    prediction: 'How many units does each payment buy?',
    activity:
        'The second time, you get five more units. Each unit costs ₹5 less.',
    example:
        '₹500 at ₹25 buys 20 units. Another ₹500 at ₹20 buys 25. You now hold '
        '45 units for ₹1,000. Your average cost is ₹1,000 ÷ 45, about ₹22.22 '
        'per unit before charges.',
    pitfall:
        'Costs can leave a fund a bit behind its index, and a regular '
        'schedule can’t stop you from making a loss.',
    sources: [_indexFunds, _regularInvesting],
  ),
  Guide(
    'corporate_actions',
    'Did a share split halve my money?',
    'Your share price drops from ₹200 to ₹100 on the day of a split. '
        'What happened to your holding?',
    'In a two-for-one split, every share becomes two. Both your share count '
        'and the company’s total double, so your ownership percentage stays the same.',
    'A split changes the share count and adjusted price while preserving your '
        'ownership percentage.',
    'shares',
    number: 18,
    activityTitle: 'Trace a stock split',
    simple:
        'Cutting each slice in half doubles the pieces without changing the '
        'size of the pizza.',
    deeper:
        'In a two-for-one split, the adjusted price is halved because there '
        'are now twice as many shares. If you compare the old, unadjusted '
        'price with the new price, it can look like a loss, but it isn’t one.',
    study: Study.compare(
      'Your stake before and after the split',
      [
        ('Before · 10 of 100', '10 × ₹200\n₹2,000'),
        ('After · 20 of 200', '20 × ₹100\n₹2,000'),
      ],
      'You still own 10% of the company, worth ₹2,000 before any market move.',
      lead: true,
    ),
    prediction:
        'Follow just one ₹200 share. How much is each new share worth '
        'after the split alone?',
    activity:
        'Compare the holding before and after. Before, 1 × ₹200 = ₹200. '
        'After, 2 × ₹100 = ₹200. The split alone changes how that total is '
        'divided.',
    example:
        'You own 10 of 100 shares at ₹200 each. After a two-for-one split you '
        'own 20 of 200 at an adjusted ₹100 each. Both holdings represent 10% '
        'of the business and a total value of ₹2,000 before any market move.',
    pitfall:
        'Check whether a chart adjusts earlier prices for splits. An '
        'unadjusted chart can make a two-for-one split look like a 50% loss.',
  ),
  Guide(
    'bonus_issue',
    'Do bonus shares make me richer?',
    'Your company announces a one-for-two bonus. What does that mean for '
        'your 12 shares?',
    'A bonus issue gives eligible owners extra shares at no charge. The '
        'ratio tells you how many new shares you get for the ones you already '
        'hold.',
    'More shares on their own don’t create more value.',
    'corporate_actions',
    number: 19,
    activityTitle: 'Count the bonus shares',
    simple: 'Everyone gets extra shares in the same proportion.',
    deeper:
        'With a one-for-two bonus, every two shares bring one more. If your '
        'holding of two was worth ₹120, the same value spread over three '
        'shares works out to a theoretical ₹40 per share.',
    study: Study.sequence(
      'One new share for every two',
      [
        ('Start with 12 shares', 'At ₹60 each, your holding is worth ₹720.'),
        (
          'Count the pairs',
          '12 ÷ 2 gives six pairs, so you receive six extra shares.',
        ),
        (
          'Adjust the price',
          'You now have 18 shares. ₹720 ÷ 18 gives ₹40 each.',
        ),
      ],
      'Your ownership percentage stays the same because everyone’s share count '
          'grew in the same proportion.',
    ),
    prediction:
        'Now try a one-for-one bonus on two shares worth ₹60 each. '
        'What happens to the total value before the market moves?',
    activity:
        'Compare 2 × ₹60 with 4 × ₹30. You have twice as many shares after a '
        'one-for-one bonus, and the same ₹120 is spread over all four.',
    example:
        'You hold 12 shares at ₹60. A one-for-two bonus gives you 12 ÷ 2 = 6 '
        'extra shares. Spread the same ₹720 value over 18 shares to get a '
        'theoretical ₹40 per share. Everyone’s count grew in the same '
        'proportion, so your ownership percentage is unchanged.',
    pitfall:
        'A bonus adds new shares, while a split divides the existing ones. '
        'Neither one guarantees what the share price will do next.',
  ),
  Guide(
    'dividend',
    'What happens when I receive a dividend?',
    'You receive ₹30 without selling any shares. Are you ₹30 better off?',
    'A cash dividend is money a company pays its shareholders. To see '
        'how you did, add the cash you received to the current value of '
        'your shares and compare that total with your starting value.',
    'Add the dividend to the change in your holding’s value to measure the '
        'combined result.',
    'bonus_issue',
    number: 20,
    activityTitle: 'Add up the shares and cash',
    simple: 'The company sends some of its cash to its owners.',
    deeper:
        'Whether you receive a dividend depends on the company’s record date '
        'and on the settlement schedule. A dividend paid in the past doesn’t '
        'promise that another one will follow.',
    study: Study.ledger(
      'If the share price falls to ₹26',
      [
        ('10 shares at ₹26', '₹260'),
        ('₹3 dividend × 10', '+₹30'),
        ('Combined value', '₹290'),
      ],
      'Even with the dividend, you’re ₹10 below the original ₹300 before tax.',
      intro: 'You started with 10 shares worth ₹30 each, or ₹300 in all.',
    ),
    prediction:
        'Try a smaller drop from ₹30 to ₹27. What does the same dividend '
        'bring your total to?',
    activity:
        'Before the dividend, your ten shares are worth ₹300. If the price '
        'adjusts by exactly ₹3 per share, you have ten at ₹27 plus ₹30 cash. '
        'That’s ₹270 + ₹30 = ₹300 before tax and other changes.',
    example:
        'Ten shares initially worth ₹30 each fall to ₹26 each. Add the ₹30 '
        'dividend to your ₹260 holding. The combined value is ₹290 before tax, '
        '₹10 below the initial ₹300 despite the cash payment.',
    pitfall:
        'After paying, the company has less cash, so the share price can '
        'adjust too.',
  ),
];
