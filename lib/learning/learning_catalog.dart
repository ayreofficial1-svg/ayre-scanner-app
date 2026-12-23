import '../services/market_models.dart';
import 'lesson_models.dart';

class LearningSubject {
  const LearningSubject(
    this.id,
    this.title,
    this.level,
    this.summary,
    this.aliases,
    this.order,
  );

  final String id;
  final String title;
  final String level;
  final String summary;
  final List<String> aliases;
  final List<String> order;
}

const subjects = [
  LearningSubject(
    'market',
    'Foundations',
    'Beginner',
    'Follow a share purchase from order to ownership.',
    ['Start here', 'Market foundations', 'Market basics', 'Basics', 'Markets'],
    [
      'shares',
      'exchange',
      'liquidity',
      'volume',
      'demat',
      'match_roles',
      'order_types',
      'trading_day',
      'long_short',
      'holding_styles',
      'candlesticks',
      'support_trend',
      'news_gaps',
      'indices',
      'market_cap',
      'sectors',
      'index_investing',
      'corporate_actions',
      'bonus_issue',
      'dividend',
    ],
  ),
  LearningSubject(
    'risk',
    'Risk and money',
    'Beginner to intermediate',
    'Calculate potential gains, planned losses and the effect of costs.',
    ['Risk and returns', 'Risk', 'Risk & returns'],
    [
      'levels',
      'gap_stop',
      'price_path',
      'potential_return',
      'risk_win_rate',
      'loss_recovery',
      'absolute_return',
      'position_size',
      'cost_drag',
      'small_sample',
      'expectancy',
      'compounding',
      'annualised',
      'diversification',
      'correlation',
      'tax_basics',
    ],
  ),
  LearningSubject(
    'app',
    'Read the research',
    'Beginner',
    'Read recommendations, track updates and interpret weekly reports.',
    ['Using Investee', 'Investee'],
    [
      'recommendation_card',
      'rationale',
      'disclosures',
      'research_limits',
      'weekly_report_card',
      'personal_results',
      'exit_updates',
    ],
  ),
  LearningSubject(
    'analysis',
    'Financial analysis',
    'Intermediate',
    'Connect sales, profits and cash flow to a company’s value.',
    ['Financial analysis', 'Fundamental', 'Fundamentals', 'Analysis'],
    [
      'fundamentals',
      'revenue',
      'results',
      'balance_sheet',
      'cash_flow',
      'pe',
      'roe',
      'debt',
    ],
  ),
  LearningSubject(
    'psychology',
    'Mind and habits',
    'All levels',
    'Spot biases and review the reasoning behind your decisions.',
    ['Trading psychology', 'Trading behaviour', 'Behavior', 'Psychology'],
    [
      'behavior_scenarios',
      'confirmation_bias',
      'averaging_down',
      'losing_streak',
      'outcome_bias',
      'survivorship',
      'myth_fact',
      'pretrade_checklist',
      'trade_journal',
    ],
  ),
  LearningSubject(
    'derivatives',
    'Derivatives',
    'Advanced',
    'Compare futures and options, from contract terms to settlement.',
    ['Derivatives explained', 'Derivatives', 'F&O'],
    [
      'futures_options',
      'mark_to_market',
      'call_put',
      'option_label',
      'moneyness',
      'option_payoff',
      'time_decay',
      'implied_volatility',
      'leverage_lots',
      'contract_settlement',
      'sebi_derivatives',
      'sebi_behaviour',
    ],
  ),
  LearningSubject(
    'safety',
    'Stay safe',
    'All levels',
    'Check investment claims, protect your account and report problems.',
    ['Investor protection', 'Safety', 'Protection'],
    [
      'scams',
      'verify_registration',
      'impersonation',
      'performance_claims',
      'complaints',
      'account_safety',
    ],
  ),
  LearningSubject(
    'library',
    'More from Investee',
    'All levels',
    'Explore additional lessons published by the research analyst.',
    [],
    [],
  ),
];

const _securities = LessonReference(
  'SEBI’s guide to the securities market',
  'https://investor.sebi.gov.in/pdf/reference-material/languages/english/SM%20Booklet_English_SEBI%20-%20Final_8ap%202022_low.pdf',
);

const _orders = LessonReference(
  'How orders trade on the NSE',
  'https://www.nseindia.com/static/trade/continuous-markets-FAQs',
);

const _settlement = LessonReference(
  'NSE Clearing’s settlement calendar',
  'https://www.nseclearing.in/introduction',
);

const _researchRoles = LessonReference(
  'SEBI’s guide to Research Analysts and Investment Advisers',
  'https://investor.sebi.gov.in/research_analyst.html',
);

const _sebiRegistration = LessonReference(
  'SEBI’s list of registered intermediaries',
  'https://www.sebi.gov.in/sebiweb/other/OtherAction.do?doRecognised=yes',
);

const _sameDay = LessonReference(
  'Optional same-day settlement',
  'https://www.nseclearing.in/t0-settlement-cycle',
);

const _shortSelling = LessonReference(
  'SEBI’s short selling rules',
  'https://www.sebi.gov.in/legal/circulars/jan-2024/framework-for-short-selling_80448.html',
);

const _indexFunds = LessonReference(
  'SEBI’s introduction to index funds',
  'https://investor.sebi.gov.in/index_mutual_fund.html',
);

const _regularInvesting = LessonReference(
  'SEBI’s guide to regular investing',
  'https://investor.sebi.gov.in/pdf/downloadable-documents/Financial%20Education%20Booklet%20-%20English.pdf#page=31',
);

const _shareSales = LessonReference(
  'Income Tax Department guidance on share sales',
  'https://www.incometaxindia.gov.in/en/sale-of-shares',
);

const _taxAct = LessonReference(
  'Income-tax Act, 2025, specified derivative transactions',
  'https://www.incometaxindia.gov.in/documents/20117/43006/Income-tax-Act-2025_2026_2026-08-25_10-41-45_a1d3cd_en.pdf/b6240d88-c54c-d2b6-04ee-5703d0bcde4f#page=92',
);

const _taxYear = LessonReference(
  'Which tax year’s rules apply',
  'https://www.incometax.gov.in/iec/foportal/help/all-topics/e-filing-services/objective-and-scope-new-act-faq',
);

const _researchAnalysts = LessonReference(
  'SEBI’s introduction to Research Analysts',
  'https://investor.sebi.gov.in/research_analyst.html',
);

const _researchRules = LessonReference(
  'SEBI Research Analysts Regulations, definitions and regulation 20',
  'https://www.sebi.gov.in/legal/regulations/oct-2026/securities-and-exchange-board-of-india-research-analysts-regulations-2014-last-amended-on-october-10-2026-_105294.html',
);

const _disclosures = LessonReference(
  'SEBI Research Analysts Regulations, regulations 19 and 20 on disclosures '
  'and research reports',
  'https://www.sebi.gov.in/legal/regulations/oct-2026/securities-and-exchange-board-of-india-research-analysts-regulations-2014-last-amended-on-october-10-2026-_105294.html',
);

const _statements = LessonReference(
  'SEC guide to financial statements',
  'https://www.sec.gov/about/reports-publications/beginners-guide-financial-statements',
);

const _terms = LessonReference(
  'NSE stock futures, options and lot sizes',
  'https://www.nseindia.com/static/products-services/equity-derivatives-individual-securities',
);

const _mtm = LessonReference(
  'How NSE Clearing settles derivatives',
  'https://www.nseclearing.in/clearing-settlement/equity-derivatives/settlement-mechanism',
);

const _optionPrice = LessonReference(
  'Options Industry Council guide to option prices',
  'https://www.optionseducation.org/referencelibrary/faq/option-price-behavior',
);

const _margin = LessonReference(
  'How NSE Clearing calculates margins',
  'https://www.nseclearing.in/risk-management/equity-derivatives/margins',
);

const _sebiProfitability = LessonReference(
  'SEBI’s profitability study, 20 Aug 2026',
  'https://www.sebi.gov.in/sebi_data/attachdocs/aug-2026/1787233506209.pdf',
  asOf: '2026-08-20',
);

const _sebiBehaviour = LessonReference(
  'SEBI’s trading behaviour study, table 16, 20 Aug 2026',
  'https://www.sebi.gov.in/sebi_data/attachdocs/aug-2026/1787233601328.pdf',
  asOf: '2026-08-20',
);

const _scamCheck = LessonReference(
  'SEBI’s guide to spotting scams',
  'https://investor.sebi.gov.in/spot-any-scam.html',
);

const _analystRegister = LessonReference(
  'SEBI’s register of research analysts',
  'https://sebi.gov.in/sebiweb/other/OtherAction.do?doRecognisedFpi=yes&intmId=14',
);

const _awareness = LessonReference(
  'SEBI’s investor safety guidance',
  'https://investor.sebi.gov.in/awareness-messages.html',
);

const _scores = LessonReference(
  'File or track a complaint with SCORES',
  'https://scores.sebi.gov.in/',
);

const _smartOdr = LessonReference(
  'SEBI’s guide to SMART ODR',
  'https://investor.sebi.gov.in/smart_orr.html',
);

const _payments = LessonReference(
  'NPCI’s guidance on payment scams',
  'https://www.npci.org.in/fraud-awareness',
);

const _dematApproval = LessonReference(
  'CDSL’s guide to demat authorisation',
  'https://www.cdslindia.com/Footer/Edis.html',
);

typedef ExamplePair = ({
  String first,
  double a,
  String second,
  double b,
  String unit,
});

/// Writing and review checklist for the bundled course
///
/// * Start with the reader’s question. Use everyday, active language suitable
///   for grades 6–8, one idea and at most two new terms per step.
/// * Reuse glossary spelling and explain the plain meaning first. Check the
///   first linked term and its aliases in context.
/// * Work through one small rupee example. Recompute it independently and
///   check the illustration, prediction, daily card and practice explanation.
/// * Give one caution, state where comparisons break down and leave the
///   formula or edge cases in the optional detail. Avoid personal advice.
/// * Verify dated claims against primary sources. Before publishing, have
///   tax, registration and derivatives wording reviewed by domain and
///   compliance specialists. Source check dates are not compliance sign-off.
/// * Keep stable keys, register the path, artwork, related topic and practice
///   cards, and check accessibility in both reading modes.
class Guide {
  const Guide(
    this.key,
    this.title,
    this.hook,
    this.explanation,
    this.takeaway,
    this.related, {
    required this.number,
    required this.activityTitle,
    required this.steps,
    required this.prediction,
    required this.activity,
    required this.simple,
    required this.deeper,
    required this.pitfall,
    required this.example,
    this.pair,
    this.formula,
    this.checkedOn,
    this.sources = const [],
  });

  final String key;
  final String? checkedOn;
  final String title;
  final String hook;
  final String explanation;
  final String takeaway;
  final String related;
  // Numbers are for display. Progress and exercises are keyed by key.
  final int number;
  final String activityTitle;
  final List<String> steps;
  final String prediction;
  final String activity;
  final String simple;
  final String deeper;
  final String pitfall;
  final String example;
  final ExamplePair? pair;
  final String? formula;
  final List<LessonReference> sources;

  Course toCourse(LearningSubject subject) => Course(
    id: 'guide/$key',
    title: title,
    category: subject.title,
    body: explanation,
    widgetKey: supportedLabs.contains(key) ? key : null,
    related: ['guide/$related'],
    references: sources,
    reviewedOn: checkedOn,
  );
}

