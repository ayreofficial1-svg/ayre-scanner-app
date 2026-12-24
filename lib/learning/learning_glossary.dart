import 'dart:async';

import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';

import '../screens/lesson_screen.dart';
import '../theme/app_theme.dart';
import '../widgets/app_haptics.dart';
import '../widgets/ayre_icons.dart';
import '../widgets/ayre_sheet.dart';
import 'learn_art.dart';
import 'learn_design.dart';
import 'learning_repository.dart';

class GlossaryTerm {
  const GlossaryTerm(
    this.name,
    this.definition,
    this.lessonKey,
    this.example, [
    this.aliases = const [],
  ]);

  final String name;
  final String definition;
  final String lessonKey;
  final String example;
  final List<String> aliases;

  Iterable<String> get names => [name, if (label != name) label, ...aliases];

  // Keep historical bookmark IDs while displaying the same terms as the lessons.
  String get label => switch (name) {
    'SmartODR' => 'SMART ODR',
    'Split' => 'Stock split',
    'Short' => 'Short selling',
    'Exit call' => 'Exit update',
    'Entry' => 'Entry price',
    'Exit' => 'Exit price',
    'Stop' => 'Stop loss',
    'Weekly Report' => 'Weekly report',
    _ => name,
  };
}

const List<GlossaryTerm> glossaryTerms = [
  GlossaryTerm(
    'Absolute return',
    'Absolute return measures the percentage change over the entire holding period.',
    'absolute_return',
    "₹100 growing to ₹120 is a 20% gain. That’s true whether it took a month or a year.",
  ),
  GlossaryTerm(
    'Annualised return',
    'This is the steady yearly rate that would turn the amount you started with into the amount you ended with. It lets you compare investments that were held for different lengths of time.',
    'annualised',
    'At 10% a year, ₹100 becomes ₹110 after the first year, then ₹121 after the second. The real years may not have gone that smoothly.',
    ['annualized return'],
  ),
  GlossaryTerm(
    'Ask',
    'An ask is the price a seller offers to accept. The lowest current offer is the best ask.',
    'liquidity',
    'A seller offers 10 shares at ₹100 and another offers 20 at ₹102. Only the first 10 are available at the best ask.',
    ['ask price'],
  ),
  GlossaryTerm(
    'Assets',
    'Assets are things a business owns or controls that can help it earn money.',
    'balance_sheet',
    'A shop has a ₹5,000 fridge and ₹2,000 in cash. Both of them are assets.',
    ['asset'],
  ),
  GlossaryTerm(
    'Averaging down',
    'This means buying more of something at a lower price, which brings down your average cost per share.',
    'averaging_down',
    'You buy one share at ₹100 and another at ₹80, so your average cost falls to ₹90. But you now hold two shares, so more of your money is at risk.',
  ),
  GlossaryTerm(
    'Balance sheet',
    'A balance sheet is a snapshot of what a company owns and what it owes on one particular date.',
    'balance_sheet',
    'A company has ₹500 in assets and owes ₹200. On paper, that leaves ₹300 for its owners.',
  ),
  GlossaryTerm(
    'Bid',
    'This is the price a buyer is offering to pay for a share.',
    'liquidity',
    "Two buyers offer ₹98 and ₹99. The best bid is ₹99, because it’s the highest price anyone is offering.",
  ),
  GlossaryTerm(
    'Bonus issue',
    'A company gives its existing shareholders extra shares, in proportion to what they already own.',
    'bonus_issue',
    'In a one-for-one bonus, your 10 shares become 20. The price of each share usually adjusts to reflect the new count.',
    ['bonus shares', 'bonus'],
  ),
  GlossaryTerm(
    'Break-even',
    "This is the point where your result is exactly zero, once you count the amounts in the example. Below it you’re losing, and above it you’re gaining.",
    'option_payoff',
    'You buy a ₹100 call option for ₹5. At expiry, it breaks even if the share is at ₹105, before any other costs.',
    ['break even', 'breakeven', 'break-even price'],
  ),
  GlossaryTerm(
    'Broker',
    'A broker is the firm or person who sends your order to the exchange for you.',
    'match_roles',
    'You ask to buy 20 shares. Your broker sends that order to the exchange so it can be matched with a seller.',
    ['stockbroker'],
  ),
  GlossaryTerm(
    'Brokerage',
    'This is a fee your broker may charge you for making a trade.',
    'cost_drag',
    "You place two orders, and each one costs ₹2 in brokerage. That’s ₹4 in total.",
  ),
  GlossaryTerm(
    'Call option',
    'When you buy a call option, you pay for the right to buy at a set price. Depending on the contract, you may get that right in the form of a cash difference instead.',
    'call_put',
    'You hold a ₹100 call and the share ends at ₹108 at expiry. The call is worth ₹8 per unit, before you subtract the premium you paid.',
    ['call', 'calls', 'CE'],
  ),
  GlossaryTerm(
    'Candle body',
    'The thick part of a candle. It joins the price at the start of the period to the price at the end of it.',
    'candlesticks',
    'A share opens at ₹100 and closes at ₹103. The body of its candle is ₹3 tall.',
    ['body'],
  ),
  GlossaryTerm(
    'Candlestick',
    'A candlestick is one mark on a chart that shows four prices for a period: the first, the highest, the lowest and the last.',
    'candlesticks',
    "A candle opens at ₹100, reaches a high of ₹105 and a low of ₹98, and closes at ₹102. It doesn’t tell you whether the high or the low came first.",
    ['candlesticks', 'candle'],
  ),
  GlossaryTerm(
    'Capital gain',
    "This is the profit you make when you sell an investment. The tax rules for that kind of asset decide exactly how it’s measured.",
    'tax_basics',
    "You buy an investment for ₹80 and sell it for ₹95. That’s a gain of ₹15, before costs or any adjustments.",
    ['capital gains'],
  ),
  GlossaryTerm(
    'Cash flow',
    "This is the cash that actually comes into a business or goes out of it, which isn’t always the same as the sales it has booked.",
    'cash_flow',
    'You send a customer a ₹500 bill in March. If they pay in April, the cash comes in during April.',
  ),
  GlossaryTerm(
    'Cash settlement',
    'In cash settlement, the two sides settle what they owe in money. No shares change hands.',
    'contract_settlement',
    'A cash-settled option is worth ₹5 per unit at expiry. For 10 units, it pays ₹50 before costs.',
    ['cash-settled'],
  ),
  GlossaryTerm(
    'Circuit breaker',
    'This is a rule that pauses trading when the whole market moves up or down by a large enough amount.',
    'trading_day',
    'The index falls sharply during the session. Trading in many shares can be paused until things settle.',
    ['circuit', 'circuits'],
  ),
  GlossaryTerm(
    'Common risk',
    'This is when one event can hurt several of the investments you hold at the same time.',
    'diversification',
    'Your portfolio has five airline shares. Higher fuel costs may hurt all five of them together.',
    ['shared risk'],
  ),
  GlossaryTerm(
    'Compounding',
    'With compounding, each new percentage change applies to the money you have after the previous change, not to the amount you started with.',
    'compounding',
    'You gain 10% twice. ₹100 becomes ₹110 after the first gain, then ₹121 after the second.',
  ),
  GlossaryTerm(
    'Confirmation bias',
    "This is the habit of giving more weight to facts that match what you already believe, and less weight to facts that don’t.",
    'confirmation_bias',
    "You expect a company’s sales to rise, so you only read the reports that agree with you.",
  ),
  GlossaryTerm(
    'Conflict of interest',
    "This is a personal or business interest that could influence someone’s judgement, even if they don’t mean it to.",
    'disclosures',
    'A research analyst writes about a company that also paid the analyst for other work. The analyst has to disclose this.',
    ['conflicts of interest'],
  ),
  GlossaryTerm(
    'Contract note',
    'A contract note is a record your broker gives you. It lists the trades made for you and the charges on them.',
    'personal_results',
    'You expected to pay ₹100 per share, and the note shows ₹101. You can compare the two numbers.',
    ['contract notes'],
  ),
  GlossaryTerm(
    'Corporate action',
    'This is a decision by a company that affects its shares, or the people who own them.',
    'corporate_actions',
    'A two-for-one split turns your 10 shares into 20.',
    ['corporate actions'],
  ),
  GlossaryTerm(
    'Correlation',
    'Correlation measures how closely two sets of returns move together across many periods. It can be positive, negative or near zero.',
    'correlation',
    'If one share usually gains when the other falls, their returns may have negative correlation. One day alone cannot establish the pattern.',
  ),
  GlossaryTerm(
    'Debt',
    'Debt is money that you, or a business, have borrowed and must pay back.',
    'debt',
    'A company borrows ₹500. It now owes ₹500, plus any interest.',
  ),
  GlossaryTerm(
    'Delivery',
    'Delivery is the actual transfer of shares that completes a purchase or a sale.',
    'holding_styles',
    'After the delivery of 12 shares, the buyer can see those shares in their demat account.',
  ),
  GlossaryTerm(
    'Demand',
    'Demand is how much buyers want to buy at a given price.',
    'exchange',
    'Two people each want 10 shares at ₹99. The demand at that price is 20 shares.',
  ),
  GlossaryTerm(
    'Demat account',
    'A demat account is the account that holds your shares in electronic form, so there are no paper certificates.',
    'demat',
    'Once your purchase has settled, your statement shows 12 shares of the company.',
    ['demat'],
  ),
  GlossaryTerm(
    'Derivative',
    'A derivative is a contract whose value depends on something else, such as a share or an index.',
    'futures_options',
    'You hold a contract tied to a share. When that share moves from ₹90 to ₹95, the value of your contract can change too.',
    ['derivatives'],
  ),
  GlossaryTerm(
    'Disclosure',
    'A disclosure is a note that tells you about interests or ties that may matter when you read a report.',
    'disclosures',
    'The author of a report says they own shares in the company they are writing about.',
    ['disclosures'],
  ),
  GlossaryTerm(
    'Diversification',
    "This means spreading your money across investments that face different risks, so one problem doesn’t hurt everything at once.",
    'diversification',
    'You hold five equal investments, and one of them falls 10%. If the other four stay flat, you lose 2% overall.',
  ),
  GlossaryTerm(
    'Dividend',
    'A dividend is a payment that a company makes to its eligible shareholders.',
    'dividend',
    'The company pays ₹3 for each share, and you hold 10 eligible shares. You receive ₹30, before tax.',
    ['dividends'],
  ),
  GlossaryTerm(
    'Drawdown',
    'This is how far your balance has fallen from its highest point.',
    'compounding',
    "Your balance falls from a peak of ₹500 to ₹400. That’s a 20% drawdown.",
  ),
  GlossaryTerm(
    'Entry',
    'This is the price at which you get into a trade. It can also be the price from which a recommendation starts measuring the move.',
    'levels',
    "Your entry price is ₹100, and the price rises to ₹110. That’s a 10% gain, before costs.",
    ['entry price'],
  ),
  GlossaryTerm(
    'EPS',
    'EPS (earnings per share) is the profit that belongs to each ordinary share. It uses the average number of shares over the period.',
    'pe',
    'The company has 100 shares, and the profit for its owners is ₹500. Its earnings per share are ₹5.',
    ['earnings per share', 'profit per share'],
  ),
  GlossaryTerm(
    'Equity',
    'Equity is what a business has left on paper for its owners, after it subtracts everything it owes.',
    'balance_sheet',
    'A company has ₹600 in assets and owes ₹200. That leaves ₹400 in equity.',
    ['shareholders’ equity', "shareholders' equity", 'shareholders equity'],
  ),
  GlossaryTerm(
    'Equity derivatives',
    'These are contracts that follow the value of a share or a share index.',
    'sebi_derivatives',
    'A call option linked to an index and a futures contract on a single share are both equity derivatives.',
    ['equity derivative'],
  ),
  GlossaryTerm(
    'Exchange',
    "An exchange is a market where buyers' and sellers' orders can meet.",
    'exchange',
    'A buyer offers ₹100 and a seller accepts that price. The exchange matches their two orders.',
    ['stock exchange'],
  ),
  GlossaryTerm(
    'Exercise',
    'To exercise an option means to use the right that the option gives its buyer.',
    'contract_settlement',
    'You hold a physically settled call. If you exercise it, you pay the strike price and take the shares.',
    ['exercised'],
  ),
  GlossaryTerm(
    'Exit',
    'The exit price is the price at which a trade actually closed.',
    'levels',
    'Your entry price is ₹100 and your exit price is ₹106. You gain ₹6 a share, before costs.',
    ['exit price'],
  ),
  GlossaryTerm(
    'Exit call',
    'An exit update means the analyst has closed the recommendation. It doesn’t sell your shares.',
    'exit_updates',
    'The analyst closes the recommendation on 5 May. You can check your own sale separately with your broker.',
    ['exit update'],
  ),
  GlossaryTerm(
    'Expectancy',
    'Expectancy is the average result you would get over many tries, based on the chances and amounts you assume.',
    'expectancy',
    'You have an equal chance of a ₹20 gain or a ₹10 loss. On average, that works out to a gain of ₹5, before costs (half of ₹20 is ₹10, half of ₹10 is ₹5, and ₹10 minus ₹5 is ₹5).',
  ),
  GlossaryTerm(
    'Expiry',
    'Expiry is the date on which a contract ends.',
    'time_decay',
    'A contract label shows SEP, which gives you the month. The full contract spells out the exact day.',
    ['expiry date'],
  ),
  GlossaryTerm(
    'F&O',
    'F&O means futures and options. These are two kinds of contracts that are linked to the prices of shares, indices or other assets.',
    'futures_options',
    'A single share can have both a futures contract and a call option tied to it.',
    ['futures and options'],
  ),
  GlossaryTerm(
    'Fill',
    'A fill happens when some or all of your order actually trades.',
    'order_types',
    'You ask to buy 10 shares. Six trade at ₹100 and four trade at ₹101, so your order is filled in two parts.',
    ['fills', 'filled', 'fill price'],
  ),
  GlossaryTerm(
    'FOMO',
    "FOMO is the fear that you’ll miss out while other people are making gains.",
    'behavior_scenarios',
    "You see other people posting their gains, and you want to jump in before you’ve read the details.",
    ['fear of missing out'],
  ),
  GlossaryTerm(
    'Fundamental analysis',
    'This means studying the business behind a share, including how it earns its money.',
    'fundamentals',
    "You look at a company’s sales and its debt over three years and compare them.",
  ),
  GlossaryTerm(
    'Futures',
    'A futures contract binds both sides to a deal in the future, at a price they agree on now.',
    'futures_options',
    'A futures contract covers 20 units. If its price rises by ₹1, the buyer gains ₹20 and the seller loses ₹20, before fees.',
    ['futures contract', 'futures contracts'],
  ),
  GlossaryTerm(
    'Gap',
    'A gap is a jump from one traded price to another, with no trades at any price in between.',
    'gap_stop',
    'A share closes at ₹100, and its next trade is at ₹92.',
    ['gaps', 'price gap', 'price gaps'],
  ),
  GlossaryTerm(
    'Gross profit on a trade',
    'This is how much a trade gained before you take off the costs of trading.',
    'cost_drag',
    "You buy at ₹100 and sell at ₹112. That’s a gross profit of ₹12 per share, before fees.",
    ['gross profit', 'gross gain'],
  ),
  GlossaryTerm(
    'GST',
    'GST is a tax on goods and services. It can apply to some of the charges you pay for trading.',
    'cost_drag',
    'Your contract note may show GST on the brokerage fee.',
    ['goods and services tax'],
  ),
  GlossaryTerm(
    'GTT',
    'A GTT (good till triggered) is an instruction you give your broker to place an order once a condition you set is met.',
    'order_types',
    'The price reaches ₹100, so the broker sends a limit order. That order may still have to wait to be filled.',
    ['good till triggered'],
  ),
  GlossaryTerm(
    'Hedge',
    'A hedge is an investment that can cut down a loss you might face somewhere else.',
    'call_put',
    'You own shares that fall by ₹10. A put option can offset part of that fall. The premium you paid for it reduces how much protection you actually get.',
    ['hedging', 'hedges'],
  ),
  GlossaryTerm(
    'Impersonation',
    'This is when someone pretends to be a person or firm you trust.',
    'impersonation',
    "A message uses a real firm’s name, but it gives you a different phone number to call.",
  ),
  GlossaryTerm(
    'Implied volatility',
    'Implied volatility is the level of price variability that makes a pricing model match the option’s market premium.',
    'implied_volatility',
    'Take two quotes for the same call. With all other inputs fixed, a higher premium implies higher volatility. It gives no direction for the move.',
    ['IV'],
  ),
  GlossaryTerm(
    'Index',
    'An index is a number that tracks a basket of investments.',
    'indices',
    'One large company can lift an index even when several smaller shares in it fall.',
    ['indices'],
  ),
  GlossaryTerm(
    'Index fund',
    'An index fund is a fund that tries to match a particular index.',
    'index_investing',
    'The index rises 5%. The fund may gain a little less than that, after its expenses.',
    ['index funds'],
  ),
  GlossaryTerm(
    'Interest coverage',
    "This tells you how many times a business’s profit before interest and tax can cover its interest bill.",
    'debt',
    'A business has ₹30 of profit before interest and tax, and ₹10 of interest to pay. It can cover that interest three times (₹30 divided by ₹10).',
    ['interest coverage ratio'],
  ),
  GlossaryTerm(
    'Intraday',
    'Intraday means getting in and out of a trade within the same trading session.',
    'holding_styles',
    'You buy at 11 in the morning and sell that same afternoon.',
  ),
  GlossaryTerm(
    'Intrinsic value',
    "This is the part of an option’s value that comes only from today’s price advantage.",
    'moneyness',
    'A call with a ₹100 strike has ₹10 of intrinsic value when the share is at ₹110.',
  ),
  GlossaryTerm(
    'Investment Adviser',
    'An investment adviser is a professional who gives you investment advice based on your own situation.',
    'match_roles',
    'An adviser looks at your goals and at how much loss you can bear.',
    ['IA', 'investment advisor'],
  ),
  GlossaryTerm(
    'Investment checklist',
    "This is a set of questions that helps you keep a record of what you’ve reviewed.",
    'pretrade_checklist',
    'You tick a question about a ₹10 planned loss, and that records your review. A price gap can still make the actual loss bigger than ₹10.',
    ['checklist'],
  ),
  GlossaryTerm(
    'Leverage',
    'Leverage means a small deposit can give you gains or losses based on a much larger amount.',
    'leverage_lots',
    "₹200 supports a ₹1,000 position. That’s five times the exposure.",
  ),
  GlossaryTerm(
    'Liabilities',
    'Liabilities are what a business owes to other people.',
    'balance_sheet',
    "A shop owes its supplier ₹400. That’s a ₹400 liability.",
    ['liability'],
  ),
  GlossaryTerm(
    'Limit order',
    "With a limit order, you set the most you’ll pay to buy, or the least you’ll accept to sell.",
    'order_types',
    'You place a buy limit at ₹100. You can end up paying ₹99 or ₹100. If the price is ₹101, your order waits.',
    ['limit orders'],
  ),
  GlossaryTerm(
    'Liquidity',
    'Liquidity is how easily you can trade the amount you want without moving the price much.',
    'liquidity',
    'Only 10 shares are for sale at ₹100. If you want to buy 30, you may have to pay more for the rest.',
  ),
  GlossaryTerm(
    'Long',
    'Being long means you own something that gains value when its price rises.',
    'long_short',
    "You buy a share for ₹100. If it rises to ₹110, you’ve gained ₹10 in value.",
    ['long position', 'long positions'],
  ),
  GlossaryTerm(
    'Losing streak',
    'A losing streak is several losses in a row.',
    'losing_streak',
    "You lose ₹5, then ₹5, then ₹10. That’s three losses in a row, adding up to ₹20.",
    ['losing run'],
  ),
  GlossaryTerm(
    'Loss aversion',
    'A loss tends to hurt more than an equal gain feels good.',
    'behavior_scenarios',
    'You forget a ₹100 gain within a day, but you worry about a ₹100 loss for a week.',
  ),
  GlossaryTerm(
    'Loss recovery',
    'This is the gain you need on the money you have left, to get back to where you started.',
    'loss_recovery',
    "You lose ₹20 out of ₹100, which leaves you with ₹80. To get back to ₹100, you need to gain ₹20 on ₹80, and that’s a 25% rise.",
    ['recovery gain'],
  ),
  GlossaryTerm(
    'Lot size',
    'Lot size is how many units one contract covers.',
    'leverage_lots',
    'One lot covers 25 units, so two lots cover 50.',
    ['lot', 'lots'],
  ),
  GlossaryTerm(
    'LTCG',
    'LTCG (long-term capital gain) is the profit from selling an investment that you held long enough to get long-term tax treatment.',
    'tax_basics',
    'For an investment share, you compare the dates you bought and sold with the rule for that tax year.',
    ['long-term capital gain', 'long-term capital gains'],
  ),
  GlossaryTerm(
    'Margin',
    'Margin is money, or other assets the broker accepts, that you set aside to cover the risk on a position.',
    'leverage_lots',
    'In one example, ₹200 of margin supports a ₹1,000 position. A loss can still be bigger than ₹200.',
  ),
  GlossaryTerm(
    'Mark-to-market',
    "Mark-to-market means working out the gain or loss on a position that’s still open, using a fresh market price.",
    'mark_to_market',
    "The futures settlement price rises by ₹2. For a buyer of 10 units, that’s ₹20 (₹2 times 10).",
    ['MTM', 'mark to market'],
  ),
  GlossaryTerm(
    'Market cap',
    'Market cap is the current share price multiplied by the number of shares outstanding.',
    'market_cap',
    'A company has 1,000 shares at ₹20 each. Its market cap is ₹20,000.',
    ['market capitalisation', 'market capitalization'],
  ),
  GlossaryTerm(
    'Market order',
    'A market order tells the exchange to trade at the best prices available at the moment your order arrives.',
    'order_types',
    'One order can be filled partly at ₹100 and partly at ₹101.',
    ['market orders'],
  ),
  GlossaryTerm(
    'Moneyness',
    'Moneyness compares the underlying price with the strike. Above the strike a call is in the money. Below it a put is in the money. At the strike both are at the money.',
    'moneyness',
    'A call with a ₹100 strike is "in the money" when the share is at ₹105. It has a ₹5 advantage, before the premium.',
    ['in the money', 'out of the money', 'at the money'],
  ),
  GlossaryTerm(
    'Net margin',
    'Net margin tells you how many rupees of profit a business keeps from each ₹100 of sales.',
    'revenue',
    'A shop earns ₹50 in profit from ₹500 in sales. Its net margin is 10%.',
    ['net profit margin'],
  ),
  GlossaryTerm(
    'Net profit',
    'Net profit is what a company earns after it pays its expenses and its tax.',
    'revenue',
    "A company has ₹500 of sales. After ₹400 of costs and tax, it’s left with ₹100.",
  ),
  GlossaryTerm(
    'Net result',
    "This is the gain or loss you’re left with after counting your trading costs.",
    'cost_drag',
    "You make a ₹20 gain, but you pay ₹25 in charges. You’re left with a ₹5 loss.",
    ['net results', 'net loss', 'net gain'],
  ),
  GlossaryTerm(
    'Nifty 50',
    "The Nifty 50 is an index of 50 large companies listed on India’s NSE.",
    'indices',
    'One heavily weighted share can move the index more than several smaller shares do.',
    ['Nifty'],
  ),
  GlossaryTerm(
    'Notional exposure',
    'This is the full value of the units in a contract at a given price, even if you only put up a small part of it.',
    'leverage_lots',
    "25 units at ₹100 each represent ₹2,500. That’s true even if the margin you pay is lower.",
    ['notional value'],
  ),
  GlossaryTerm(
    'Option',
    'An option is a contract. It gives the buyer a right, and it gives the seller a matching obligation.',
    'call_put',
    "You pay ₹4 for a call with a ₹100 strike. What it’s worth at expiry depends on where the price ends up.",
    ['options'],
  ),
  GlossaryTerm(
    'Order book',
    'The order book is a list of buy and sell orders that are still waiting, grouped by price.',
    'order_types',
    'Buyers are offering ₹99 for 12 shares. Sellers want ₹100 for 10.',
    ['order books'],
  ),
  GlossaryTerm(
    'OTP',
    'An OTP (one-time password) is a private code, used once, to confirm an action.',
    'account_safety',
    'A caller asks for your login code. Keep it private and end the call.',
    ['OTPs', 'one-time password'],
  ),
  GlossaryTerm(
    'Outcome bias',
    'This is judging a decision only by how it turned out, and not by how good the thinking behind it was.',
    'outcome_bias',
    'You get a lucky ₹50 gain, and it makes you forget that you had missed a warning.',
  ),
  GlossaryTerm(
    'P/E',
    "P/E (price to earnings) tells you how much you pay for each ₹1 of a company’s yearly earnings per share. It only makes sense when the earnings are positive.",
    'pe',
    'A share costs ₹200, and its annual earnings per share are ₹10. Its P/E is 20 (₹200 divided by ₹10).',
    [
      'price to earnings',
      'price-to-earnings',
      'P/E ratio',
      'price to earnings ratio',
      'price-to-earnings ratio',
    ],
  ),
  GlossaryTerm(
    'Payoff',
    'The payoff is what an option is worth at expiry, before you subtract what you paid for it.',
    'option_payoff',
    'A call with a ₹100 strike pays ₹10 per unit if the share ends at ₹110.',
  ),
  GlossaryTerm(
    'Phishing',
    'Phishing is when a fake message or web page tries to trick you into sharing your details or sending money.',
    'impersonation',
    "A message copies your broker’s logo and links you to a login page that only looks like the real one.",
  ),
  GlossaryTerm(
    'Physical settlement',
    'In physical settlement, the contract is completed by handing over what was agreed, and paying for it.',
    'contract_settlement',
    'A buyer takes delivery of 10 shares at ₹100. They must pay ₹1,000, before charges.',
    ['physical delivery', 'physically settled'],
  ),
  GlossaryTerm(
    'Portfolio',
    'Your portfolio is all the investments you hold, taken together.',
    'diversification',
    'Your shares, bonds and fund units can all be part of one portfolio.',
  ),
  GlossaryTerm(
    'Portfolio manager',
    'A portfolio manager invests money on your behalf, under a written agreement.',
    'match_roles',
    "The manager follows the limits you’ve agreed, and reports your holdings to you.",
  ),
  GlossaryTerm(
    'Position',
    "Your position is how much you hold in a trade, or how much you’ve sold short.",
    'position_size',
    'You hold 30 shares. A ₹1 change per share changes their total value by ₹30.',
    ['positions', 'position size'],
  ),
  GlossaryTerm(
    'Potential return',
    'This is the percentage move from the entry price to the target.',
    'potential_return',
    "A rise from ₹80 to ₹100 would be 25%. The calculation doesn’t tell you how likely that rise is.",
  ),
  GlossaryTerm(
    'Pre-open',
    'Pre-open is an auction held before normal trading begins. It helps find the first price for eligible shares.',
    'trading_day',
    'Buy and sell orders are collected before the session starts. Together, they can set the opening price at ₹100.',
    ['preopen', 'pre-open session'],
  ),
  GlossaryTerm(
    'Premium',
    'The premium is what the buyer pays for an option.',
    'call_put',
    'The premium is ₹4 per unit. For 25 units, you pay ₹100, before charges.',
    ['option premium'],
  ),
  GlossaryTerm(
    'Price path',
    'The price path is the sequence of prices a share goes through over time, not just where it ends up.',
    'price_path',
    'A share moves from ₹100 to ₹90 and then to ₹120. If you only look at ₹120, you miss the dip along the way.',
  ),
  GlossaryTerm(
    'Put option',
    'When you buy a put option, you pay for the right to sell at a set price. Depending on the contract, you may get that right in the form of a cash difference instead.',
    'call_put',
    'You hold a ₹100 put and the share ends at ₹92 at expiry. The put is worth ₹8 per unit, before you subtract the premium you paid.',
    ['put', 'puts', 'PE'],
  ),
  GlossaryTerm(
    'Quote',
    'A quote shows the latest prices that buyers are offering and sellers are asking for a share.',
    'liquidity',
    'A quote might show buyers at ₹99 and sellers at ₹101.',
    ['quotes'],
  ),
  GlossaryTerm(
    'Rationale',
    'The rationale is the reasoning and evidence behind a recommendation.',
    'rationale',
    'An analyst expects higher profit because the company has cut its rent.',
  ),
  GlossaryTerm(
    'Realised volatility',
    'This is how much the returns actually varied over a period that has already happened.',
    'implied_volatility',
    'One share rises 4% one day and falls 4% the next. Another rises 1% on both days. The first one moved more.',
    ['realized volatility'],
  ),
  GlossaryTerm(
    'Recency bias',
    "This is giving more weight to recent events just because they’re fresh in your mind.",
    'confirmation_bias',
    'One strong month makes you forget about a weak year.',
  ),
  GlossaryTerm(
    'Recommendation',
    "A recommendation is the research analyst’s published view about a particular investment. It is an opinion backed by reasons, not a promise of returns.",
    'recommendation_card',
    'A report may give a reason, a date and an entry price of ₹100. Any orders you place are separate from it.',
    ['recommendations'],
  ),
  GlossaryTerm(
    'Reporting period',
    'The reporting period is the stretch of time that the figures in a report cover.',
    'results',
    'A quarter that ends in June covers April, May and June.',
  ),
  GlossaryTerm(
    'Research Analyst',
    'A research analyst is a person who studies investments and publishes research about them, such as research reports and buy, sell or hold recommendations, for a fee. In India, a research analyst must be registered with SEBI to do this. Registration does not guarantee returns.',
    'match_roles',
    "An analyst describes a company’s results and risks in a report.",
    ['RA'],
  ),
  GlossaryTerm(
    'Resistance',
    'Resistance is an area where a rising price has often turned back down.',
    'support_trend',
    'A share turns down near ₹120 twice, and later it rises above that level.',
  ),
  GlossaryTerm(
    'Revenue',
    'Revenue is how much a business earns from its sales, before it subtracts any costs.',
    'revenue',
    'You sell 10 items for ₹50 each. That brings in ₹500 in revenue.',
    ['sales'],
  ),
  GlossaryTerm(
    'Risk to reward',
    'The ratio compares the planned loss with the potential gain at the target.',
    'levels',
    'An entry at ₹100, stop at ₹90 and target at ₹120 give ₹10 of planned loss and ₹20 of potential gain. That is 1 to 2 before costs.',
    [
      'risk vs gain',
      'risk:reward',
      'risk/reward',
      'risk-to-reward',
      'risk to reward ratio',
      'risk-to-reward ratio',
    ],
  ),
  GlossaryTerm(
    'ROE',
    "ROE (return on equity) shows how much profit a company makes for each ₹100 of its owners’ money, as shown on its books.",
    'roe',
    'A company makes ₹10 of profit on ₹100 of average equity. Its return on equity is 10% for that period.',
    ['return on equity'],
  ),
  GlossaryTerm(
    'Sample size',
    'Sample size is how many observations you counted.',
    'small_sample',
    'You win four of five trades, so your sample is just five. That tells you very little about your next trade.',
    ['small sample'],
  ),
  GlossaryTerm(
    'SCORES',
    "SCORES is SEBI’s online service for filing and tracking market complaints that qualify.",
    'complaints',
    'You can follow an unresolved complaint against a broker by using its reference number.',
  ),
  GlossaryTerm(
    'SEBI',
    "SEBI is the Securities and Exchange Board of India. It oversees India’s securities market.",
    'verify_registration',
    "You can use SEBI’s official records to check whether a firm is registered.",
    ['Securities and Exchange Board of India'],
  ),
  GlossaryTerm(
    'Sector',
    'A sector is a group of companies that do similar kinds of work.',
    'sectors',
    'Two banks can be in the same sector, even if they serve different kinds of customers.',
    ['sectors'],
  ),
  GlossaryTerm(
    'Sensex',
    "The Sensex is an index of 30 major companies listed on India’s BSE.",
    'indices',
    'The Sensex can rise even if some of those shares fall.',
    ['BSE Sensex'],
  ),
  GlossaryTerm(
    'Settlement',
    "Settlement is the final handover that completes a trade. The money moves, and so do the shares, when they’re needed.",
    'trading_day',
    'A buyer pays ₹500 and receives five shares at ₹100 each.',
  ),
  GlossaryTerm(
    'Settlement price',
    "This is the price used to work out what’s owed when a contract is settled.",
    'mark_to_market',
    "A futures contract was at ₹100, and its settlement price is ₹102. That adds ₹2 per unit to the buyer’s side.",
  ),
  GlossaryTerm(
    'Share',
    'A share is one small piece of ownership in a company.',
    'shares',
    "You hold 10 of a company’s 1,000 equal shares. That means you own 1% of the company.",
    ['shares', 'stock', 'stocks'],
  ),
  GlossaryTerm(
    'Short',
    "Going short means you sell a share you don’t own. If you later buy it back at a lower price, you gain, before costs.",
    'long_short',
    'You sell at ₹100 and later buy back at ₹110. That costs you ₹10 a share, before fees.',
    ['short position', 'short selling', 'short sale', 'short positions'],
  ),
  GlossaryTerm(
    'SIP',
    'A SIP (systematic investment plan) is a plan to put a fixed amount into a fund at regular times.',
    'index_investing',
    '₹500 buys 20 units when each unit costs ₹25. When each unit costs ₹20, the same ₹500 buys 25 units.',
    ['systematic investment plan', 'SIPs'],
  ),
  GlossaryTerm(
    'Slippage',
    'Slippage is the gap between the price you expected and the price you actually got.',
    'cost_drag',
    'You expect to pay ₹100 but you pay ₹101. The difference is ₹1 per share.',
  ),
  GlossaryTerm(
    'SmartODR',
    'SMART ODR is an online service that helps settle disputes in the securities market, if they qualify.',
    'complaints',
    'A neutral person helps a customer and a broker try to agree on a solution.',
    ['Smart ODR'],
  ),
  GlossaryTerm(
    'Spread',
    'The spread is the gap between the best price a buyer offers and the lowest price a seller asks.',
    'liquidity',
    'The bid is ₹99 and the ask is ₹101. That leaves a spread of ₹2.',
    ['bid-ask spread', 'bid/ask spread', 'bid/ask'],
  ),
  GlossaryTerm(
    'Stamp duty',
    'Stamp duty is a government charge that can apply to a trade.',
    'cost_drag',
    'Your contract note may show stamp duty on a purchase, listed separately from brokerage.',
  ),
  GlossaryTerm(
    'STCG',
    'STCG (short-term capital gain) is the profit from selling an investment within the short-term holding period set by the tax rules.',
    'tax_basics',
    'Even a large gain counts as short-term if you held the shares for a short enough time.',
    ['short-term capital gain', 'short-term capital gains'],
  ),
  GlossaryTerm(
    'Split',
    'In a split, a company divides each share into smaller ones. You still own the same fraction of the company as before.',
    'corporate_actions',
    'In a two-for-one split, one ₹100 share becomes two shares, each at an adjusted price of ₹50.',
    ['stock split', 'share split', 'stock splits'],
  ),
  GlossaryTerm(
    'Stop',
    'A stop loss is a planned exit level for limiting loss. An order triggered there can fill at a different price or remain unfilled.',
    'gap_stop',
    'A sell stop triggers at ₹90. A market order could fill at ₹87. A sell limit of ₹89 would have to wait for a buyer at ₹89 or more.',
    ['stop-loss', 'stop loss', 'stop order', 'stoploss', 'stop price'],
  ),
  GlossaryTerm(
    'Stop-limit order',
    'A stop-limit order has two prices. When the price reaches your trigger, it sends an order that can trade only at your limit price or better.',
    'order_types',
    'A sale triggers at ₹90, with a limit of ₹89. If the price drops to ₹85, the order can stay unfilled.',
    ['SL', 'SL limit', 'stop-limit', 'stop limit order'],
  ),
  GlossaryTerm(
    'Stop-market order',
    'A stop-market order waits for a price trigger. Once triggered, it sends an order to trade at the best prices available.',
    'order_types',
    "Your sale triggers at ₹90. It could fill at ₹88 if that’s the best bid available.",
    ['SL-M', 'stop-market', 'stop market order'],
  ),
  GlossaryTerm(
    'Strike',
    "The strike is the price fixed in an option contract. It’s used for buying or selling, or for working out a cash payment.",
    'option_label',
    'A call labelled SEP 100 CE has a strike price of ₹100.',
    ['strike price'],
  ),
  GlossaryTerm(
    'STT',
    'STT (securities transaction tax) is a tax on certain purchases and sales of securities in India.',
    'cost_drag',
    'Your contract note can list STT separately from brokerage.',
    ['securities transaction tax'],
  ),
  GlossaryTerm(
    'Sunk cost',
    "A sunk cost is time or money you’ve already spent and can’t get back.",
    'behavior_scenarios',
    'You spent four hours reading a report. Those hours are gone, even if the business later changes its plans.',
  ),
  GlossaryTerm(
    'Supply',
    'Supply is how much sellers are willing to sell at a given price.',
    'exchange',
    'Sellers list 10 shares at ₹102, and others list 20 shares at ₹102. The supply at that price is 30 shares.',
  ),
  GlossaryTerm(
    'Support',
    'Support is an area where a falling price has often turned back up.',
    'support_trend',
    'A share bounces near ₹90 twice, and later it falls through that level.',
  ),
  GlossaryTerm(
    'Survivorship bias',
    'Drawing conclusions only from the survivors and ignoring those that disappeared.',
    'survivorship',
    "A chart that only shows today’s companies misses the firms that closed down.",
  ),
  GlossaryTerm(
    'T+0',
    'T+0 is an optional way to settle eligible trades on the same day the trade happens.',
    'trading_day',
    'An eligible trade made on Monday under T+0 settles that same Monday.',
    ['same-day settlement'],
  ),
  GlossaryTerm(
    'T+1',
    'Under T+1, a trade settles on the next working day for settlement.',
    'trading_day',
    'A trade made on Monday settles on Tuesday, as long as Tuesday is a settlement day.',
  ),
  GlossaryTerm(
    'Target',
    'The target is the price the analyst hopes the share will reach.',
    'levels',
    'A target of ₹120 means you plan to sell at ₹120. The price may never get there.',
    ['target price', 'planned exit price', 'target exit'],
  ),
  GlossaryTerm(
    'Technical analysis',
    'This means studying past prices and trading activity to look for patterns.',
    'fundamentals',
    "You compare a share’s price and volume from before and after its results.",
  ),
  GlossaryTerm(
    'Ticker symbol',
    'A ticker symbol is a short code that identifies a security on an exchange.',
    'recommendation_card',
    'A fictional bakery might show up as BAKE on its recommendation card.',
    ['symbol', 'trading symbol'],
  ),
  GlossaryTerm(
    'Time decay',
    'The extra value an option has because of the time left tends to shrink as expiry gets closer, if other things stay the same.',
    'time_decay',
    'The share stays at ₹95. A ₹100 call worth ₹2 today can end at zero at expiry.',
  ),
  GlossaryTerm(
    'Time value',
    'Time value is the extra amount you pay for what could happen before the option ends.',
    'time_decay',
    'In a simple example, an option has a ₹12 premium and ₹8 of intrinsic value. That leaves ₹4 of time value (₹12 minus ₹8).',
  ),
  GlossaryTerm(
    'TPIN',
    'A TPIN is a private code that can approve a transfer of shares out of your demat account.',
    'account_safety',
    "A caller says they’re fixing a problem and asks for your TPIN. Keep it private.",
    ['TPINs'],
  ),
  GlossaryTerm(
    'Trade journal',
    'A trade journal is your own notes on what you expected, how you felt and what actually happened.',
    'trade_journal',
    'You expected sales of ₹500 and later recorded ₹420. Your note helps you look back at that ₹80 difference.',
    ['trading journal', 'journal'],
  ),
  GlossaryTerm(
    'Trading account',
    'Your trading account is the account you use to place orders through a broker.',
    'demat',
    'You order 10 shares through this account. If only six are bought, those six reach your demat account after settlement.',
  ),
  GlossaryTerm(
    'Trend',
    'A trend is the overall direction prices move in over a period.',
    'support_trend',
    'Closing prices of ₹90, ₹94 and ₹97 show a rise over three days.',
  ),
  GlossaryTerm(
    'Trigger price',
    'The trigger price is the price that sets a waiting instruction off.',
    'gap_stop',
    'A trigger at ₹90 can release a sell order, even if the next buyer is only offering ₹87.',
    ['trigger'],
  ),
  GlossaryTerm(
    'Underlying',
    'The underlying is the share, index or other asset that a contract follows.',
    'futures_options',
    'A call is tied to a share priced at ₹110. That share is the underlying. Its price can change, while the strike stays fixed.',
    [
      'underlying asset',
      'underlying share',
      'underlying price',
      'underlying shares',
    ],
  ),
  GlossaryTerm(
    'UPI PIN',
    'Your UPI PIN is a private code that can approve a payment from your account.',
    'account_safety',
    'A request to enter your PIN so you can "receive" a refund is a warning sign.',
    ['UPI PINs'],
  ),
  GlossaryTerm(
    'Volatility',
    'Volatility is how much the changes in a price vary over time.',
    'volume',
    'Daily moves of +5% and −5% vary more than daily moves of +1% and −1%.',
  ),
  GlossaryTerm(
    'Volume',
    'Volume is how many shares, or other units, were traded over a period.',
    'volume',
    'Two trades of 20 and 30 shares give a volume of 50.',
  ),
  GlossaryTerm(
    'Weekly Report',
    'The weekly report summarises what happened to each published recommendation. It follows the rules stated in the report.',
    'weekly_report_card',
    'A ₹10 move on five shares gives a ₹50 change in the report, before costs. Your own trade can turn out differently.',
    ['weekly reports'],
  ),
  GlossaryTerm(
    'Weight',
    'Weight is the fraction of a basket that one holding makes up.',
    'indices',
    'A company worth ₹40 in a ₹100 basket has a weight of 40%.',
    ['weights', 'index weight'],
  ),
  GlossaryTerm(
    'Wick',
    'A wick is the thin line that runs from the candle body up to the high price, or down to the low price.',
    'candlesticks',
    'A candle opens at ₹100, closes at ₹103, and has a high of ₹108. The top wick covers ₹5 (from ₹103 to ₹108).',
    ['wicks', 'shadow'],
  ),
  GlossaryTerm(
    'Win rate',
    'Win rate is the share of trades in a group that ended in a gain.',
    'risk_win_rate',
    'Six out of 10 trades made money, so the win rate is 60%. This is true no matter how much each trade made.',
  ),
];

