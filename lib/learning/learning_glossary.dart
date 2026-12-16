import 'dart:async';

import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';

import '../screens/lesson_screen.dart';
import '../theme/app_theme.dart';
import '../widgets/ayre_icons.dart';
import '../widgets/ayre_sheet.dart';
import 'learn_art.dart';
import 'learn_design.dart';
import 'learning_repository.dart';
import 'story_choice.dart';

class GlossaryTerm {
  const GlossaryTerm(
    this.name,
    this.hindi,
    this.definition,
    this.lessonKey,
    this.example, [
    this.aliases = const [],
  ]);

  final String name;
  final String hindi;
  final String definition;
  final String lessonKey;
  final String example;
  final List<String> aliases;

  Iterable<String> get names => [name, ...aliases, hindi];

  // Keep historical bookmark IDs while displaying the same terms as the lessons.
  String get label => switch (name) {
    'Entry' => 'Entry price',
    'Exit' => 'Exit price',
    'Target' => 'Target (planned exit price)',
    _ => name,
  };

  String title(bool bilingual) => bilingual ? '$label · $hindi' : label;
}

const List<GlossaryTerm> glossaryTerms = [
  GlossaryTerm(
    'Absolute return',
    'कुल रिटर्न',
    'How much you gained or lost over the whole time you held an investment.',
    'absolute_return',
    '₹100 growing to ₹120 is a 20% gain, whether it took a month or a year.',
  ),
  GlossaryTerm(
    'Annualised return',
    'सालाना रिटर्न',
    'The steady yearly rate that would turn your starting amount into your final amount.',
    'annualised',
    'At 10% a year, ₹100 becomes ₹110, then ₹121. The actual years can differ.',
    ['annualized return'],
  ),
  GlossaryTerm(
    'Ask',
    'बेचने का भाव',
    'The price a seller wants for a share.',
    'liquidity',
    'If sellers want ₹100 and ₹102, the best ask is ₹100.',
    ['ask price'],
  ),
  GlossaryTerm(
    'Assets',
    'संपत्तियाँ',
    'Things a business owns or controls that can help it earn money.',
    'balance_sheet',
    'A shop’s ₹5,000 fridge and ₹2,000 in cash are both assets.',
    ['asset'],
  ),
  GlossaryTerm(
    'Averaging down',
    'औसत लागत घटाना',
    'Buying more at a lower price brings down your average cost per share.',
    'averaging_down',
    'Buy one share at ₹100 and another at ₹80. The average falls to ₹90, but you now have two shares at risk.',
  ),
  GlossaryTerm(
    'Balance sheet',
    'बैलेंस शीट',
    'A picture of what a company owns and owes on one date.',
    'balance_sheet',
    '₹500 in assets minus ₹200 owed leaves ₹300 for the owners on the books.',
  ),
  GlossaryTerm(
    'Bid',
    'खरीदने की बोली',
    'The price someone offers to pay for a share.',
    'liquidity',
    'If two buyers offer ₹98 and ₹99, the best bid is ₹99.',
  ),
  GlossaryTerm(
    'Bonus issue',
    'बोनस शेयर जारी करना',
    'A company gives extra shares to eligible owners in proportion to what they hold.',
    'bonus_issue',
    'A one-for-one bonus doubles 10 shares to 20. The price per share usually adjusts.',
    ['bonus shares', 'bonus'],
  ),
  GlossaryTerm(
    'Broker',
    'स्टॉक ब्रोकर',
    'The firm or person who sends your order to the exchange.',
    'exchange',
    'You ask to buy 20 shares. Your broker sends the order for a match.',
    ['stockbroker'],
  ),
  GlossaryTerm(
    'Brokerage',
    'ब्रोकरेज शुल्क',
    'A fee a broker may charge you for a trade.',
    'cost_drag',
    'Two orders at ₹2 each cost ₹4 in brokerage.',
  ),
  GlossaryTerm(
    'Call option',
    'खरीदने का अधिकार',
    'A contract that gives you the right to buy at a set price, or receive the cash difference under its rules.',
    'call_put',
    'A ₹100 call is worth ₹8 per unit at expiry if the share ends at ₹108, before the premium.',
    ['call', 'CE'],
  ),
  GlossaryTerm(
    'Candle body',
    'कैंडल का मुख्य भाग',
    'The thick part of a candle joins the first and last prices for the period.',
    'candlesticks',
    'A ₹100 open and ₹103 close make a body ₹3 tall.',
    ['body'],
  ),
  GlossaryTerm(
    'Candlestick',
    'कैंडलस्टिक',
    'One mark on a chart shows the first, highest, lowest and last prices in a period.',
    'candlesticks',
    'A candle opens at ₹100, reaches ₹105 and ₹98, and closes at ₹102. It can’t tell you which extreme came first.',
    ['candlesticks', 'candle'],
  ),
  GlossaryTerm(
    'Capital gain',
    'पूँजीगत लाभ',
    'A gain from selling a capital asset for more than its cost under the relevant tax rules.',
    'tax_basics',
    'An investment bought for ₹80 and sold for ₹95 gains ₹15 before costs or adjustments.',
    ['capital gains'],
  ),
  GlossaryTerm(
    'Cash flow',
    'नकदी का आना-जाना',
    'Cash that actually comes in or goes out of a business.',
    'cash_flow',
    'You bill ₹500 in March. If the customer pays in April, that cash comes in during April.',
  ),
  GlossaryTerm(
    'Circuit breaker',
    'कारोबार पर अस्थायी रोक',
    'A rule that pauses trading when the whole market moves far enough.',
    'trading_day',
    'A sharp index fall can pause trades in many shares during the session.',
    ['circuit', 'circuits'],
  ),
  GlossaryTerm(
    'Compounding',
    'चक्रवृद्धि',
    'Each new percentage change applies to the money you have after the last change.',
    'compounding',
    'Two gains of 10% take ₹100 to ₹110, then ₹121.',
  ),
  GlossaryTerm(
    'Conflict of interest',
    'हितों का टकराव',
    'A personal or business interest that could sway someone’s judgement.',
    'disclosures',
    'A firm covers a company that also pays it for other work.',
    ['conflicts of interest'],
  ),
  GlossaryTerm(
    'Confirmation bias',
    'अपनी राय की पुष्टि का झुकाव',
    'You give more weight to facts that fit what you already believe.',
    'confirmation_bias',
    'You expect sales to rise and read only reports that agree.',
  ),
  GlossaryTerm(
    'Contract note',
    'सौदे का विवरण',
    'A record from your broker of the trades made for you and the charges.',
    'personal_results',
    'You can compare the ₹101 price on the note with the ₹100 you expected.',
    ['contract notes'],
  ),
  GlossaryTerm(
    'Corporate action',
    'कंपनी की औपचारिक कार्रवाई',
    'A company decision that affects its shares or the people who own them.',
    'corporate_actions',
    'A two-for-one split turns 10 shares into 20.',
    ['corporate actions'],
  ),
  GlossaryTerm(
    'Correlation',
    'सहसंबंध',
    'How closely two things tend to move together over time.',
    'correlation',
    'If two shares often rise and fall together, their returns may have a positive correlation.',
  ),
  GlossaryTerm(
    'Debt',
    'कर्ज़',
    'Money you or a business have borrowed and must pay back.',
    'debt',
    'A company borrows ₹500. It owes ₹500 plus any interest.',
  ),
  GlossaryTerm(
    'Delivery',
    'शेयरों का हस्तांतरण',
    'The actual transfer of shares to complete a purchase or sale.',
    'holding_styles',
    'After delivery of 12 shares, the buyer can see them in the demat account.',
  ),
  GlossaryTerm(
    'Demat account',
    'डीमैट खाता',
    'The account that holds your shares electronically.',
    'demat',
    'Your statement shows 12 shares in a company after the purchase settles.',
    ['demat'],
  ),
  GlossaryTerm(
    'Derivative',
    'डेरिवेटिव',
    'A contract whose value depends on something else, such as a share or index.',
    'futures_options',
    'A contract tied to a share can change in value as that share moves from ₹90 to ₹95.',
    ['derivatives'],
  ),
  GlossaryTerm(
    'Disclosure',
    'खुलासा',
    'A note that tells you about interests or ties that may matter when you read a report.',
    'disclosures',
    'The author says they own shares in the company they cover.',
    ['disclosures'],
  ),
  GlossaryTerm(
    'Diversification',
    'अलग-अलग जगह निवेश',
    'Spreading your money across investments that face different risks.',
    'diversification',
    'One of five equal holdings falls 10%. If the others stay flat, you lose 2% overall.',
  ),
  GlossaryTerm(
    'Dividend',
    'लाभांश',
    'A payment a company makes to eligible shareholders.',
    'dividend',
    '₹3 for each of 10 eligible shares gives you ₹30 before tax.',
    ['dividends'],
  ),
  GlossaryTerm(
    'Drawdown',
    'शिखर से गिरावट',
    'How far your balance has fallen from its high point.',
    'compounding',
    'A fall from a peak of ₹500 to ₹400 is a 20% drawdown.',
  ),
  GlossaryTerm(
    'Entry',
    'प्रवेश भाव',
    'The price where you get in, or where a recommendation starts measuring the move.',
    'levels',
    'An entry price of ₹100 and a rise to ₹110 mean a 10% gain before costs.',
    ['entry price'],
  ),
  GlossaryTerm(
    'EPS',
    'प्रति शेयर कमाई',
    'The profit for each ordinary share, using the average share count over the period.',
    'pe',
    'If the share count stays at 100 and owners’ profit is ₹500, earnings per share are ₹5.',
    ['earnings per share'],
  ),
  GlossaryTerm(
    'Equity',
    'मालिकों की हिस्सेदारी',
    'What belongs to the owners on the books after taking away what the business owes.',
    'balance_sheet',
    '₹600 in assets minus ₹200 owed leaves ₹400 in equity.',
    ['shareholders’ equity', 'shareholders equity'],
  ),
  GlossaryTerm(
    'Exchange',
    'स्टॉक एक्सचेंज',
    'A market where buyers’ and sellers’ orders can meet.',
    'exchange',
    'A buyer offers ₹100 and a seller accepts it. The exchange matches their orders.',
    ['stock exchange'],
  ),
  GlossaryTerm(
    'Exercise',
    'अधिकार का इस्तेमाल',
    'Using the right an option gives its buyer.',
    'contract_settlement',
    'With a physically settled call, exercising means paying the strike price and taking the shares.',
    ['exercised'],
  ),
  GlossaryTerm(
    'Exit',
    'निकासी भाव',
    'The price where you get out, or plan to get out, of a trade.',
    'levels',
    'An entry price of ₹100 and an exit price of ₹106 give you ₹6 a share before costs.',
    ['exit price', 'target exit'],
  ),
  GlossaryTerm(
    'Exit call',
    'बाहर निकलने की सूचना',
    'An update saying an analyst has closed a recommendation.',
    'exit_updates',
    'The analyst closes the recommendation on 5 May. You can check your own sale separately with your broker.',
    ['exit update'],
  ),
  GlossaryTerm(
    'Expectancy',
    'औसत अपेक्षित नतीजा',
    'The average result your assumed chances and amounts would give over many tries.',
    'expectancy',
    'Equal chances of a ₹20 gain and a ₹10 loss give an average gain of ₹5 before costs.',
  ),
  GlossaryTerm(
    'Expiry',
    'समाप्ति की तारीख',
    'The date a contract ends.',
    'time_decay',
    'SEP gives the month. The full contract specifies the exact day.',
    ['expiry date'],
  ),
  GlossaryTerm(
    'F&O',
    'फ्यूचर्स और ऑप्शंस',
    'Two kinds of contracts linked to prices of shares, indices or other assets.',
    'futures_options',
    'A share can have both a futures contract and a call option tied to it.',
    ['futures and options'],
  ),
  GlossaryTerm(
    'Fill',
    'ऑर्डर का पूरा होना',
    'When some or all of your order actually trades.',
    'order_types',
    'You ask for 10 shares. Six trade at ₹100 and four at ₹101 in two fills.',
    ['fills', 'filled', 'fill price'],
  ),
  GlossaryTerm(
    'FOMO',
    'मौका चूकने का डर',
    'The fear you’ll miss out while other people gain.',
    'behavior_scenarios',
    'Seeing others post gains makes you want to act before reading the details.',
    ['fear of missing out'],
  ),
  GlossaryTerm(
    'Fundamental analysis',
    'बुनियादी विश्लेषण',
    'Studying the business behind a share and how it earns money.',
    'fundamentals',
    'You compare the company’s sales and debt over three years.',
  ),
  GlossaryTerm(
    'Futures',
    'वायदा अनुबंध',
    'Contracts that bind both sides to a future deal based on an agreed price.',
    'futures_options',
    'On 20 units, a ₹1 rise in the futures price gives the buyer ₹20 and costs the seller ₹20 before fees.',
    ['futures contract', 'futures contracts'],
  ),
  GlossaryTerm(
    'Gap',
    'भाव में छलाँग',
    'A jump from one traded price to another with no trades at the prices in between.',
    'gap_stop',
    'A share closes at ₹100 and next trades at ₹92.',
    ['gaps'],
  ),
  GlossaryTerm(
    'GST',
    'वस्तु एवं सेवा कर',
    'A tax on goods and services that can apply to some trading charges.',
    'cost_drag',
    'Your contract note may show GST on the brokerage fee.',
    ['goods and services tax'],
  ),
  GlossaryTerm(
    'GTT',
    'शर्त पूरी होने तक निर्देश',
    'A broker instruction to place an order when a condition is met.',
    'order_types',
    'A price hits ₹100. The broker sends a limit order that may still have to wait.',
    ['good till triggered'],
  ),
  GlossaryTerm(
    'Impersonation',
    'किसी और की पहचान का इस्तेमाल',
    'Someone pretends to be a person or firm you trust.',
    'impersonation',
    'A message copies a real firm’s name but gives a different phone number.',
  ),
  GlossaryTerm(
    'Implied volatility',
    'निहित अस्थिरता',
    'How much price movement an option’s price suggests in a model.',
    'implied_volatility',
    'Ahead of a result, a higher premium can imply a bigger possible move in either direction.',
    ['IV'],
  ),
  GlossaryTerm(
    'Index',
    'सूचकांक',
    'A number that tracks a basket of investments.',
    'indices',
    'One large company can lift an index even when several smaller shares fall.',
    ['indices'],
  ),
  GlossaryTerm(
    'Index fund',
    'इंडेक्स फंड',
    'A fund that tries to match a chosen index.',
    'index_investing',
    'If the index rises 5%, the fund may gain a little less after expenses.',
    ['index funds'],
  ),
  GlossaryTerm(
    'Intraday',
    'एक ही दिन का सौदा',
    'Getting in and out during the same trading session.',
    'holding_styles',
    'You buy at 11 in the morning and sell that afternoon.',
  ),
  GlossaryTerm(
    'Intrinsic value',
    'आंतरिक मूल्य',
    'The part of an option’s value you get from today’s price advantage alone.',
    'moneyness',
    'A call with a ₹100 strike has ₹10 of intrinsic value when the share is at ₹110.',
  ),
  GlossaryTerm(
    'Investment Adviser',
    'निवेश सलाहकार',
    'A professional who gives investment advice based on your situation.',
    'verify_registration',
    'An adviser considers your goals and how much loss you can bear.',
    ['IA', 'investment advisor'],
  ),
  GlossaryTerm(
    'Leverage',
    'कम रकम पर बड़ा जोखिम',
    'A small amount of money gives you exposure to a larger amount, so both gains and losses can loom large.',
    'leverage_lots',
    '₹200 supporting a ₹1,000 position means five times the exposure.',
  ),
  GlossaryTerm(
    'Liabilities',
    'देनदारियाँ',
    'What a business owes to others.',
    'balance_sheet',
    'A shop that owes a supplier ₹400 has a ₹400 liability.',
    ['liability'],
  ),
  GlossaryTerm(
    'Limit order',
    'सीमित भाव का ऑर्डर',
    'You set the most you’ll pay to buy or the least you’ll accept to sell.',
    'order_types',
    'With a ₹100 buy limit, you can pay ₹99 or ₹100. At ₹101 your order waits.',
    ['limit orders'],
  ),
  GlossaryTerm(
    'Liquidity',
    'खरीद-बिक्री में आसानी',
    'How easily you can trade the amount you want without moving the price much.',
    'liquidity',
    'With only 10 shares for sale at ₹100, buying 30 may mean paying more for the rest.',
  ),
  GlossaryTerm(
    'Long',
    'तेज़ी की पोज़िशन',
    'A position that gains when its price rises, before costs.',
    'long_short',
    'A share bought for ₹100 gains ₹10 in value if it rises to ₹110.',
    ['long position', 'long positions'],
  ),
  GlossaryTerm(
    'Loss aversion',
    'नुकसान का डर',
    'A loss can hurt more than an equal gain feels good.',
    'behavior_scenarios',
    'You forget a ₹100 gain in a day but worry about a ₹100 loss for a week.',
  ),
  GlossaryTerm(
    'Lot size',
    'एक लॉट में इकाइयाँ',
    'How many units one contract covers.',
    'leverage_lots',
    'If one lot covers 25 units, two lots cover 50.',
    ['lot', 'lots'],
  ),
  GlossaryTerm(
    'LTCG',
    'लंबी अवधि का पूँजीगत लाभ',
    'A gain on an asset that counts as long-term under the tax rules for that asset.',
    'tax_basics',
    'For an investment share, compare the purchase and sale dates with the rule for that tax year.',
    ['long-term capital gain', 'long-term capital gains'],
  ),
  GlossaryTerm(
    'Margin',
    'मार्जिन राशि',
    'Money or other accepted assets set aside to cover risk on a position.',
    'leverage_lots',
    'In one example, ₹200 supports a ₹1,000 position. A loss can exceed ₹200.',
  ),
  GlossaryTerm(
    'Mark-to-market',
    'बाज़ार भाव पर हिसाब',
    'Working out the gain or loss on an open position at a fresh market price.',
    'mark_to_market',
    'A ₹2 rise in the futures settlement price gives a buyer of 10 units ₹20.',
    ['MTM', 'mark to market'],
  ),
  GlossaryTerm(
    'Market cap',
    'बाज़ार पूँजीकरण',
    'The price of one share times the total number of shares outstanding.',
    'market_cap',
    '1,000 shares at ₹20 each give a market cap of ₹20,000.',
    ['market capitalisation', 'market capitalization'],
  ),
  GlossaryTerm(
    'Market order',
    'बाज़ार भाव का ऑर्डर',
    'An order to trade at the best prices available when it reaches the market.',
    'order_types',
    'One order can fill partly at ₹100 and partly at ₹101.',
    ['market orders'],
  ),
  GlossaryTerm(
    'Moneyness',
    'स्ट्राइक के मुकाबले भाव',
    'Whether the current price gives an option buyer an advantage over the strike.',
    'moneyness',
    'A ₹100 strike call is in the money at ₹105. It has a ₹5 advantage before the premium.',
    ['in the money', 'out of the money', 'at the money'],
  ),
  GlossaryTerm(
    'Net profit',
    'शुद्ध मुनाफ़ा',
    'What a company earns after expenses and tax.',
    'revenue',
    '₹500 of sales minus ₹400 of costs and tax leaves ₹100.',
  ),
  GlossaryTerm(
    'Nifty 50',
    'निफ्टी 50',
    'An index of 50 large companies listed on India’s NSE.',
    'indices',
    'One heavily weighted share can make a bigger difference to the index than several smaller ones.',
    ['Nifty'],
  ),
  GlossaryTerm(
    'Notional exposure',
    'अनुबंध का कुल संदर्भ मूल्य',
    'The full value represented by the units in a contract at a given price.',
    'leverage_lots',
    '25 units at ₹100 each represent ₹2,500, even if the margin is lower.',
    ['notional value'],
  ),
  GlossaryTerm(
    'Option',
    'विकल्प अनुबंध',
    'A contract giving a buyer a right and a seller a matching obligation.',
    'call_put',
    'You pay ₹4 for a call with a ₹100 strike. Its value at expiry depends on where the price ends.',
    ['options'],
  ),
  GlossaryTerm(
    'Order book',
    'खरीद-बिक्री के ऑर्डर की सूची',
    'A list of waiting buy and sell orders, grouped by price.',
    'order_types',
    'Buyers offer ₹99 for 12 shares. Sellers want ₹100 for 10.',
    ['order books'],
  ),
  GlossaryTerm(
    'OTP',
    'एक बार का पासवर्ड',
    'A private, one-time code to confirm an action.',
    'account_safety',
    'If a caller asks for your login code, keep it private and end the call.',
    ['OTPs', 'one-time password'],
  ),
  GlossaryTerm(
    'Outcome bias',
    'नतीजे से फ़ैसले को आँकना',
    'You judge a decision only by how it turned out.',
    'outcome_bias',
    'A lucky ₹50 gain makes you forget that you had missed a warning.',
  ),
  GlossaryTerm(
    'P/E',
    'भाव और कमाई का अनुपात',
    'How much you pay for each ₹1 of yearly earnings per share when earnings are positive.',
    'pe',
    'A ₹200 share with ₹10 in annual earnings per share has a P/E of 20.',
    ['price to earnings', 'price-to-earnings', 'P/E ratio', 'price to earnings ratio', 'price-to-earnings ratio'],
  ),
  GlossaryTerm(
    'Payoff',
    'समाप्ति पर मिलने वाला मूल्य',
    'What the option is worth at expiry before you subtract what you paid for it.',
    'option_payoff',
    'A ₹100 strike call pays ₹10 per unit if the share ends at ₹110.',
  ),
  GlossaryTerm(
    'Phishing',
    'जानकारी चुराने का झाँसा',
    'A fake message or page tries to trick you into sharing details or sending money.',
    'impersonation',
    'A message copies your broker’s logo and links to a lookalike login page.',
  ),
  GlossaryTerm(
    'Portfolio',
    'निवेश का समूह',
    'All the investments you hold together.',
    'diversification',
    'Your shares, bonds and fund units can be part of one portfolio.',
  ),
  GlossaryTerm(
    'Portfolio manager',
    'पोर्टफ़ोलियो प्रबंधक',
    'A professional who manages your investments under an agreement.',
    'match_roles',
    'A manager follows agreed limits and reports your holdings to you.',
  ),
  GlossaryTerm(
    'Position',
    'सौदे में हिस्सेदारी',
    'How much you hold or have sold short in a trade.',
    'position_size',
    'With 30 shares, a ₹1 change per share changes their total value by ₹30.',
    ['positions'],
  ),
  GlossaryTerm(
    'Potential return',
    'संभावित रिटर्न',
    'The percentage move from the entry price to the planned exit price.',
    'potential_return',
    'A rise from ₹80 to ₹100 would be 25%. The calculation leaves the chance of that rise unknown.',
  ),
  GlossaryTerm(
    'Pre-open',
    'बाज़ार खुलने से पहले की नीलामी',
    'An auction before normal trading helps find the first price for eligible shares.',
    'trading_day',
    'Buy and sell orders collected before the session can set an opening price of ₹100.',
    ['preopen', 'pre-open session'],
  ),
  GlossaryTerm(
    'Premium',
    'ऑप्शन की कीमत',
    'What the buyer pays for an option.',
    'option_payoff',
    'At ₹4 per unit, 25 units cost ₹100 before charges.',
    ['option premium'],
  ),
  GlossaryTerm(
    'Put option',
    'बेचने का अधिकार',
    'A contract that gives you the right to sell at a set price, or receive the cash difference under its rules.',
    'call_put',
    'A ₹100 put is worth ₹8 per unit at expiry if the share ends at ₹92, before the premium.',
    ['put', 'PE'],
  ),
  GlossaryTerm(
    'Rationale',
    'सिफ़ारिश का कारण',
    'The reasoning and evidence behind a recommendation.',
    'rationale',
    'An analyst expects higher profit because the company has cut its rent.',
  ),
  GlossaryTerm(
    'Recency bias',
    'हाल की बातों को ज़्यादा महत्व देना',
    'You give more weight to recent events because they are fresh in your mind.',
    'confirmation_bias',
    'One strong month overshadows a weak year.',
  ),
  GlossaryTerm(
    'Recommendation',
    'सिफ़ारिश',
    'An analyst’s published view about a particular investment.',
    'recommendation_card',
    'A report may give a reason, a date and a ₹100 entry price. Your orders are separate.',
    ['recommendations'],
  ),
  GlossaryTerm(
    'Reporting period',
    'रिपोर्ट की अवधि',
    'The span of time covered by the figures in a report.',
    'results',
    'A quarter ending in June covers April, May and June.',
  ),
  GlossaryTerm(
    'Research Analyst',
    'शोध विश्लेषक',
    'A professional who studies investments and publishes research.',
    'verify_registration',
    'An analyst describes a company’s results and risks in a report.',
    ['RA'],
  ),
  GlossaryTerm(
    'Resistance',
    'ऊपरी रुकावट का क्षेत्र',
    'An area where a rising price has often turned down.',
    'support_trend',
    'A share turns down near ₹120 twice, then later rises above it.',
  ),
  GlossaryTerm(
    'Revenue',
    'बिक्री से आय',
    'How much a business earns from sales before costs.',
    'revenue',
    'Selling 10 items for ₹50 each brings in ₹500 in revenue.',
    ['sales'],
  ),
  GlossaryTerm(
    'Risk to reward',
    'जोखिम और लाभ का अनुपात',
    'How much you plan to risk compared with how much you could gain.',
    'risk_win_rate',
    'A possible ₹5 loss and ₹10 gain give a ratio of 1 to 2.',
    ['risk:reward', 'risk/reward', 'risk-to-reward', 'risk to reward ratio', 'risk-to-reward ratio'],
  ),
  GlossaryTerm(
    'ROE',
    'इक्विटी पर रिटर्न',
    'How much profit a company makes for each ₹100 of owners’ money on its books.',
    'roe',
    '₹10 profit on ₹100 of average equity gives a 10% return on equity for that period.',
    ['return on equity'],
  ),
  GlossaryTerm(
    'SCORES',
    'सेबी की शिकायत प्रणाली',
    'SEBI’s online service for filing and tracking eligible market complaints.',
    'complaints',
    'You can follow an unresolved complaint against a broker with its reference number.',
  ),
  GlossaryTerm(
    'SEBI',
    'भारतीय प्रतिभूति और विनिमय बोर्ड',
    'The Securities and Exchange Board of India oversees India’s securities market.',
    'verify_registration',
    'You can use SEBI’s official records to check a firm’s registration.',
    ['Securities and Exchange Board of India'],
  ),
  GlossaryTerm(
    'Sector',
    'उद्योग क्षेत्र',
    'A group of companies doing similar work.',
    'sectors',
    'Two banks can be in the same sector even if they serve different customers.',
    ['sectors'],
  ),
  GlossaryTerm(
    'Sensex',
    'सेंसेक्स',
    'An index of 30 major companies listed on India’s BSE.',
    'indices',
    'The Sensex can rise even if some of those shares fall.',
    ['BSE Sensex'],
  ),
  GlossaryTerm(
    'Settlement',
    'निपटान',
    'The final transfer of money and, when required, shares to complete a trade.',
    'trading_day',
    'A buyer pays ₹500 and receives five shares at ₹100 each.',
  ),
  GlossaryTerm(
    'Share',
    'शेयर',
    'One small unit of ownership in a company.',
    'shares',
    'If you hold 10 of 1,000 equal shares, you own 1% of the company.',
    ['shares', 'stock', 'stocks'],
  ),
  GlossaryTerm(
    'Short',
    'मंदी की पोज़िशन',
    'A position that gains as its price falls and loses as it rises, before costs.',
    'long_short',
    'Selling at ₹100 and buying back at ₹110 costs you ₹10 a share before fees.',
    ['short position', 'short selling', 'short sale', 'short positions'],
  ),
  GlossaryTerm(
    'SIP',
    'नियमित निवेश योजना',
    'A plan to invest a set amount in a fund at regular times.',
    'index_investing',
    '₹500 buys 20 units at ₹25 each. At ₹20 each, the same ₹500 buys 25 units.',
    ['systematic investment plan', 'SIPs'],
  ),
  GlossaryTerm(
    'Slippage',
    'अनुमान और सौदे के भाव का अंतर',
    'The gap between the price you expected and the price you actually got.',
    'cost_drag',
    'You expect to pay ₹100 and pay ₹101. The difference is ₹1 per share.',
  ),
  GlossaryTerm(
    'SmartODR',
    'ऑनलाइन विवाद समाधान',
    'A service to help settle eligible disputes in the securities market online.',
    'complaints',
    'A neutral person can help a customer and a broker try to agree on a solution.',
    ['Smart ODR'],
  ),
  GlossaryTerm(
    'Split',
    'शेयर विभाजन',
    'A company divides each share into more pieces while your share of ownership stays the same.',
    'corporate_actions',
    'In a two-for-one split, one ₹100 share becomes two at an adjusted ₹50 each.',
    ['stock split', 'share split', 'stock splits'],
  ),
  GlossaryTerm(
    'Spread',
    'बोली और माँग का अंतर',
    'The gap between the best price a buyer offers and the lowest price a seller asks.',
    'liquidity',
    'A ₹99 bid and a ₹101 ask leave a ₹2 spread.',
    ['bid-ask spread'],
  ),
  GlossaryTerm(
    'Stamp duty',
    'स्टाम्प शुल्क',
    'A government charge that can apply to a trade.',
    'cost_drag',
    'Your contract note may show stamp duty on a purchase separately from brokerage.',
  ),
  GlossaryTerm(
    'STCG',
    'छोटी अवधि का पूँजीगत लाभ',
    'A gain on an asset that counts as short-term under the tax rules for that asset.',
    'tax_basics',
    'Even a large gain can count as short-term if you held the shares for a short enough time.',
    ['short-term capital gain', 'short-term capital gains'],
  ),
  GlossaryTerm(
    'Stop',
    'नुकसान सीमित करने का भाव',
    'The price where you plan to get out to limit a loss.',
    'gap_stop',
    'A stop at ₹90 can trigger a sale that fills at ₹87 after a gap.',
    ['stop-loss', 'stop loss', 'stop order', 'stoploss', 'stop price'],
  ),
  GlossaryTerm(
    'Stop-limit order',
    'ट्रिगर के बाद सीमित भाव का ऑर्डर',
    'A price trigger sends an order that can trade only at your limit or better.',
    'order_types',
    'A sale triggered at ₹90 with a limit of ₹89 can stay unfilled at ₹85.',
    ['SL', 'SL limit', 'stop-limit', 'stop limit order'],
  ),
  GlossaryTerm(
    'Stop-market order',
    'ट्रिगर के बाद बाज़ार भाव का ऑर्डर',
    'A price trigger sends an order to trade at the best prices available.',
    'order_types',
    'After a ₹90 trigger, your sale could fill at ₹88 if that’s the best available bid.',
    ['SL-M', 'stop-market', 'stop market order'],
  ),
  GlossaryTerm(
    'Strike',
    'तय भाव',
    'The price fixed in an option contract for buying or selling, or for working out a cash payment.',
    'option_label',
    'A call labelled SEP 100 CE has a strike price of ₹100.',
    ['strike price'],
  ),
  GlossaryTerm(
    'STT',
    'प्रतिभूति लेनदेन कर',
    'A tax on certain purchases and sales of securities in India.',
    'cost_drag',
    'Your contract note can list STT separately from brokerage.',
    ['securities transaction tax'],
  ),
  GlossaryTerm(
    'Sunk cost',
    'पहले ही खर्च हो चुकी रकम या समय',
    'Time or money you’ve already spent and can’t get back.',
    'behavior_scenarios',
    'Four hours spent reading a report are gone even if the business changes its plans.',
  ),
  GlossaryTerm(
    'Support',
    'निचले सहारे का क्षेत्र',
    'An area where a falling price has often turned up.',
    'support_trend',
    'A share bounces near ₹90 twice and later falls through it.',
  ),
  GlossaryTerm(
    'Survivorship bias',
    'सिर्फ़ बचे हुए उदाहरणों को देखना',
    'You draw a conclusion from the survivors and leave out those that disappeared.',
    'survivorship',
    'A chart of today’s companies misses firms that closed.',
  ),
  GlossaryTerm(
    'T+1',
    'अगले निपटान दिवस पर सौदा पूरा होना',
    'The trade settles on the next working day for settlement.',
    'trading_day',
    'A Monday trade settles on Tuesday if Tuesday is a settlement day.',
  ),
  GlossaryTerm(
    'Target',
    'लक्ष्य भाव',
    'Another name for the planned exit price if the trade goes well.',
    'levels',
    'A ₹120 target means a planned exit price of ₹120. The price may never reach it.',
    ['target price'],
  ),
  GlossaryTerm(
    'Technical analysis',
    'तकनीकी विश्लेषण',
    'Studying past prices and trading activity to spot patterns.',
    'fundamentals',
    'You compare the share price and volume before and after results.',
  ),
  GlossaryTerm(
    'Time decay',
    'समय के साथ मूल्य में कमी',
    'An option’s extra value for time tends to shrink as expiry gets closer, other things equal.',
    'time_decay',
    'If the share stays at ₹95, a ₹100 call worth ₹2 today can end at zero at expiry.',
  ),
  GlossaryTerm(
    'Time value',
    'बचे समय का मूल्य',
    'The extra amount you pay for what could happen before the option ends.',
    'time_decay',
    'In a simple example, a ₹12 premium with ₹8 of intrinsic value leaves ₹4 of time value.',
  ),
  GlossaryTerm(
    'TPIN',
    'लेनदेन का गोपनीय पिन',
    'A private code that can approve a transfer from your demat account.',
    'account_safety',
    'A caller claiming to fix a problem asks for your TPIN. Keep it private.',
    ['TPINs'],
  ),
  GlossaryTerm(
    'Trading account',
    'ट्रेडिंग खाता',
    'The account you use to place orders through a broker.',
    'demat',
    'You order 10 shares here. After settlement you see them in your demat account.',
  ),
  GlossaryTerm(
    'Trend',
    'कीमत का रुझान',
    'The overall direction prices take over a period.',
    'support_trend',
    'Closing prices of ₹90, ₹94 and ₹97 show a rise over three days.',
  ),
  GlossaryTerm(
    'Underlying',
    'आधार संपत्ति',
    'The share, index or other asset a contract follows.',
    'option_label',
    'If a call is tied to a ₹110 share, that share is the underlying. Its price can change while the strike stays fixed.',
    ['underlying asset', 'underlying share', 'underlying price'],
  ),
  GlossaryTerm(
    'UPI PIN',
    'यूपीआई पिन',
    'Your private code that can approve a payment from your account.',
    'account_safety',
    'A request to enter a PIN to receive a refund is a warning sign.',
    ['UPI PINs'],
  ),
  GlossaryTerm(
    'Volatility',
    'उतार-चढ़ाव',
    'How much the changes in a price vary over time.',
    'volume',
    'Daily moves of +5% and −5% vary more than +1% and −1%.',
  ),
  GlossaryTerm(
    'Volume',
    'कारोबार की मात्रा',
    'How many shares or other units traded over a period.',
    'volume',
    'Two trades of 20 and 30 shares give a volume of 50.',
  ),
  GlossaryTerm(
    'Wick',
    'कैंडल की पतली रेखा',
    'The thin line from the candle body to the high or low price.',
    'candlesticks',
    'With a ₹100 open, ₹103 close and ₹108 high, the top wick covers ₹5.',
    ['wicks', 'shadow'],
  ),
  GlossaryTerm(
    'Win rate',
    'लाभ वाले सौदों का प्रतिशत',
    'The share of trades in a group that ended in a gain.',
    'risk_win_rate',
    'If six of 10 trades made money, the win rate is 60%, regardless of how much each made.',
  ),
];