const guides = [
  Guide(
    'shares',
    'What do I actually own when I buy a share?',
    'Imagine you buy two shares in a bakery. How much of the bakery is now '
    'yours?',
    'A share is a unit of ownership in a company. If all its shares are equal, '
    'divide the number you own by the total held by all owners. Multiply '
    'by 100 to get your percentage of the business.',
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
    steps: [
      'A company is divided into 100 shares. Each share is one equal slice of '
      'ownership.',
      'You own 2 of those shares.',
      'That’s 2 slices out of every 100, so you own 2% of the company.',
    ],
    prediction:
        'What happens to your percentage if the bakery sells new shares to '
        'other people?',
    activity:
        'Count each dot as one share. Keep your two dots and increase the '
        'total from 100 to 200, then 500. Your stake falls from 2% to 1% to '
        '0.4%. Your two shares are still there.',
    example:
        'Two shares at ₹50 each cost ₹100. With 100 equal shares in all, you '
        'own 2%. The bakery then sells another 100 shares to other people. You '
        'still hold two, but 2 ÷ 200 × 100 gives you just 1% of the business.',
    pitfall:
        'A smaller ownership percentage alone can’t tell you what your stake '
        'is worth. You also need the current price per share.',
    pair: (
      first: '2 of 100 shares',
      a: 2,
      second: '2 of 200 shares',
      b: 1,
      unit: '%',
    ),
    sources: [_securities, _orders],
  ),
  Guide(
    'exchange',
    'What changes the last traded price?',
    'You’d like to buy a share at ₹99, but the cheapest seller wants more '
    'than that. What happens now?',
    'A broker sends orders to a stock exchange. The exchange matches a buy '
    'order with a sell order when their prices allow a trade. The last traded '
    'price is the price of the most recent match. A new offer can change the '
    'prices available without changing that record.',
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
    steps: [
      'A buyer says they’ll pay ₹99.',
      'A seller says they want ₹101.',
      'The two prices don’t match, so both orders wait.',
    ],
    prediction:
        'If the seller now asks for more money, has the last traded price '
        'changed?',
    activity:
        'The last trade stays the same. Now keep the seller’s offer at ₹101. '
        'At ₹99 you’re ₹2 short. At ₹101 or even ₹103, your order can match '
        'the waiting seller at ₹101. Your limit is the most you’ll pay.',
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
    'Why do I see two prices for one share?',
    'You want to buy 30 shares, but only 10 are available at the best price '
    'on screen. What now?',
    'The best bid is the most a buyer offers. The best ask is the least a '
    'seller accepts. Subtract the bid from the ask to get the spread. '
    'Liquidity also depends on how many shares you can trade at prices close '
    'to those quotes.',
    'Liquidity means how easily you can trade the quantity you want without '
    'moving far from the price you see.',
    'order_types',
    number: 3,
    activityTitle: 'Buy across two prices',
    simple: 'The price on your screen may be for only a few shares.',
    deeper:
        'If the best bid is ₹98 and the ask is ₹101, the spread is ₹3. Two '
        'shares can have that same spread with very different quantities for '
        'sale. Look at the quantities beside each price to estimate the cost '
        'of a larger order.',
    steps: [
      'Sellers have 10 shares available at ₹100 each.',
      'Another 20 shares are available at ₹102 each.',
      'Buying all 30 shares costs ₹3,040 in total, before fees.',
    ],
    prediction: 'Can you buy all 30 shares at the first price?',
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
    pair: (
      first: 'Shares offered at ₹100',
      a: 10,
      second: 'Shares offered at ₹102',
      b: 20,
      unit: ' shares',
    ),
    sources: [_orders],
  ),
  Guide(
    'volume',
    'Does a busy day mean big price swings?',
    'More shares are changing hands today than usual, yet the price has '
    'barely moved. Is that strange?',
    'Volume counts shares traded in a period. A buyer and seller exchanging 20 '
    'shares add 20 to volume, because each share changes hands once. The day’s '
    'range measures the distance from low to high. Volatility describes how '
    'much returns vary over a series of periods.',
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
    steps: [
      '100 shares are traded.',
      'Another 40 shares change hands.',
      'The total volume, meaning the number of shares traded, is 140 shares.',
    ],
    prediction:
        'Monday trades 800 shares and Tuesday trades 200. Can volume alone '
        'tell you which day has the wider price range?',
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
        'One wide range on one day doesn’t tell you how the price usually '
        'behaves.',
    pair: (
      first: 'Monday volume',
      a: 800,
      second: 'Tuesday volume',
      b: 200,
      unit: ' shares',
    ),
  ),
  Guide(
    'demat',
    'Where do my shares go after I buy?',
    'Your broker’s app says "order placed", but your holdings are still '
    'empty. Did something go wrong?',
    'Your trading account lets you send an order through a broker. When the '
    'exchange matches some or all of it, a trade takes place. At settlement, '
    'payment and shares change hands. Your demat account records the shares '
    'you hold electronically.',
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
    steps: [
      'You place an order through your broker.',
      'The trade is matched and confirmed.',
      'Once settlement is done, the shares are credited to your demat account.',
    ],
    prediction:
        'You order three shares and two trade. How many should arrive at '
        'settlement?',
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
    'Who writes the research and who sends my order?',
    'You see the same brand name on a research screen and on a trading '
    'screen. Is it all the same service?',
    'A research analyst studies a company and explains a recommendation. An '
    'investment adviser considers your finances and goals before giving '
    'personal advice. A broker sends your order to the exchange. One app can '
    'show all three services, so check who provides each one.',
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
    steps: [
      'An analyst publishes research.',
      'A reader makes a decision.',
      'A broker sends an order to the exchange.',
    ],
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
        'The analyst’s price may be hours old. Check the trade confirmation to '
        'see the price your broker actually obtained.',
    checkedOn: '2026-12-16',
    sources: [_researchRoles, _sebiRegistration],
  ),
  Guide(
    'order_types',
    'Why did my order have to wait?',
    'You offer ₹40 for a share. The lowest seller asks ₹42. Which order would '
    'let you wait for a lower price?',
    'A market order tries to trade at the best available prices. A buy limit '
    'sets the most you will pay per share. A sell limit sets the least you '
    'will accept. A fill is the quantity that actually trades. One order can '
    'have several fills.',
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
    steps: [
      'You place a buy limit order at ₹40, which means you won’t pay more '
      'than ₹40.',
      'The lowest price any seller is asking is ₹42.',
      'Since ₹42 is above your ₹40, your order waits for as long as it stays '
      'valid.',
    ],
    prediction:
        'A sell order triggers at ₹95. What if the best buyer will pay only '
        '₹92?',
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
    'When do the shares actually arrive?',
    'You buy a share on Friday. Do the shares reach you on Saturday?',
    'A trade confirms the price and quantity. Clearing works out who owes cash '
    'and who owes shares. Settlement transfers them. In T+1, T is the trading '
    'day and +1 means one settlement business day later.',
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
    steps: [
      'On Friday, you buy five shares at ₹80 each.',
      'The buyer owes ₹400 before fees. The seller owes five shares.',
      'On the settlement day, the buyer receives the shares and the seller '
      'receives payment.',
    ],
    prediction:
        'If Monday is a settlement holiday, when could a Friday T+1 trade '
        'settle?',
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
    'Why can the same price rise help one person and hurt another?',
    'One person buys a share at ₹100. Another sells a borrowed share at ₹100. '
    'Why would a rise to ₹110 affect them differently?',
    'Buying and holding a share gives you a long position. A higher price '
    'increases its value. Selling a share you don’t own creates a short '
    'position. In this example, the seller borrows a share and later buys one '
    'to return it. A higher price makes that purchase more expensive.',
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
    steps: [
      'The price goes up by ₹10.',
      'If you hold the share, you gain ₹10 on each share.',
      'A short seller sold first and has to buy the share back later. So they '
      'now owe a share that’s worth ₹10 more.',
    ],
    prediction:
        'The share rises from ₹100 to ₹110. Which position gains ₹10 before '
        'costs?',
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
    'You buy a share in the morning. What changes if you still own it tonight?',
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
    steps: [
      'You buy at noon.',
      'You keep the shares until the market closes.',
      'News that comes out overnight can change the price of the next trade.',
    ],
    prediction:
        'Who is exposed to the next morning’s price change, the person who '
        'sold at the close or the person who held on?',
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
        'The overnight gap uses yesterday’s close as its starting point. Your '
        'own gain or loss uses your purchase price.',
  ),
  Guide(
    'candlesticks',
    'What can one candle on a chart tell me?',
    'One small shape on a chart can show you a whole day of trading. Where '
    'did the price start, and where did it finish?',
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
    steps: [
      'The share opens at ₹100 and closes at ₹106.',
      'The high is ₹110, so the upper wick extends ₹4 above the body.',
      'The low is ₹96, so the lower wick extends ₹4 below the body.',
    ],
    prediction:
        'If a share finishes higher, must it have reached the low before the '
        'high?',
    activity:
        'Either extreme could have come first. Try changing one price at a '
        'time.\n\n'
        'Open and close. Move the close above the open for an up candle or '
        'below it for a down candle. Bring them together and the body becomes '
        'a flat line.\n\n'
        'High and low. If the high meets the top of the body, the upper wick '
        'disappears. The same happens to the lower wick when the low meets '
        'the bottom. Replay the prices to see one possible route between the '
        'open and close.',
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
    'Why do two people draw different lines on the same chart?',
    'You see the price bounce twice from around the same level. Will it '
    'bounce there again?',
    'An area where earlier declines paused is called support. An area where '
    'earlier rises stalled is called resistance. A trend is the overall '
    'direction across a chosen period. Two readers can mark different areas or '
    'trends if they choose different dates.',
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
    steps: [
      'Earlier, the price fell to a low near ₹90.',
      'Now the price has come back down to ₹90 again.',
      'Even so, the price could still move below ₹90.',
    ],
    prediction:
        'Would you draw the same lines using just the recent turns and the '
        'wider range?',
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
        'The direction you see on a chart, called the trend, can look '
        'different when you zoom out.',
  ),
  Guide(
    'news_gaps',
    'How can a price jump overnight?',
    'The price was ₹100 at the close yesterday. Nothing traded overnight. How '
    'can it open somewhere else?',
    'News can change what people are willing to pay while the market is '
    'closed. When trading starts again, the first trade may happen far from '
    'yesterday’s price. A jump between two trades like this is called a gap.',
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
    steps: [
      'The share closes the day at ₹100.',
      'The company releases its results overnight.',
      'The next trade happens at ₹94.',
    ],
    prediction:
        'If the last trade was ₹100 and the next trade is ₹94, did anyone have '
        'to trade at ₹97?',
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
    'Your company’s share fell today, but a whole basket of shares went up. '
    'How is that possible?',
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
    steps: [
      'Pick a group of shares, which we can call a basket.',
      'Decide how much each share counts for. That’s its weight.',
      'Add up the price moves of all the shares, using those weights, to get '
      'one number for the whole basket.',
    ],
    prediction:
        'A rises 10% and B falls 10%. What happens to the basket if A has the '
        'larger weight?',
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
    'Is a share with a higher price a bigger company?',
    'You’re comparing a ₹20 share with a ₹50 share. Is the ₹50 company '
    'bigger?',
    'Market capitalisation, or market cap, is the market value of a company’s '
    'outstanding shares. For one class of shares, multiply the price per share '
    'by the number of shares held by all shareholders.',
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
    steps: [
      'The company has 100 shares.',
      'Each share trades at ₹20.',
      'Multiply the two, and the market cap is ₹2,000.',
    ],
    prediction:
        'A is worth ₹2,000. If each share of B costs ₹50, how many would B '
        'need to match A?',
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
    'Why do several companies react to one piece of news?',
    'Two airlines both report a higher fuel bill on the same day. Is that a '
    'coincidence?',
    'A sector is a group of businesses that do similar work. They often share '
    'the same costs, or depend on the same kinds of customers. So one event, '
    'like a rise in fuel prices, can affect several of them, though not '
    'always by the same amount.',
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
    steps: [
      'Identify a shared cost, such as fuel.',
      'Find how much each company buys at the new price.',
      'Multiply that quantity by the price increase per unit.',
    ],
    prediction:
        'A buys twice as many litres as B. If both pay the same increase per '
        'litre, whose bill rises more?',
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
    'What does a regular payment into a fund buy?',
    'You put in the same amount of money twice, and the second time you get '
    'more units. Why?',
    'An index fund tries to match an index by holding a similar basket in '
    'similar proportions. A systematic investment plan (SIP) is a schedule for '
    'investing a set amount regularly. You can use a SIP to buy units of an '
    'index fund.',
    'The fund decides what you own, and the SIP decides when your money goes '
    'in.',
    'indices',
    number: 17,
    activityTitle: 'Compare two fund purchases',
    simple: 'A fixed amount buys more units when each unit costs less.',
    deeper:
        'At each purchase, divide the amount invested by the price per unit. '
        'To find your average cost later, divide everything you paid by the '
        'total units bought. A simple average of the two prices gives each '
        'purchase equal weight even when you bought different quantities.',
    steps: [
      'You make a first payment of ₹500, when each unit costs ₹25.',
      'You make a second payment of ₹500, when each unit costs ₹20.',
      'The same ₹500 buys 20 units the first time and 25 units the second '
      'time.',
    ],
    prediction: 'When the price falls, do you get more units or fewer?',
    activity:
        'The second time, you get five more units. Each unit costs ₹5 less.',
    example:
        '₹500 at ₹25 buys 20 units. Another ₹500 at ₹20 buys 25. You now hold '
        '45 units for ₹1,000. Your average cost is ₹1,000 ÷ 45, about ₹22.22 '
        'per unit before charges.',
    pitfall:
        'Costs can leave a fund a bit behind its index, and a regular '
        'schedule can’t stop you from making a loss.',
    pair: (
      first: 'First instalment',
      a: 20,
      second: 'Later instalment',
      b: 25,
      unit: ' units',
    ),
    sources: [_indexFunds, _regularInvesting],
  ),
  Guide(
    'corporate_actions',
    'Did a share split cost me half my money?',
    'The price of your share suddenly halves, but you now hold twice as many '
    'shares. Did you lose money?',
    'A two-for-one split turns every share into two shares. Your share count '
    'doubles and so does the company’s total. Your fraction of the company '
    'stays the same.',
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
    steps: [
      'You hold one share worth ₹200.',
      'The company does a two-for-one split, so each share becomes two.',
      'You now have two shares worth ₹100 each, if nothing else changes.',
    ],
    prediction:
        'If your share count doubles in a split, what happens to the adjusted '
        'price per share?',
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
    'Your company gives you one extra share for every share you own. Are you '
    'richer?',
    'A company can give its existing owners extra shares for free. This is '
    'called a bonus issue. Every eligible owner gets the same number of new '
    'shares for each share they already hold.',
    'More shares on their own don’t create more value.',
    'corporate_actions',
    number: 19,
    activityTitle: 'Count the bonus shares',
    simple: 'Everyone gets extra shares in the same proportion.',
    deeper:
        'Take a one-for-two bonus: for every two shares, you get one more, so '
        'two shares become three. If your holding was worth ₹120, spread over '
        'three shares it works out to a theoretical ₹40 per share.',
    steps: [
      'You hold two shares worth ₹60 each.',
      'The company gives you one extra share for every share you hold.',
      'You now have four shares worth ₹30 each, before the market moves the '
      'price.',
    ],
    prediction:
        'A one-for-one bonus doubles your share count. What happens to the '
        'adjusted value of the whole holding?',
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
    'Where does a dividend come from?',
    'Money lands in your bank account even though you didn’t sell any '
    'shares. Where did it come from?',
    'A company can choose to share some of its cash with the people who own '
    'its shares. That payment is called a cash dividend.',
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
    steps: [
      'You qualify for a dividend on ten shares.',
      'The company declares ₹3 per share.',
      'Multiply 10 by ₹3 to get ₹30 before tax.',
    ],
    prediction:
        'Ten shares pay ₹3 each. If the price also falls ₹3 per share, how '
        'does your combined value change?',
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
  Guide(
    'levels',
    'How do I compare a planned loss with a potential gain?',
    'You buy a share at ₹100 and plan to sell if it falls to ₹90 or rises to '
    '₹120. How far is each exit from your entry?',
    'For a share you buy, measure both distances from the entry price. '
    'Subtract the stop loss from the entry to find the planned loss. Subtract '
    'the entry from the target to find the potential gain. Comparing the two '
    'gives the risk-to-reward ratio.',
    'Risk vs gain compares the potential gain with each ₹1 of planned loss.',
    'gap_stop',
    number: 21,
    activityTitle: 'Adjust the entry, stop and target',
    simple:
        'Start at the purchase price. Compare the distance down to the stop '
        'with the distance up to the target.',
    deeper:
        'If you could gain twice what you risk, the app shows Risk ₹1, '
        'Gain ₹2.00. That’s a risk-to-reward ratio of 1 to 2.',
    steps: [
      'Your entry price, the price you buy at, is ₹100.',
      'You set a stop loss at ₹90, so the loss you’ve planned for is ₹10.',
      'You set a target of ₹120, so the gain you could make is ₹20.',
    ],
    prediction:
        'You keep the ₹100 entry and lower the stop loss from ₹90 to ₹85. Does the '
        'planned loss grow, shrink or stay the same?',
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
    'Why did my sale go through below my stop loss?',
    'You set your stop loss at ₹90. But when it triggered, your shares sold at '
    '₹84. What happened?',
    'A sell stop-market order activates when the traded price reaches or falls '
    'below its trigger. The order then seeks the best available bids. If a '
    'price gap puts those bids below the trigger, the sale can happen at a '
    'lower price.',
    'The trigger activates the order. The available bids and order type '
    'determine whether it sells and at what price.',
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
    steps: [
      'You buy at ₹100 and set a sell stop-market trigger at ₹90.',
      'The first trade next morning is at ₹84. That crosses the trigger.',
      'In this example a buyer takes your share at ₹84.',
    ],
    prediction:
        'A sell stop triggers at ₹90 or below. What changes if the first trade '
        'is at ₹96, ₹90 or ₹84?',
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
    'What if the price touched both my stop loss and my target in one day?',
    'You were away all day. When you check, the price touched both your stop loss '
    'and your target. So did you win or lose?',
    'In this example a sale happens at the first exit level reached. A stop '
    'loss first locks in a loss. A target first locks in a gain. If neither '
    'price is reached, the position stays open. A daily high and low alone can '
    'leave the sequence unknown.',
    'The order in which prices happen matters just as much as the prices '
    'themselves.',
    'candlesticks',
    number: 23,
    activityTitle: 'Follow three price paths',
    simple: 'Once you’ve sold, a later rise doesn’t change your result.',
    deeper:
        'Time-stamped trades can reveal which level the market reached first. '
        'Your own trade confirmation shows whether your order filled and at '
        'what price.',
    steps: [
      'The price starts at ₹100.',
      'Along the way, it trades down to ₹89.',
      'If it then closes at ₹105, that closing price hides the earlier dip.',
    ],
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
    'What does "potential return" really tell me?',
    'Next to a recommendation you see a percentage. Is it the chance that the '
    'recommendation will work?',
    'Potential return measures the change from the entry price to the target. '
    'For a purchase, subtract the entry from the target, divide by the entry '
    'and multiply by 100 to express the result as a percentage.',
    'Potential return measures the percentage rise needed to reach the target. '
    'It gives no odds of reaching it.',
    'levels',
    number: 24,
    activityTitle: 'Move the target',
    simple: 'A 20% target means a ₹20 rise for every ₹100 of entry price.',
    deeper:
        'A ₹20 rise on ₹80 is 25%. Using the ₹100 target as the base would '
        'give 20%, which describes the fall from ₹100 back to ₹80. The '
        'starting price determines the percentage.',
    steps: [
      'Your entry price is ₹100.',
      'Your target is ₹120.',
      'The difference is ₹20, which is 20% of your entry price.',
    ],
    prediction: 'Does a larger percentage make the move more likely?',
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
    'Can I lose more often than I win and still break even?',
    'You finish three trades, and only one of them made money. Does that mean '
    'you’re losing overall?',
    'Win rate is the number of profitable trades divided by all trades, '
    'expressed as a percentage. To see whether you broke even, compare the '
    'rupees gained across the wins with the rupees lost across the losses.',
    'A low win rate can break even when the average win is large enough.',
    'expectancy',
    number: 25,
    activityTitle: 'Combine wins and losses',
    simple: 'One big win can pay for two small losses.',
    deeper:
        'Divide the average win by the size of the average loss. With an '
        'average win of ₹12 and an average loss of ₹8, that is ₹1.50 gained '
        'per ₹1 lost. Individual trades can be quite different from those '
        'averages.',
    steps: [
      'You have two losses of ₹10 each.',
      'Then you have one gain of ₹20.',
      'Across the three trades, the gain cancels out the losses, before costs.',
    ],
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
    'Why does it take a 100% gain to recover from losing half?',
    'You start with ₹100 and lose half of it. How much do you now need to '
    'earn to get back to ₹100?',
    'After a loss, divide the amount you need to recover by the money left and '
    'multiply by 100. The same rupee amount is a larger percentage of a '
    'smaller balance.',
    'The less money you have left, the bigger the percentage gain you need to '
    'get back to where you started.',
    'compounding',
    number: 26,
    activityTitle: 'Find the gain needed to recover',
    simple: 'To turn ₹50 back into ₹100, you have to double it.',
    deeper:
        'It’s tempting to add a loss percentage and a gain percentage '
        'together, as if they started from the same amount. But the second '
        'change starts from the reduced balance. That smaller starting point '
        'is why recovery is steeper.',
    steps: [
      'Start with ₹100.',
      'A 50% loss leaves you with ₹50.',
      'To get back to ₹100, you need a 100% gain.',
    ],
    prediction:
        'After a 20% loss, would a 20% gain bring the balance back to its '
        'starting point?',
    activity:
        'With no loss, you have nothing to recover. Lose 10% and you need '
        'about 11.1% on the ₹90 left. A 20% loss needs 25%, a 50% loss needs '
        '100%, and a 75% loss needs 300%. That’s why the recovery curve gets '
        'steeper.',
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
    'You and a friend each made ₹50. But you started with different amounts. '
    'Did you do equally well?',
    'An absolute return measures the percentage change over the entire holding '
    'period. For a single purchase and sale with no other payments, divide the '
    'rupee gain or loss by the purchase amount and multiply by 100.',
    'Divide the change by the starting amount to compare gains on different '
    'sums.',
    'annualised',
    number: 27,
    activityTitle: 'Compare the same rupee gain',
    simple: 'Earning ₹50 means more if you started with less.',
    deeper:
        'A percentage on its own hides how much money was involved, unless '
        'you know the starting amount. A rupee figure on its own hides the '
        'size of the change compared with the start. Look at both, over the '
        'same period of time, and treat costs the same way each time.',
    steps: [
      'You invest ₹500.',
      'You gain ₹50.',
      '₹50 divided by ₹500 is 10%. That’s your absolute return, the plain '
      'gain as a percentage of what you put in.',
    ],
    prediction:
        'Which gives the higher percentage return, a ₹50 gain on ₹500 or the '
        'same gain on ₹1,000?',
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
    pair: (
      first: 'Gain on ₹500',
      a: 10,
      second: 'Gain on ₹1,000',
      b: 5,
      unit: '%',
    ),
  ),
  Guide(
    'position_size',
    'How does the number of shares change the loss I’m planning for?',
    'You’re willing to risk ₹100 on a trade. How many shares fit that plan?',
    'The number of shares you hold is your position size. If you hold twice '
    'as many shares, the same fall in price costs you twice as much. So your '
    'planned loss depends on two things: how far the stop loss is from your entry, '
    'and how many shares you hold.',
    'Your planned loss grows with both the distance to your stop loss and the '
    'number of shares you hold.',
    'gap_stop',
    number: 28,
    activityTitle: 'Change the distance to the stop',
    simple: 'Twice the shares means twice the loss for the same fall in price.',
    deeper:
        'A budget of ₹50 with ₹8 of planned loss per share gives 6.25 shares. '
        'With whole shares, six fit at ₹48. Seven would risk ₹56. The money '
        'needed to buy even six shares can be a separate constraint.',
    steps: [
      'Your entry price and your stop loss are ₹5 apart.',
      'In this example, you hold 20 shares.',
      'Your planned risk is ₹100 (₹5 × 20), before any price gaps and fees.',
    ],
    prediction:
        'If the distance to your stop doubles, how many shares fit the same '
        'loss budget?',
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
    formula: 'Shares = loss budget ÷ planned loss per share, rounded down',
    pitfall:
        'If the price gaps past your stop loss, your real loss can be bigger than '
        'your budget.',
  ),
  Guide(
    'cost_drag',
    'Where did my gain go?',
    'You sold for more than you paid, yet your account balance went down. How '
    'is that possible?',
    'Your gross result is what you made before costs. What’s left after you '
    'pay the costs is your net result. Costs can eat up a small gain, or turn '
    'it into a loss.',
    'Costs can turn a small gain into a loss, so always look at your net '
    'result.',
    'personal_results',
    number: 29,
    activityTitle: 'Subtract the costs',
    simple: 'What you keep is what you made, minus what you spent.',
    deeper:
        'Slippage is the difference between the expected price and your fill. '
        'Check the fill and charges on the broker’s contract note. If your '
        'calculation already uses the actual fill, subtracting slippage again '
        'would count the same difference twice.',
    steps: [
      'The price move gives you a ₹40 gain.',
      'Costs take ₹15 of it.',
      'You’re left with ₹25.',
    ],
    prediction:
        'You buy ten shares at ₹100 and expect to sell at ₹102. Will the ₹20 '
        'you expect to earn cover the costs?',
    activity:
        'Start with the expected ₹20. Subtract ₹5 brokerage, ₹2 securities '
        'transaction tax (STT), ₹1 goods and services tax (GST) and ₹1 stamp '
        'duty. That leaves ₹11. A worse sale price costs another ₹16 across '
        'the ten shares. You finish ₹5 down.\n\n'
        'Change the expected sale price or any cost. If total reductions '
        'equal the expected gain, you break even. If they exceed it, the '
        'difference is your loss.',
    example:
        'Ten shares bought at ₹100 sell at ₹100.40 instead of the expected '
        '₹102. The gross gain is ₹0.40 × 10 = ₹4. Subtract ₹9 in example '
        'charges and the net result is a ₹5 loss.',
    pitfall: 'Charges differ by broker, by product and by date.',
  ),
  Guide(
    'small_sample',
    'What can a short winning streak hide?',
    'A fair coin lands heads four times in a row. What do you think comes '
    'next?',
    'A short run of results can look very different from what you’d see '
    'after many tries. When you’ve only seen a few results, you’re looking '
    'at a small sample, and it can give you a misleading picture.',
    'A few outcomes can give you a misleading picture, so don’t read too '
    'much into a short streak.',
    'expectancy',
    number: 30,
    activityTitle: 'Compare short and long runs',
    simple: 'With only a few tries, a rare result can look normal.',
    deeper:
        'In this simple model, earlier flips don’t change the next one. '
        'After a streak, it feels as if the opposite result is "due", but '
        'each new flip has the same chances as before.',
    steps: [
      'A fair coin lands heads twice.',
      'So both flips you saw were heads.',
      'The next flip still has a 50% chance of heads.',
    ],
    prediction: 'How different might the first ten tosses look from all 100?',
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
    'What does an "average result" leave out?',
    'Two sets of trades end with the same total. But one of them had a long '
    'run of losses along the way. Are they really the same?',
    'An observed average spreads the actual result over all trades. Expectancy '
    'is a model’s average per trade, based on the chances and sizes of gains '
    'and losses. A short run can finish far above or below it.',
    'An average tells you little about the next result, or about the path you '
    'took to get there.',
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
    steps: [
      'Three trades each gain ₹10.',
      'One trade loses ₹22.',
      'Altogether that’s ₹8 over four trades, or ₹2 per trade, before costs.',
    ],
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
        'Even with a positive average, a bad order of losses can be painful '
        'to live through.',
  ),
  Guide(
    'compounding',
    'Why don’t equal rises and falls cancel each other out?',
    'You gain 20% one month and lose 20% the next. Are you back where you '
    'started?',
    'Compounding applies each percentage change to the latest balance. A gain '
    'increases the amount exposed to the next change. An equal percentage fall '
    'then takes away more rupees than the gain added.',
    'Every percentage change starts from a new base, so ups and downs of the '
    'same size don’t cancel.',
    'annualised',
    number: 32,
    activityTitle: 'Compare two growth paths',
    simple:
        'You earn or lose money on whatever amount you have at that moment.',
    deeper:
        'If ₹100 rises to ₹150 and then falls to ₹120, the drop from the peak '
        'is ₹30. Divide by the peak of ₹150 to get a 20% drawdown. You can be '
        'ahead overall while still being below your best balance.',
    steps: [
      'You start with ₹1,000.',
      'A 10% gain adds ₹100.',
      'The next 10% gain adds ₹110, because it’s worked out on the bigger '
      'amount.',
    ],
    prediction:
        'What difference does one bad period make to eight periods of growth?',
    activity:
        'Start both paths at ₹10,000. Let one grow steadily and give the '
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
    'What does a "return per year" mean?',
    'You see a single number for a two-year result. Did your money really '
    'earn that much every year?',
    'Imagine your money had grown at exactly the same rate every year and '
    'ended up at the same final amount. That steady yearly rate is called the '
    'annualised return. It smooths out the bumps between your starting amount '
    'and your final amount.',
    'Annualised return is the constant yearly rate that connects the start and '
    'end values through compounding.',
    'compounding',
    number: 33,
    activityTitle: 'Track two years of growth',
    simple:
        'Picture the same rate every year, leading to the same final amount.',
    deeper:
        'If you simply divide a multi-year gain by the number of years, you '
        'miss the effect of compounding. Also check for deposits and '
        'withdrawals. A change in your account balance can include new money '
        'you put in, not only investment gains.',
    steps: [
      'You start with ₹1,000.',
      'Two years later, you have ₹1,210.',
      'That’s the same as growing 10% each year, with each year’s gain kept '
      'invested.',
    ],
    prediction: 'Which year earns more rupees at the same rate?',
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
    pair: (
      first: 'First year gain',
      a: 100,
      second: 'Second year gain',
      b: 110,
      unit: '₹',
    ),
  ),
  Guide(
    'diversification',
    'What if all my shares fall together?',
    'You own shares in five companies, but all five depend on the same big '
    'customer. Are you really spread out?',
    'Spreading your money across different sources of risk is called '
    'diversification. Owning several companies doesn’t always do that. If '
    'they all depend on the same thing, one event can hurt all of them at '
    'once.',
    'Look for shared risks. A single shock can affect several holdings at '
    'once.',
    'correlation',
    number: 34,
    activityTitle: 'Compare one holding with five',
    simple: 'Five companies can all depend on one thing.',
    deeper:
        'Putting equal amounts in each company describes how you started. '
        'Each one can still end up with a different gain or loss. And five '
        'companies in the same industry may all react to the same shock.',
    steps: [
      'Imagine you hold shares in three airlines.',
      'Fuel costs go up.',
      'All three airlines can feel the effect.',
    ],
    prediction:
        'What changes if only one holding falls by 10%? What if they all '
        'fall?',
    activity:
        'Divide ₹500 equally among one to five holdings. With just one, a 10% '
        'fall costs ₹50. With five, a fall in one costs ₹10. Now let them all '
        'fall together. The loss is ₹50 however many times you divided the '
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
    'You notice that two of your shares often rise on the same days. Is that '
    'a pattern?',
    'Correlation measures how two sets of returns move together. Positive '
    'correlation means higher returns on one tend to coincide with higher '
    'returns on the other. With negative correlation, higher returns on one '
    'tend to coincide with lower returns on the other.',
    'Compare many moves over the same dates before saying two shares move '
    'together.',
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
    steps: [
      'Choose the same trading days for both shares.',
      'Calculate each day’s percentage change from the previous close.',
      'Pair the returns by date and compare the pattern across many dates.',
    ],
    prediction:
        'Which share rises and falls with A over these four days?',
    activity:
        'Start with A’s best and worst days. B has its best and worst days '
        'on those dates too. C has them in reverse.\n\n'
        'D moves with A twice and against it twice. For these particular '
        'returns the linear correlation is zero. The sizes of the changes '
        'matter as well as their signs.',
    example:
        'Two shares start at ₹100. Over three days A returns +5%, −2% and +1%. '
        'B returns −5%, +2% and −1% on those same days. Their returns move in '
        'opposite directions each time. That illustrates negative correlation '
        'over this short sample.',
    pitfall:
        'Two shares can have the same average return even if their good days '
        'never coincide. Averages discard the dates you need to compare.',
  ),
  Guide(
    'tax_basics',
    'Why can two gains be taxed differently?',
    'You make the same amount of money on shares and on a futures contract. '
    'Will the tax be the same?',
    'In India, a gain on shares held as an investment can be a capital gain. '
    'The purchase and sale dates help determine whether it is short term or '
    'long term. A futures trade carried out as part of a business can fall '
    'under business income instead.',
    'Work out what type of income it is before you look up any tax rate.',
    'holding_styles',
    number: 36,
    activityTitle: 'Compare two sources of income',
    simple: 'How you made the money matters as much as how much you made.',
    deeper:
        'Short-term and long-term capital gains are often called STCG and '
        'LTCG. Eligible exchange-traded F&O trading, when it’s carried on as '
        'a business, generally falls under non-speculative business income. '
        'The exact legal conditions and the tax year both matter.',
    steps: [
      'Work out what kind of transaction it is.',
      'Check how long you held it and which financial year it falls in.',
      'Apply the tax rules for that type of income.',
    ],
    prediction: 'Do equal rupee gains always belong in the same category?',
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
  Guide(
    'recommendation_card',
    'How do I read a recommendation card?',
    'You open Investee and see three prices next to a company’s name. What '
    'do they mean?',
    'The stock symbol identifies the security. The publication date tells you '
    'when the analyst issued the recommendation. Read the entry, stop loss and '
    'target as a plan, then check the rationale for the evidence behind it and '
    'look for later updates.',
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
    steps: [
      'First, check which company the recommendation is about.',
      'Then read the price levels it publishes.',
      'Finally, check the reasoning behind it and any updates posted later.',
    ],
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
    steps: [
      'The note makes a claim about sales.',
      'It backs the claim with evidence from recent orders.',
      'It also relies on an assumption about future demand.',
    ],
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
        'bakery gains ₹500 that month. Check the opening dates to see whether '
        'the forecast still holds.',
    pitfall:
        'A signed agreement on its own doesn’t tell you when the orders will '
        'actually begin.',
  ),
  Guide(
    'disclosures',
    'Who wrote this report, and what’s in it for them?',
    'A research analyst writes about a bakery. In the past year, that same '
    'bakery also paid the analyst for another service. Does that matter?',
    'A disclosure describes interests or relationships that could affect an '
    'analyst’s judgement. For example, a company might pay the analyst for '
    'other work. Read the disclosure to identify that possible conflict, then '
    'check what evidence supports the forecast.',
    'Check the author, the date and any ties, alongside the evidence.',
    'verify_registration',
    number: 39,
    activityTitle: 'Spot a possible conflict',
    simple: 'Who wrote it, and who pays them?',
    deeper:
        'SEBI requires disclosures about financial interests and material '
        'conflicts. Its rules also ask whether ownership reached 1% at the '
        'previous month-end and whether the company paid the analyst or its '
        'associates in the past 12 months. A smaller holding can still be a '
        'financial interest.',
    steps: [
      'Find out who wrote it and when.',
      'Read what the author says about their own financial interests.',
      'Compare the evidence in the note with the company’s original filings.',
    ],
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
    'You read a careful forecast. Then the company loses a customer. What now?',
    'A forecast estimates what could happen under stated assumptions. To '
    'assess it, identify which facts were available when it was written and '
    'what the analyst assumed would stay the same.',
    'Check what a forecast depends on, and when it was written.',
    'rationale',
    number: 40,
    activityTitle: 'Update a sales forecast',
    simple: 'New facts can change the answer.',
    deeper:
        'An analyst can explain a company well without knowing your personal '
        'finances. Read the assumptions, evidence, publication date and any '
        'later updates together, as one record.',
    steps: [
      'The estimate assumes costs stay steady.',
      'Then a supplier raises its prices.',
      'So the estimate needs a fresh look.',
    ],
    prediction: 'How much of the forecast survives the cancellation?',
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
    'The weekly report says a price was hit. What does that mean for you?',
    'Each row records what happened to one published recommendation under the '
    'report’s rules. Read the entry date, outcome date and price levels. '
    'Duration measures the time between those dates. Check losses alongside '
    'gains to see the full set of outcomes.',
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
    steps: [
      'Find the date of entry.',
      'Read the outcome that was recorded.',
      'Compare the exit price with the entry price.',
    ],
    prediction:
        'Both examples start at ₹100 on 9 Jun. What changes when the stock '
        'reaches a different level?',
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
    'You sold at the same price the report shows, but you earned less. Why?',
    'Your own result starts from the prices you actually got. Your quantity '
    'and your costs matter too. The report can’t see any of that, so your '
    'result and the report’s result can differ.',
    'Use the prices you received, multiply the change by your quantity and '
    'subtract your costs.',
    'weekly_report_card',
    number: 42,
    activityTitle: 'Compare two entry prices',
    simple: 'What you paid affects what you made.',
    deeper:
        'If you gain ₹5 per share on 20 shares, the gross gain is ₹100. With '
        '₹12 of charges, you keep ₹88. To understand your whole account, '
        'include the money you left uninvested and your other holdings too.',
    steps: [
      'The published entry price is ₹100.',
      'Your own order gets filled at ₹105.',
      'If you sell at ₹110, you earn ₹5 per share, before costs.',
    ],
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
    pair: (
      first: 'Reported gain',
      a: 10,
      second: 'Gain with a different fill',
      b: 4.76,
      unit: '%',
    ),
  ),
  Guide(
    'exit_updates',
    'What does an exit update change?',
    'The company delays a project, and Investee closes its recommendation. '
    'Did your shares get sold?',
    'An exit update tells you that the research analyst has closed a '
    'recommendation. It doesn’t touch your account. Your broker keeps track '
    'of your own orders and holdings separately.',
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
    steps: [
      'A recommendation is published.',
      'New information arrives.',
      'An exit update closes the recommendation.',
    ],
    prediction: 'Does the update sell your shares?',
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
  Guide(
    'fundamentals',
    'Why study both a business and its share chart?',
    'Your local bakery earned more this year, but its share price fell. Why '
    'would that happen?',
    'Fundamental analysis examines a business through its sales, expenses, '
    'assets and debts. Technical analysis studies patterns in traded prices '
    'and volume. The same period can show a stronger business and a lower '
    'share price.',
    'The business and the chart answer different questions, so it helps to '
    'look at both.',
    'revenue',
    number: 44,
    activityTitle: 'Compare profit and share price',
    simple:
        'The accounts show what the business earned. The chart shows what '
        'buyers paid for its shares.',
    deeper:
        'A company’s report can explain why its costs went up. A chart shows '
        'what happened to the share price and how much was traded. But the '
        'chart alone can’t tell you why the costs rose.',
    steps: [
      'A company’s profit rises.',
      'But investors had expected an even bigger rise.',
      'So the share price can still fall.',
    ],
    prediction: 'Must the share price rise when profit grows?',
    activity:
        'Profit went up while the price went down. Buyers may have been '
        'hoping for even higher earnings.',
    example:
        'Annual profit rose from ₹100 to ₹120, a 20% increase. Over the same '
        'period the share price went from ₹100 to ₹90, a 10% fall. The '
        'accounts confirm the profit change. The chart alone can’t tell you '
        'why buyers paid less.',
    pitfall:
        'The share price may already include hopes of even faster growth, so '
        'good results can still disappoint.',
    pair: (
      first: 'Increase in profit',
      a: 20,
      second: 'Fall in share price',
      b: 10,
      unit: '%',
    ),
  ),
  Guide(
    'revenue',
    'How much of each sale does a company keep?',
    'You run a bakery and the till is full at the end of the day. Does that '
    'mean you earned that much?',
    'Revenue is the value of sales a business records, even when customers pay '
    'later. Subtract all expenses and tax to get net profit in this bakery '
    'example. Net margin tells you how much of each ₹100 in sales remains as '
    'profit.',
    'Follow each rupee of sales through the costs to see how much is left.',
    'cash_flow',
    number: 45,
    activityTitle: 'Calculate the profit margin',
    simple: 'Start with your sales, then take away all the bills.',
    deeper:
        'If you mix up revenue with profit, you can’t see what it costs to '
        'run the business. A discount might bring in more customers and more '
        'sales, but leave you with less profit on each loaf. So compare both '
        'the total and the margin.',
    steps: [
      'The company makes ₹1,000 in sales.',
      'It spends ₹850 on expenses and taxes in total.',
      'That leaves ₹150 as net profit.',
    ],
    prediction:
        'If sales stay at ₹1,000, what happens to profit margin as costs rise?',
    activity:
        'Change the expenses and tax. At ₹800, ₹200 remains and the margin is '
        '20%. At ₹850, it’s 15%. At ₹1,000, the whole amount goes towards '
        'bills and profit is zero.',
    example:
        'The bakery sells 20 cakes at ₹50 each, recording ₹1,000 in revenue. '
        'Expenses and tax total ₹850, leaving ₹150 profit. Divide ₹150 by '
        '₹1,000 and multiply by 100. The 15% net margin means it keeps ₹15 per '
        '₹100 of sales.',
    formula: 'Net margin = net profit ÷ revenue × 100',
    pitfall: 'A sale recorded today may bring in the cash only next month.',
    pair: (first: 'Revenue', a: 1000, second: 'Expenses', b: 850, unit: '₹'),
  ),
  Guide(
    'results',
    'Sales went up, so why did profit fall?',
    'Your bakery sold more bread this quarter, but you earned less. How?',
    'Compare the same quarter in two years so seasonal peaks, such as festival '
    'orders, appear on both sides. Subtract costs from sales for each period. '
    'If costs grew by more rupees than sales did, profit fell.',
    'Compare the change in sales with the change in costs over matching '
    'periods.',
    'cash_flow',
    number: 46,
    activityTitle: 'Compare two quarters',
    simple: 'You can sell more and still keep less, if your costs grow faster.',
    deeper:
        'Compare changes in rupees alongside percentages. Profit rising from '
        '₹2 to ₹3 is a 50% increase, yet the gain is only ₹1. The starting '
        'amount explains why a small change can produce a large percentage.',
    steps: [
      'Sales rise by ₹200.',
      'Costs rise by ₹240.',
      'So profit falls by ₹40.',
    ],
    prediction:
        'This quarter’s sales rose by ₹200. How far can costs rise before '
        'profit falls below last year’s?',
    activity:
        'Last year, ₹1,000 in sales less ₹900 in costs left ₹100. This year’s '
        'sales are ₹1,200. At ₹1,100 of costs, the bakery earns the same ₹100 '
        'as last year. Lower costs leave more than ₹100, and higher costs '
        'leave less.',
    example:
        'Sales go up from ₹1,000 to ₹1,200, a rise of ₹200. But costs go up '
        'from ₹900 to ₹1,140, a rise of ₹240. So profit falls from ₹100 to '
        '₹60.',
    pitfall:
        'A one-time gain from selling land can lift reported profit. Look in '
        'the notes to see what the bakery earned from normal operations.',
    pair: (
      first: 'Earlier quarter profit',
      a: 100,
      second: 'This quarter profit',
      b: 60,
      unit: '₹',
    ),
    sources: [_statements],
  ),
  Guide(
    'balance_sheet',
    'What does a company own and what does it owe?',
    'Your bakery owns an oven, but it still owes money for it. So how much is '
    'the bakery really worth to its owners?',
    'A balance sheet is a snapshot on one date. Assets include cash and '
    'equipment the bakery owns. Liabilities include loans and unpaid bills. '
    'Subtract liabilities from assets to get the owners’ equity on the books.',
    'Subtract what’s owed from what’s owned to find equity.',
    'debt',
    number: 47,
    activityTitle: 'Find the owners’ equity',
    simple:
        'What would be left for the owners after the bakery paid everything '
        'it owes?',
    deeper:
        'A valuable machine counts as an asset, but it does little to pay '
        'tomorrow’s electricity bill. So it helps to separate things the '
        'company can use quickly from things that are tied up for years.',
    steps: [
      'The business owns assets worth ₹1,000.',
      'Subtract the liabilities, the money it owes, of ₹400.',
      'What’s left is equity of ₹600. That’s the owners’ part.',
    ],
    prediction:
        'Two shops have ₹1,000 of assets each. What changes for the owners if '
        'one shop owes more?',
    activity:
        'Compare two balance sheets with the same ₹1,000 of assets. One owes '
        '₹400 and shows ₹600 in equity. The other owes ₹700 and shows ₹300. '
        'You’re comparing two funding arrangements. A fresh cash loan would '
        'also change the assets.',
    example:
        'Assets of ₹1,000 less liabilities of ₹400 leave ₹600 equity. Now the '
        'bakery borrows ₹100 in cash. Assets rise to ₹1,100 and liabilities '
        'rise to ₹500. Equity remains ₹600 because both sides grew by the same '
        'amount.',
    formula: 'Assets = liabilities + equity',
    pitfall:
        'A balance sheet shows just one date, and the values in the books can '
        'differ from the price you’d get if you sold the items.',
    pair: (first: 'Liabilities', a: 400, second: 'Equity', b: 600, unit: '₹'),
  ),
  Guide(
    'cash_flow',
    'Can a profitable shop run out of cash?',
    'You delivered bread to a café today, but the café will only pay you next '
    'month. Do you have the money?',
    'You can record a sale on the day you deliver the bread, even if the café '
    'pays later. Cash flow tracks when money actually moves in and out. So a '
    'company can show a profit and still be short of cash for a while.',
    'Compare the date of each sale with the date the customer actually paid.',
    'revenue',
    number: 48,
    activityTitle: 'Follow the cash',
    simple: 'A customer can owe you money that you can’t spend yet.',
    deeper:
        'Money owed by customers is recorded as receivables. If that balance '
        'rises while cash from operations falls, check whether customers are '
        'taking longer to pay. Borrowing can temporarily hide a cash shortage.',
    steps: [
      'A company sells goods on credit, which means the customer will pay '
      'later.',
      'The sale is recorded today.',
      'The cash only arrives later.',
    ],
    prediction: 'Did cash go up on the day you made the sale?',
    activity:
        'Your cash falls by ₹60 today, even though on paper you’ve made a '
        '₹40 profit. The café still owes you the money.',
    example:
        'You deliver ₹100 of bread in March and pay ₹60 for supplies that '
        'month. March shows ₹40 profit but a ₹60 cash outflow. The café pays '
        '₹100 in April. Cash across both months is now up ₹40, with no second '
        'sale to record.',
    pitfall: 'A loan can bring in cash even when sales are weak.',
  ),
  Guide(
    'pe',
    'How much am I paying for each ₹1 of profit?',
    'You know a share’s price, and you want to compare it with what the '
    'company earns. How do you do that?',
    'Basic earnings per share (EPS) divides profit available to ordinary '
    'shareholders by the weighted average number of ordinary shares over the '
    'period. Divide the price of one share by annual EPS to get its '
    'price-to-earnings ratio, or P/E.',
    'When comparing P/E ratios, check which period each earnings figure '
    'covers.',
    'roe',
    number: 49,
    activityTitle: 'Change earnings per share',
    simple: 'How much does each rupee of yearly profit cost you?',
    deeper:
        'If the share count changes, basic EPS gives each count weight '
        'according to how long it applied. For 100 shares in the first half of '
        'a year and 200 in the second half, the average is 150. An unusual '
        'one-time gain can also distort EPS.',
    steps: [
      'A company earns ₹1,000 for ordinary shareholders.',
      'It has 100 ordinary shares all year, so EPS is ₹1,000 ÷ 100 = ₹10.',
      'At a price of ₹200, P/E is ₹200 ÷ ₹10 = 20.',
    ],
    prediction:
        'How much would you pay per rupee of profit if earnings halved?',
    activity:
        'Change annual EPS from ₹10 to ₹5. The P/E rises from 20 to 40 even '
        'though the price didn’t move. Raise EPS to ₹20 and the ratio falls '
        'to 10.',
    example:
        'A ₹200 share earns ₹10 of profit per share in a year. ₹200 ÷ ₹10 '
        'gives a P/E of 20. That means you’re paying ₹20 for each ₹1 of '
        'yearly profit.',
    formula: 'P/E = share price ÷ earnings per share',
    pitfall:
        'When EPS is zero, the division is undefined. With a loss, a negative '
        'ratio can’t tell you the price paid per ₹1 of profit.',
    pair: (
      first: 'Original P/E',
      a: 20,
      second: 'P/E if profit halves',
      b: 40,
      unit: '×',
    ),
  ),
  Guide(
    'roe',
    'Why does the same profit give different ROEs?',
    'Two shops earn exactly the same profit, but the owners put in different '
    'amounts of money. Did both do equally well?',
    'Return on equity (ROE) compares net profit for a period with the owners’ '
    'average equity during it. A simple estimate averages the opening and '
    'closing equity. Divide net profit by that average and multiply by 100.',
    'Read ROE alongside how much the company owes.',
    'debt',
    number: 50,
    activityTitle: 'Compare returns on equity',
    simple: 'How much profit did the owners’ money earn?',
    deeper:
        'If the owners’ share of the money is small, or the company borrows '
        'a lot, ROE can look high even if sales haven’t improved. When '
        'equity is very small or negative, the figure becomes hard to read. '
        'So look at ROE together with debt and cash flow.',
    steps: [
      'Net profit is ₹60.',
      'Average equity is ₹600.',
      'So return on equity (ROE), the profit as a percentage of the owners’ '
      'money in the business, is 10%.',
    ],
    prediction:
        'If two shops each earn ₹60, which has the higher ROE, the one with '
        '₹300 or ₹600 in average equity?',
    activity:
        'Keep profit at ₹60. Reduce average equity from ₹600 to ₹300 and ROE '
        'doubles. The shops still earned exactly the same rupees.',
    example:
        'A shop opens the year with ₹500 equity and ends with ₹700. Its '
        'average equity is ₹600. A ₹60 profit gives 10% ROE. A second shop '
        'with the same profit on ₹300 average equity earns 20% ROE.',
    formula: 'ROE = profit ÷ average equity × 100',
    pitfall:
        'A business financed mostly with debt can show a high ROE on its small '
        'equity base. Check whether its earnings can also cover interest.',
    pair: (
      first: 'ROE on ₹600 equity',
      a: 10,
      second: 'ROE on ₹300 equity',
      b: 20,
      unit: '%',
    ),
  ),
  Guide(
    'debt',
    'Can the business afford its interest?',
    'A bakery borrows money to buy an oven. Then sales slow down, but the '
    'interest it has to pay stays the same. Can it cope?',
    'The amount borrowed is the principal. Interest is the charge for using '
    'it. To measure interest coverage, divide earnings before interest and tax '
    'by the interest expense for the same period. This compares earnings with '
    'the interest bill.',
    'Interest coverage measures earnings against interest. Principal '
    'repayments also require cash.',
    'balance_sheet',
    number: 51,
    activityTitle: 'Check interest coverage',
    simple: 'How many times over could the profit pay the interest?',
    deeper:
        'A payment due tomorrow needs cash. If the bakery repays ₹100 of '
        'principal from its bank account, cash and debt each fall by ₹100. '
        'That repayment reduces what it owes. It is separate from the interest '
        'expense.',
    steps: [
      'The bakery borrows ₹100 at 10% simple interest for one year.',
      'The interest is ₹100 × 10% = ₹10.',
      'Earnings of ₹30 before interest and tax cover the ₹10 bill three times.',
    ],
    prediction: 'What happens to coverage if profit halves?',
    activity:
        'Hold interest at ₹10 and move earnings before interest and tax from '
        '₹30 to ₹15. Coverage falls from 3 times to 1.5 times. At ₹10 it’s '
        'exactly once, and at zero there are no earnings to cover the bill.',
    example:
        'The bakery earns ₹30 before interest and tax. With ₹10 interest, '
        'coverage is ₹30 ÷ ₹10 = 3 times. If earnings fall to ₹15, coverage '
        'falls to 1.5 times. The bakery still owes the original ₹100 until it '
        'repays the principal.',
    pitfall:
        'Interest isn’t the whole bill. The company may also have to repay '
        'the loan itself.',
    pair: (
      first: 'Original coverage',
      a: 3,
      second: 'After profit falls',
      b: 1.5,
      unit: '×',
    ),
  ),
  Guide(
    'behavior_scenarios',
    'How can feelings change a trade plan?',
    'A share is nearing your stop loss and you hope it will recover. What '
    'would moving the stop farther away change?',
    'Fear of taking a loss can make a larger risk feel acceptable. Fear of '
    'missing out can make a repeated tip feel urgent. Ask what new evidence '
    'appeared and calculate how the proposed change would affect your loss if '
    'the price keeps falling.',
    'Before changing a plan, identify the new evidence and measure the change '
    'in risk.',
    'averaging_down',
    number: 52,
    activityTitle: 'Try a different decision',
    simple:
        'Moving a planned sale from ₹95 to ₹90 means accepting ₹5 more loss '
        'per share at those prices.',
    deeper:
        'Time or money you have already spent and can’t recover is a sunk '
        'cost. Eight hours spent studying a company won’t make a delayed shop '
        'open sooner. Reassess the sales forecast using the new opening date.',
    steps: [
      'Your entry price is ₹100.',
      'You move your stop loss from ₹95 down to ₹90.',
      'The loss you planned for doubles, from ₹5 to ₹10.',
    ],
    prediction:
        'What changes in each story when you try a different response?',
    activity:
        'Asha wants to avoid a loss. Keep ₹95 and the planned loss is ₹5 per '
        'share, possibly more after a gap. Move to ₹90 and the plan allows '
        '₹10 even though the price is still ₹97. Remove the stop loss and it can '
        'no longer trigger. At ₹80 she’d be down ₹20 and could lose more.\n\n'
        'Dev sees a tip spreading. A post claims a company won a large order. '
        'Whether he sees 1, 6 or 18 forwards, they all trace back to one '
        'claim. Fear of missing out can make repetition feel like proof.\n\n'
        'Noor remembers two wins. The latest two entries show 2 wins out of '
        '2. The latest five show 3 out of 5. All ten show 5 out of 10. '
        'Forgetting the earlier losses can feed overconfidence.\n\n'
        'Maya has spent hours researching a shop. Its opening is delayed. '
        'Whether she spent 1, 4 or 8 hours, she can’t get that time back. '
        'That time is a sunk cost. The delay still changes her forecast.\n\n'
        'Ravi wants to recover ₹100 quickly. A further ₹4 fall costs ₹40 on '
        '10 shares, ₹80 on 20 or ₹160 on 40. Including the earlier loss, he’s '
        'down ₹140, ₹180 or ₹260 before charges. Taking more risk to win '
        'money back in a hurry is often called revenge trading.',
    example:
        'You bought ten shares at ₹100. A sale at ₹95 would lose ₹5 each, or '
        '₹50. Moving the planned exit to ₹90 doubles the planned loss to ₹100 '
        'even if the current price stays at ₹97. A gap or charges could '
        'increase the loss further.',
    pitfall:
        'If the share bounces back afterwards, it’s easy to feel you made '
        'the right call. But you still took on extra risk, and the bounce '
        'doesn’t erase that.',
  ),
  Guide(
    'confirmation_bias',
    'Why do I only notice good news about a share I already like?',
    'You remember the upbeat forecast in a report, but you skipped past the '
    'warning printed on the very same page. Sound familiar?',
    'Confirmation bias means favouring information that supports your existing '
    'view and giving less weight to evidence against it. If you expect profit '
    'to rise, check what happened to costs as carefully as you check sales.',
    'Ask yourself which fact would change your mind, then go and look for it.',
    'rationale',
    number: 53,
    activityTitle: 'Check the costs behind the headline',
    simple: 'It’s easy to skip the news you don’t want to hear.',
    deeper:
        'Reading five articles can feel like five separate confirmations, but '
        'if they’re all based on the same announcement, you’ve really only '
        'heard one story five times. Trace each article back to where the '
        'information came from. Then compare the exciting headline with the '
        'longer record, including the stretches that go against your view.',
    steps: [
      'You start with a view you already hold.',
      'You only notice the news that supports it.',
      'So you miss the evidence that challenges it.',
    ],
    prediction: 'Did higher sales improve profit here?',
    activity:
        'Profit fell by ₹20. If you’d read only the sales headline, it would '
        'have backed up the story you wanted to believe.',
    example:
        'A headline reports ₹100 of extra sales. A footnote reports ₹120 of '
        'extra costs. With everything else unchanged, ₹100 − ₹120 = −₹20. The '
        'headline was accurate, yet the full report shows profit fell.',
    pitfall:
        'The newest headlines can also push older evidence out of your mind. '
        'That habit of giving too much weight to whatever happened most '
        'recently is called recency bias.',
  ),
  Guide(
    'averaging_down',
    'Does buying more at a lower price make my position safer?',
    'The price of your share has fallen, so you buy one more. Your average '
    'buying price comes down. Does that mean you’re now in a safer spot?',
    'Averaging down means buying more shares at a price below your existing '
    'average cost. Divide all the money spent by the new share count to find '
    'the lower average. The larger holding also makes each later price change '
    'matter more.',
    'After averaging down, recalculate the loss on the entire holding for a '
    'further price fall.',
    'position_size',
    number: 54,
    activityTitle: 'Add shares after a fall',
    simple:
        'A lower cost per share can mean you’ve made a bigger bet overall.',
    deeper:
        'Once you hold more shares, every future price move affects a bigger '
        'amount of your money. Also, changing your average price doesn’t '
        'change anything about the company itself. If the reasons you first '
        'liked the company have weakened, buying more doesn’t fix that.',
    steps: [
      'You buy one share at ₹100.',
      'You add one more at ₹80.',
      'Your average cost falls to ₹90 per share, but you now have ₹180 '
      'invested.',
    ],
    prediction:
        'After you add a second share, how much would a ₹10 fall per share '
        'cost?',
    activity:
        'Start with the original share and add shares at ₹80. With one extra, '
        '₹180 spent buys a holding now worth ₹160. With two extra, ₹260 spent '
        'buys ₹240 of shares. The original ₹20 loss remains either way. A '
        'further ₹10 fall costs ₹10 for every share you now own.',
    example:
        'You pay ₹100 for one share and ₹80 for another. Your average cost is '
        '₹180 ÷ 2 = ₹90. At a price of ₹80 the pair is worth ₹160, still ₹20 '
        'below cost. A further ₹10 fall adds ₹20 to that loss because you now '
        'own two shares.',
    pitfall:
        'Ask why the price fell. The reason may have changed what the '
        'business is really worth.',
  ),
  Guide(
    'losing_streak',
    'If I’ve lost several times in a row, is a win "due"?',
    'You’ve lost a few times in a row, and you feel like putting in a bigger '
    'amount next time to win it all back.',
    'Think of a game where every round starts completely fresh. Even after '
    'three losses, your chance of winning the next round is exactly what it '
    'was before. A string of losses doesn’t "build up" a win you’re owed.',
    'Investigate the cause of a losing streak before assuming the odds have '
    'changed.',
    'small_sample',
    number: 55,
    activityTitle: 'Explain a losing streak',
    simple: 'You can lose again, even after losing several times.',
    deeper:
        'Real trades can share a risk. Several holdings might fall after the '
        'same news. Compare the dates, reasons, order sizes and actual prices '
        'before deciding whether a losing run reflects one shared event or '
        'several separate decisions.',
    steps: [
      'Three independent rounds each cost ₹10.',
      'The total loss is ₹30.',
      'A fresh round has the same odds, even if you raise the amount at stake.',
    ],
    prediction:
        'How could you tell whether a losing streak came from chance, changing '
        'conditions or your own decisions?',
    activity:
        'Chance. Even with unchanged odds, losses can cluster together.\n\n'
        'Conditions. A single change in the market can hurt several similar '
        'holdings at once.\n\n'
        'Decisions. Larger purchases, worse fills or unexpected charges can '
        'deepen losses. Compare your records with the original plan to see '
        'which explanation fits.',
    example:
        'Three losses of ₹10 each leave you ₹30 down. Now you double the next '
        'amount to ₹20 to catch up. If that round also goes wrong, your total '
        'loss becomes ₹30 + ₹20 = ₹50.',
    pitfall:
        'A game with fresh rounds is a simplified picture. Markets change '
        'over time, and your trades can share the same risks, so they aren’t '
        'truly independent like coin flips.',
  ),
  Guide(
    'outcome_bias',
    'Can a poor decision still make money?',
    'You acted on a rumour, and the share went up. Does that mean it was a '
    'good decision?',
    'If you judge a decision only by how it turned out, that’s outcome bias. '
    'A lucky result can come from a weak decision, and a sensible decision '
    'can still end badly. To judge fairly, go back to what you actually knew '
    'at the time you decided.',
    'Judge your reasons separately from your results.',
    'losing_streak',
    number: 56,
    activityTitle: 'Examine the evidence',
    simple: 'A lucky result can come from a bad guess.',
    deeper:
        'Once you know how a story ended, it’s easy to remember the clues '
        'that point towards the ending and forget the ones that didn’t. If '
        'you wrote down your expectations and your doubts before the result, '
        'you can later tell what you really could have known from what only '
        'looks obvious afterwards.',
    steps: [
      'You make a careful decision.',
      'Something unexpected happens.',
      'The outcome is bad, even though your reasoning was sound.',
    ],
    prediction: 'Does earning ₹10 prove the rumour was true?',
    activity:
        'The sale shows you made a gain. But a price can rise for many '
        'reasons, so the rumour still needs a source.',
    example:
        'Two buyers each pay ₹100 and sell at ₹110. One checked a company '
        'filing. The other relied on an unverified message. Both earned ₹10 '
        'before charges. Only their records show who checked the claim before '
        'acting.',
    pitfall:
        'When you know the ending, a risky choice can suddenly look like it '
        'was obvious all along.',
  ),
  Guide(
    'survivorship',
    'Who is missing from this success story?',
    'You read about businesses that are still running after five years. But '
    'what happened to the ones that aren’t?',
    'Survivorship bias occurs when a study of everyone who started leaves out '
    'those who dropped out. Start with the original list and include each '
    'outcome, even if a business closed or a fund merged.',
    'Use the original group to measure results, including the participants who '
    'left.',
    'sebi_derivatives',
    number: 57,
    activityTitle: 'Include the closed shops',
    simple: 'Count the shops that shut down too.',
    deeper:
        'A list of today’s successful businesses leaves out the firms that '
        'vanished along the way. Even if the figures are accurate, they can '
        'mislead when your question is about everyone who started.',
    steps: [
      'You start with 100 businesses.',
      '40 of them close.',
      'If you study only the 60 still running, you leave out the closures.',
    ],
    prediction: 'Can the whole group lose money while every survivor gains?',
    activity:
        'The 60 open shops made ₹600 in total. The 40 closed shops lost ₹800. '
        'Together, they lost ₹200.',
    example:
        'The 60 shops still open earned ₹600 together, an average gain of ₹10. '
        'The 40 that closed lost ₹800 together. Across all 100 shops, ₹600 − '
        '₹800 = −₹200. The original group averaged a ₹2 loss per shop.',
    pitfall:
        'The shops that closed may have had all kinds of different outcomes. '
        'You need their records to count them fairly.',
    pair: (
      first: 'Still operating',
      a: 60,
      second: 'Closed',
      b: 40,
      unit: ' businesses',
    ),
  ),
  Guide(
    'myth_fact',
    'Which claims about the market sound too sure of themselves?',
    'Someone tells you a share "must bounce back" because it has already '
    'fallen so far.',
    'An absolute claim such as “it must bounce back” needs to hold in every '
    'case. Try to find one plausible case where it fails. Then name the '
    'condition the claim overlooked.',
    'Try a small example with simple numbers before trusting a big claim.',
    'performance_claims',
    number: 58,
    activityTitle: 'Check six claims',
    simple: 'Change a number and see if the claim still works.',
    deeper:
        'A short stretch of good results can’t prove that something works '
        'reliably. Be careful with any guarantee. For example, setting an '
        'order trigger doesn’t guarantee that your order will actually get '
        'filled. Look for the conditions hiding behind simple-sounding claims.',
    steps: [
      'Someone makes a confident claim.',
      'There’s an assumption hidden inside it.',
      'A small example can bring that assumption into the open.',
    ],
    prediction: 'Which of these six statements would you trust?',
    activity:
        '1. “A 10% potential return is what I’ll earn.” Myth. In this '
        'example, the analyst’s target is 10% above the stated entry price. '
        'The stock might never reach the target. You could lose money.\n\n'
        '2. “A stop loss guarantees my selling price.” Myth. A ₹90 trigger could '
        'release a market order that sells at ₹88. A stop-limit order could '
        'wait without selling.\n\n'
        '3. “After losing half, I can gain 50% and still be behind.” Fact. '
        '₹100 falls to ₹50. A 50% rise adds ₹25. You need a 100% rise from '
        '₹50 to recover fully.\n\n'
        '4. “Charges can turn a winning trade into a loss.” Fact. A ₹12 gain '
        'less ₹15 in costs leaves a ₹3 loss.\n\n'
        '5. “Two wins make a third more likely.” Myth. In an independent game '
        'the odds stay the same. Two results tell you little about real '
        'trading odds.\n\n'
        '6. “The group guarantees profits, so my money is safe.” Myth. Anyone '
        'can type a promise or copy a genuine registration number. Trading '
        'still involves risk.',
    example:
        'A share falls from ₹100 to ₹50. The company then loses a major '
        'customer and the next trade is at ₹40. This possible path is enough '
        'to disprove the claim that a steep fall guarantees an immediate '
        'recovery.',
    pitfall:
        'Words like "always" and "never" often hide a condition you’d need '
        'to check.',
  ),
  Guide(
    'pretrade_checklist',
    'What might I be forgetting before I place a trade?',
    'You’ve got a recommendation in front of you, and you want to see what '
    'your plan is quietly assuming.',
    'A useful checklist identifies the evidence behind a plan, what would '
    'weaken it and what the trade might cost. Mark unanswered questions for '
    'review. A specific question such as “What if the sale is below my stop?” '
    'gives you a calculation to do.',
    'Turn each unanswered question into a specific item to review, such as a '
    'missing cost or a possible gap.',
    'rationale',
    number: 59,
    activityTitle: 'Review a trade plan',
    simple: 'Write down what you still need to find out.',
    deeper:
        'Consider the whole position and the cost of trading. A potential gain '
        'of ₹20 with ₹8 in charges would leave ₹12. A different fill could '
        'reduce that amount again.',
    steps: [
      'Your entry price is ₹100 and your stop loss is ₹90.',
      'So your planned loss is ₹10 per share.',
      'One question is still open: what happens if the next trade is at ₹84?',
    ],
    prediction:
        'Which of these six questions can you answer in your own words?',
    activity:
        '1. My plan. What am I considering? Who published the recommendation, '
        'when was it written and has the analyst updated it?\n\n'
        '2. Evidence. What supports the analyst’s view? What risks or '
        'conflicts does the report disclose? What could change my mind?\n\n'
        '3. Orders. If the price jumps past my level, what price might I '
        'actually get? Could the order stay open?\n\n'
        '4. Money at risk. How many rupees could I lose across all the '
        'shares, including charges and a possible gap?\n\n'
        '5. Shared risks. Could the same piece of news hurt several of my '
        'holdings?\n\n'
        '6. Pressure. Am I rushing because I feel left behind or want to win '
        'back an earlier loss?\n\n'
        'Mark each thought as Considered or Needs review. Save the questions '
        'you want to revisit in your journal.',
    example:
        'Five shares bought at ₹100 with a planned exit at ₹90 put ₹50 at risk '
        'before costs. A sale at ₹84 loses ₹16 per share, or ₹80 in total. The '
        'gap adds ₹30 to the planned loss.',
    pitfall:
        'Ticking every box on a checklist doesn’t take the market risk away.',
  ),
  Guide(
    'trade_journal',
    'What was I thinking before I knew how it turned out?',
    'You remember how the price moved, but you’ve forgotten why you expected '
    'it to.',
    'A journal separates what you expected before a decision from what you '
    'learned afterwards. Date the original note and record the evidence, your '
    'doubts and any pressure you felt. Add the actual result separately so you '
    'can compare them.',
    'Compare your dated forecast with the outcome to learn which assumptions '
    'held up.',
    'outcome_bias',
    number: 60,
    activityTitle: 'Record a decision',
    simple: 'Write down what you expect before you see the result.',
    deeper:
        'When you look at several dated entries side by side, you can spot '
        'patterns that a single good or bad outcome would hide. Keep what you '
        'expected separate from what you learnt afterwards.',
    steps: [
      'You expected sales of ₹500.',
      'The company reported ₹420.',
      'Your journal is a place to note what explains the ₹80 gap.',
    ],
    prediction:
        'What would help you understand this decision a month from now?',
    activity:
        'My takeaway. What’s one point from this lesson I’d like to remember?\n\n'
        'My decision. What did I expect, and why? What changed my view? How '
        'did I feel at the time? What would I check next time? A sentence '
        'about a real or fictional example is enough.\n\n'
        'How I felt. I was calm, afraid of missing out, worried, '
        'overconfident or frustrated. If a feeling influenced what you did, '
        'describe how.\n\n'
        'Weekly reflection. Which feeling came up most often this week? When '
        'it appeared, what did I do differently?\n\n'
        'Privacy. Investee keeps journal entries in app preferences on this '
        'device for this account, without adding its own encryption. Signing '
        'out leaves entries here. They don’t sync across devices. Deleting an '
        'entry removes it here. Deleting your account here clears this '
        'device’s journal, and clearing app data can erase it too.',
    example:
        'Before results, you write “I expect ₹500 in sales if both cafés open '
        'on time.” Later you add “Sales were ₹420. One café opened late.” You '
        'now have an ₹80 shortfall and a specific question to investigate. How '
        'much came from the delay?',
    pitfall:
        'Keep private account details and security codes out of your notes.',
  ),
  Guide(
    'futures_options',
    'What exactly am I agreeing to in a futures contract?',
    'Today you agree on a price for something that will change hands later. '
    'What happens if the price moves in between?',
    'A futures contract fixes a price for a set quantity of an underlying '
    'asset, such as shares, or a reference such as an index. Both sides have '
    'obligations while the contract is open. The contract terms specify how it '
    'settles at expiry.',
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
    steps: [
      'The futures price is ₹100.',
      'The settlement price is ₹94.',
      'The buyer loses ₹6 per unit, before fees.',
    ],
    prediction:
        'A futures buyer enters at ₹100 per unit. If the final price is ₹94, '
        'what happens to each side?',
    activity:
        'No. Compare both sides for one unit. At ₹94 the buyer loses ₹6 and '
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
    'Why did money leave my account before the contract ended?',
    'You’re still holding your futures contract, but its price is lower than '
    'it was yesterday. Why has money already gone from your account?',
    'Each trading day, a futures position is valued at the settlement price. '
    'Gains and losses are settled along the way. This is called '
    'mark-to-market. On the first day, compare settlement with your trade '
    'price. On later days, compare it with the previous settlement.',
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
    steps: [
      'A futures buyer starts at ₹100.',
      'At the end of day one, the contract settles at ₹97.',
      'The next change is counted from ₹97, not from ₹100.',
    ],
    prediction:
        'A futures position opened at ₹100 settles at ₹97 on day one. Which '
        'price starts day two?',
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
    'Imagine paying a small booking fee to keep a price open for you until a '
    'set date.',
    'An option buyer pays a premium for a right. A call gives the right to buy '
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
    steps: [
      'The strike price is ₹100.',
      'The share ends at ₹110.',
      'Before counting the premium, the price paid for the option, the call '
      'pays ₹10 and the put pays ₹0.',
    ],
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
        'A booking comparison leaves out the seller’s obligation. Exercise may '
        'happen automatically at expiry and can require payment or delivery.',
    checkedOn: '2026-12-16',
    sources: [_terms],
  ),
  Guide(
    'option_label',
    'How do I read an option label?',
    'You see a name, a date, a price and two letters all squeezed into one '
    'line. What are they telling you?',
    'Identify the underlying share or index, the expiry when the contract '
    'ends, the fixed strike price and the option type. In this label CE means '
    'a call and PE means a put. BUY or SELL describes the order you would '
    'place.',
    'Always read the underlying, expiry, strike and type together.',
    'futures_options',
    number: 64,
    activityTitle: 'Decode an option label',
    simple: 'Read the name, the end date, the fixed price and the type.',
    deeper:
        'A short label may show only the expiry month. Check the exchange’s '
        'contract specifications for the exact expiry date, year and lot size. '
        'Two contracts can share a strike and still expire on different dates.',
    steps: [
      'Find the share the contract is based on.',
      'Find the expiry date, when the contract ends, and the strike price, '
      'the price fixed in the contract.',
      'Look for CE, which means call, or PE, which means put.',
    ],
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
    'Your call lets you buy at a price that’s lower than where the share '
    'trades today. What is that right worth?',
    'Intrinsic value measures the current price advantage. For a call, '
    'subtract the strike from the share price. For a put, subtract the share '
    'price from the strike. Use zero if the result is negative. When price '
    'equals strike, both options are at the money and have zero intrinsic '
    'value.',
    'Compare the strike with the current price first, then look at how the '
    'premium compares.',
    'option_payoff',
    number: 65,
    activityTitle: 'Break down a premium',
    simple:
        'What advantage does the strike offer compared with the share price '
        'now?',
    deeper:
        'An option with positive intrinsic value is in the money. If the '
        'strike gives a worse price than the market, it is out of the money. '
        'At a share price of ₹92, a ₹100 put has ₹8 of intrinsic value and the '
        '₹100 call has zero.',
    steps: [
      'A call has a strike price of ₹100.',
      'The share trades at ₹108, giving the call ₹8 of intrinsic value.',
      'The premium above intrinsic value is the time value in this example.',
    ],
    prediction: 'How much of the ₹12 is extra?',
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
    pair: (
      first: 'Intrinsic value',
      a: 8,
      second: 'Time value',
      b: 4,
      unit: '₹',
    ),
  ),
  Guide(
    'option_payoff',
    'Why can my call be worth something and still leave me with a loss?',
    'The share has ended above your call’s strike. Does that mean you’ve '
    'earned your fee back?',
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
    steps: [
      'The call option has a strike of ₹100.',
      'The buyer pays ₹6 per unit for it.',
      'At expiry, ₹106 is the break-even price, before costs.',
    ],
    prediction: 'What happens on either side of the break-even price?',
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
    'Why can my option lose value just because time passes?',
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
    steps: [
      'The option’s premium is ₹10.',
      '₹4 of that is intrinsic value.',
      'The other ₹6 is time value.',
    ],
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
    'Why might an option get cheaper after big news, even if the share '
    'hasn’t moved?',
    'You paid more for a call before the company’s results came out. Now the '
    'results are out and the uncertainty has eased.',
    'Implied volatility is the level of price variation that makes an option '
    'pricing model match the market premium. It reflects the size of swings '
    'priced into the option. Realised volatility measures how much returns '
    'actually varied over a period.',
    'A higher implied volatility signals larger swings priced into the option. '
    'It gives no direction for the next move.',
    'time_decay',
    number: 68,
    activityTitle: 'Compare option premiums',
    simple: 'People may pay more when they expect a bigger move.',
    deeper:
        'To compare expectations with outcomes, record implied volatility '
        'today and later measure realised volatility over the same horizon on '
        'a comparable basis. The actual swings may be larger or smaller than '
        'the market priced in.',
    steps: [
      'Observe the premium for a specific strike and expiry.',
      'Enter the share price, strike, time remaining, rates and dividends in a '
      'pricing model.',
      'Find the volatility that makes the model reproduce the premium.',
    ],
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
    pair: (
      first: 'Before announcement',
      a: 8,
      second: 'After announcement',
      b: 5,
      unit: '₹',
    ),
    sources: [_optionPrice],
  ),
  Guide(
    'leverage_lots',
    'How can a ₹1 move in the price affect me so much?',
    'Your deposit is small, yet your balance changes surprisingly fast.',
    'A futures lot contains a fixed number of units. Price times total units '
    'gives the full value controlled, called notional exposure. Margin is the '
    'cash or collateral set aside to support the position. Controlling more '
    'than the margin you post is leverage.',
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
    steps: [
      'One lot has 50 units.',
      'The price moves by ₹1 per unit.',
      'So your futures position changes by ₹50.',
    ],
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
    'What might I have to pay or deliver when the contract ends?',
    'Your contract ends tomorrow. Will cash change hands, or shares?',
    'With cash settlement, only the difference in price is paid. With '
    'physical settlement, you may have to pay for the underlying shares in '
    'full, or deliver them. So before you work out how much you owe, find out '
    'which settlement method applies.',
    'Read the settlement method before you make sense of the amount due.',
    'leverage_lots',
    number: 70,
    activityTitle: 'Compare settlement methods',
    simple: 'You might have to pay for all the shares.',
    deeper:
        'The cash needed at settlement can differ sharply from the profit or '
        'loss. A buyer who pays for all the shares also receives those shares. '
        'Compare their value with the amount paid and include the premium and '
        'charges when calculating the final result.',
    steps: [
      'Check the terms of the contract.',
      'Find the expiry date.',
      'Work out whether it settles in cash or by delivery of the shares.',
    ],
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
    'How many people lost money in SEBI’s study of equity derivatives '
    'traders?',
    'You see a screenshot of someone’s winning trades. But how common were '
    'losses across the whole group?',
    'SEBI studied individual traders in equity derivatives. Of those who '
    'traded in financial year 2024–25 (FY25), 90.9% lost money after costs. '
    'For FY26 the figure was 87.7%. Each percentage counts traders active in '
    'that year.',
    'Always check the period and the costs behind a loss figure.',
    'sebi_behaviour',
    number: 71,
    activityTitle: 'Compare results after costs',
    simple: 'Most people in this study lost money after costs.',
    deeper:
        'SEBI’s profitability study, dated 20 Aug 2026, measures results '
        'after transaction costs. The gap between the two yearly loss shares '
        'is 3.2 percentage points (90.9% − 87.7%).',
    steps: [
      'This comes from SEBI’s profitability study, dated 20 Aug 2026.',
      'The figures are for FY26, after costs.',
      '87.7% of the group made a loss.',
    ],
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
    'You come across a five-year statistic. But who exactly was still in the '
    'group for all five years?',
    'SEBI’s August 2026 study followed people who traded equity derivatives '
    'in every year from FY22 to FY26. Among those people, 65.6% lost money in '
    'all five years, and only 0.5% made money in all five. Making a profit '
    'overall is a different thing from making a profit every single year.',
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
    steps: [
      'This comes from SEBI’s trading behaviour study, dated 20 Aug 2026.',
      'It looks at people who were active in every year from FY22 to FY26.',
      '65.6% of this group lost money in every one of those years.',
    ],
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
  Guide(
    'scams',
    'What’s wrong with this "money-making" message?',
    'A stranger messages you, promising daily gains if you pay within minutes.',
    'Two big warning signs are a promise of guaranteed returns from the '
    'market and pressure to hurry. Before you trust the sender, take a close '
    'look at the message, then check the offer through an independent, '
    'official source.',
    'Pause, and check any offer through an independent, official source.',
    'impersonation',
    number: 73,
    activityTitle: 'Spot warning signs',
    simple:
        'No one controls market returns well enough to guarantee a daily '
        'profit.',
    deeper:
        'A screenshot can’t prove that the figures are accurate, who the '
        'person is, or that they have a real track record. Check the person '
        'through a source you find yourself. Be especially careful with any '
        'claim of guaranteed returns, because market risk is always there.',
    steps: [
      'You’re promised fixed profits.',
      'You’re pressured to act quickly.',
      'Pause, and check the claim yourself through a separate source.',
    ],
    prediction: 'Which part of the promise deserves a closer look?',
    activity:
        '“Everyone in my group earned 20% last month.” Where’s the full '
        'record? The image may leave out losses and charges.\n\n'
        '“Deposit ₹2,000 and I guarantee ₹500 daily.” The sender can’t '
        'control market returns.\n\n'
        '“You have five minutes to join.” A short deadline gives you less '
        'time to check the story.\n\n'
        '“Send the fee to my personal account.” Pause. Look up the firm '
        'independently and verify who should receive any payment.',
    example:
        'A group guarantees ₹500 daily on a ₹2,000 deposit. ₹500 ÷ ₹2,000 × '
        '100 = 25% every day. The promise of certainty is a warning sign even '
        'if the sender later quotes a much smaller gain.',
    pitfall:
        'A screenshot of profits can be edited, or can leave out the losses.',
    checkedOn: '2026-12-16',
    sources: [_scamCheck, _sebiRegistration],
  ),
  Guide(
    'verify_registration',
    'Does a real registration number prove that this message is genuine?',
    'Someone sends you a real-looking registration number along with a '
    'request for money.',
    'Check the legal name, registration category and current status in SEBI’s '
    'official register. Then contact the firm using details you obtained '
    'independently. A copied registration number can lead to a real firm while '
    'the request comes from an impostor.',
    'Reach the firm through a contact you found independently.',
    'match_roles',
    number: 74,
    activityTitle: 'Check the registration details',
    simple: 'A real number can still show up in a fake message.',
    deeper:
        'A research analyst registration covers research services. If a sender '
        'offers a plan tailored to your finances, check whether that provider '
        'also has the appropriate investment adviser registration.',
    steps: [
      'Find the official register.',
      'Check that the name and category match.',
      'Compare the contact details listed there with the ones you were given.',
    ],
    prediction: 'Is the registration number enough to confirm the sender?',
    activity:
        'In this made-up example, Lotus Research appears under Research '
        'Analyst with the reference 001. The listed phone number ends in 84.\n\n'
        '“Lotus Research · 001.” Those details match, but anyone can copy '
        'them.\n\n'
        '“I’ll design an investment plan just for you.” That sounds like '
        'personalised investment advice. The entry you found covers the '
        'Research Analyst role. Check whether the provider is also registered '
        'as an Investment Adviser.\n\n'
        '“Call the number ending in 98 to pay ₹2,000.” The listed contact '
        'ends in 84. Use the independently listed contact to ask about the '
        'fee.',
    example:
        'An account using a registered firm’s name asks for a ₹2,000 fee. You '
        'call the number in the official register. The firm confirms it sent '
        'no request. The registration was real, but the fee request was '
        'fraudulent.',
    pitfall:
        'Registration, exchange enlistment and NISM certification give no '
        'assurance of returns. SEBI registration does not mean SEBI endorses '
        'an analyst’s recommendations.',
    checkedOn: '2026-12-16',
    sources: [_analystRegister, _sebiRegistration, _scamCheck],
  ),
  Guide(
    'impersonation',
    'Can a message with a real name and logo still be fake?',
    'Someone uses a familiar logo and asks you to pay through a new link.',
    'Phishing is an attempt to trick you into paying money or revealing '
    'information by pretending to be someone you trust. A sender can copy a '
    'real firm’s name and logo. Check an unexpected request through the '
    'provider’s official app or a contact you found independently.',
    'Check the request through a channel you already trust.',
    'verify_registration',
    number: 75,
    activityTitle: 'Verify a payment request',
    simple: 'Anyone can copy a logo.',
    deeper:
        'A browser padlock indicates an encrypted connection to that site. A '
        'fake site can also have one. Check the actual address and open the '
        'official service independently.',
    steps: [
      'A message arrives with a logo you recognise.',
      'Look up the official contact details separately.',
      'Check the request through that official contact.',
    ],
    prediction: 'Would a familiar logo prove who sent the request?',
    activity:
        'The provider confirms that nothing is due. Anyone can copy a logo. '
        'Use contact details that you’ve found on your own, not the ones in '
        'the message.',
    example:
        'A “renew now” message requests ₹500. You open the provider’s app '
        'yourself and find your subscription is active with ₹0 due. Leave the '
        'message link unopened and report the request through the official '
        'app.',
    pitfall:
        'A phone number inside the suspicious message can connect you straight '
        'back to the sender.',
    checkedOn: '2026-12-16',
    sources: [_sebiRegistration, _awareness],
  ),
  Guide(
    'performance_claims',
    'What’s missing from a screenshot full of winning trades?',
    'You see three winning trades and not a single loss.',
    'A win rate needs two counts from the same period. Divide the number of '
    'wins by the total number of trades. Then compare the rupees won with the '
    'rupees lost and subtract costs. A high win rate alone can hide a loss.',
    'Look for the whole period, the losses and the costs.',
    'survivorship',
    number: 76,
    activityTitle: 'Restore a missing loss',
    simple: 'A list of wins can hide bigger losses.',
    deeper:
        'An impressive winning percentage can hide how large the losses were. '
        'Look for a complete set of results, an explanation of the fees, and '
        'the same start and end dates for everything. A screenshot alone '
        'can’t prove a track record.',
    steps: [
      'Three gains of ₹20 each are shown.',
      'One loss of ₹80 has been left out.',
      'The full record is a ₹20 loss, before costs.',
    ],
    prediction: 'Can a single missing trade reverse the total?',
    activity:
        'The ₹60 gain in the screenshot turns into a ₹20 loss, before costs, '
        'once you count all four trades.',
    example:
        'Three wins of ₹20 and one loss of ₹80 give a 75% win rate. Yet ₹60 − '
        '₹80 leaves a ₹20 loss. If the four trades cost ₹8 in total, the net '
        'loss grows to ₹28.',
    pitfall:
        'Even a full record of past results can’t guarantee future gains.',
    pair: (
      first: 'Combined gains',
      a: 60,
      second: 'Size of the missing loss',
      b: 80,
      unit: '₹',
    ),
    sources: [_awareness],
  ),
  Guide(
    'complaints',
    'Where can I take a complaint that hasn’t been solved?',
    'A charge has appeared twice on your statement. You’ve already asked the '
    'provider for help, but nothing has changed.',
    'Start with the provider’s grievance contact and keep the reply and '
    'reference number. SEBI’s SCORES portal lets you file and track eligible '
    'unresolved complaints. SMART ODR offers a separate online process for '
    'resolving eligible disputes.',
    'Contact the provider first. Keep its response and reference number for '
    'any further complaint.',
    'verify_registration',
    number: 77,
    activityTitle: 'Trace a disputed charge',
    simple: 'Keep a copy of the bill, your complaint and the reply.',
    deeper:
        'Identify who charged you before writing. A research subscription '
        'query goes to the research provider. A brokerage charge goes to the '
        'broker. Keep the invoice, statement, relevant dates and copies of '
        'earlier messages together.',
    steps: [
      'Keep your documents and dates.',
      'Raise the issue with the provider.',
      'If it’s still not resolved, check whether you’re eligible to use '
      'SCORES, SEBI’s complaint portal.',
    ],
    prediction:
        'One ₹250 service appears twice on your statement. How much should you '
        'dispute?',
    activity:
        'Start with the provider. If the duplicate charge is for research, '
        'use the Research Analyst’s published grievance contact. For a '
        'brokerage charge, contact the broker’s grievance officer. Explain '
        'that you expected one ₹250 charge and saw two. Keep a copy of the '
        'complaint and its reference number.\n\n'
        'SCORES. If an eligible complaint remains unresolved, submit the '
        'details on SEBI’s portal and follow the responses there.\n\n'
        'SMART ODR. For an eligible dispute, check the official online '
        'dispute resolution process, deadlines, conditions and possible fees '
        'before choosing this route.',
    example:
        'The invoice shows ₹250. Two ₹250 debits total ₹500. The disputed '
        'difference is ₹500 − ₹250 = ₹250. Include the two transaction '
        'references and the invoice in your complaint.',
    pitfall:
        'The SMART ODR dispute process has its own eligibility rules and fees. '
        'Check the current steps before you start.',
    sources: [_scores, _smartOdr],
  ),
  Guide(
    'account_safety',
    'What would I actually be approving when I enter this code?',
    'Someone offers you a refund and asks you to enter your UPI PIN.',
    'Before approving anything, check the action, amount and recipient in the '
    'official service. Entering a UPI PIN can authorise a payment. You do not '
    'need to enter it to receive a refund. Decline unexpected payment '
    'requests.',
    'Trust the action on the official screen over a caller’s description.',
    'impersonation',
    number: 78,
    activityTitle: 'Spot an unsafe request',
    simple: 'Read the screen to see who pays whom.',
    deeper:
        'A one-time password (OTP) can authorise a login or transaction. A '
        'depository TPIN can help authorise a transfer of shares. Enter a code '
        'only in the official service for an action you started and '
        'understand. Never read it out to a caller.',
    steps: [
      'An approval request arrives that you weren’t expecting.',
      'Read the amount and who would receive it.',
      'If you don’t recognise the request, decline it and contact the '
      'provider.',
    ],
    prediction:
        'A caller says “refund” while the app says “Pay ₹500”. Which way would '
        'the money move?',
    activity:
        '“Read me the code you just got.” A one-time password (OTP) could '
        'approve a login or transaction. Keep it private. Use it only for an '
        'action you started on the official service.\n\n'
        '“Share your TPIN to update your profile.” A depository TPIN can help '
        'authorise transfers from your demat account. Use the official '
        'authorisation process yourself and never read it to a caller.\n\n'
        '“Enter your UPI PIN for your refund.” A UPI PIN can approve a '
        'payment. You don’t need it to accept an incoming refund.',
    example:
        'A caller promises ₹500 back. Your payment screen lists you as the '
        'payer and the caller as the recipient. Approving would reduce your '
        'balance by ₹500. Decline and check the refund through the provider’s '
        'official service.',
    pitfall:
        'Keep your OTPs, depository TPINs and UPI PINs private. You never '
        'need a UPI PIN to receive money.',
    sources: [_awareness, _payments, _dematApproval],
  ),
];