final _termsByName = {
  for (final term in glossaryTerms)
    for (final name in term.names) name.toLowerCase(): term,
};

// A term can be introduced in one lesson and revisited in others. Choose the
// definitions that explain this particular idea, independent of A–Z ordering.
// Values use stable term names, so changing a display label preserves links.
const _focusTerms = <String, List<String>>{
  'exchange': ['Exchange', 'Bid', 'Ask'],
  'demat': ['Trading account', 'Demat account'],
  'liquidity': ['Bid', 'Ask', 'Liquidity'],
  'trading_day': ['Settlement', 'T+1', 'T+0'],
  'order_types': ['Market order', 'Limit order', 'Fill'],
  'match_roles': ['Research Analyst', 'Broker', 'Investment Adviser'],
  'candlesticks': ['Candlestick', 'Candle body', 'Wick'],
  'support_trend': ['Support', 'Resistance', 'Trend'],
  'news_gaps': ['Gap'],
  'indices': ['Index', 'Weight'],
  'levels': ['Entry', 'Stop', 'Target'],
  'price_path': ['Price path', 'Fill'],
  'recommendation_card': ['Recommendation', 'Rationale'],
  'research_limits': ['Rationale', 'Disclosure'],
  'weekly_report_card': ['Weekly Report', 'Exit call'],
  'personal_results': ['Fill', 'Net result'],
  'risk_win_rate': ['Win rate', 'Risk to reward', 'Break-even'],
  'cost_drag': ['Gross profit on a trade', 'Net result', 'Slippage'],
  'diversification': ['Diversification', 'Common risk'],
  'tax_basics': ['Capital gain', 'STCG', 'LTCG'],
  'revenue': ['Revenue', 'Net profit'],
  'balance_sheet': ['Assets', 'Liabilities', 'Equity'],
  'behavior_scenarios': ['Loss aversion', 'Stop'],
  'myth_fact': ['Loss recovery', 'Gap'],
  'futures_options': ['Futures', 'Underlying'],
  'call_put': ['Call option', 'Put option', 'Premium'],
  'option_label': ['Expiry', 'Strike'],
  'moneyness': ['Moneyness', 'Intrinsic value', 'Time value'],
  'option_payoff': ['Payoff', 'Premium', 'Break-even'],
  'time_decay': ['Time value', 'Time decay'],
  'leverage_lots': ['Lot size', 'Margin', 'Leverage'],
  'contract_settlement': ['Cash settlement', 'Physical settlement'],
  'sebi_derivatives': ['Equity derivatives', 'Net result'],
  'sebi_behaviour': ['Equity derivatives', 'Sample size'],
  'scams': ['Phishing', 'Impersonation'],
  'performance_claims': ['Win rate', 'Net result'],
  'account_safety': ['UPI PIN', 'OTP', 'TPIN'],
};

