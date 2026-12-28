part of 'learning_catalog.dart';

const _derivativesGuides = [
  Guide(
    'futures_options',
    'What does a futures contract commit me to?',
    'A futures buyer and seller agree on the same price. Who gains when it falls?',
    'A futures contract sets a price and quantity for an asset or index. '
        'Both sides have obligations while the contract remains open. Its terms '
        'specify how it settles at expiry.',
    'In futures, both sides have a duty until the position is closed or '
        'settled.',
    'option_label',
    number: 61,
    activityTitle: 'Compare buyer and seller',
    simple: 'Both sides make a promise about a price in the future.',
    deeper:
        'In futures, both the buyer and the seller have obligations. Options '
        'are different: an option buyer pays for a right, while the seller '
        'takes on the matching duty.',
    study: Study.compare(
      'When ₹100 falls to ₹94',
      [
        ('Buyer', '−₹6 per unit\n−₹120 in all'),
        ('Seller', '+₹6 per unit\n+₹120 in all'),
      ],
      'Multiply the ₹6 move by 20. The buyer and seller have opposite results before costs.',
      intro: 'This fictional futures contract covers 20 units.',
    ),
    prediction:
        'Now compare one unit at ₹106. Which side gains when the price rises?',
    activity:
        'Compare both sides for one unit. At ₹94 the buyer loses ₹6 and '
        'the seller gains ₹6. At ₹106 the buyer gains ₹6 and the seller loses '
        '₹6. At ₹100 both are even before costs. These are total price '
        'effects, leaving aside when money moves.',
    example:
        'A futures contract covers 20 units at ₹100 each. At a final price of '
        '₹94, the buyer loses ₹6 per unit. That is ₹6 × 20 = ₹120. The seller '
        'gains the same ₹120 before costs, counting all daily settlements '
        'together.',
    pitfall:
        'You may have to pay for losses along the way, even before the '
        'contract ends.',
    checkedOn: '2026-12-16',
    sources: [_terms, _mtm],
  ),
  Guide(
    'mark_to_market',
    'Why did my futures balance change overnight?',
    'Your futures position is still open, yet your balance has already changed.',
    'This daily adjustment is called mark-to-market. The first settlement '
        'measures the change from your trade price. Each later settlement '
        'measures only the change since the previous one.',
    'Every day’s settlement price becomes the starting point for the next '
        'day.',
    'leverage_lots',
    number: 62,
    activityTitle: 'Track two daily settlements',
    simple:
        'After the first day, only the price change since the previous '
        'settlement counts.',
    deeper:
        'A seller has the opposite price exposure. A ₹3 fall earns the seller '
        '₹3 per unit before costs. The next day starts at the new settlement '
        'price for both sides, so neither counts the first move twice.',
    study: Study.timeline(
      'Two days with ten units',
      [
        ('Buy at ₹100', 'The trade price sets the first starting point.'),
        (
          'Day 1 · Settle at ₹97',
          'A ₹3 fall on ten units costs the buyer ₹30.',
        ),
        ('Day 2 · Start at ₹97', 'Settlement at ₹99 adds ₹2 × 10 = ₹20.'),
      ],
      'Together the two days give −₹30 + ₹20 = −₹10 before costs.',
      lead: true,
    ),
    prediction:
        'Try ₹100 for day two. How much of the day-one loss does that recover?',
    activity:
        'Follow ten units. On day one each loses ₹3, for a ₹30 loss. Move the '
        'second settlement above ₹97 and you recover ₹10 for each ₹1 rise. At '
        '₹97 the day adds nothing. Below ₹97 you lose more.',
    example:
        'You buy ten units at ₹100. Day one settles at ₹97, a ₹30 loss. Day '
        'two settles at ₹99, a gain of ₹2 × 10 = ₹20. The two days together '
        'give −₹30 + ₹20 = −₹10 before costs.',
    formula:
        'Daily result for a buyer = (settlement price − starting price) × '
        'units\nThe starting price is the trade price on day one and the '
        'previous settlement after that.',
    pitfall:
        'While your position is open, you may need to put in more money '
        'before the contract ends.',
    checkedOn: '2026-12-16',
    sources: [_mtm],
  ),
  Guide(
    'call_put',
    'What do a call and a put actually let me do?',
    'A buyer pays a premium to secure a right. Which right depends on the option type.',
    'A call gives the right to buy '
        'and a put gives the right to sell at the agreed strike price. The seller '
        'takes on the matching obligation. The contract sets when exercise occurs '
        'and how settlement works.',
    'A call locks in a price to buy at, and a put locks in a price to sell at.',
    'option_payoff',
    number: 63,
    activityTitle: 'Compare calls and puts',
    simple: 'A call lets you buy. A put lets you sell.',
    deeper:
        'Suppose you hold a put with a ₹100 price. If the underlying ends at '
        '₹90 at expiry, the put is worth ₹10. If you paid a ₹4 premium, '
        'you’re left with ₹6, before other costs. The seller of an option '
        'can lose much more than the premium they collected.',
    study: Study.compare(
      'Two rights at a ₹100 strike',
      [
        ('Call · Buy at ₹100', 'At ₹110, the right is worth ₹10.'),
        ('Put · Sell at ₹100', 'At ₹90, the right is worth ₹10.'),
      ],
      'Each buyer in these two examples paid ₹4 per unit. A ₹10 payoff leaves ₹6 before other costs.',
      intro: 'Compare two different prices at expiry.',
    ),
    prediction:
        'A call has a ₹100 strike and costs ₹4. If the share ends at ₹110, '
        'what is the buyer’s result per unit?',
    activity:
        'Call. At ₹110, buying for ₹100 has a ₹10 advantage. After ₹4 '
        'premium, the buyer gains ₹6 and the seller loses ₹6.\n\n'
        'Put. At ₹90, selling for ₹100 gives the same ₹10 advantage. After '
        'premium the buyer gains ₹6 and the seller loses ₹6. At ₹100 neither '
        'right has a price advantage. Each buyer loses the ₹4 paid and each '
        'seller keeps ₹4 before other costs.',
    example:
        'You pay ₹4 per unit for a call that lets you buy at ₹100. At expiry '
        'the price is ₹110, so that right is worth ₹110 − ₹100 = ₹10. After '
        'subtracting the ₹4 you paid, you’re left with ₹6.',
    pitfall:
        'An option seller has a duty to fulfil the contract if the buyer’s '
        'right is exercised. Exercise at expiry can require payment or delivery.',
    checkedOn: '2026-12-16',
    sources: [_terms],
  ),
  Guide(
    'option_label',
    'How do I read an option label?',
    'You see a name, a date, a price and two letters all squeezed into one '
        'line. What are they telling you?',
    'Read the action and underlying first. Then match the expiry, strike '
        'and option type. CE means a call and PE means a put.',
    'Always read the underlying, expiry, strike and type together.',
    'futures_options',
    number: 64,
    activityTitle: 'Decode an option label',
    simple: 'Read the name, the end date, the fixed price and the type.',
    deeper:
        'A short label may show only the expiry month. Check the exchange’s '
        'contract specifications for the exact expiry date, year and lot size. '
        'Two contracts can share a strike and still expire on different dates.',
    study: Study.evidence(
      'BUY ABC SEP 100 CE',
      [
        ('BUY · ABC', 'Buy an option on the fictional share ABC.'),
        (
          'SEP',
          'It expires in September. Check the exact date and year in the contract.',
        ),
        (
          '100 · CE',
          'A call with a ₹100 strike gives its buyer the right to buy at ₹100.',
        ),
      ],
      'The premium is quoted separately. At ₹6 per unit, a lot of 20 costs ₹120 before charges.',
      lead: true,
    ),
    prediction:
        'Which part changes if you need a right to sell instead of a right to '
        'buy?',
    activity:
        'BUY means you’re buying the right. Someone opening a short option '
        'position by selling takes on the duty. ABC is the fictional share. '
        'SEP tells you the expiry month. Check the contract for the exact '
        'date and year. 100 is the ₹100 strike. CE gives a buying right. '
        'Change it to PE for a selling right.\n\n'
        'The separate ₹6 per unit is the premium. Check the lot size to find '
        'how many units the contract covers.',
    example:
        '“BUY ABC SEP 100 CE” means buying a call on the fictional share ABC '
        'with a September expiry and ₹100 strike. At a premium of ₹6 per unit, '
        'a sample lot of 20 costs ₹120 before charges. The 100 in the label is '
        'the strike.',
    pitfall:
        'The strike is not the same as the premium you pay. And contracts '
        'with different expiry dates can have different prices.',
    checkedOn: '2026-12-16',
    sources: [_terms],
  ),
  Guide(
    'moneyness',
    'How much of an option’s price is intrinsic value?',
    'A call lets you buy below the current price. How much of its premium pays for that advantage?',
    'For a call, subtract the strike from the share price. For a put, '
        'reverse the subtraction. Intrinsic value stops at zero. When the '
        'price equals the strike, both options are at the money.',
    'Compare the strike with the current price first, then look at how the '
        'premium compares.',
    'option_payoff',
    number: 65,
    activityTitle: 'Break down a premium',
    scene: (
      'The right to buy a share for ₹100 costs ₹12. The share is trading at ₹108.',
      'Split the premium',
    ),
    simple:
        'What advantage does the strike offer compared with the share price '
        'now?',
    deeper:
        'An option with positive intrinsic value is in the money. If the '
        'strike gives a worse price than the market, it is out of the money. '
        'At a share price of ₹92, a ₹100 put has ₹8 of intrinsic value and the '
        '₹100 call has zero.',
    study: Study.ledger(
      'Inside a ₹12 call premium',
      [
        ('Share price', '₹108'),
        ('Strike', '₹100'),
        ('Intrinsic value', '₹108 − ₹100 = ₹8'),
        ('Time value', '₹12 − ₹8 = ₹4'),
      ],
      'The call saves ₹8 on the purchase. The other ₹4 is time value. '
          'A put at the same strike has no intrinsic value because you could '
          'sell for more in the market.',
    ),
    prediction: 'How much of the ₹12 is left after you account for the saving on the share?',
    activity:
        'The gap between the share price and ₹100 accounts for ₹8 of the ₹12. '
        'The other ₹4 is for the time still left.',
    example:
        'Compare a ₹100 call and a ₹100 put when the share is at ₹108. Buying '
        'at the strike saves ₹8, while selling at the strike gives no '
        'advantage. The call has ₹8 intrinsic value and the put has ₹0. A ₹12 '
        'call premium therefore includes ₹4 of time value.',
    pitfall:
        'Even when there’s a price advantage, it can still be smaller than '
        'the premium you paid.',
  ),
  Guide(
    'option_payoff',
    'How can a call pay out and still lose money?',
    'A call can finish above the strike without earning back its premium.',
    'The payoff is the value of the option at expiry. Subtract the premium to '
        'find the buyer’s result before charges. A call breaks even at the strike '
        'plus the premium. A put breaks even at the strike minus the premium.',
    'Your break-even price includes the premium.',
    'time_decay',
    number: 66,
    activityTitle: 'Find the break-even price',
    simple:
        'The buyer breaks even when the option’s value at expiry covers the '
        'premium before charges.',
    deeper:
        'For a ₹100 put bought for ₹4, the share must finish at ₹96 for the '
        'payoff to cover the premium exactly. A finish at ₹90 gives a ₹10 '
        'payoff and ₹6 profit per unit before charges.',
    study: Study.ledger(
      'Expiry at ₹104',
      [
        ('Payoff', '₹104 − ₹100 = ₹4'),
        ('Premium paid', '−₹6'),
        ('Buyer’s result', '−₹2 per unit'),
      ],
      'At ₹106 the payoff reaches ₹6. That covers the premium exactly, before charges.',
      intro: 'The strike is ₹100 and the premium is ₹6 per unit.',
      lead: true,
    ),
    prediction: 'Move the final price past ₹106. What changes when you switch to a put?',
    activity:
        'For a call with a ₹100 strike and ₹6 premium, a finish at or below '
        '₹100 loses the ₹6. Between ₹100 and ₹106 you recover only part of '
        'it. At ₹106 the result is zero. Above ₹106 there’s a profit.\n\n'
        'Switch to a put with the same terms. It breaks even at ₹94 and '
        'profits below that. Change the strike or premium and watch where the '
        'result crosses zero. The option’s value less the premium is the '
        'buyer’s result per unit.',
    example:
        'A call has a strike of ₹100 and costs ₹6. If the share ends at ₹104, '
        'the payoff is ₹4. After the ₹6 premium, you’re at a ₹2 loss. You '
        'only break even when the share reaches ₹106, because ₹106 − ₹100 = '
        '₹6, which exactly covers the premium.',
    formula:
        'Call payoff = greater of ₹0 and (final price − strike)\nPut payoff = '
        'greater of ₹0 and (strike − final price)\nBuyer’s result per unit '
        'before charges = payoff − premium',
    pitfall:
        'A buyer can lose the whole premium. Delivery duties and costs can '
        'also add to the cash needed at expiry.',
    checkedOn: '2026-12-16',
    sources: [_terms],
  ),
  Guide(
    'time_decay',
    'What happens to an option as time runs out?',
    'A month gives the price much more time to move than a single day does.',
    'Time decay describes the effect of less time remaining before expiry, '
        'holding the other pricing inputs steady. In this example the option loses '
        'time value as the deadline approaches. At expiry only intrinsic value can '
        'remain.',
    'When expiry arrives, there’s no time value left.',
    'moneyness',
    number: 67,
    activityTitle: 'Follow time value to expiry',
    simple: 'Less time means fewer chances for the price to move.',
    deeper:
        'To see what time does by itself, we imagine everything else staying '
        'the same. In a real market, the price of the underlying and the '
        'expected volatility can change too. So an option’s premium can even '
        'rise while time to expiry shrinks.',
    study: Study.timeline(
      'A ₹100 call',
      [
        (
          'Today',
          'A ₹10 premium includes ₹4 of intrinsic value and ₹6 of time value.',
        ),
        (
          'Closer to expiry',
          'Time value falls to ₹2. The call is now worth ₹4 + ₹2 = ₹6.',
        ),
        (
          'At expiry',
          'Time value reaches zero. Only the ₹4 price advantage remains.',
        ),
      ],
      'The next example moves the share to ₹100. What happens to that ₹4 advantage?',
      intro: 'Keep the share price at ₹104 as time passes.',
    ),
    prediction:
        'What’s left at expiry if the share stays exactly at the strike?',
    activity:
        'Thirty days to expiry. With both the share and the call strike at '
        '₹100, the full ₹20 premium in this illustration is time value. '
        'Follow it to zero. It falls faster near the end in this example.\n\n'
        'Compare different share prices. Across ₹60 to ₹140, compare the '
        'sample call price today with its value at expiry. The gap at ₹100 '
        'shows the time value left on the chosen day. At expiry the curves '
        'meet everywhere. Above ₹100 the call still has intrinsic value.',
    example:
        'A call with a ₹100 strike has a ₹10 premium when the share is at '
        '₹104. Of that, ₹4 is intrinsic value and ₹6 is time value. If time '
        'value drops to ₹2 while the share stays at ₹104, the premium becomes '
        '₹6. At expiry the same share price leaves only ₹4.',
    pitfall:
        'The curve in the lab shows one example, where the decay speeds up '
        'near expiry. Other prices and what the market expects can change its '
        'shape.',
  ),
  Guide(
    'implied_volatility',
    'Why might a call get cheaper after big news?',
    'The share price stays still, but uncertainty about the company’s results has eased.',
    'Implied volatility is the level of price variation that makes an option '
        'pricing model match the market premium. It reflects the size of swings '
        'priced into the option. Realised volatility measures how much returns '
        'actually varied over a period.',
    'A higher implied volatility signals larger swings priced into the option. '
        'It gives no direction for the next move.',
    'time_decay',
    number: 68,
    activityTitle: 'Compare option premiums',
    scene: (
      'A call costs ₹8 before the company announces its results. The share stays at ₹100 as the news comes out and uncertainty eases.',
      'Compare premiums',
    ),
    simple: 'People may pay more when they expect a bigger move.',
    deeper:
        'To compare expectations with outcomes, record implied volatility '
        'today and later measure realised volatility over the same horizon on '
        'a comparable basis. The actual swings may be larger or smaller than '
        'the market priced in.',
    study: Study.scale(
      'A ₹3 drop in the premium',
      [('Before results', '₹8'), ('After results', '₹5')],
      'Lower expected volatility could explain part of the drop. Time passed too. To isolate volatility in a model, hold time, price, strike, rates and dividends fixed.',
      values: [8, 5],
    ),
    prediction: 'Can the option price fall while the share stays still?',
    activity:
        'The premium falls from ₹8 to ₹5 while the share stays at ₹100. A drop '
        'in expected volatility could help explain that ₹3 change. Time has '
        'passed too.',
    example:
        'Compare two model scenarios at the same instant. Both calls have a '
        '₹100 share price, ₹100 strike and the same expiry. Keep interest '
        'rates and dividends fixed. The ₹8 premium implies more volatility '
        'than the ₹5 premium. Changing only the premium isolates that '
        'relationship.',
    pitfall:
        'Time passing and other things also move option prices. A change in '
        'premium alone can’t tell you the reason.',
    sources: [_optionPrice],
  ),
  Guide(
    'leverage_lots',
    'How can a ₹1 move in the price affect me so much?',
    'A small deposit can support a much larger futures position.',
    'Each lot has a fixed number of units. Multiply the price by all '
        'your units to get the notional exposure. Margin is the cash or '
        'collateral you set aside. Exposure larger than that deposit creates leverage.',
    'The full number of futures units determines your rupee gain or loss for '
        'each price move.',
    'contract_settlement',
    number: 69,
    activityTitle: 'Change the lot size',
    simple: 'A ₹1 change counts once for every unit in the lot.',
    deeper:
        'An extra lot changes how many units you control. A change to the '
        'margin requirement alone changes the collateral you need, while the '
        'same price movement still produces the same gain or loss on those '
        'units.',
    study: Study.ledger(
      'One lot of 50 units',
      [
        ('Exposure', '50 × ₹100 = ₹5,000'),
        ('Margin at 20%', '₹1,000'),
        ('A ₹1 fall', '−₹50 for the buyer'),
        ('Loss as % of margin', '₹50 ÷ ₹1,000 = 5%'),
      ],
      'The price fell 1%. The loss equals 5% of the deposit because the exposure is five times the margin.',
    ),
    prediction:
        'A buyer has ₹1,000 in margin. What does a ₹50 gain or loss mean '
        'relative to that deposit?',
    activity:
        'Try one lot of 50 units at ₹100 and a sample margin of 20%. A ₹1 '
        'rise gains ₹50 and a ₹1 fall loses ₹50. Either change is 5% of the '
        '₹1,000 deposit.\n\n'
        'Double the lots or units per lot and the rupee effect doubles. '
        'Change only the margin percentage and the deposit changes. The same '
        'units still gain or lose the same ₹50 for a ₹1 move.',
    example:
        'At ₹100 per unit, 50 futures units give ₹5,000 of exposure. With '
        '₹1,000 in margin, that is five times the deposit. A ₹1 fall is 1% of '
        'the price but costs the buyer ₹50, or 5% of the deposit before fees.',
    pitfall:
        'Losses can be bigger than your margin. Lot sizes and margin rules '
        'change, so use the current contract file and margin rules.',
    checkedOn: '2026-12-16',
    sources: [_terms, _margin],
  ),
  Guide(
    'contract_settlement',
    'What might I owe at expiry?',
    'At expiry, check which settlement method your contract requires.',
    'Cash settlement pays the price difference. Physical settlement can '
        'require the buyer to pay for shares in full and the seller to deliver them.',
    'Read the settlement method before you make sense of the amount due.',
    'leverage_lots',
    number: 70,
    activityTitle: 'Compare settlement methods',
    scene: (
      'You exercise two calls. One requires delivery of 20 shares at '
          '₹100 each. The other pays the ₹5 difference per share in cash.',
      'Compare settlement amounts',
    ),
    simple: 'You might have to pay for all the shares.',
    deeper:
        'The cash needed at settlement can differ sharply from the profit or '
        'loss. A buyer who pays for all the shares also receives those shares. '
        'Compare their value with the amount paid and include the premium and '
        'charges when calculating the final result.',
    study: Study.compare(
      'Same payoff, different cash needs',
      [
        ('Delivery', 'Pay ₹2,000\nReceive 20 shares'),
        ('Cash settlement', 'Receive ₹100\nNo shares'),
      ],
      'The shares are worth ₹2,100. Subtract the ₹2,000 paid and the difference is ₹100, before premium and charges.',
      intro: 'Compare two exercised calls covering 20 shares each. The strike is ₹100 and the final price is ₹105.',
    ),
    prediction: 'Which settlement needs the full purchase amount?',
    activity:
        'Taking delivery means paying ₹2,000 for the shares. The cash '
        'difference on its own is only ₹100. Which one applies is set by the '
        'contract.',
    example:
        'An exercised call covers 20 shares at a ₹100 strike when each is '
        'worth ₹105. With delivery, the buyer pays ₹2,000 and receives shares '
        'worth ₹2,100. A comparable cash-settled payoff is just the ₹100 '
        'difference. Both examples leave out the premium and charges.',
    pitfall:
        'A small premium can sit next to a large payment or delivery duty. '
        'Check the contract and your broker’s deadlines.',
    checkedOn: '2026-12-16',
    sources: [_terms, _mtm],
  ),
  Guide(
    'sebi_derivatives',
    'How common were losses in SEBI’s study?',
    'A screenshot of a winning trade leaves out everyone else. Who did the study count?',
    'SEBI counted individual equity derivatives traders active in each '
        'financial year. After costs, 90.9% lost money in FY25 (2024–25) and '
        '87.7% in FY26 (2025–26). The two groups can differ.',
    'Always check the period and the costs behind a loss figure.',
    'sebi_behaviour',
    number: 71,
    activityTitle: 'Compare results after costs',
    simple: 'Most people in this study lost money after costs.',
    deeper:
        'SEBI’s profitability study, dated 20 Aug 2026, measures results '
        'after transaction costs. The gap between the two yearly loss shares '
        'is 3.2 percentage points (90.9% − 87.7%).',
    study: Study.ledger(
      'How costs change the count',
      [
        ('Trading gain', '+₹100'),
        ('Transaction costs', '−₹120'),
        ('Net result', '−₹20'),
      ],
      'The trader made a net loss. Each active trader contributes one result for that year.',
    ),
    prediction:
        'The loss figure fell from FY25 to FY26. How many of every 100 traders '
        'still lost money in FY26?',
    activity:
        'Picture 100 people for each year. In FY25 about 91 of the 100 lost '
        'money after costs. In FY26 about 88 did. Each dot represents one in '
        'a hundred, so the counts are rounded. The exact percentages are '
        '90.9% and 87.7% on the same 0–100% scale.',
    example:
        'Imagine a trader gains ₹100 before costs and pays ₹120 in charges. '
        'The net result is a ₹20 loss. A study counting net losses places this '
        'trader in the loss group even though trading gains were positive.',
    pitfall:
        'The study covers particular traders and particular years. It can’t '
        'tell you your personal odds.',
    checkedOn: '2026-12-16',
    sources: [_sebiProfitability],
  ),
  Guide(
    'sebi_behaviour',
    'Who actually kept making money across five years?',
    'Does a profit over five years mean a profit every year?',
    'SEBI followed people who traded equity derivatives in every year '
        'from FY22 through FY26. In that group, 65.6% lost money every year '
        'and 0.5% made money every year. The remaining traders had mixed results.',
    'Check whether a study counts traders active in every year and whether it '
        'measures yearly or total profits.',
    'survivorship',
    number: 72,
    activityTitle: 'Read the five-year figures',
    simple:
        'Making money over five years doesn’t mean you made money in each '
        'year.',
    deeper:
        'Table 16 in SEBI’s behaviour study (dated 20 Aug 2026) looks at '
        'traders who were present in all five years. The rest of the traders '
        'had a mix of outcomes, so the two percentages don’t have to add up '
        'to 100%.',
    study: Study.evidence(
      'One fictional five-year record',
      [
        ('FY22 to FY24', '+₹100, −₹10, +₹20'),
        ('FY25 to FY26', '−₹30, +₹10'),
        ('All five years', '+₹90 in total, with two losing years'),
      ],
      'This record would count as mixed. A positive total can include losing years.',
      lead: true,
    ),
    prediction:
        'Among 1,000 traders with the study’s proportions, how many would have '
        'made a profit in every year?',
    activity:
        'Out of every 1,000 with the same proportions, 656 would have lost '
        'money every year and 5 would have earned a profit every year. The '
        'remaining 339 would fit neither description. We’ve used 1,000 people '
        'to make the percentages easier to picture. The actual group was '
        'larger.',
    example:
        'Suppose five yearly results were +₹100, −₹10, +₹20, −₹30 and +₹10. '
        'They add to a ₹90 gain, yet two years were losses. This trader would '
        'fit neither the every-year profit group nor the every-year loss '
        'group.',
    pitfall:
        'This group leaves out people who stopped trading or skipped a year.',
    checkedOn: '2026-12-16',
    sources: [_sebiBehaviour],
  ),
];