final _termsByName = {
  for (final term in glossaryTerms)
    for (final name in term.names) name.toLowerCase(): term,
};

// Longest first keeps "exit call" and "stop-limit order" intact. An explicit
// {{term|display text}} from an online lesson always wins over inferred terms.
final _aliasPattern = (_termsByName.keys.toList()
  ..sort((a, b) => b.length.compareTo(a.length)))
  .map(RegExp.escape).join('|');
final _words = RegExp(
  r'\{\{([^{}|]+)\|([^{}|\n]+)\}\}|(?<![A-Za-z0-9])(' + _aliasPattern + r')(?![A-Za-z0-9])',
  caseSensitive: false,
);

// Restrict ordinary verbs and adjectives to the lessons where they have a
// market meaning. Editors can also opt in with explicit markup.
const _contextWords = <String,Set<String>>{
  'ask': {'liquidity','exchange','order_types','trading_day'},
  'body': {'candlesticks'},
  'call': {'call_put','moneyness','option_label','option_payoff','time_decay','contract_settlement','implied_volatility'},
  'put': {'call_put','moneyness','option_label','option_payoff','time_decay','contract_settlement','implied_volatility'},
  'long': {'long_short','futures_options','mark_to_market'},
  'short': {'long_short','futures_options','mark_to_market'},
  'support': {'support_trend'},
  'resistance': {'support_trend'},
  'exercise': {'call_put','option_payoff','contract_settlement','moneyness'},
  'lot': {'option_label','leverage_lots','contract_settlement','mark_to_market','option_payoff'},
  'stop': {'levels','gap_stop','price_path','recommendation_card','weekly_report_card','position_size','order_types','risk_win_rate','behavior_scenarios','myth_fact','pretrade_checklist','trade_journal','exit_updates','personal_results'},
  'entry': {'levels','potential_return','gap_stop','price_path','recommendation_card','weekly_report_card','position_size','risk_win_rate','personal_results','absolute_return','trade_journal'},
  'exit': {'levels','potential_return','gap_stop','price_path','recommendation_card','weekly_report_card','position_size','risk_win_rate','personal_results','absolute_return','trade_journal','exit_updates'},
};