Iterable<GlossaryTerm> lessonDefinitions(String topic) {
  final names = _focusTerms[topic];
  if (names == null) {
    return glossaryTerms.where((term) => term.lessonKey == topic);
  }
  return names
      .map((name) => _termsByName[name.toLowerCase()])
      .whereType<GlossaryTerm>();
}

// Longest first keeps "exit call" and "stop-limit order" intact. An explicit
// {{term|display text}} from an online lesson always wins over inferred terms.
final _aliasPattern =
    (_termsByName.keys.toList()..sort((a, b) => b.length.compareTo(a.length)))
        .map(RegExp.escape)
        .join('|');
final _words = RegExp(
  r'\{\{([^{}|]+)\|([^{}|\n]+)\}\}|(?<![A-Za-z0-9])(' +
      _aliasPattern +
      r')(?![A-Za-z0-9])',
  caseSensitive: false,
);

// Restrict ordinary verbs and adjectives to the lessons where they have a
// market meaning. Editors can also opt in with explicit markup.
const _contextWords = <String, Set<String>>{
  'gap': {
    'news_gaps',
    'holding_styles',
    'levels',
    'gap_stop',
    'price_path',
    'position_size',
    'weekly_report_card',
    'order_types',
  },
  'gaps': {
    'news_gaps',
    'holding_styles',
    'levels',
    'gap_stop',
    'price_path',
    'position_size',
    'risk_win_rate',
  },
  'margin': {
    'futures_options',
    'mark_to_market',
    'leverage_lots',
    'contract_settlement',
    'option_payoff',
  },
  'weights': {'indices', 'index_investing', 'sectors', 'diversification'},
  'ask': {'liquidity', 'exchange', 'order_types', 'trading_day'},
  'trigger': {'order_types', 'gap_stop', 'levels', 'price_path'},
  'symbol': {'recommendation_card', 'weekly_report_card', 'option_label'},
  'split': {'corporate_actions', 'bonus_issue', 'shares', 'market_cap'},
  'weight': {'indices', 'index_investing', 'sectors', 'diversification'},
  'body': {'candlesticks'},
  'call': {
    'call_put',
    'moneyness',
    'option_label',
    'option_payoff',
    'time_decay',
    'contract_settlement',
    'implied_volatility',
  },
  'put': {
    'call_put',
    'moneyness',
    'option_label',
    'option_payoff',
    'time_decay',
    'contract_settlement',
    'implied_volatility',
  },
  'long': {'long_short', 'futures_options', 'mark_to_market'},
  'short': {'long_short', 'futures_options', 'mark_to_market'},
  'support': {'support_trend'},
  'resistance': {'support_trend'},
  'exercise': {'call_put', 'option_payoff', 'contract_settlement', 'moneyness'},
  'lot': {
    'option_label',
    'leverage_lots',
    'contract_settlement',
    'mark_to_market',
    'option_payoff',
  },
  'stop': {
    'levels',
    'gap_stop',
    'price_path',
    'recommendation_card',
    'weekly_report_card',
    'position_size',
    'order_types',
    'risk_win_rate',
    'behavior_scenarios',
    'myth_fact',
    'pretrade_checklist',
    'trade_journal',
    'exit_updates',
    'personal_results',
  },
  'entry': {
    'levels',
    'potential_return',
    'gap_stop',
    'price_path',
    'recommendation_card',
    'weekly_report_card',
    'position_size',
    'risk_win_rate',
    'personal_results',
    'absolute_return',
    'trade_journal',
  },
  'exit': {
    'levels',
    'potential_return',
    'gap_stop',
    'price_path',
    'recommendation_card',
    'weekly_report_card',
    'position_size',
    'risk_win_rate',
    'personal_results',
    'absolute_return',
    'trade_journal',
    'exit_updates',
  },
};

final _beforeVerb = RegExp(
  r'\b(?:you|i|we|they|to|can|could|will|please|must|might)\s+$',
  caseSensitive: false,
);

GlossaryTerm? _termFor(Match match, String key) {
  final explicit = match.group(1);
  if (explicit != null) {
    return _termsByName[explicit.toLowerCase()] ??
        _termsByName[explicit.replaceAll('_', ' ').toLowerCase()];
  }
  final word = match.group(3)!;
  final lower = word.toLowerCase();
  // A quantity ("share of sales") or verb ("share cash") isn't a stock.
  if (lower == 'share' || lower == 'shares') {
    final before = match.input.substring(0, match.start).toLowerCase();
    final after = match.input.substring(match.end).toLowerCase();
    if (before.endsWith('can ') ||
        before.endsWith('never ') ||
        before.endsWith('loss ') ||
        before.endsWith('risks you ') ||
        after.startsWith(' of ') ||
        after.startsWith(' was ') && after.contains('%')) {
      return null;
    }
  }
  if (lower == 'margin' && key == 'revenue') return _termsByName['net margin'];
  if ((lower == 'ask' || lower == 'trigger') &&
      _beforeVerb.hasMatch(match.input.substring(0, match.start))) {
    return null;
  }
  final contextWord = switch (lower) {
    'calls' => 'call',
    'puts' => 'put',
    _ => lower,
  };
  if (_contextWords[contextWord]?.contains(key) == false) return null;
  if (const {'CE', 'PE', 'RA', 'IA', 'IV', 'SL'}.contains(word.toUpperCase()) &&
      word != word.toUpperCase()) {
    return null;
  }
  return _termsByName[lower];
}