GlossaryTerm? _termFor(Match match, String key) {
  final explicit = match.group(1);
  if (explicit != null) {
    return _termsByName[explicit.toLowerCase()] ??
      _termsByName[explicit.replaceAll('_', ' ').toLowerCase()];
  }
  final word = match.group(3)!;
  final lower = word.toLowerCase();
  if (_contextWords[lower]?.contains(key) == false) return null;
  if (const {'CE','PE','RA','IA','IV','SL'}.contains(word.toUpperCase()) &&
      word != word.toUpperCase()) return null;
  return _termsByName[lower];
}

String annotateLesson(String key, String body) {
  return body.replaceAllMapped(_words, (match) {
    final term = _termFor(match, key);
    if (term == null || match.group(1) != null) return match[0]!;
    return '{{${term.name}|${match[0]}}}';
  });
}

Set<String> glossaryMatches(String text) => {
  for (final match in _words.allMatches(text))
    if (_termFor(match, '') case final term?) term.name,
};

void showDefinition(BuildContext context, GlossaryTerm term) {
  final library = LearningScope.of(context);
  unawaited(library.viewTerm(term.name));
  final lesson = library.find(term.lessonKey);
  showAyreSheet<void>(
    context: context,
    builder: (sheetContext) {
      final c = LearnColors.of(sheetContext);
      return AyreSheet(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: AppSpace.s13,
          children: [
            Row(
              children: [
                Expanded(
                  child: Semantics(
                    header: true,
                    child: Text(term.title(library.progress.hindiTerms), style: c.title(25)),
                  ),
                ),
                _TermBookmark(library: library, term: term),
              ],
            ),
            Text(term.definition, style: c.reading),
            DecoratedBox(
              decoration: BoxDecoration(
                color: lesson == null ? c.surface : c.tint(lesson.subject.id),
                borderRadius: BorderRadius.circular(18),
              ),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  spacing: 8,
                  children: [
                    if (lesson != null)
                      SizedBox(
                        height: 94,
                        child: LearnArt(subject: lesson.subject.id, concept: lesson.key),
                      ),
                    Text('Example', style: c.meta),
                    Text(term.example, style: c.reading),
                  ],
                ),
              ),
            ),
            if (lesson != null)
              LearnRow(
                title: 'See in lesson',
                subtitle: lesson.title,
                leading: AyreIcon(AyreGlyph.learn, color: c.forest),
                trailing: AyreIcon(AyreGlyph.forward, color: c.muted),
                onTap: () {
                  Navigator.pop(sheetContext);
                  if (context.mounted) {
                    showLearnPage(context, LessonScreen(lesson: lesson));
                  }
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
    setState(() => _busy = true);
    try {
      await widget.library.toggleTerm(widget.term.name);
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Could not save this change. Try again.')),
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
      final saved = widget.library.progress.savedTerms.contains(widget.term.name);
      return IconButton(
        tooltip: saved ? 'Remove ${widget.term.name} from saved terms'
            : 'Save ${widget.term.name}',
        constraints: const BoxConstraints(
          minWidth: AppSpace.minTarget,
          minHeight: AppSpace.minTarget,
        ),
        onPressed: _busy ? null : _toggle,
        color: LearnColors.of(context).forest,
        icon: AyreIcon(
          saved ? AyreGlyph.check : AyreGlyph.learn,
          color: LearnColors.of(context).forest, filled: saved,
        ),
      );
    },
  );
}

class LessonText extends StatefulWidget {
  const LessonText({super.key, required this.text, this.style, this.seen = const {}});

  final String text;
  final TextStyle? style;
  /// Canonical names encountered on earlier pages or blocks in reading order.
  final Set<String> seen;

  @override
  State<LessonText> createState() => _LessonTextState();
}

class _LessonTextState extends State<LessonText> {
  final _recognizers = <GlossaryTerm, TapGestureRecognizer>{};

  TapGestureRecognizer _recognizer(GlossaryTerm term) =>
      _recognizers.putIfAbsent(term, () => TapGestureRecognizer()
        ..onTap = () => showDefinition(context, term));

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
    final bilingual = LearningScope.maybeOf(context)?.progress.hindiTerms ?? false;
    final spans = <InlineSpan>[];
    final text = widget.text;
    final seen = {...widget.seen};
    var start = 0;
    for (final match in _words.allMatches(text)) {
      final term = _termFor(match, '');
      final word = match.group(2) ?? match[0]!;
      if (start < match.start) spans.add(TextSpan(text: text.substring(start, match.start)));
      start = match.end;
      if (term == null || !seen.add(term.name)) {
        spans.add(TextSpan(text: word));
        continue;
      }
      spans.add(TextSpan(
        text: word,
        recognizer: _recognizer(term),
        style: TextStyle(
          decoration: TextDecoration.underline,
          decorationStyle: TextDecorationStyle.dotted,
          decorationColor: colors.muted,
          decorationThickness: 1.1,
        ),
      ));
      if (bilingual && word != term.hindi) {
        spans.add(TextSpan(text: ' (${term.hindi})', style: TextStyle(color: colors.muted)));
      }
    }
    if (start < text.length) spans.add(TextSpan(text: text.substring(start)));
    return Text.rich(TextSpan(children: spans), style: widget.style ?? colors.reading);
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
  String? _track;
  String? _initial;
  bool _byTrack = false;
  bool _saving = false;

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

  void _filter(LearningRepository library) {
    showAyreSheet<void>(
      context: context,
      builder: (sheet) => AyreSheet(
        title: 'Browse by track',
        child: Column(
          children: [
            for (final path in [null, ...library.collections])
              LearnRow(
                title: path?.title ?? 'All tracks',
                trailing: _track == path?.id
                    ? AyreIcon(AyreGlyph.check, color: LearnColors.of(context).forest)
                    : const SizedBox.shrink(),
                onTap: () {
                  Navigator.pop(sheet);
                  _update(() {
                    _initial = null;
                    _track = path?.id;
                  });
                },
              ),
          ],
        ),
      ),
    );
  }

  Future<void> _language(bool value) async {
    setState(() => _saving = true);
    try {
      await LearningScope.of(context).preferences(hindiTerms: value);
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Couldn’t save your language preference on this device.')),
        );
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  int _rank(GlossaryTerm term) {
    if (_query.isEmpty) return 0;
    final names = term.names.map((n) => n.toLowerCase());
    if (names.contains(_query)) return 0;
    if (names.any((name) => name.startsWith(_query))) return 1;
    if (names.any((name) => name.contains(_query))) return 2;
    if (term.definition.toLowerCase().contains(_query)) return 3;
    return 4;
  }

  void _find(String value) => _update(() {
    _query = value.trim().toLowerCase();
    _initial = null;
  });

  @override
  Widget build(BuildContext context) {
    final library = LearningScope.of(context);
    final colors = LearnColors.of(context);
    final gutter = AppSpace.gutterOf(context);
    final bilingual = library.progress.hindiTerms;
    final track = library.collections.where((s) => s.id == _track).firstOrNull;
    final ranked = <GlossaryTerm, int>{
      for (final term in glossaryTerms)
        if (track == null || library.find(term.lessonKey)?.subject == track)
          term: _rank(term),
    };
    final available = ranked.keys.map((term) => term.name[0]).toSet();
    final results = ranked.keys.where((term) => ranked[term]! < 4 &&
        (_initial == null || term.name.startsWith(_initial!))).toList()
      ..sort((a, b) {
        final rank = ranked[a]!.compareTo(ranked[b]!);
        return rank == 0 ? a.name.toLowerCase().compareTo(b.name.toLowerCase()) : rank;
      });
    final recent = library.progress.recentTerms
        .map((name) => _termsByName[name.toLowerCase()])
        .whereType<GlossaryTerm>().where(results.contains).take(4);
    final sections = <String,List<GlossaryTerm>>{};
    final group = _byTrack && _query.isEmpty && track == null;
    if (group) {
      for (final path in library.collections) {
        final terms = results.where((term) => library.find(term.lessonKey)?.subject == path).toList();
        if (terms.isNotEmpty) sections[path.title] = terms;
      }
    } else {
      for (final term in results) {
        final heading = _query.isEmpty ? term.name[0] :
            ranked[term] == 3 ? 'In definitions' : 'Terms and aliases';
        (sections[heading] ??= []).add(term);
      }
    }

    return LearnPage(
      title: 'Glossary',
      actions: [
        Text('हिंदी', style: colors.label),
        Semantics(
          label: 'Hindi terms beside English',
          child: Switch(value: bilingual, onChanged: _saving ? null : _language),
        ),
      ],
      child: CustomScrollView(
        controller: _scroll,
        keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
        slivers: [
          SliverPadding(
            padding: EdgeInsets.symmetric(horizontal: gutter, vertical: 8),
            sliver: SliverToBoxAdapter(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  TextField(
                    controller: _search,
                    decoration: InputDecoration(
                      labelText: 'Find a term or meaning',
                      prefixIcon: AyreIcon(AyreGlyph.search, color: colors.muted),
                      suffixIcon: _query.isEmpty ? null : IconButton(
                        tooltip: 'Clear search',
                        icon: AyreIcon(AyreGlyph.close, color: colors.muted),
                        onPressed: () {
                          _search.clear();
                          _find('');
                        },
                      ),
                    ),
                    textInputAction: TextInputAction.search,
                    onChanged: _find,
                  ),
                  Wrap(
                    alignment: WrapAlignment.spaceBetween,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      TextButton.icon(
                        onPressed: () => _filter(library),
                        icon: AyreIcon(AyreGlyph.filter, color: colors.forest),
                        label: Text(track?.title ?? 'All tracks'),
                      ),
                      if (_query.isEmpty && track == null)
                        TextButton.icon(
                          onPressed: () => _update(() => _byTrack = !_byTrack),
                          icon: AyreIcon(AyreGlyph.sort, color: colors.forest),
                          label: Text(group ? 'Group A–Z' : 'Group by track'),
                        ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          if (_query.isEmpty)
            PinnedHeaderSliver(
              child: ColoredBox(
                color: colors.paper,
                child: SingleChildScrollView(
                  primary: false,
                  scrollDirection: Axis.horizontal,
                  padding: EdgeInsets.symmetric(horizontal: gutter),
                  child: Row(
                    children: [
                      for (final letter in [null,...'ABCDEFGHIJKLMNOPQRSTUVWXYZ'.split('')])
                        Semantics(
                          selected: letter == _initial,
                          child: TextButton(
                            style: TextButton.styleFrom(
                              minimumSize: const Size(48,48),
                              foregroundColor: letter == _initial ? colors.paper : colors.forest,
                              backgroundColor: letter == _initial ? colors.forest : null,
                            ),
                            onPressed: letter != null && !available.contains(letter)
                                ? null : () => _update(() => _initial = letter),
                            child: Text(letter ?? 'All'),
                          ),
                        ),
                    ],
                  ),
                ),
              ),
            ),
          if (_query.isEmpty && _initial == null && recent.isNotEmpty)
            SliverPadding(
              padding: EdgeInsets.symmetric(horizontal: gutter, vertical: 12),
              sliver: SliverToBoxAdapter(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Recently viewed', style: colors.label),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 6, runSpacing: 6,
                      children: [
                        for (final term in recent)
                          StoryChoice(
                            label: term.title(bilingual),
                            selected: false,
                            onTap: () => showDefinition(context, term),
                          ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          if (results.isEmpty)
            SliverToBoxAdapter(
              child: Padding(
                padding: EdgeInsets.all(gutter),
                child: Text('No matches. Try a shorter term or another track.', style: colors.reading),
              ),
            ),
          for (final section in sections.entries) ...[
            SliverToBoxAdapter(
              child: Padding(
                padding: EdgeInsets.fromLTRB(gutter,18,gutter,4),
                child: Semantics(
                  header: true,
                  child: Text(section.key, style: colors.title(22)),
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
                    title: term.title(bilingual),
                    subtitle: term.definition,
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