// The page index and the displayed text need the same matches. Keep only
// recent short passages, without retaining contexts or gesture recognizers.
typedef _Mention = ({int start, int end, String word, GlossaryTerm? term});
final _annotations = <(String, String), String>{};
final _passages = <String, List<_Mention>>{};

V _rememberPassage<K, V extends Object>(
  Map<K, V> cache,
  K key,
  int length,
  V Function() parse,
) {
  if (length > 4096) return parse();
  final cached = cache[key];
  if (cached != null) return cached;
  if (cache.length >= 128) cache.remove(cache.keys.first);
  return cache[key] = parse();
}

String annotateLesson(String key, String body) => _rememberPassage(
  _annotations,
  (key, body),
  body.length,
  () => body.replaceAllMapped(_words, (match) {
    final term = _termFor(match, key);
    if (term == null || match.group(1) != null) return match[0]!;
    return '{{${term.name}|${match[0]}}}';
  }),
);

List<_Mention> _mentions(String text) => _rememberPassage(
  _passages,
  text,
  text.length,
  () => [
    for (final match in _words.allMatches(text))
      (
        start: match.start,
        end: match.end,
        word: match.group(2) ?? match[0]!,
        term: _termFor(match, ''),
      ),
  ],
);

Set<String> glossaryMatches(String text) => {
  for (final match in _mentions(text))
    if (match.term case final term?) term.name,
};

void showDefinition(
  BuildContext context,
  GlossaryTerm term, {
  Lesson? fromExplanation,
}) {
  final library = LearningScope.catalogueOf(context);
  unawaited(library.viewTerm(term.name));
  final current = fromExplanation ??
      context.findAncestorWidgetOfExactType<LessonScreen>()?.lesson;
  final lesson = library.find(term.lessonKey);
  final reading = lesson != null && lesson.id == current?.id;
  showAyreSheet<void>(
    context: context,
    builder: (sheet) {
      final c = LearnColors.of(sheet);
      return AyreSheet(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 14,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    lesson?.subject.title ?? 'Glossary',
                    style: c.meta.copyWith(color: c.forest),
                  ),
                ),
                _TermBookmark(library: library, term: term),
                IconButton(
                  tooltip: 'Close definition',
                  icon: AyreIcon(AyreGlyph.close, color: c.muted),
                  onPressed: () => Navigator.pop(sheet),
                ),
              ],
            ),
            Semantics(
              header: true,
              child: Text(term.label, style: c.pageTitle),
            ),
            AyreText(term.definition, style: c.reading),
            DecoratedBox(
              decoration: BoxDecoration(
                color: c.tint('analysis'),
                borderRadius: AppShape.field,
              ),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  spacing: 6,
                  children: [
                    Text('Example', style: c.label.copyWith(color: c.gold)),
                    AyreText(term.example, style: c.reading),
                  ],
                ),
              ),
            ),
            if (lesson != null)
              LearnRow(
                title: reading
                    ? fromExplanation == null
                        ? 'Back to lesson'
                        : 'Back to explanation'
                    : 'Open lesson',
                subtitle: lesson.title,
                leading: MediaQuery.textScalerOf(sheet).scale(16) <= 22
                    ? SizedBox(
                        width: 66,
                        height: 58,
                        child: LearnArt(
                          subject: lesson.subject.id,
                          concept: lesson.heroKey,
                          compact: true,
                        ),
                      )
                    : null,
                trailing: AyreIcon(
                  reading ? AyreGlyph.back : AyreGlyph.forward,
                  color: c.forest,
                ),
                onTap: () {
                  if (reading) {
                    Navigator.pop(sheet);
                    return;
                  }
                  // Back from a linked lesson restores this exact definition.
                  showLearnPage(sheet, LessonScreen(lesson: lesson, resume: true));
                },
              ),
          ],
        ),
      );
    },
  );
}

class _TermBookmark extends StatefulWidget {
  const _TermBookmark({required this.library, required this.term});

  final LearningRepository library;
  final GlossaryTerm term;

  @override
  State<_TermBookmark> createState() => _TermBookmarkState();
}

class _TermBookmarkState extends State<_TermBookmark> {
  bool _busy = false;

  Future<void> _toggle() async {
    if (_busy) return;
    final reader = widget.library.reader;
    setState(() => _busy = true);
    try {
      await widget.library.toggleTerm(widget.term.name);
      if (mounted && reader == widget.library.reader) {
        AppHaptics.selection(context);
      }
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text("We couldn’t save that change. Please try again."),
          ),
          snackBarAnimationStyle: AppMotion.snackBarStyleOf(context),
        );
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: widget.library,
    builder: (context, _) {
      final saved = widget.library.progress.savedTerms.contains(
        widget.term.name,
      );
      return IconButton(
        tooltip: saved
            ? 'Remove ${widget.term.label} from saved terms'
            : 'Save ${widget.term.label}',
        constraints: const BoxConstraints(
          minWidth: AppSpace.minTarget,
          minHeight: AppSpace.minTarget,
        ),
        onPressed: _busy ? null : _toggle,
        color: LearnColors.of(context).forest,
        icon: LearnBookmarkIcon(
          saved: saved,
          color: LearnColors.of(context).forest,
        ),
      );
    },
  );
}

class LessonText extends StatefulWidget {
  const LessonText({
    super.key,
    required this.text,
    this.style,
    this.seen = const {},
  });

  final String text;
  final TextStyle? style;

  /// Canonical names already linked in earlier blocks of this step.
  final Set<String> seen;

  @override
  State<LessonText> createState() => _LessonTextState();
}

class _LessonTextState extends State<LessonText> {
  final _recognizers = <GlossaryTerm, TapGestureRecognizer>{};

  TapGestureRecognizer _recognizer(GlossaryTerm term) =>
      _recognizers.putIfAbsent(
        term,
        () =>
            TapGestureRecognizer()..onTap = () => showDefinition(context, term),
      );

  @override
  void dispose() {
    for (final recognizer in _recognizers.values) {
      recognizer.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colors = LearnColors.of(context);
    final spans = <InlineSpan>[];
    final style = widget.style ?? colors.reading;
    final sizes = InlineSizes(
      MediaQuery.textScalerOf(context),
      style.fontSize ?? colors.reading.fontSize!,
    );
    final text = widget.text;
    final seen = {...widget.seen};
    var start = 0;
    for (final match in _mentions(text)) {
      final term = match.term;
      final word = match.word;
      if (start < match.start) {
        spans.add(sizes.span(text.substring(start, match.start)));
      }
      start = match.end;
      if (term == null || !seen.add(term.name)) {
        spans.add(sizes.span(word));
        continue;
      }
      spans.add(
        TextSpan(
          text: word,
          recognizer: _recognizer(term),
          style: TextStyle(
            color: colors.link,
            decoration: TextDecoration.underline,
            decorationStyle: TextDecorationStyle.dotted,
            decorationColor: colors.link,
            decorationThickness: 1.1,
          ),
        ),
      );
    }
    if (start < text.length) spans.add(sizes.span(text.substring(start)));
    return Text.rich(
      TextSpan(children: spans),
      style: style.copyWith(fontSize: sizes.prose),
      textScaler: TextScaler.noScaling,
    );
  }
}

class GlossaryScreen extends StatefulWidget {
  const GlossaryScreen({super.key});

  @override
  State<GlossaryScreen> createState() => _GlossaryScreenState();
}

class _GlossaryScreenState extends State<GlossaryScreen> {
  final _scroll = ScrollController();
  final _search = TextEditingController();
  String _query = '';
  String? _path;
  String? _initial;
  bool _groupByPath = false;
  bool _savedOnly = false;

  @override
  void dispose() {
    _search.dispose();
    _scroll.dispose();
    super.dispose();
  }

  void _update(VoidCallback change) {
    setState(change);
    if (_scroll.hasClients) _scroll.jumpTo(0);
  }

  void _clear() => _update(() {
    _search.clear();
    _query = '';
    _initial = _path = null;
    _groupByPath = _savedOnly = false;
  });

  void _find(String value) => _update(() {
    _query = value.trim().toLowerCase();
    _initial = null;
  });

  void _chooseLetter(Iterable<GlossaryTerm> terms) {
    FocusScope.of(context).unfocus();
    final initials = terms.map((term) => term.label[0]).toSet().toList()..sort();
    showAyreSheet<void>(
      context: context,
      builder: (sheet) {
        final c = LearnColors.of(sheet);
        return AyreSheet(
          title: 'Choose a letter',
          child: Wrap(
            spacing: 6,
            runSpacing: 6,
            children: [
              for (final letter in [null, ...initials])
                Semantics(
                  selected: letter == _initial,
                  child: TextButton(
                    style: TextButton.styleFrom(
                      minimumSize: const Size(48, 48),
                      foregroundColor: letter == _initial ? c.onAccent : c.forest,
                      backgroundColor: letter == _initial ? c.accent : c.sheetOption,
                      shape: RoundedRectangleBorder(
                        borderRadius: AppShape.field,
                      ),
                    ),
                    onPressed: () {
                      Navigator.pop(sheet);
                      _update(() => _initial = letter);
                    },
                    child: Text(letter ?? 'All'),
                  ),
                ),
            ],
          ),
        );
      },
    );
  }

  void _choosePath(LearningRepository library) {
    FocusScope.of(context).unfocus();
    final paths = glossaryTerms
        .map((term) => library.find(term.lessonKey)?.subject.id)
        .toSet();
    showAyreSheet<void>(
      context: context,
      builder: (sheet) {
        Widget option(String title, {String? id, bool group = false}) {
          final selected = id == _path && _groupByPath == group;
          return Semantics(
            selected: selected,
            child: LearnRow(
              title: title,
              trailing: selected
                  ? AyreIcon(AyreGlyph.check, color: LearnColors.of(sheet).forest)
                  : const SizedBox.shrink(),
              onTap: () {
                Navigator.pop(sheet);
                _update(() {
                  _initial = null;
                  _path = id;
                  _groupByPath = group;
                });
              },
            ),
          );
        }

        return AyreSheet(
          title: 'Browse by learning path',
          child: Column(
            children: [
              option('All paths'),
              option('Group by path', group: true),
              for (final path in library.collections)
                if (paths.contains(path.id)) option(path.title, id: path.id),
            ],
          ),
        );
      },
    );
  }

  int _rank(GlossaryTerm term) {
    if (_query.isEmpty) return 0;
    final names = term.names.map((n) => n.toLowerCase());
    if (names.contains(_query)) return 0;
    if (names.any((name) => name.startsWith(_query))) return 1;
    if (names.any((name) => name.contains(_query))) return 2;
    if (term.definition.toLowerCase().contains(_query)) return 3;
    if (term.example.toLowerCase().contains(_query)) return 4;
    return 5;
  }

  @override
  Widget build(BuildContext context) {
    final library = LearningScope.of(context);
    final c = LearnColors.of(context);
    final gutter = AppSpace.gutterOf(context);
    final floatSearchLabel =
        c.dark && MediaQuery.textScalerOf(context).scale(15) > 20;
    final path = library.collections.where((s) => s.id == _path).firstOrNull;
    final saved = library.progress.savedTerms;
    final ranked = <GlossaryTerm, int>{
      for (final term in glossaryTerms)
        if ((!_savedOnly || saved.contains(term.name)) &&
            (path == null || library.find(term.lessonKey)?.subject == path))
          term: _rank(term),
    };
    final results = ranked.keys.where((term) =>
        ranked[term]! < 5 &&
        (_initial == null || term.label.startsWith(_initial!))).toList()
      ..sort((a, b) {
        final rank = ranked[a]!.compareTo(ranked[b]!);
        return rank == 0
            ? a.label.toLowerCase().compareTo(b.label.toLowerCase())
            : rank;
      });
    final recent = library.progress.recentTerms
        .map((name) => _termsByName[name.toLowerCase()])
        .whereType<GlossaryTerm>()
        .where(results.contains)
        .take(4);
    final sections = <String, List<GlossaryTerm>>{};
    if (_groupByPath) {
      for (final subject in library.collections) {
        final terms = results
            .where((term) => library.find(term.lessonKey)?.subject == subject)
            .toList();
        if (terms.isNotEmpty) sections[subject.title] = terms;
      }
    } else {
      for (final term in results) {
        final heading = _query.isEmpty
            ? term.label[0]
            : switch (ranked[term]) {
                4 => 'In examples',
                3 => 'In definitions',
                _ => 'Terms and aliases',
              };
        (sections[heading] ??= []).add(term);
      }
    }

    Widget control(String label, VoidCallback onTap, {bool active = false}) {
      return TextButton.icon(
        iconAlignment: IconAlignment.end,
        style: TextButton.styleFrom(
          minimumSize: const Size(48, 48),
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
          foregroundColor: active ? c.onAccent : c.forest,
          backgroundColor: active ? c.accent : c.sage,
          textStyle: c.label,
        ),
        icon: AyreIcon(AyreGlyph.down, size: 16, color: active ? c.onAccent : c.forest),
        label: Text(label),
        onPressed: onTap,
      );
    }

    return LearnPage(
      title: _savedOnly ? 'Saved terms' : 'Glossary',
      actions: [
        Semantics(
          selected: _savedOnly,
          child: IconButton(
            tooltip: _savedOnly ? 'Show all terms' : 'Show saved terms',
            icon: AyreIcon(
              AyreGlyph.bookmark,
              color: c.forest,
              filled: _savedOnly,
            ),
            onPressed: () => _update(() {
              _initial = null;
              _savedOnly = !_savedOnly;
            }),
          ),
        ),
      ],
      child: CustomScrollView(
        controller: _scroll,
        keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
        slivers: [
          PinnedHeaderSliver(
            child: ColoredBox(
              color: c.paper,
              child: Padding(
                padding: EdgeInsets.fromLTRB(
                  gutter,
                  floatSearchLabel ? AppSpace.md : AppSpace.xxs,
                  gutter,
                  AppSpace.s8,
                ),
                child: TextField(
                  controller: _search,
                  decoration: InputDecoration(
                    labelText: 'Search words and examples',
                    floatingLabelBehavior: floatSearchLabel
                        ? FloatingLabelBehavior.always
                        : null,
                    prefixIcon: Center(
                      widthFactor: 1,
                      heightFactor: 1,
                      child: AyreIcon(AyreGlyph.search, color: c.muted),
                    ),
                    suffixIcon: _query.isEmpty
                        ? null
                        : IconButton(
                            tooltip: 'Clear search',
                            icon: AyreIcon(AyreGlyph.close, color: c.muted),
                            onPressed: () {
                              _search.clear();
                              _find('');
                            },
                          ),
                  ),
                  textInputAction: TextInputAction.search,
                  onChanged: _find,
                ),
              ),
            ),
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: gutter, vertical: 6),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: 12,
                children: [
                  if (_query.isEmpty && _initial == null && !_savedOnly)
                    Text(
                      'Look up a word, see it in a short example and follow the lesson link to try it in context.',
                      style: c.reading,
                    ),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      if (_query.isEmpty)
                        control(
                          _initial ?? 'A–Z',
                          () => _chooseLetter(ranked.keys),
                          active: _initial != null,
                        ),
                      control(
                        path?.title ?? (_groupByPath ? 'By path' : 'All paths'),
                        () => _choosePath(library),
                        active: path != null || _groupByPath,
                      ),
                      Semantics(
                        liveRegion: true,
                        child: AyreText(
                          '${results.length} ${results.length == 1 ? "term" : "terms"}',
                          style: c.meta,
                        ),
                      ),
                    ],
                  ),
                  if (_query.isEmpty &&
                      _initial == null &&
                      !_savedOnly &&
                      recent.isNotEmpty) ...[
                    Text('Recently viewed', style: c.meta),
                    Wrap(
                      spacing: 6,
                      runSpacing: 6,
                      children: [
                        for (final term in recent)
                          FilledButton(
                            style: FilledButton.styleFrom(
                              foregroundColor: c.forest,
                              minimumSize: const Size(48, 48),
                              backgroundColor: c.track,
                            ).copyWith(side: c.optionFocus()),
                            onPressed: () => showDefinition(context, term),
                            child: Text(term.label),
                          ),
                      ],
                    ),
                  ],
                  if (results.isEmpty) ...[
                    Text(
                      _savedOnly && saved.isEmpty
                          ? 'Tap the bookmark beside a word to save it here.'
                          : "We couldn’t find any matches. Try a shorter word, or look in another path.",
                      style: c.reading,
                    ),
                    TextButton(
                      onPressed: _clear,
                      child: const Text('Show all terms'),
                    ),
                  ],
                ],
              ),
            ),
          ),
          for (final section in sections.entries) ...[
            SliverToBoxAdapter(
              child: Padding(
                padding: EdgeInsets.fromLTRB(gutter, 20, gutter, 4),
                child: Semantics(
                  header: true,
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(
                          section.key,
                          style: c.sectionTitle.copyWith(color: c.forest),
                        ),
                      ),
                      const SizedBox(width: 12),
                      SizedBox(width: 32, child: Divider(color: c.line)),
                    ],
                  ),
                ),
              ),
            ),
            SliverPadding(
              padding: EdgeInsets.symmetric(horizontal: gutter),
              sliver: SliverList.builder(
                itemCount: section.value.length,
                itemBuilder: (context, index) {
                  final term = section.value[index];
                  return LearnRow(
                    key: ValueKey(term.name),
                    title: term.label,
                    subtitle: ranked[term] == 4 ? term.example : term.definition,
                    trailing: _TermBookmark(library: library, term: term),
                    onTap: () => showDefinition(context, term),
                  );
                },
              ),
            ),
          ],
          const SliverToBoxAdapter(child: SizedBox(height: 32)),
        ],
      ),
    );
  }
}
