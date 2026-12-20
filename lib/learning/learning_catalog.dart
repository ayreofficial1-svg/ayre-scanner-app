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
    'Start with what a share is, then follow an order step by step: from the '
    'price you see on screen, to the trade, to the shares reaching your '
    'account.',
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
    'Take the same amount of money and see what happens when the price, the '
    'timing or the costs change.',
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
    'Learn to read a recommendation, see how to follow its updates, and '
    'understand what a Weekly Report is really showing you.',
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
    'Follow a made-up business from its first sale to the numbers you see in '
    'a research report.',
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
    'See how your feelings, your memory and half-told stories can quietly '
    'steer your money decisions, and learn simple habits that keep you honest '
    'with yourself.',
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
    'Break down what a contract really says, see how a buyer\'s payoff works '
    'out, and learn what can happen when the contract ends (at expiry).',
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
    'Learn to spot misleading claims, check who you\'re really dealing with, '
    'and know where to take a concern.',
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
    'More reading from the research analyst.',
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
  'SEBI’s profitability study, 20 August 2026',
  'https://www.sebi.gov.in/sebi_data/attachdocs/aug-2026/1787233506209.pdf',
  asOf: '2026-08-20',
);

const _sebiBehaviour = LessonReference(
  'SEBI’s trading behaviour study, table 16, 20 August 2026',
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
    'A share is a small slice of a company. How big your slice is depends on '
    'two numbers: how many shares you hold, and how many shares exist in '
    'total. Owning 2 shares sounds like a lot or a little depending on '
    'whether the company has 100 shares or 100,000.',
    'Your number of shares only means something when you compare it with the '
    'total number of shares.',
    'corporate_actions',
    number: 1,
    simple:
        'Two slices out of 100 is a bigger piece than two slices out of 200.',
    deeper:
        'Sometimes a company splits its shares, which cuts each share into '
        'smaller pieces but leaves every owner with the same overall stake. '
        'Sometimes it creates new shares and sells them to someone else. In '
        'that case you still hold the same number of shares, but there are '
        'now more shares in total, so your percentage shrinks.',
    steps: [
      'A company is divided into 100 shares. Each share is one equal slice of '
      'ownership.',
      'You own 2 of those shares.',
      'That\'s 2 slices out of every 100, so you own 2% of the company.',
    ],
    prediction:
        'What happens to your slice of the bakery if it issues more shares?',
    activity:
        'Count each dot as one share. Keep your two dots and increase the '
        'total from 100 to 200, then 500. Your stake falls from 2% to 1% to '
        '0.4%. Your two shares are still there.',
    example:
        'Two shares at ₹50 each cost you ₹100. If the bakery has 100 equal '
        'shares in total, you own 2 out of 100, which is 2%. Now say the '
        'bakery creates another 100 shares and sells them to other people. '
        'You still hold your 2 shares, but there are now 200 in total. Two '
        'out of 200 is 1%, so your slice has halved.',
    pitfall:
        'Owning part of the bakery doesn\'t mean you can walk in and take '
        'bread from the shelves. You own a share of the business, not its '
        'stock.',
    pair: (
      first: '2 of 100 shares',
      a: 2,
      second: '2 of 200 shares',
      b: 1,
      unit: '%',
    ),
    sources: [_securities],
  ),
  Guide(
    'exchange',
    'Why does a share price move?',
    'You\'d like to buy a share at ₹99, but the cheapest seller wants more '
    'than that. What happens now?',
    'Buyers who want a share create demand. Sellers who offer shares create '
    'supply. A stock exchange is the place that connects them: it matches a '
    'buyer\'s order with a seller\'s order, but only when their prices meet. '
    'If you want to pay ₹99 and the seller wants ₹101, no trade happens until '
    'one of you changes your mind.',
    'The price only changes when a real buyer and a real seller agree on a '
    'new price.',
    'order_types',
    number: 2,
    simple:
        'The price changes when a buyer and a seller finally agree on a new '
        'amount.',
    deeper:
        'The price you see on screen is the price of the most recent trade, '
        'and that trade may already be old. A seller can cancel their offer '
        'before anyone accepts it. So even if the last price says ₹100, there '
        'may be nobody willing to trade at ₹100 right now.',
    steps: [
      'A buyer says they\'ll pay ₹99.',
      'A seller says they want ₹101.',
      'The two prices don\'t match, so both orders wait.',
    ],
    prediction:
        'If the seller now asks for more money, has the last traded price '
        'changed?',
    activity:
        'The last trade stays the same. Now keep the seller’s offer at ₹101. '
        'At ₹99 you’re ₹2 short. At ₹101 or even ₹103, your order can match '
        'the waiting seller at ₹101. Your limit is the most you’ll pay.',
    example:
        'You\'re willing to pay ₹99 and the cheapest seller wants ₹101. '
        'Nobody agrees, so there is no trade. Then you decide to accept ₹101. '
        'If that seller is still there, you both trade at ₹101, and ₹101 '
        'becomes the new last traded price.',
    pitfall:
        'The last traded price can stay on your screen long after the seller '
        'who made it has left.',
    sources: [_securities],
  ),
  Guide(
    'liquidity',
    'Why do I see two prices for one share?',
    'You want to buy 30 shares, but only 10 are available at the best price '
    'on screen. What now?',
    'Buyers say what they\'re willing to pay, and sellers say what they want '
    'to receive. The highest price a buyer offers is called the best bid. The '
    'lowest price a seller wants is called the best ask. The gap between them '
    'is the spread. How easily you can buy or sell the amount you want, close '
    'to the price you see, is called liquidity.',
    'Liquidity means how easily you can trade the quantity you want without '
    'moving far from the price you see.',
    'order_types',
    number: 3,
    simple: 'The price on your screen may be for only a few shares.',
    deeper:
        'A small gap between bid and ask only describes the very first offers '
        'on each side. It doesn\'t tell you what happens if you want a large '
        'quantity. To know that, add up how many shares are on offer at each '
        'price level and see what the whole order would really cost.',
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
        'Ten shares are offered at ₹100 and twenty at ₹102. To buy 30, you '
        'buy 10 at ₹100 (₹1,000) and 20 at ₹102 (₹2,040). The total is '
        '₹3,040. Divide by 30 shares and you paid about ₹101.33 per share on '
        'average, not ₹100.',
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
    'Volume is simply how many shares were traded. Volatility is something '
    'different: it tells you how much the price tends to move up and down. A '
    'day can have lots of trading with a tiny price move, or very little '
    'trading with a big one.',
    'How much trading happens and how far the price moves are two separate '
    'things. One doesn\'t tell you the other.',
    'candlesticks',
    number: 4,
    simple:
        'A thousand shares can be traded and the price can stay exactly where '
        'it was.',
    deeper:
        'One day with a wide price range gives you a small clue about that '
        'day only. To judge how much a share usually moves, you need to look '
        'at its changes over many days. And a busy day doesn\'t tell you much '
        'about what will happen next.',
    steps: [
      '100 shares are traded.',
      'Another 40 shares change hands.',
      'The total volume, meaning the number of shares traded, is 140 shares.',
    ],
    prediction:
        'Which day has the wider price range, the busy one or the quiet one?',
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
        'One wide range on one day doesn\'t tell you how the price usually '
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
    'What happens after I tap "buy"? Where do my shares go?',
    'Your broker\'s app says "order placed", but your holdings are still '
    'empty. Did something go wrong?',
    'Buying a share involves two different accounts. You send your order '
    'through your trading account. Then a seller has to agree to your price. '
    'Once the trade happens and the shares arrive, your demat account is '
    'where they are kept for you, a bit like a locker for your shares.',
    'Your trading account sends the order. Your demat account holds the '
    'shares.',
    'trading_day',
    number: 5,
    simple: 'One account sends the request. The other keeps what you bought.',
    deeper:
        '"Order placed" only means your broker received your request. The '
        'order may still be waiting for someone to match it. Look for the '
        'trade confirmation to see what actually traded, and check your '
        'holdings statement later. The shares don\'t arrive instantly, and '
        'holidays can change the day you see them in your account.',
    steps: [
      'You place an order through your broker.',
      'The trade is matched and confirmed.',
      'Once settlement is done, the shares are credited to your demat account.',
    ],
    prediction:
        'If only two of your shares trade, how many shares arrive in your '
        'account?',
    activity:
        'Change the number matched from zero to three. At ₹50 each, the '
        'possible purchases are ₹0, ₹50, ₹100 and ₹150 before fees. Subtract '
        'the number matched from three to see how many are still waiting '
        'while the order is open.',
    example:
        'You place an order for three shares at ₹50 each. Only two of them '
        'find a seller. So you pay ₹100 for two shares (₹50 × 2), before '
        'fees, and those two shares reach your account after settlement. The '
        'third share is simply not bought.',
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
    'Different jobs are done by different kinds of providers. A research '
    'analyst writes and publishes research, and needs to be registered with '
    'SEBI to do so for clients. A broker is the one who sends your order to '
    'the exchange. Even if one app shows both, they are separate roles, so it '
    'helps to match each thing you see to the job it does.',
    'Always ask which provider is doing which job: research, order placing, '
    'or advice.',
    'verify_registration',
    number: 6,
    simple: 'Writing a report and placing an order are two separate jobs.',
    deeper:
        'A broker\'s job is to carry out your order. Advice that is tailored '
        'to your own situation comes from an investment adviser, and managing '
        'a portfolio on your behalf is yet another service. If the same brand '
        'appears on several screens, check who is actually providing each '
        'service.',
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
        'A research report talks about a share priced at ₹100. Reading it '
        'doesn\'t buy anything. Only an order you place separately through '
        'your broker can do that, for example buying two shares for ₹200 '
        '(₹100 × 2), before charges.',
    pitfall:
        'A research recommendation is not personal investment advice. An '
        'investment adviser looks at your own circumstances, and a research '
        'report doesn\'t.',
    checkedOn: '2026-12-16',
    sources: [_researchRoles, _sebiRegistration],
  ),
  Guide(
    'order_types',
    'Why did my order have to wait?',
    'Think of buying vegetables. You can pay whatever the seller asks, or you '
    'can say, "I\'ll pay ₹40 a kilo at most."',
    'When you buy a share, you have the same two choices. A market order '
    'says, "Give me the best prices available right now." A limit order says, '
    '"I\'ll pay this much at most." With a buy limit order, if no seller '
    'agrees to your price, your order just waits. The part of your order that '
    'actually trades is called a fill.',
    'A fill is the part of your order that really traded, and it may be less '
    'than the full amount you wanted.',
    'liquidity',
    number: 7,
    simple:
        'You can ask for the best price available now, or you can name the '
        'most you\'re willing to pay.',
    deeper:
        'There are also stop loss orders. A stop-limit order sends a limit order '
        'once the price reaches your trigger. A stop-market order sends a '
        'market order at the trigger, so it takes whatever price is '
        'available. Some brokers also offer GTT orders, which send an order '
        'for you when a condition is met. Which order types you can use '
        'depends on your broker.',
    steps: [
      'You place a buy limit order at ₹40, which means you won\'t pay more '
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
        'A seller wants ₹42 for a share. A market order for one share would '
        'buy it at ₹42. Your limit order at ₹40 would not trade, because the '
        'seller wants more than you\'re willing to pay. It waits until '
        'someone offers a share for ₹40 or less.',
    pitfall:
        'Unlike one vegetable stall, the exchange order book keeps changing '
        'while your order is on its way. You may get only part of what you '
        'asked for.',
    sources: [_orders],
  ),
  Guide(
    'trading_day',
    'When do the shares actually arrive?',
    'You buy a share on Friday. Do the shares reach you on Saturday?',
    'When you trade, you only agree on the price. The actual handing over of '
    'money and shares happens a bit later. That handover is called '
    'settlement. "T" means the day you traded, and "+1" means one settlement '
    'business day after that.',
    'T is the day you trade, and T+1 is the next business day on which '
    'settlement happens.',
    'demat',
    number: 8,
    simple:
        'You agree on the sale first. The money and the shares change hands '
        'later.',
    deeper:
        'The trading day has a few stages. Before the market opens, there\'s '
        'a pre-open session that helps find a fair opening price. During '
        'trading, circuit breakers can pause the market. After the trade, '
        'settlement happens on whichever cycle applies to that trade.',
    steps: [
      'The day starts with the opening auction, before regular trading begins.',
      'Then comes continuous trading, where buyers and sellers get matched '
      'all through the day.',
      'At the end, clearing and settlement finish off the day\'s trades.',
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
        'You buy five shares at ₹80 each, which costs ₹400 before fees (₹80 × '
        '5). On the usual T+1 cycle, a Friday trade settles on the next '
        'settlement business day. Saturday and Sunday aren\'t settlement '
        'days, so that\'s Monday.',
    pitfall:
        'Holidays can push the date back. Some eligible trades can use an '
        'optional same-day cycle called T+0.',
    checkedOn: '2026-12-16',
    sources: [_settlement, _sameDay],
  ),
  Guide(
    'long_short',
    'Why can the same price rise help one person and hurt another?',
    'You own a book. Your friend promised to give someone a copy of that '
    'book, but doesn\'t have one. The book suddenly costs more. Who\'s happy '
    'and who\'s worried?',
    'When you own a share, you are "long". You gain if the price goes up. '
    'Selling a share you don\'t own at the time of the sale is called going '
    '"short". You have to buy it back later, so you gain if the price falls, '
    'and you lose if it rises.',
    'A price rise helps the person who is long and hurts the person who is '
    'short.',
    'holding_styles',
    number: 9,
    simple:
        'A higher price helps you if you own a share and hurts you if you owe '
        'one.',
    deeper:
        'A short seller has borrowed a share and has to give it back as '
        'agreed. The price can rise far above where you sold it, so an '
        'uncovered short position can lose more than the money you got from '
        'the sale. There are also costs and market rules to follow.',
    steps: [
      'The price goes up by ₹10.',
      'If you hold the share, you gain ₹10 on each share.',
      'A short seller sold first and has to buy the share back later. So they '
      'now owe a share that\'s worth ₹10 more.',
    ],
    prediction: 'Who pays more when the price goes up?',
    activity:
        'Move the price either side of ₹100. At ₹90 the long side is down ₹10 '
        'and the short side is up ₹10. At ₹100 both are even before costs. '
        'Above ₹100 their positions reverse.',
    example:
        'Say you buy a share at ₹100 and it rises to ₹110. You\'re ahead by '
        '₹10. Now imagine someone who sold a share short at ₹100. To buy it '
        'back at ₹110, they pay ₹10 more than they received, before fees.',
    pitfall:
        'Unlike borrowing a book from a friend, short selling comes with '
        'market rules and delivery duties. The cost of buying the share back '
        'can end up far above where you sold it.',
    sources: [_shortSelling],
  ),
  Guide(
    'holding_styles',
    'How long does a trade last: a day, or longer?',
    'You buy a share in the morning. What changes if you still own it tonight?',
    'An intraday trade is opened and closed within the same trading day. A '
    'delivery purchase means you keep the shares beyond that day. If you hold '
    'them overnight, you accept one more risk: the price might open somewhere '
    'different the next morning. That jump is called a gap.',
    'Holding a share overnight means you take on the risk of a gap.',
    'trading_day',
    number: 10,
    simple:
        'If you keep a share overnight, you have to accept whatever opening '
        'price tomorrow brings.',
    deeper:
        '"Delivery" is about owning the shares and settling the trade. '
        'Holding overnight also means your position is exposed to anything '
        'that happens before the next opening. So the name of a holding style '
        'on its own doesn\'t tell you how risky it is.',
    steps: [
      'You buy at noon.',
      'You keep the shares until the market closes.',
      'News that comes out overnight can change the price of the next trade.',
    ],
    prediction:
        'Who is exposed to the next morning\'s price change, the person who '
        'sold at the close or the person who held on?',
    activity:
        'Compare three timelines. The intraday example ends within one '
        'session, the swing example spans five sessions and the positional '
        'example spans thirty. The longer two cross several nights. Actual '
        'holding times vary.',
    example:
        'Say you bought a share at ₹100 and it ends the day at ₹103. If you '
        'sell at the close, you make ₹3 before costs. If you hold on and the '
        'share opens next morning at ₹96, you\'re now sitting on a ₹4 loss '
        '(₹100 − ₹96).',
    pitfall:
        'The closing price can change a lot before you get your next chance '
        'to trade.',
  ),
  Guide(
    'candlesticks',
    'What can one candle on a chart tell me?',
    'One small shape on a chart can show you a whole day of trading. Where '
    'did the price start, and where did it finish?',
    'A candlestick has a thick part, called the body, that connects the '
    'opening price to the closing price. Thin lines sticking out of it, '
    'called wicks, reach up to the day\'s highest price and down to the '
    'lowest price.',
    'Read the body first to see where the day started and finished. Then read '
    'the wicks to see the full range.',
    'price_path',
    number: 11,
    simple: 'The thick part shows where trading started and where it ended.',
    deeper:
        'A long wick tells you the price touched that level at some point. It '
        'doesn\'t tell you how long the price stayed there, or whether the '
        'high or the low came first. The body only links the opening price '
        'and the closing price.',
    steps: [
      'The price opens at ₹100.',
      'During the period, it trades anywhere between ₹96 and ₹110.',
      'It closes at ₹106.',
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
        'A share opens at ₹100 and closes at ₹106, so the body runs from ₹100 '
        'to ₹106. The wicks reach ₹110 at the top and ₹96 at the bottom. The '
        'full range for the day is ₹110 − ₹96 = ₹14.',
    pitfall:
        'A candle doesn\'t show the order of trades. The high could have come '
        'first, or the low could have.',
  ),
  Guide(
    'support_trend',
    'Why do two people draw different lines on the same chart?',
    'You see the price bounce twice from around the same level. Will it '
    'bounce there again?',
    'You might mark the area where price falls have paused before as '
    '"support". Someone else might draw their line at a different bounce. An '
    'area where price rises have stalled is called "resistance". These lines '
    'are drawn by people looking at the past, so two people can draw them '
    'differently.',
    'A line only describes what has already happened, and the price is free '
    'to cross it.',
    'news_gaps',
    number: 12,
    simple: 'A line on an old chart can\'t tell you where a fall will stop.',
    deeper:
        'A support or resistance area is usually more meaningful than one '
        'exact price. The price can also go right through a support area. And '
        'what you see depends on the time window of the chart you\'re looking '
        'at.',
    steps: [
      'Earlier, the price fell to a low near ₹90.',
      'Now the price has come back down to ₹90 again.',
      'Even so, the price could still move below ₹90.',
    ],
    prediction:
        'Would you draw the same lines using just the recent turns and the '
        'wider range?',
    activity:
        'The visible series starts at ₹94 and ends at ₹105. For recent turns, '
        'compare ₹98 support and ₹110 resistance with a trend from ₹87 to '
        '₹114. A wider view puts the guides at ₹92 and ₹111, with the trend '
        'ending at ₹106.\n\n'
        'Reveal ₹113 and ₹88. The first rises through any resistance you '
        'marked below ₹113. The second falls through any support you marked '
        'above ₹88. Both stay inside if your guides cover that whole range.',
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
    'yesterday\'s price. A jump between two trades like this is called a gap.',
    'When new orders meet, a price can skip over many levels without trading '
    'at any of them.',
    'gap_stop',
    number: 13,
    simple:
        'If nobody trades in between, the price can skip straight to a new '
        'level.',
    deeper:
        'A headline often leaves out the details and assumptions in the '
        'company\'s actual filing. The opening price comes from many buyers '
        'and sellers at once, so one announcement may explain only part of '
        'the move.',
    steps: [
      'The share closes the day at ₹100.',
      'The company releases its results overnight.',
      'The next trade happens at ₹94.',
    ],
    prediction: 'Did a trade have to happen at ₹97?',
    activity:
        'At the close, the last trade in this example is ₹100. After hours, '
        'the bakery reports an unexpected rise in costs. Some buyers lower '
        'their offers. At the next open, a buyer and seller agree at ₹94. No '
        'trade took place at ₹97.',
    example:
        'A bakery shares its news after the market closes at ₹100: its costs '
        'have gone up. The next morning, the first trade happens at ₹94. No '
        'trades took place anywhere between ₹94 and ₹100, so that leaves a ₹6 '
        'gap.',
    pitfall:
        'A headline alone can\'t explain why every single buyer and seller '
        'changed their price.',
  ),
  Guide(
    'indices',
    'Why did my share fall when the index went up?',
    'Your company\'s share fell today, but a whole basket of shares went up. '
    'How is that possible?',
    'An index tracks a basket of shares using fixed rules. Each company has a '
    'weight, which decides how much its price moves count for in the index. '
    'The same percentage move has more effect if the company has a bigger '
    'weight.',
    'The bigger a company\'s weight in the index, the more its price move '
    'matters to the index.',
    'diversification',
    number: 14,
    simple:
        'When one company counts for much more, it can pull the whole group '
        'up on its own.',
    deeper:
        'To work out how an index moved, you take each company\'s return, '
        'multiply it by that company\'s share of the basket, and add them up. '
        'Also, a price index can be different from a total return index, '
        'which includes dividends too.',
    steps: [
      'Pick a group of shares, which we can call a basket.',
      'Decide how much each share counts for. That\'s its weight.',
      'Add up the price moves of all the shares, using those weights, to get '
      'one number for the whole basket.',
    ],
    prediction: 'Which side moves the basket more?',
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
        'An index isn\'t like your own shopping basket. It follows set rules '
        'about which companies belong and when their weights change.',
  ),
  Guide(
    'market_cap',
    'Is a share with a higher price a bigger company?',
    'You\'re comparing a ₹20 share with a ₹50 share. Is the ₹50 company '
    'bigger?',
    'Imagine adding up the price of every single share of a company. That '
    'total is its market cap, which is short for market capitalisation. It '
    'tells you what the market values the company\'s shares at, in total.',
    'To compare company sizes, multiply the price by the number of shares. '
    'Don\'t compare share prices alone.',
    'indices',
    number: 15,
    simple: 'Count all the shares, then multiply by the price of one.',
    deeper:
        'Some indices only count the shares that are available for the public '
        'to trade. This free-float value can be much smaller than the full '
        'market cap.',
    steps: [
      'The company has 100 shares.',
      'Each share trades at ₹20.',
      'Multiply the two, and the market cap is ₹2,000.',
    ],
    prediction: 'Which company has the bigger market cap?',
    activity:
        'Change B’s share count. With fewer than 40 shares it’s smaller by '
        'market cap. At 40 it matches A because 40 × ₹50 = ₹2,000. Above 40 '
        'it’s larger.',
    example:
        'Company A has 100 shares priced at ₹20, so its market cap is ₹2,000 '
        '(100 × ₹20). Company B has 20 shares priced at ₹50, so its market '
        'cap is ₹1,000 (20 × ₹50). Even though B\'s share price is higher, A '
        'is the larger company by market value.',
    formula:
        'Market cap = price × shares outstanding. In words: the price of one '
        'share, multiplied by the number of shares that exist.',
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
    simple: 'Businesses that do similar work can run into the same problem.',
    deeper:
        'Two airlines may have bought fuel in advance in different quantities '
        'and at different prices. So the same change can hit their costs at '
        'different times and by different amounts.',
    steps: [
      'Fuel becomes ₹2 more expensive per litre.',
      'An airline that buys 100 litres pays ₹200 more.',
      'Another airline that buys 50 litres pays ₹100 more.',
    ],
    prediction: 'Do both airlines pay the same extra amount?',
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
    'An index fund tries to follow an index. A systematic investment plan, or '
    'SIP, is a way to put money into a fund regularly, such as the same '
    'amount every month. So the fund decides what you own, and the SIP '
    'decides when you pay in.',
    'The fund decides what you own, and the SIP decides when your money goes '
    'in.',
    'indices',
    number: 17,
    simple: 'A fixed amount buys more units when each unit costs less.',
    deeper:
        'A regular schedule cannot prevent losses. A fund can also end up a '
        'little behind its index because of its expenses and small tracking '
        'differences. Trading actively on your own adds timing, selection and '
        'trading costs on top.',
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
        'You put in ₹500 when each unit costs ₹25, so you get 20 units (₹500 '
        '÷ ₹25). Next time you put in ₹500 again, but now each unit costs '
        '₹20, so you get 25 units (₹500 ÷ ₹20).',
    pitfall:
        'Costs can leave a fund a bit behind its index, and a regular '
        'schedule can\'t stop you from making a loss.',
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
    'Think of cutting the same pizza into twice as many slices. You still '
    'have the same amount of pizza, just in smaller pieces. A share split '
    'works the same way: each share is divided into several smaller shares.',
    'After a split, compare the value of all your shares together, not the '
    'price of a single share.',
    'shares',
    number: 18,
    simple: 'Twice as many slices can still be just one pizza.',
    deeper:
        'In a two-for-one split, the adjusted price is halved because there '
        'are now twice as many shares. If you compare the old, unadjusted '
        'price with the new price, it can look like a loss, but it isn\'t one.',
    steps: [
      'You hold one share worth ₹200.',
      'The company does a two-for-one split, so each share becomes two.',
      'You now have two shares worth ₹100 each, if nothing else changes.',
    ],
    prediction: 'What changes if the number of slices doubles?',
    activity:
        'Compare the holding before and after. Before, 1 × ₹200 = ₹200. '
        'After, 2 × ₹100 = ₹200. The split alone changes how that total is '
        'divided.',
    example:
        'You own one share worth ₹200. It splits into two shares. Each is now '
        'worth ₹100 on an adjusted basis. You hold two shares at ₹100 each, '
        'which is still ₹200 in total.',
    pitfall:
        'Unlike pizza slices, shares keep trading, so the real price can move '
        'up or down after the split.',
  ),
  Guide(
    'bonus_issue',
    'Do bonus shares make me richer?',
    'Your company gives you one extra share for every share you own. Are you '
    'richer?',
    'A company can give its existing owners extra shares for free. This is '
    'called a bonus issue. Every eligible owner gets the same number of new '
    'shares for each share they already hold.',
    'More shares on their own don\'t create more value.',
    'corporate_actions',
    number: 19,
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
    prediction: 'What happens to the value of your whole holding?',
    activity:
        'Compare 2 × ₹60 with 4 × ₹30. You have twice as many shares after a '
        'one-for-one bonus, and the same ₹120 is spread over all four.',
    example:
        'You have two shares worth ₹60 each, so ₹120 in total. The company '
        'gives a one-for-one bonus, so you now have four shares. In theory, '
        'each is worth ₹30 (₹120 ÷ 4). Your total is still ₹120.',
    pitfall:
        'A bonus adds new shares, while a split divides the existing ones. '
        'Neither one guarantees what the share price will do next.',
  ),
  Guide(
    'dividend',
    'Where does a dividend come from?',
    'Money lands in your bank account even though you didn\'t sell any '
    'shares. Where did it come from?',
    'A company can choose to share some of its cash with the people who own '
    'its shares. That payment is called a cash dividend.',
    'Look at both parts: the cash you receive and any change in the share\'s '
    'value.',
    'bonus_issue',
    number: 20,
    simple: 'The company sends some of its cash to its owners.',
    deeper:
        'Whether you receive a dividend depends on the company\'s record date '
        'and on the settlement schedule. A dividend paid in the past doesn\'t '
        'promise that another one will follow.',
    steps: [
      'You hold ten shares worth ₹30 each.',
      'The company pays a dividend, which is a part of its profit paid out in '
      'cash, of ₹3 per share.',
      'You receive ₹30 in cash, before tax.',
    ],
    prediction: 'How much cash comes from ten shares?',
    activity:
        'Before the dividend, your ten shares are worth ₹300. If the price '
        'adjusts by exactly ₹3 per share, you have ten at ₹27 plus ₹30 cash. '
        'That’s ₹270 + ₹30 = ₹300 before tax and other changes.',
    example:
        'You hold ten shares, and the company pays ₹3 for each share. You '
        'receive ₹30 (₹3 × 10), before any tax.',
    pitfall:
        'After paying, the company has less cash, so the share price can '
        'adjust too.',
  ),
  Guide(
    'levels',
    'Where would I get in, cut a loss and get out?',
    'Say you buy a share at ₹100. Before you do, ask yourself: at what price '
    'would you walk away if things go badly, and at what price would you be '
    'happy to sell if things go well?',
    'A trade plan has three prices. Your entry price is the price you buy at. '
    'Your stop loss is the price where you\'ve decided to sell if the share falls, '
    'so that a loss doesn\'t keep growing. Your planned exit price is the '
    'price where you hope to sell and take your gain. Once you have all '
    'three, you can compare how much you\'re risking with how much you could '
    'gain. That comparison is called the risk-to-reward ratio.',
    'The risk-to-reward ratio simply compares the loss you\'ve planned for '
    'with the gain you\'re hoping for.',
    'gap_stop',
    number: 21,
    simple:
        'Write down three things before you buy: what you pay, the price '
        'where you\'d cut a loss, and the price where you hope to sell.',
    deeper:
        'If the gain you\'re '
        'hoping for is twice the loss you\'re willing to take, we write the '
        'risk-to-reward ratio as 1 to 2.',
    steps: [
      'Your entry price, the price you buy at, is ₹100.',
      'You set a stop loss at ₹90, so the loss you\'ve planned for is ₹10.',
      'You set an exit price of ₹120, so the gain you could make is ₹20.',
    ],
    prediction:
        'You keep the ₹100 entry and lower the stop loss from ₹90 to ₹85. Does the '
        'planned loss grow, shrink or stay the same?',
    activity:
        'It grows. You’ve moved the stop loss ₹5 farther away, so your planned '
        'loss rises from ₹10 to ₹15 per share. Try moving the entry instead. '
        'As it moves closer to the exit price, there’s less to gain and more to '
        'lose if both other prices stay fixed.',
    example:
        'You buy at ₹100 and set a stop loss at ₹90. If the stop loss is hit, you lose '
        '₹10 on each share. You also plan to sell at ₹120, which would give '
        'you ₹20 on each share. That\'s twice the loss you planned for, so '
        'the risk-to-reward ratio is 1 to 2.',
    formula: 'Risk = ₹100 − ₹90 = ₹10\nReward = ₹120 − ₹100 = ₹20',
    pitfall:
        'A stop loss is only a plan, not a promise. If the price jumps past it, '
        'you may not get to sell at your stop loss price. The next lesson shows '
        'how that happens.',
  ),
  Guide(
    'gap_stop',
    'Why did my sale go through below my stop loss?',
    'You set your stop loss at ₹90. But when it triggered, your shares sold at '
    '₹84. What happened?',
    'When the price touches your stop loss, that triggers an order to sell. But a '
    'trigger doesn\'t decide the price you get. The price you actually get '
    'depends on what buyers are willing to pay at that moment. If the price '
    'has dropped fast, the buyers may be at ₹84, not ₹90.',
    'A stop loss only starts the order. The price you get comes from the buyers '
    'who are actually there.',
    'order_types',
    number: 22,
    simple:
        'You can only sell at a price that some buyer is actually willing to '
        'pay.',
    deeper:
        'A market order can match with several buyers, each at a different '
        'price. Your final average price then depends on how many shares each '
        'buyer takes.',
    steps: [
      'Your stop loss trigger is ₹90.',
      'The market opens at ₹84, which is below your stop loss.',
      'Your sale happens at ₹84, so you lose ₹6 more per share than you '
      'planned.',
    ],
    prediction:
        'Compare three openings after a ₹96 close. When does the stop loss '
        'trigger?',
    activity:
        'Open at ₹96. The price is above the stop loss. No sale happens at the '
        'open.\n\n'
        'Open at ₹90. The stop loss triggers. A sale at ₹90 gives the planned ₹10 '
        'loss.\n\n'
        'Open at ₹84. The price has jumped below the trigger. This example '
        'assumes the market order finds a buyer at the open. The lower the '
        'opening fill, the bigger the loss.',
    example:
        'You buy at ₹100 and plan to lose at most ₹10 per share. The price '
        'drops suddenly, and your market order sells at ₹84. That\'s a ₹16 '
        'loss per share (₹100 − ₹84), before fees, which is more than the ₹10 '
        'you planned for.',
    pitfall:
        'If you use a stop loss with a price limit, your order may not sell at all '
        'when the market jumps past that limit. You\'d be left holding the '
        'share.',
  ),
  Guide(
    'price_path',
    'What if the price touched both my stop loss and my exit price in one day?',
    'You were away all day. When you check, the price touched both your stop loss '
    'and your planned exit price. So did you win or lose?',
    'To find out, you need to know which happened first. If the price fell to '
    'your stop loss first and you sold there, you were out of the trade. A rise to '
    'your exit price afterwards can\'t change that, because you no longer own '
    'the share.',
    'The order in which prices happen matters just as much as the prices '
    'themselves.',
    'candlesticks',
    number: 23,
    simple: 'Once you\'ve sold, a later rise doesn\'t change your result.',
    deeper:
        'Two different days can show the same high, low, opening and closing '
        'prices, yet the prices may have moved in a different order. To know '
        'the order, you need time-stamped trades or a clear rule that settles '
        'it.',
    steps: [
      'The price starts at ₹100.',
      'Along the way, it trades down to ₹89.',
      'If it then closes at ₹105, that closing price hides the earlier dip.',
    ],
    prediction:
        'With a ₹90 stop loss and a ₹120 exit price, which of these three routes ends '
        'the trade?',
    activity:
        'Stop loss first. ₹100 → ₹103 → ₹98 → ₹95 → ₹90. The example closes down '
        '10%.\n\n'
        'Exit price first. ₹100 → ₹96 → ₹104 → ₹112 → ₹120. It closes up 20%.\n\n'
        'Neither. ₹100 → ₹106 → ₹97 → ₹110 → ₹103. The trade stays open. ₹103 '
        'is the latest price, so there’s no final sale result.',
    example:
        'The price starts at ₹100. It trades at ₹90 first, then goes up to '
        '₹120. If you sold at ₹90, the later rise to ₹120 can\'t undo your '
        '₹10 loss.',
    pitfall: 'A day\'s high and low don\'t tell you which one came first.',
  ),
  Guide(
    'potential_return',
    'What does "potential return" really tell me?',
    'Next to a recommendation you see a percentage. Is it the chance that the '
    'recommendation will work?',
    'No, it isn\'t. Start with your entry price. Then work out how far the '
    'price would need to rise to reach your planned exit price. Express that '
    'rise as a percentage of your entry price, and you have the potential '
    'return.',
    'The percentage tells you how far the price would have to travel, not how '
    'likely it is to get there.',
    'levels',
    number: 24,
    simple:
        'The number tells you how big the possible gain is, not how likely it '
        'is.',
    deeper:
        'The entry price is the base you divide by. If you divided by the '
        'exit price instead, you\'d be measuring the move backwards from the '
        'finish, which gives a different number. Either way, potential return '
        'is the analyst\'s expectation of how far the price could move. It is '
        'not a promise, and it is not an assured return.',
    steps: [
      'Your entry price is ₹100.',
      'Your planned exit price is ₹120.',
      'The difference is ₹20, which is 20% of your entry price.',
    ],
    prediction: 'Does a larger percentage make the move more likely?',
    activity:
        'Keep the entry at ₹100. An exit price of ₹110 is 10% higher. An exit price of '
        '₹120 is 20% higher. Changing the exit price changes the calculation. It '
        'can’t make a buyer appear at either price.',
    example:
        'The price goes from ₹100 to ₹120, a gap of ₹20. Divide ₹20 by the '
        'starting ₹100 and you get 20%.',
    formula: '(Exit price − entry price) ÷ entry price × 100',
    pitfall:
        'This calculation assumes you can actually trade at both prices, and '
        'it leaves out costs.',
  ),
  Guide(
    'risk_win_rate',
    'Can I lose more often than I win and still break even?',
    'You finish three trades, and only one of them made money. Does that mean '
    'you\'re losing overall?',
    'Your win rate counts how often you make a gain. But it doesn\'t tell you '
    'how much you gain or lose each time. What you end up with depends on the '
    'size of your wins and losses, so you need to count rupees as well as '
    'wins.',
    'Count the rupees, not just the number of wins.',
    'expectancy',
    number: 25,
    simple: 'One big win can pay for two small losses.',
    deeper:
        'Let R be your average gain divided by your average loss. If R is 2, '
        'each win is twice as big as each loss, so one win covers two losses, '
        'before costs.',
    steps: [
      'You have two losses of ₹10 each.',
      'Then you have one gain of ₹20.',
      'Across the three trades, the gain cancels out the losses, before costs.',
    ],
    prediction: 'Out of 100 trades, what if you win 40 and lose 60?',
    activity:
        'With ₹20 per win and ₹10 per loss, 40 wins bring in ₹800 and 60 '
        'losses cost ₹600. That leaves ₹200, or ₹2 per trade. Change the '
        'reward for each ₹1 risked. Smaller wins mean you need more of them '
        'to cover the losses.',
    example:
        'You lose ₹10 twice, which is ₹20 lost. Then you win ₹20 once. The '
        '₹20 gain cancels the ₹20 of losses, so winning just one trade in '
        'three leaves you at break even, before costs.',
    formula: 'Break-even win rate = 1 ÷ (1 + R)',
    pitfall: 'Fees and price gaps can tip this balance into a loss.',
  ),
  Guide(
    'loss_recovery',
    'Why does it take a 100% gain to recover from losing half?',
    'You start with ₹100 and lose half of it. How much do you now need to '
    'earn to get back to ₹100?',
    'You have ₹50 left. Any gain from here is measured against that smaller '
    '₹50, not the original ₹100. So you need a much bigger percentage to '
    'climb back.',
    'The less money you have left, the bigger the percentage gain you need to '
    'get back to where you started.',
    'compounding',
    number: 26,
    simple: 'To turn ₹50 back into ₹100, you have to double it.',
    deeper:
        'It\'s tempting to add a loss percentage and a gain percentage '
        'together, as if they started from the same amount. But the second '
        'change starts from the reduced balance. That smaller starting point '
        'is why recovery is steeper.',
    steps: [
      'Start with ₹100.',
      'A 50% loss leaves you with ₹50.',
      'To get back to ₹100, you need a 100% gain.',
    ],
    prediction:
        'Do small and large losses take equally large percentage gains to '
        'reverse?',
    activity:
        'With no loss, you have nothing to recover. Lose 10% and you need '
        'about 11.1% on the ₹90 left. A 20% loss needs 25%, a 50% loss needs '
        '100%, and a 75% loss needs 300%. That’s why the recovery curve gets '
        'steeper.',
    example:
        'To get back to ₹100, you must earn ₹50 on your remaining ₹50. '
        'That\'s doubling your money, a 100% gain.',
    formula: 'Gain needed = amount lost ÷ amount left × 100',
    pitfall:
        'A 50% rise on ₹50 adds only ₹25, so you\'d be at ₹75, still short of '
        '₹100.',
  ),
  Guide(
    'absolute_return',
    'Can two equal gains give different returns?',
    'You and a friend each made ₹50. But you started with different amounts. '
    'Did you do equally well?',
    'Your gain is simply the change in rupees. A percentage return compares '
    'that change with the money you started with. So the same ₹50 looks '
    'bigger as a percentage when it was earned on a smaller starting amount.',
    'The same gain makes a bigger percentage on a smaller starting amount.',
    'annualised',
    number: 27,
    simple: 'Earning ₹50 means more if you started with less.',
    deeper:
        'A percentage on its own hides how much money was involved, unless '
        'you know the starting amount. A rupee figure on its own hides the '
        'size of the change compared with the start. Look at both, over the '
        'same period of time, and treat costs the same way each time.',
    steps: [
      'You invest ₹500.',
      'You gain ₹50.',
      '₹50 divided by ₹500 is 10%. That\'s your absolute return, the plain '
      'gain as a percentage of what you put in.',
    ],
    prediction: 'Whose ₹50 gain is a bigger percentage?',
    activity:
        'Keep the gain at ₹50 and change the starting amount. With ₹100 it’s '
        'a 50% return, with ₹500 it’s 10%, and with ₹1,000 it’s 5%. The rupee '
        'gain stays exactly the same.',
    example:
        '₹50 earned on ₹500 is 10% (50 ÷ 500). The same ₹50 earned on ₹1,000 '
        'is 5% (50 ÷ 1,000).',
    formula: 'Gain ÷ starting amount × 100',
    pitfall:
        'Comparing returns over different lengths of time can mislead you.',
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
    'How does the number of shares change the loss I\'m planning for?',
    'You\'re willing to risk ₹100 on a trade. How many shares fit that plan?',
    'The number of shares you hold is your position size. If you hold twice '
    'as many shares, the same fall in price costs you twice as much. So your '
    'planned loss depends on two things: how far the stop loss is from your entry, '
    'and how many shares you hold.',
    'Your planned loss grows with both the distance to your stop loss and the '
    'number of shares you hold.',
    'gap_stop',
    number: 28,
    simple: 'Twice the shares means twice the loss for the same fall in price.',
    deeper:
        'If you round the number of shares up, you can end up above the '
        'amount you set aside. And if your sale happens at a worse price than '
        'planned, the loss per share grows. This calculation is a made-up '
        'budget that works only under the assumptions you put in.',
    steps: [
      'Your entry price and your stop loss are ₹5 apart.',
      'In this example, you hold 20 shares.',
      'Your planned risk is ₹100 (₹5 × 20), before any price gaps and fees.',
    ],
    prediction:
        'What happens if you move the stop loss farther away but keep the same '
        'budget?',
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
    'Your gross result is what you made before costs. What\'s left after you '
    'pay the costs is your net result. Costs can eat up a small gain, or turn '
    'it into a loss.',
    'Costs can turn a small gain into a loss, so always look at your net '
    'result.',
    'personal_results',
    number: 29,
    simple: 'What you keep is what you made, minus what you spent.',
    deeper:
        'The price you actually get can differ from the price you expected. '
        'That difference is called slippage. Your broker\'s contract note '
        'shows the real trade price and every charge.',
    steps: [
      'The price move gives you a ₹40 gain.',
      'Costs take ₹15 of it.',
      'You\'re left with ₹25.',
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
        'You earn ₹20 before fees, then pay ₹25 in costs. ₹20 − ₹25 leaves '
        'you with a ₹5 loss.',
    pitfall: 'Charges differ by broker, by product and by date.',
  ),
  Guide(
    'small_sample',
    'What can a short winning streak hide?',
    'A fair coin lands heads four times in a row. What do you think comes '
    'next?',
    'A short run of results can look very different from what you\'d see '
    'after many tries. When you\'ve only seen a few results, you\'re looking '
    'at a small sample, and it can give you a misleading picture.',
    'A few outcomes can give you a misleading picture, so don\'t read too '
    'much into a short streak.',
    'expectancy',
    number: 30,
    simple: 'With only a few tries, a rare result can look normal.',
    deeper:
        'In this simple model, earlier flips don\'t change the next one. '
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
        'Imagine a game where heads pays you ₹1 and tails costs you ₹1. Four '
        'heads in a row earn you ₹4. A later run of four tails would take all '
        'of it back.',
    pitfall:
        'A fair coin has fixed odds and every flip is independent. Real '
        'markets are different, because conditions can change.',
  ),
  Guide(
    'expectancy',
    'What does an "average result" leave out?',
    'Two sets of trades end with the same total. But one of them had a long '
    'run of losses along the way. Are they really the same?',
    'Imagine playing the same game many times. The average amount you\'d '
    'expect to win or lose each time is called expectancy. It\'s a useful '
    'summary, but it says little about what the next result will be, or what '
    'the ride is like along the way.',
    'An average tells you little about the next result, or about the path you '
    'took to get there.',
    'losing_streak',
    number: 31,
    simple:
        'Spread the total gain or loss equally across all your tries, and '
        'that\'s the average.',
    deeper:
        'An average over many trades can\'t tell you in what order the '
        'results came. Even with exactly the same chances, you can get very '
        'different runs. And real conditions may change between one trade and '
        'the next.',
    steps: [
      'Three trades each gain ₹10.',
      'One trade loses ₹22.',
      'Altogether that\'s ₹8 over four trades, or ₹2 per trade, before costs.',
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
        'You make four gains of ₹20, which is ₹80 in total. You also make six '
        'losses of ₹10, which is ₹60 in total. Over the ten tries you\'re up '
        '₹20 (₹80 − ₹60). Spread over ten tries, that\'s an average gain of '
        '₹2 per try.',
    formula: '(Total gains − total losses) ÷ number of attempts',
    pitfall:
        'Even with a positive average, a bad order of losses can be painful '
        'to live through.',
  ),
  Guide(
    'compounding',
    'Why don\'t equal rises and falls cancel each other out?',
    'You gain 20% one month and lose 20% the next. Are you back where you '
    'started?',
    'No. Each percentage change is applied to the balance you have now, not '
    'the balance you started with. This is called compounding. The gain and '
    'the loss have different starting points, so they don\'t cancel out.',
    'Every percentage change starts from a new base, so ups and downs of the '
    'same size don\'t cancel.',
    'annualised',
    number: 32,
    simple:
        'You earn or lose money on whatever amount you have at that moment.',
    deeper:
        'A final balance can hide a deep drop along the way. Drawdown '
        'measures how far you\'ve fallen from the highest point you\'d '
        'reached. Look at the path and the lowest point, as well as the final '
        'balance.',
    steps: [
      'You start with ₹1,000.',
      'A 10% gain adds ₹100.',
      'The next 10% gain adds ₹110, because it\'s worked out on the bigger '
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
    'A yearly rate is a smoothed-out summary of the journey between two '
    'amounts.',
    'compounding',
    number: 33,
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
      'That\'s the same as growing 10% each year, with each year\'s gain kept '
      'invested.',
    ],
    prediction: 'Which year earns more rupees at the same rate?',
    activity:
        'Year two starts with ₹100 more than year one did. That extra ₹100 '
        'earns another ₹10 of its own.',
    example:
        'At 10% a year, ₹1,000 earns ₹100 in year one. In year two, the 10% '
        'is applied to ₹1,100, so you earn ₹110 and end up with ₹1,210.',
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
    'diversification. Owning several companies doesn\'t always do that. If '
    'they all depend on the same thing, one event can hurt all of them at '
    'once.',
    'Count the risks your holdings share, not just how many holdings you have.',
    'correlation',
    number: 34,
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
        'You hold ₹100 in each of five shares. A 10% fall in just one costs '
        'you ₹10. But the same 10% fall in all five costs you ₹50.',
    pitfall:
        'Even companies that seem unrelated can fall together in a broad '
        'market drop.',
  ),
  Guide(
    'correlation',
    'How closely do my shares move together?',
    'You notice that two of your shares often rise on the same days. Is that '
    'a pattern?',
    'Line up the daily changes of your two shares. Do they tend to rise and '
    'fall together, or do they move in opposite directions? Correlation '
    'measures how closely linked their moves are.',
    'Compare many moves over the same dates before saying two shares move '
    'together.',
    'diversification',
    number: 35,
    simple: 'Do the two prices tend to rise and fall at the same time?',
    deeper:
        'A link you measured during calm months can change during a crisis. '
        'Correlation describes only the period you measured. It can\'t '
        'promise how two holdings will behave when conditions change.',
    steps: [
      'Collect the price changes of two things over the same dates.',
      'Compare how they move together.',
      'Check whether that pattern stays the same over time.',
    ],
    prediction:
        'What happens to the combined amount if the changes cancel out?',
    activity:
        '₹105 and ₹95 still add up to ₹200. One day tells you very little '
        'about how often the two move together.',
    example:
        'One ₹100 share rises ₹5, while another ₹100 share falls ₹5. '
        'Together, they still add up to ₹200 on that day, because the changes '
        'cancel out.',
    pitfall:
        'One day is far too short to show a pattern, and old patterns can '
        'change.',
  ),
  Guide(
    'tax_basics',
    'Why can two gains be taxed differently?',
    'You make the same amount of money on shares and on a futures contract. '
    'Will the tax be the same?',
    'Not necessarily. When you sell shares you held as an investment, the '
    'profit can count as a capital gain. How long you held them helps decide '
    'whether it\'s a short-term or a long-term gain. Other kinds of income '
    'can be treated in different ways.',
    'Work out what type of income it is before you look up any tax rate.',
    'holding_styles',
    number: 36,
    simple: 'How you made the money matters as much as how much you made.',
    deeper:
        'Short-term and long-term capital gains are often called STCG and '
        'LTCG. Eligible exchange-traded F&O trading, when it\'s carried on as '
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
        'You buy a share at ₹100 and sell it at ₹130, which gives you a ₹30 '
        'gain. A ₹30 gain on a futures contract is the same amount, but the '
        'two may belong in different tax categories.',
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
    'You open Investee and see three prices next to a company\'s name. What '
    'do they mean?',
    'The card shows three prices set by the research analyst: an entry price, '
    'a stop loss and a planned exit price. The note '
    'underneath explains the analyst\'s reasoning. It\'s best to read the '
    'prices together with the reason and the date. The card is the analyst\'s '
    'view, not a promise of any result.',
    'Read the prices, the reason and the date together.',
    'rationale',
    number: 37,
    simple:
        'The three prices describe a plan. Nothing has been bought for you.',
    deeper:
        'It\'s easy to look at a big percentage and skip the reasoning. But '
        'check what evidence the card is based on, and when the analyst '
        'published it. A newer update can change how you should read the '
        'original card.',
    steps: [
      'First, check which company the recommendation is about.',
      'Then read the price levels it publishes.',
      'Finally, check the reasoning behind it and any updates posted later.',
    ],
    prediction: 'How would you read this fictional buy recommendation?',
    activity:
        'DEMO · Sample. DEMO is a made-up stock symbol. Look for the '
        'publication date on a current recommendation. “Revised” means '
        'the analyst changed the recommendation after publication.\n\n'
        'Entry price · ₹100. This is the starting price the analyst uses to '
        'compare the possible outcomes. A buyer may get a different price.\n\n'
        'Stop loss · ₹90. The analyst has identified this level as a '
        'point to exit if the price falls. It’s ₹10 below entry. The level '
        'doesn’t place a sell order or cap your loss at ₹10.\n\n'
        'Exit price · ₹120. The analyst thinks the stock could reach this '
        'price. It’s ₹20 above entry. The price could fall instead.\n\n'
        'Rationale. The analyst points to a rise in repeat orders. The sales '
        'forecast assumes customers will keep coming back. Fewer repeat '
        'orders would weaken the case for the recommendation.\n\n'
        'Risk and reward · 1 to 2. The entry is ₹10 above the stop loss '
        'and ₹20 below the exit price. It sits one third of the way from ₹90 to '
        '₹120. The ratio compares those two distances. It can’t predict which '
        'price, if either, the stock will reach.',
    example:
        'The entry price is ₹100. A stop loss at ₹90 is ₹10 below the entry price '
        '(₹100 − ₹90). A planned exit price of ₹120 is ₹20 above it (₹120 − '
        '₹100).',
    pitfall:
        'Opening a recommendation doesn\'t place any order in your account. '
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
    'Look for three things: the fact, the assumption, and what would change '
    'the conclusion.',
    'research_limits',
    number: 38,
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
        'What happens to this month\'s extra sales if both cafés delay their '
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
        'Two cafés agree to buy ₹500 of bread from the bakery each month. If '
        'both start ordering, that adds ₹1,000 in sales (₹500 × 2). That\'s '
        'still an "if", because it only happens once they start.',
    pitfall:
        'A signed agreement on its own doesn\'t tell you when the orders will '
        'actually begin.',
  ),
  Guide(
    'disclosures',
    'Who wrote this report, and what\'s in it for them?',
    'A research analyst writes about a bakery. In the past year, that same '
    'bakery also paid the analyst for another service. Does that matter?',
    'The analyst might have a reason to speak well of the bakery. A note that '
    'tells you about links like this is called a disclosure. SEBI\'s rules '
    'require a research analyst to disclose things like a financial interest '
    'in the company, owning 1% or more of it at the end of the previous '
    'month, any payment received from the company in the past 12 months, and '
    'any other important conflict of interest. So when you read research, '
    'look at who wrote it, the date and any ties they have, along with the '
    'evidence itself.',
    'Check the author, the date and any ties, alongside the evidence.',
    'verify_registration',
    number: 39,
    simple: 'Who wrote it, and who pays them?',
    deeper:
        'A registration number alone can\'t tell you whether an assumption is '
        'sound. SEBI registration shows that someone is registered as a '
        'research analyst. It does not guarantee how good their research is '
        'or give any assurance of returns. Look for where each estimate comes '
        'from, which time period it covers, and any relationships mentioned. '
        'Also keep any later corrections next to the original report.',
    steps: [
      'Find out who wrote it and when.',
      'Read what the author says about their own financial interests.',
      'Compare the evidence in the note with the company\'s original filings.',
    ],
    prediction: 'Can the payment tell you whether the forecast is right?',
    activity:
        'Because of that payment, the analyst may have a conflict of '
        'interest, meaning a reason to favour the bakery. A research analyst '
        'has to disclose a payment like this. You\'d still need evidence to '
        'judge the sales forecast itself.',
    example:
        'The bakery paid the research analyst ₹5,000 for a separate service '
        'in the past year. That doesn\'t prove the forecast is wrong, but '
        'it\'s a payment you should know about when you read the analyst\'s '
        'sales forecast.',
    pitfall:
        'A disclosed link doesn\'t tell you, on its own, whether the forecast '
        'is good or bad.',
    sources: [_disclosures],
  ),
  Guide(
    'research_limits',
    'Can careful research still turn out wrong?',
    'You read a careful forecast. Then the company loses a customer. What now?',
    'Research is written using the evidence available on one particular date. '
    'What happens afterwards can be different, so the result depends on '
    'events that come after the report was written.',
    'Check what a forecast depends on, and when it was written.',
    'rationale',
    number: 40,
    simple: 'New facts can change the answer.',
    deeper:
        'An analyst can explain a company well without knowing anything about '
        'your personal finances. Treat the assumptions, the evidence, the '
        'publication date and any later updates as parts of one record, and '
        'read them together.',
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
        'A report expects ₹1,000 in sales. Then a ₹200 order is cancelled. If '
        'everything else stays the same, sales would be ₹800 (₹1,000 − ₹200).',
    pitfall:
        'Even a correct calculation can rest on an assumption that later '
        'changes. That is why a research report can never assure a return.',
  ),
  Guide(
    'weekly_report_card',
    'How do I read a Weekly Report?',
    'The weekly result says a price was reached. What does that mean for you?',
    'The Weekly Report follows the recommendations that were published, under '
    'its own stated rules. Each row shows the recorded result for one '
    'recommendation. To understand a row, read the dates, the prices and the '
    'quantity behind it.',
    'Always look at the dates, prices and quantity behind each result.',
    'personal_results',
    number: 41,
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
        'Both examples start at ₹100 on 9 June. What changes when the stock '
        'reaches a different level?',
    activity:
        'Symbol and action. DEMO and SAMPLE stand for fictional stocks. In an '
        'illustrative option label such as “BUY SEP 3850 CE”, the parts '
        'represent the action, expiry month, strike of 3,850 and option type. '
        'CE identifies a call.\n\n'
        'DEMO · Exit price hit. The stock goes from ₹100 on 9 June to the '
        '₹120 exit price on 12 June, three calendar days later. The price moved '
        'up ₹20 per share, or 20% of the ₹100 entry.\n\n'
        'SAMPLE · Stop loss hit. The stock goes from ₹100 on 9 June to the ₹90 '
        'stop loss on 11 June, two calendar days later. The price moved '
        'down ₹10 per share, or 10%. These two rows explain the calculation '
        'using fictional prices. They don’t represent the analyst’s past '
        'performance or any investor’s trades.',
    example:
        'A price moves from ₹100 to ₹110, so the gain is ₹10 per share. For a '
        'sample quantity of five shares, the gain is ₹50 (₹10 × 5), before '
        'costs.',
    pitfall:
        'The report may show that a price level was touched, but your own '
        'order may not have been filled at that level.',
  ),
  Guide(
    'personal_results',
    'Why is my result different from the report?',
    'You sold at the same price the report shows, but you earned less. Why?',
    'Your own result starts from the prices you actually got. Your quantity '
    'and your costs matter too. The report can\'t see any of that, so your '
    'result and the report\'s result can differ.',
    'Use your own trade record to work out your own result.',
    'weekly_report_card',
    number: 42,
    simple: 'What you paid affects what you made.',
    deeper:
        'Applying a displayed return to your whole account assumes you had '
        'the same price, the same quantity and the same timing as the report. '
        'Check your actual trade record and the charges you paid before you '
        'compare the two numbers.',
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
        '₹105). As a percentage of what you paid, that\'s ₹5 ÷ ₹105, or about '
        '4.76%, before costs.',
    pitfall:
        'A report can\'t see the prices your broker actually filled your '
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
    'recommendation. It doesn\'t touch your account. Your broker keeps track '
    'of your own orders and holdings separately.',
    'A closed recommendation doesn\'t change what you own.',
    'weekly_report_card',
    number: 43,
    simple: 'The report can close while you still own the share.',
    deeper:
        'A notice can arrive while the original card still feels fresh in '
        'your mind, so compare the dates and the company symbol. Your '
        'broker\'s records are the place to check whether any of your own '
        'orders were actually filled.',
    steps: [
      'A recommendation is published.',
      'New information arrives.',
      'An exit update closes the recommendation.',
    ],
    prediction: 'Does the update sell your shares?',
    activity:
        '3 June · Published. In this fictional recommendation, the entry price '
        'is ₹100. The analyst expects higher sales if the company opens new '
        'shops on schedule.\n\n'
        '10 June · New information. The company postpones the openings by six '
        'months.\n\n'
        '10 June · Exit update. The delay weakens the case for higher sales. '
        'The analyst closes the recommendation at a reference price of ₹110. '
        'In this example you haven’t placed a sell order, so you still own '
        'the share.',
    example:
        'The report records an exit price of ₹110 after a ₹100 entry price. '
        'But you haven\'t sold, so you still hold the share when its price '
        'falls to ₹98.',
    pitfall: 'A notification can reach you after the price has already moved.',
  ),
  Guide(
    'fundamentals',
    'Why study both a business and its share chart?',
    'Your local bakery earned more this year, but its share price fell. Why '
    'would that happen?',
    'Studying a company\'s sales and profits is called fundamental analysis. '
    'Studying its past share prices and trading activity is called technical '
    'analysis. They answer different questions: one asks how the business is '
    'doing, and the other asks what the share price has been doing.',
    'The business and the chart answer different questions, so it helps to '
    'look at both.',
    'revenue',
    number: 44,
    simple: 'One looks at the company. The other looks at its share price.',
    deeper:
        'A company\'s report can explain why its costs went up. A chart shows '
        'what happened to the share price and how much was traded. But the '
        'chart alone can\'t tell you why the costs rose.',
    steps: [
      'A company\'s profit rises.',
      'But investors had expected an even bigger rise.',
      'So the share price can still fall.',
    ],
    prediction: 'Must the share price rise when profit grows?',
    activity:
        'Profit went up while the price went down. Buyers may have been '
        'hoping for even higher earnings.',
    example:
        'Profit grows from ₹100 to ₹120, which is up 20%. But the share price '
        'falls from ₹100 to ₹90, which is down 10%.',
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
    'Money that comes in from sales is called revenue. But you still have to '
    'pay for flour, rent, wages and tax. What\'s left after all the expenses '
    'and tax is the net profit.',
    'Follow each rupee of sales through the costs to see how much is left.',
    'cash_flow',
    number: 45,
    simple: 'Start with your sales, then take away all the bills.',
    deeper:
        'If you mix up revenue with profit, you can\'t see what it costs to '
        'run the business. A discount might bring in more customers and more '
        'sales, but leave you with less profit on each loaf. So compare both '
        'the total and the margin.',
    steps: [
      'The company makes ₹1,000 in sales.',
      'It spends ₹850 on expenses and taxes in total.',
      'That leaves ₹150 as net profit.',
    ],
    prediction: 'What remains after all the bills?',
    activity:
        'Change the expenses and tax. At ₹800, ₹200 remains and the margin is '
        '20%. At ₹850, it’s 15%. At ₹1,000, the whole amount goes towards '
        'bills and profit is zero.',
    example:
        'You sell ₹1,000 of bread. Your costs and taxes add up to ₹850. That '
        'leaves ₹150, which is 15% of your sales.',
    formula: 'Net margin = net profit ÷ revenue × 100',
    pitfall: 'A sale recorded today may bring in the cash only next month.',
    pair: (first: 'Revenue', a: 1000, second: 'Expenses', b: 850, unit: '₹'),
  ),
  Guide(
    'results',
    'Sales went up, so why did profit fall?',
    'Your bakery sold more bread this quarter, but you earned less. How?',
    'Compare the same quarter from one year to the next. Then look at what '
    'changed in both sales and costs. If costs rise by more than sales, the '
    'extra sales don\'t help.',
    'Extra costs can swallow all of the extra sales.',
    'cash_flow',
    number: 46,
    simple: 'You can sell more and still keep less, if your costs grow faster.',
    deeper:
        'A one-time sale can make profit look good for one quarter. So look '
        'at the ordinary day-to-day business, the cash, and the notes to the '
        'accounts. Also make sure both columns use the same units and cover '
        'the same set of businesses.',
    steps: [
      'Sales rise by ₹200.',
      'Costs rise by ₹240.',
      'So profit falls by ₹40.',
    ],
    prediction: 'Did the extra ₹200 of sales cover the extra costs?',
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
        'A one-time gain can hide a weaker business. Read the notes, and '
        'compare like with like, meaning the same set of companies.',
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
    'Things the bakery owns, like the oven and cash, are called assets. The '
    'bills and loans it still has to pay are called liabilities. If you '
    'subtract what it owes from what it owns, you get equity, which is '
    'what\'s left for the owners.',
    'Subtract what\'s owed from what\'s owned to find equity.',
    'debt',
    number: 47,
    simple:
        'What would be left for the owners after the bakery paid everything '
        'it owes?',
    deeper:
        'A valuable machine counts as an asset, but it does little to pay '
        'tomorrow\'s electricity bill. So it helps to separate things the '
        'company can use quickly from things that are tied up for years.',
    steps: [
      'The business owns assets worth ₹1,000.',
      'Subtract the liabilities, the money it owes, of ₹400.',
      'What\'s left is equity of ₹600. That\'s the owners\' part.',
    ],
    prediction: 'How much belongs to the owners on paper?',
    activity:
        'Compare two balance sheets with the same ₹1,000 of assets. One owes '
        '₹400 and shows ₹600 in equity. The other owes ₹700 and shows ₹300. '
        'You’re comparing two funding arrangements. A fresh cash loan would '
        'also change the assets.',
    example:
        'The bakery owns ₹1,000 of assets and owes ₹400. That leaves ₹600 for '
        'the owners, according to the books. This amount is called equity.',
    formula: 'Assets = liabilities + equity',
    pitfall:
        'A balance sheet shows just one date, and the values in the books can '
        'differ from the price you\'d get if you sold the items.',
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
    'Check when the money arrives, not only when the sale is recorded.',
    'revenue',
    number: 48,
    simple: 'A customer can owe you money that you can\'t spend yet.',
    deeper:
        'Cash can also go up because the company took a loan. So find out '
        'where the money came from before you decide whether customers are '
        'buying more. Compare cash from operations with profit over several '
        'periods.',
    steps: [
      'A company sells goods on credit, which means the customer will pay '
      'later.',
      'The sale is recorded today.',
      'The cash only arrives later.',
    ],
    prediction: 'Did cash go up on the day you made the sale?',
    activity:
        'Your cash falls by ₹60 today, even though on paper you\'ve made a '
        '₹40 profit. The café still owes you the money.',
    example:
        'You bill the café ₹100 and pay ₹60 for supplies now. On paper '
        'you\'ve made a ₹40 profit. But your cash has gone down by ₹60 until '
        'the café pays you.',
    pitfall: 'A loan can bring in cash even when sales are weak.',
  ),
  Guide(
    'pe',
    'How much am I paying for each ₹1 of profit?',
    'You know a share\'s price, and you want to compare it with what the '
    'company earns. How do you do that?',
    'Ask yourself how much you\'re paying for each ₹1 of the company\'s '
    'yearly profit. To find out, divide the share price by the yearly profit '
    'per share. The answer is the price-to-earnings ratio, or P/E.',
    'A P/E needs two things: a price, and the period of earnings it\'s '
    'compared with.',
    'roe',
    number: 49,
    simple: 'How much does each rupee of yearly profit cost you?',
    deeper:
        'Suppose the yearly profit per share drops from ₹10 to ₹5, while the '
        'price stays at ₹200. Then the P/E goes from 20 up to 40. So a higher '
        'P/E doesn\'t always come from a higher price.',
    steps: [
      'A company earns ₹1,000.',
      'With 100 shares, that\'s ₹10 of earnings for each share.',
      'If a share costs ₹200, the P/E, which is the price divided by earnings '
      'per share, is 20.',
    ],
    prediction:
        'How much would you pay per rupee of profit if earnings halved?',
    activity:
        'Change annual EPS from ₹10 to ₹5. The P/E rises from 20 to 40 even '
        'though the price didn’t move. Raise EPS to ₹20 and the ratio falls '
        'to 10.',
    example:
        'A ₹200 share earns ₹10 of profit per share in a year. ₹200 ÷ ₹10 '
        'gives a P/E of 20. That means you\'re paying ₹20 for each ₹1 of '
        'yearly profit.',
    formula: 'P/E = share price ÷ earnings per share',
    pitfall:
        'A one-off gain can make earnings look better than usual. And if the '
        'company made a loss, this comparison isn\'t helpful.',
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
    'Compare a shop\'s profit with the owners\' money in the business. Profit '
    'as a percentage of the owners\' average equity is called return on '
    'equity, or ROE.',
    'Read ROE alongside how much the company owes.',
    'debt',
    number: 50,
    simple: 'How much profit did the owners\' money earn?',
    deeper:
        'If the owners\' share of the money is small, or the company borrows '
        'a lot, ROE can look high even if sales haven\'t improved. When '
        'equity is very small or negative, the figure becomes hard to read. '
        'So look at ROE together with debt and cash flow.',
    steps: [
      'Net profit is ₹60.',
      'Average equity is ₹600.',
      'So return on equity (ROE), the profit as a percentage of the owners\' '
      'money in the business, is 10%.',
    ],
    prediction: 'Which shop shows the larger ROE?',
    activity:
        'Keep profit at ₹60. Reduce average equity from ₹600 to ₹300 and ROE '
        'doubles. The shops still earned exactly the same rupees.',
    example:
        '₹60 profit on ₹600 of average equity gives 10% (60 ÷ 600). The same '
        '₹60 on only ₹300 of equity gives 20% (60 ÷ 300).',
    formula: 'ROE = profit ÷ average equity × 100',
    pitfall:
        'Borrowing can shrink the owners\' share of the funding and push ROE '
        'up, while also adding risk.',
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
    'Borrowed money is called debt. Interest coverage shows how many times '
    'the company\'s operating profit could pay its interest bill. The higher '
    'the number, the more comfortable the company is.',
    'A fixed bill takes a bigger bite out of a smaller profit.',
    'balance_sheet',
    number: 51,
    simple: 'How many times over could the profit pay the interest?',
    deeper:
        'Paying interest is only part of the story. A loan may also have a '
        'big amount due at the end. So look at the repayment dates and the '
        'cash the company has, as well as the coverage number.',
    steps: [
      'Operating profit is ₹90.',
      'Interest due is ₹30.',
      'So the profit covers the interest three times over.',
    ],
    prediction: 'What happens to coverage if profit halves?',
    activity:
        'Hold interest at ₹10 and move earnings before interest and tax from '
        '₹30 to ₹15. Coverage falls from 3 times to 1.5 times. At ₹10 it’s '
        'exactly once, and at zero there are no earnings to cover the bill.',
    example:
        'The bakery makes ₹30 of profit before interest and tax, and its '
        'interest bill is ₹10. So profit covers the interest three times (30 '
        '÷ 10). If profit falls to ₹15, it covers the bill only 1.5 times (15 '
        '÷ 10).',
    pitfall:
        'Interest isn\'t the whole bill. The company may also have to repay '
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
    'What really changes when I move my stop loss because I\'m nervous?',
    'Your share is creeping down towards your stop loss, and you\'re hoping it '
    'will bounce back. It\'s tempting to nudge the stop loss a little lower. What '
    'actually changes when you do?',
    'A stop loss is the price at which you\'ve decided to sell so that a loss '
    'stays small. When you move it further away, you\'ve quietly decided to '
    'accept a bigger loss than you planned. Before you move it, write down '
    'one thing: has any new evidence about the company appeared, or are you '
    'just afraid of taking the loss? Naming the extra risk first, before you '
    'look at how things turn out, keeps you honest.',
    'Before you judge how things turned out, notice how much more risk you '
    'took on when you moved the stop loss.',
    'averaging_down',
    number: 52,
    simple: 'The longer you wait to sell, the more money you leave at risk.',
    deeper:
        'Moving your stop loss further away raises the loss you planned for, even '
        'if the share price hasn\'t moved at all. A short note on why you '
        'moved it helps you tell the difference between a real new reason and '
        'plain fear of losing.',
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
        'Say you bought at ₹100 and set your stop loss at ₹95. If it gets hit, you '
        'lose ₹5 per share. Now you move the stop loss down to ₹90. If that one '
        'gets hit, you lose ₹10 per share. Your planned loss has doubled from '
        '₹5 to ₹10, and the share price didn\'t even have to move.',
    pitfall:
        'If the share bounces back afterwards, it\'s easy to feel you made '
        'the right call. But you still took on extra risk, and the bounce '
        'doesn\'t erase that.',
  ),
  Guide(
    'confirmation_bias',
    'Why do I only notice good news about a share I already like?',
    'You remember the upbeat forecast in a report, but you skipped past the '
    'warning printed on the very same page. Sound familiar?',
    'When news agrees with what you already believe, it jumps out at you. '
    'When it doesn\'t, it\'s easy to skim over it. Giving extra weight to the '
    'news you like and ignoring the warning signs is called confirmation '
    'bias, because you end up only "confirming" what you already thought. A '
    'simple way to push back is to ask yourself: "What fact would change my '
    'mind?"',
    'Ask yourself which fact would change your mind, then go and look for it.',
    'rationale',
    number: 53,
    simple: 'It\'s easy to skip the news you don\'t want to hear.',
    deeper:
        'Reading five articles can feel like five separate confirmations, but '
        'if they\'re all based on the same announcement, you\'ve really only '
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
        'Profit fell by ₹20. If you\'d read only the sales headline, it would '
        'have backed up the story you wanted to believe.',
    example:
        'You notice the ₹100 of extra sales and feel good about it. But you '
        'miss that the company also had ₹120 of extra costs. Put the two '
        'together: ₹100 more coming in, ₹120 more going out, so profit is ₹20 '
        'lower, not higher.',
    pitfall:
        'The newest headlines can also push older evidence out of your mind. '
        'That habit of giving too much weight to whatever happened most '
        'recently is called recency bias.',
  ),
  Guide(
    'averaging_down',
    'Does buying more at a lower price make my position safer?',
    'The price of your share has fallen, so you buy one more. Your average '
    'buying price comes down. Does that mean you\'re now in a safer spot?',
    'When you buy more of a share after its price has dropped, the average '
    'price you\'ve paid per share goes down. That\'s called averaging down. '
    'It can feel like you\'ve fixed the problem, but you\'ve also put more '
    'money into the same share. A lower average cost can come with more money '
    'at risk.',
    'A lower average price feels comforting, but if you own more shares, you '
    'also have more at stake.',
    'position_size',
    number: 54,
    simple:
        'A lower cost per share can mean you\'ve made a bigger bet overall.',
    deeper:
        'Once you hold more shares, every future price move affects a bigger '
        'amount of your money. Also, changing your average price doesn\'t '
        'change anything about the company itself. If the reasons you first '
        'liked the company have weakened, buying more doesn\'t fix that.',
    steps: [
      'You buy one share at ₹100.',
      'You add one more at ₹80.',
      'Your average cost falls to ₹90 per share, but you now have ₹180 '
      'invested.',
    ],
    prediction: 'How much does the next ₹10 fall cost?',
    activity:
        'Start with the original share and add shares at ₹80. With one extra, '
        '₹180 spent buys a holding now worth ₹160. With two extra, ₹260 spent '
        'buys ₹240 of shares. The original ₹20 loss remains either way. A '
        'further ₹10 fall costs ₹10 for every share you now own.',
    example:
        'You buy one share at ₹100 and another at ₹80. Together they cost '
        '₹180 for two shares, so your average is ₹90 each. Now if the price '
        'falls another ₹10, you lose ₹10 on each of the two shares, which is '
        '₹20. Before you bought the second share, the same ₹10 fall would '
        'have cost you only ₹10.',
    pitfall:
        'Ask why the price fell. The reason may have changed what the '
        'business is really worth.',
  ),
  Guide(
    'losing_streak',
    'If I\'ve lost several times in a row, is a win "due"?',
    'You\'ve lost a few times in a row, and you feel like putting in a bigger '
    'amount next time to win it all back.',
    'Think of a game where every round starts completely fresh. Even after '
    'three losses, your chance of winning the next round is exactly what it '
    'was before. A string of losses doesn\'t "build up" a win you\'re owed.',
    'Losing a few times in a row doesn\'t give you a claim on a win next time.',
    'small_sample',
    number: 55,
    simple: 'You can lose again, even after losing several times.',
    deeper:
        'If you only look at your latest result, you can miss real changes, '
        'like slipping on how carefully you place orders, or costs creeping '
        'up. A better habit is to look back across all your trades. Compare '
        'the reasons you wrote down, the evidence you had, and the prices you '
        'actually got.',
    steps: [
      'You go through a run of losses.',
      'It starts to feel like a win is due.',
      'But each event stands on its own and keeps its own odds.',
    ],
    prediction: 'What could doubling the next amount do to your loss?',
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
        'over time, and your trades can share the same risks, so they aren\'t '
        'truly independent like coin flips.',
  ),
  Guide(
    'outcome_bias',
    'Can a poor decision still make money?',
    'You acted on a rumour, and the share went up. Does that mean it was a '
    'good decision?',
    'If you judge a decision only by how it turned out, that\'s outcome bias. '
    'A lucky result can come from a weak decision, and a sensible decision '
    'can still end badly. To judge fairly, go back to what you actually knew '
    'at the time you decided.',
    'Judge your reasons separately from your results.',
    'losing_streak',
    number: 56,
    simple: 'A lucky result can come from a bad guess.',
    deeper:
        'Once you know how a story ended, it\'s easy to remember the clues '
        'that point towards the ending and forget the ones that didn\'t. If '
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
        'A rumour makes you buy at ₹100, and you sell at ₹110. You made ₹10 '
        'per share. But that gain doesn\'t show the rumour was true. The '
        'price might have gone up for completely different reasons.',
    pitfall:
        'When you know the ending, a risky choice can suddenly look like it '
        'was obvious all along.',
  ),
  Guide(
    'survivorship',
    'Who is missing from this success story?',
    'You read about businesses that are still running after five years. But '
    'what happened to the ones that aren\'t?',
    'If you study only the ones that made it to the end, you get survivorship '
    'bias. The ones who dropped out along the way are missing from the story, '
    'and they can change the answer completely. So it helps to ask: who was '
    'there at the start?',
    'Always find out who was there at the start, not just who is left at the '
    'end.',
    'sebi_derivatives',
    number: 57,
    simple: 'Count the shops that shut down too.',
    deeper:
        'A list of today\'s successful businesses leaves out all the firms '
        'that vanished along the way. Even if the figures for the survivors '
        'are perfectly accurate, they can give a very wrong picture if your '
        'question was about everyone who started.',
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
        'Out of 100 shops, 60 are still open and each earned ₹10. That\'s 60 '
        '× ₹10 = ₹600 earned. The other 40 shops each lost ₹20 before '
        'closing, which is 40 × ₹20 = ₹800 lost. Put everyone together and '
        'the result is ₹600 − ₹800 = a ₹200 loss, even though every shop '
        'still open made money.',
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
    'A claim can sound convincing because it leaves out the starting point. A '
    'simple test is to change one number and see if the claim still holds up. '
    'Try it on a small example with simple numbers before you trust a big, '
    'sweeping statement.',
    'Try a small example with simple numbers before trusting a big claim.',
    'performance_claims',
    number: 58,
    simple: 'Change a number and see if the claim still works.',
    deeper:
        'A short stretch of good results can\'t prove that something works '
        'reliably. Be careful with any guarantee. For example, setting an '
        'order trigger doesn\'t guarantee that your order will actually get '
        'filled. Look for the conditions hiding behind simple-sounding claims.',
    steps: [
      'Someone makes a confident claim.',
      'There\'s an assumption hidden inside it.',
      'A small example can bring that assumption into the open.',
    ],
    prediction: 'Which of these six statements would you trust?',
    activity:
        '1. “A 10% potential return is what I’ll earn.” Myth. In this '
        'example, the analyst’s exit price is 10% above the stated entry price. '
        'The stock might never reach the exit price. You could lose money.\n\n'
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
        'A ₹100 share falls to ₹50. People say it only needs to rise 50% to '
        'get back. But 50% of ₹50 is just ₹25, so it would only climb to ₹75, '
        'still short of ₹100.',
    pitfall:
        'Words like "always" and "never" often hide a condition you\'d need '
        'to check.',
  ),
  Guide(
    'pretrade_checklist',
    'What might I be forgetting before I place a trade?',
    'You\'ve got a recommendation in front of you, and you want to see what '
    'your plan is quietly assuming.',
    'A checklist gives you a place to mark the questions you haven\'t '
    'answered yet. You can come back to it later and see what you\'ve checked '
    'and what you haven\'t.',
    'Use a checklist to keep track of what you still need to check.',
    'rationale',
    number: 59,
    simple: 'Write down what you still need to find out.',
    deeper:
        'Suppose you get in at ₹100 and set your stop loss at ₹90. If the price '
        'jumps and your order only fills at ₹84, you\'d lose ₹16 per share '
        'before costs. Writing this possibility down shows you why your '
        'planned loss might be too low.',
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
        'With an entry price of ₹100 and a stop loss at ₹90, your plan allows a '
        'loss of ₹10 per share. Now ask yourself: what would change if you '
        'only got a fill at ₹84?',
    pitfall:
        'Ticking every box on a checklist doesn\'t take the market risk away.',
  ),
  Guide(
    'trade_journal',
    'What was I thinking before I knew how it turned out?',
    'You remember how the price moved, but you\'ve forgotten why you expected '
    'it to.',
    'A journal lets you write down your reasons and your feelings next to '
    'what actually happened, so you can compare them later. Because you wrote '
    'the note today, the original thinking is protected from hindsight, which '
    'tends to rewrite the story afterwards.',
    'A note you write today keeps your original reasoning safe from hindsight.',
    'outcome_bias',
    number: 60,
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
        'You expected the company\'s sales to be ₹500, but it reported ₹420. '
        'That\'s ₹500 − ₹420 = ₹80 short. If you wrote a note about that '
        'missing ₹80, you now have something specific to look into later.',
    pitfall:
        'Keep private account details and security codes out of your notes.',
  ),
  Guide(
    'futures_options',
    'What exactly am I agreeing to in a futures contract?',
    'Today you agree on a price for something that will change hands later. '
    'What happens if the price moves in between?',
    'In a futures contract, two sides agree on a price today, and the deal is '
    'settled at a later date. The share or index the contract follows is '
    'called the underlying. Until the position is closed or settled, both '
    'sides have to keep their side of the deal.',
    'In futures, both sides have a duty until the position is closed or '
    'settled.',
    'option_label',
    number: 61,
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
    prediction: 'Can the buyer simply walk away from that loss?',
    activity:
        'No. Compare both sides for one unit. At ₹94 the buyer loses ₹6 and '
        'the seller gains ₹6. At ₹106 the buyer gains ₹6 and the seller loses '
        '₹6. At ₹100 both are even before costs. These are total price '
        'effects, leaving aside when money moves.',
    example:
        'You buy a futures contract at ₹100 per unit, and the final price '
        'turns out to be ₹94. You lose ₹100 − ₹94 = ₹6 per unit, before costs.',
    pitfall:
        'You may have to pay for losses along the way, even before the '
        'contract ends.',
    checkedOn: '2026-12-16',
    sources: [_terms, _mtm],
  ),
  Guide(
    'mark_to_market',
    'Why did money leave my account before the contract ended?',
    'You\'re still holding your futures contract, but its price is lower than '
    'it was yesterday. Why has money already gone from your account?',
    'The exchange works out your gain or loss every day. This daily reset is '
    'called mark-to-market. Each day\'s settlement price becomes the starting '
    'point for the next day\'s calculation.',
    'Every day\'s settlement price becomes the starting point for the next '
    'day.',
    'leverage_lots',
    number: 62,
    simple: 'Each day, you count only the change since the last price check.',
    deeper:
        'Say you\'re a buyer. If the price falls from ₹100 to ₹97, you lose '
        '₹3 per unit. If it then rises to ₹99, you get ₹2 per unit back. Over '
        'ten units, that adds up to a net loss of ₹10 before fees.',
    steps: [
      'A futures buyer starts at ₹100.',
      'At the end of day one, the contract settles at ₹97.',
      'The next change is counted from ₹97, not from ₹100.',
    ],
    prediction: 'Where does the second day\'s calculation start?',
    activity:
        'Follow ten units. On day one each loses ₹3, for a ₹30 loss. Move the '
        'second settlement above ₹97 and you recover ₹10 for each ₹1 rise. At '
        '₹97 the day adds nothing. Below ₹97 you lose more.',
    example:
        'You bought ten units at ₹100. If the settlement price is ₹97, '
        'you\'ve lost ₹3 × 10 = ₹30. The next day the price rises from ₹97 to '
        '₹99, which adds back ₹2 × 10 = ₹20. Notice that day two starts from '
        '₹97, not from ₹100.',
    formula:
        'Buyer\'s daily result = (new price − prior price) × units. In plain '
        'words: take today\'s price minus the last price, then multiply by '
        'how many units you hold.',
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
    'The fee you pay is called the premium. A call gives you the right to buy '
    'at a fixed price. A put gives you the right to sell at a fixed price. '
    'The word "right" matters: you can choose to use it or not.',
    'A call locks in a price to buy at, and a put locks in a price to sell at.',
    'option_payoff',
    number: 63,
    simple: 'A call lets you buy. A put lets you sell.',
    deeper:
        'Suppose you hold a put with a ₹100 price. If the underlying ends at '
        '₹90 at expiry, the put is worth ₹10. If you paid a ₹4 premium, '
        'you\'re left with ₹6, before other costs. The seller of an option '
        'can lose much more than the premium they collected.',
    steps: [
      'The strike price is ₹100.',
      'The share ends at ₹110.',
      'Before counting the premium, the price paid for the option, the call '
      'pays ₹10 and the put pays ₹0.',
    ],
    prediction: 'How much is left after paying for the call?',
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
        'subtracting the ₹4 you paid, you\'re left with ₹6.',
    pitfall:
        'Unlike a simple booking, an option puts a duty on the seller. If the '
        'buyer uses the right, the seller may owe cash or shares.',
    checkedOn: '2026-12-16',
    sources: [_terms],
  ),
  Guide(
    'option_label',
    'How do I read the line of letters and numbers on an option?',
    'You see a name, a date, a price and two letters all squeezed into one '
    'line. What are they telling you?',
    'The date is when the contract ends, called the expiry. The fixed price '
    'written into the contract is called the strike. To read an option '
    'properly, look at four things together: the underlying, the expiry, the '
    'strike and the type (call or put).',
    'Always read the underlying, expiry, strike and type together.',
    'futures_options',
    number: 64,
    simple: 'Read the name, the end date, the fixed price and the type.',
    deeper:
        'On an option contract, PE means a put. The strike is the contract\'s '
        'price that\'s used to work out its payoff. Check the full details of '
        'the contract, because short labels can leave out the exact date and '
        'the number of units.',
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
        'Take a ticket that says ₹100 CE. CE means it\'s a call, and the '
        'strike is ₹100. If the same ticket said PE instead, it would be a '
        'put.',
    pitfall:
        'The strike is not the same as the premium you pay. And contracts '
        'with different expiry dates can have different prices.',
    checkedOn: '2026-12-16',
    sources: [_terms],
  ),
  Guide(
    'moneyness',
    'How much is my option worth right now, and how much is just extra?',
    'Your call lets you buy at a price that\'s lower than where the share '
    'trades today. What is that right worth?',
    'The value you get purely from that price advantage is called intrinsic '
    'value. In this example, the rest of the premium is time value. To work '
    'it out, compare the strike with the current price first, and only then '
    'think about the premium.',
    'Compare the strike with the current price first, then look at how the '
    'premium compares.',
    'option_payoff',
    number: 65,
    simple: 'If you used the right at today\'s price, what would it be worth?',
    deeper:
        'A call can end up above its strike and still lose money for its '
        'buyer. Always compare the value you receive with the premium you '
        'originally paid. The words "in the money" only describe how the '
        'current price compares with the strike. They don\'t say whether '
        'you\'ve made a profit.',
    steps: [
      'A call option has a strike price of ₹100.',
      'The underlying share is at ₹108.',
      'So the call has ₹8 of intrinsic value, the part of its price that '
      'exists right now because the share is above the strike.',
    ],
    prediction: 'How much of the ₹12 is extra?',
    activity:
        'The gap between the share price and ₹100 accounts for ₹8 of the ₹12. '
        'The other ₹4 is for the time still left.',
    example:
        'The share is at ₹108 and your call has a strike of ₹100. The price '
        'advantage is ₹108 − ₹100 = ₹8, so the intrinsic value is ₹8. If the '
        'premium is ₹12, then the extra ₹12 − ₹8 = ₹4 is time value.',
    pitfall:
        'Even when there\'s a price advantage, it can still be smaller than '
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
    'The share has ended above your call\'s strike. Does that mean you\'ve '
    'earned your fee back?',
    'What the option is worth at expiry is called the payoff. To find out '
    'what the buyer really made, subtract the premium from the payoff (before '
    'other costs). That\'s why your break-even price has to include the '
    'premium you paid.',
    'Your break-even price includes the premium.',
    'time_decay',
    number: 66,
    simple: 'What\'s left after you take away the fee you paid?',
    deeper:
        'A call can be worth something above its strike and still not cover '
        'its premium. The payoff measures only the value the contract '
        'delivers. Your profit also takes into account what you paid for it '
        'and any other costs.',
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
        'the payoff is ₹4. After the ₹6 premium, you\'re at a ₹2 loss. You '
        'only break even when the share reaches ₹106, because ₹106 − ₹100 = '
        '₹6, which exactly covers the premium.',
    formula:
        'Call payoff = greater of ₹0 and (final price − strike)\nBuyer\'s '
        'result = payoff − premium\nIn plain words: the payoff is whatever '
        'the share is above the strike, or zero if it isn\'t above. Then take '
        'away what you paid.',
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
    'The fewer days an option has left, the less time there is for the price '
    'to make a big move. The part of the premium you paid for "time" can '
    'slowly melt away. That\'s called time decay. By expiry, there\'s no time '
    'value left at all.',
    'When expiry arrives, there\'s no time value left.',
    'moneyness',
    number: 67,
    simple: 'Less time means fewer chances for the price to move.',
    deeper:
        'To see what time does by itself, we imagine everything else staying '
        'the same. In a real market, the price of the underlying and the '
        'expected volatility can change too. So an option\'s premium can even '
        'rise while time to expiry shrinks.',
    steps: [
      'The option\'s premium is ₹10.',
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
        'Suppose an option\'s premium of ₹10 includes ₹6 for time. If that '
        'time part shrinks to ₹2, and the other ₹4 stays the same, the price '
        'falls to ₹4 + ₹2 = ₹6.',
    pitfall:
        'The curve in the lab shows one example, where the decay speeds up '
        'near expiry. Other prices and what the market expects can change its '
        'shape.',
  ),
  Guide(
    'implied_volatility',
    'Why might an option get cheaper after big news, even if the share '
    'hasn\'t moved?',
    'You paid more for a call before the company\'s results came out. Now the '
    'results are out and the uncertainty has eased.',
    'Imagine starting from the option\'s price and working backwards. A model '
    'can estimate how big a price movement would explain that price. That '
    'estimate is called implied volatility. It tells you how much movement is '
    'expected, but not in which direction.',
    'Expected movement tells you about size, not direction.',
    'time_decay',
    number: 68,
    simple: 'People may pay more when they expect a bigger move.',
    deeper:
        'Some people read a high number as a sign the price will fall. '
        'That\'s not what it means. It describes how large a swing the model '
        'thinks the price implies. The number also depends on the model, the '
        'expiry and the premium that was used.',
    steps: [
      'Look at the option\'s current price.',
      'Put that price into an option pricing model.',
      'Find the volatility, meaning how big the price swings are expected to '
      'be, that matches that price.',
    ],
    prediction: 'Can the option price fall while the share stays still?',
    activity:
        'The option\'s price dropped by ₹3, even though the share didn\'t '
        'move. Buyers may now expect smaller price swings.',
    example:
        'The share stays at ₹100, but the option premium drops from ₹8 to ₹5. '
        'That ₹3 drop could be because people now expect less movement.',
    pitfall:
        'Time passing and other things also move option prices. A change in '
        'premium alone can\'t tell you the reason.',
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
    'A contract covers a fixed number of units, called a lot. The money or '
    'other assets you set aside to back your position is called margin. Every '
    'unit in the lot feels the price change.',
    'Every unit in the lot feels each price change, so small moves add up.',
    'contract_settlement',
    number: 69,
    simple: 'A ₹1 change counts once for every unit in the lot.',
    deeper:
        'Margin is a kind of security deposit. Losses on some contracts can '
        'be bigger than the margin. If the lot size changes, the amount '
        'you\'re exposed to for each contract changes too, so always check '
        'the current contract details before making sense of a quoted figure.',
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
        'Say the price is ₹100 and the lot has 50 units. That\'s 50 × ₹100 = '
        '₹5,000 of exposure. Even if you\'ve only put in ₹1,000 as margin, a '
        '₹1 move changes your result by ₹1 × 50 = ₹50.',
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
    simple: 'You might have to pay for all the shares.',
    deeper:
        'A small premium or margin deposit can hide a much bigger delivery '
        'duty. The contract\'s settlement method, its deadlines, the funds '
        'you need and the delivery rules all matter. This example leaves out '
        'fees and any extra requirements from the exchange or your broker.',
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
        'Taking delivery of 20 units at ₹100 each needs 20 × ₹100 = ₹2,000. '
        'In cash settlement, a price difference of ₹5 per unit would be 20 × '
        '₹5 = ₹100.',
    pitfall:
        'A small premium can sit next to a large payment or delivery duty. '
        'Check the contract and your broker\'s deadlines.',
    checkedOn: '2026-12-16',
    sources: [_terms, _mtm],
  ),
  Guide(
    'sebi_derivatives',
    'How many people lost money in SEBI\'s study of equity derivatives '
    'traders?',
    'You see a screenshot of someone\'s winning trades. But how common were '
    'losses across the whole group?',
    'In August 2026, SEBI looked at people who traded equity derivatives. '
    'After costs, 90.9% of those who traded in FY25 lost money. In FY26, that '
    'figure was 87.7%. When you see a loss figure like this, check which '
    'period it covers and whether costs are included.',
    'Always check the period and the costs behind a loss figure.',
    'sebi_behaviour',
    number: 71,
    simple: 'Most people in this study lost money after costs.',
    deeper:
        'SEBI\'s profitability study, dated 20 August 2026, measures results '
        'after transaction costs. The gap between the two yearly loss shares '
        'is 3.2 percentage points (90.9% − 87.7%).',
    steps: [
      'This comes from SEBI\'s profitability study, dated 20 August 2026.',
      'The figures are for FY26, after costs.',
      '87.7% of the group made a loss.',
    ],
    prediction: 'Does a gain before costs always count as a net gain?',
    activity:
        'Picture 100 people for each year. In FY25 about 91 of the 100 lost '
        'money after costs. In FY26 about 88 did. Each dot represents one in '
        'a hundred, so the counts are rounded. The exact percentages are '
        '90.9% and 87.7% on the same 0–100% scale.',
    example:
        'Suppose you make ₹100 of trading gains but pay ₹120 in costs. You '
        'end up with a ₹20 net loss. This shows how costs are counted.',
    pitfall:
        'The study covers particular traders and particular years. It can\'t '
        'tell you your personal odds.',
    checkedOn: '2026-12-16',
    sources: [_sebiProfitability],
  ),
  Guide(
    'sebi_behaviour',
    'Who actually kept making money across five years?',
    'You come across a five-year statistic. But who exactly was still in the '
    'group for all five years?',
    'SEBI\'s August 2026 study followed people who traded equity derivatives '
    'in every year from FY22 to FY26. Among those people, 65.6% lost money in '
    'all five years, and only 0.5% made money in all five. Making a profit '
    'overall is a different thing from making a profit every single year.',
    'A profit overall is different from a profit in every year.',
    'survivorship',
    number: 72,
    simple:
        'Making money over five years doesn\'t mean you made money in each '
        'year.',
    deeper:
        'Table 16 in SEBI\'s behaviour study (dated 20 August 2026) looks at '
        'traders who were present in all five years. The rest of the traders '
        'had a mix of outcomes, so the two percentages don\'t have to add up '
        'to 100%.',
    steps: [
      'This comes from SEBI\'s trading behaviour study, dated 20 August 2026.',
      'It looks at people who were active in every year from FY22 to FY26.',
      '65.6% of this group lost money in every one of those years.',
    ],
    prediction: 'Does a positive total mean every year was profitable?',
    activity:
        'Out of every 1,000 with the same proportions, 656 would have lost '
        'money every year and 5 would have earned a profit every year. The '
        'remaining 339 would fit neither description. We’ve used 1,000 people '
        'to make the percentages easier to picture. The actual group was '
        'larger.',
    example:
        'Imagine a ₹100 gain in year one and a ₹10 loss in year two. You\'d '
        'have ₹90 left over in total, but you didn\'t make a gain in every '
        'year.',
    pitfall:
        'This group leaves out people who stopped trading or skipped a year.',
    checkedOn: '2026-12-16',
    sources: [_sebiBehaviour],
  ),
  Guide(
    'scams',
    'What\'s wrong with this "money-making" message?',
    'A stranger messages you, promising daily gains if you pay within minutes.',
    'Two big warning signs are a promise of guaranteed returns from the '
    'market and pressure to hurry. Before you trust the sender, take a close '
    'look at the message, then check the offer through an independent, '
    'official source.',
    'Pause, and check any offer through an independent, official source.',
    'impersonation',
    number: 73,
    simple: 'A stranger can\'t promise you a sure profit.',
    deeper:
        'A screenshot can\'t prove that the figures are accurate, who the '
        'person is, or that they have a real track record. Check the person '
        'through a source you find yourself. Be especially careful with any '
        'claim of guaranteed returns, because market risk is always there.',
    steps: [
      'You\'re promised fixed profits.',
      'You\'re pressured to act quickly.',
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
        'A group promises ₹500 every day for a ₹2,000 deposit. ₹500 out of '
        '₹2,000 is 25% of your deposit every single day, with no risk. Nobody '
        'can guarantee that.',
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
    'Use SEBI\'s register to check that the legal name, the current status '
    'and the type of service all match. Compare the contact details too. Then '
    'contact the firm through a channel you found on your own, not the one '
    'the sender gave you.',
    'Reach the firm through a contact you found independently.',
    'match_roles',
    number: 74,
    simple: 'A real number can still show up in a fake message.',
    deeper:
        'If you open a directory using a link the sender gave you, it could '
        'lead right back to the sender. Open the official source yourself. A '
        'registration tells you which regulated role a firm has, but the '
        'contact details must match as well.',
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
        'A sender asks for ₹2,000, using a registered firm\'s name. The firm '
        'listed in the register says it never asked for any fee. If you\'d '
        'paid, you could have lost ₹2,000.',
    pitfall:
        'A copied number can belong to someone else. And being registered '
        'doesn\'t guarantee any returns. SEBI registration (together with any '
        'exchange enlistment and NISM certification) does not guarantee how '
        'well a research analyst performs, and it gives no assurance of '
        'returns. It also doesn\'t mean SEBI has approved or endorsed the '
        'analyst\'s recommendations.',
    checkedOn: '2026-12-16',
    sources: [_analystRegister, _sebiRegistration, _scamCheck],
  ),
  Guide(
    'impersonation',
    'Can a message with a real name and logo still be fake?',
    'Someone uses a familiar logo and asks you to pay through a new link.',
    'A scammer can copy real contact details. A message made to trick you '
    'into giving up money or private information is called phishing. Always '
    'find the provider\'s official contact details on your own.',
    'Find the provider\'s official contact yourself, rather than using the '
    'one in the message.',
    'verify_registration',
    number: 75,
    simple: 'Anyone can copy a logo.',
    deeper:
        'If you follow a link in a suspicious message, you can end up on '
        'another page controlled by the sender. Use an independent official '
        'directory or a contact you already know, especially when the message '
        'asks for a payment or an approval.',
    steps: [
      'A message arrives with a logo you recognise.',
      'Look up the official contact details separately.',
      'Check the request through that official contact.',
    ],
    prediction: 'Would a familiar logo prove who sent the request?',
    activity:
        'The provider confirms that nothing is due. Anyone can copy a logo. '
        'Use contact details that you\'ve found on your own, not the ones in '
        'the message.',
    example:
        'A message asks for ₹500 to "renew a service". When you check the '
        'provider\'s published contact, it confirms that no payment is due. '
        'Paying would have cost you ₹500 for nothing.',
    pitfall:
        'A link in the message can lead to another page run by the same '
        'sender.',
    checkedOn: '2026-12-16',
    sources: [_sebiRegistration, _awareness],
  ),
  Guide(
    'performance_claims',
    'What\'s missing from a screenshot full of winning trades?',
    'You see three winning trades and not a single loss.',
    'A list of winners can leave out losing trades or fees. So ask which '
    'dates and which results went into it.',
    'Look for the whole period, the losses and the costs.',
    'survivorship',
    number: 76,
    simple: 'A list of wins can hide bigger losses.',
    deeper:
        'An impressive winning percentage can hide how large the losses were. '
        'Look for a complete set of results, an explanation of the fees, and '
        'the same start and end dates for everything. A screenshot alone '
        'can\'t prove a track record.',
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
        'Three gains of ₹20 add up to ₹60. But if one missing loss of ₹80 is '
        'added, the total becomes ₹60 − ₹80 = a ₹20 loss, before costs.',
    pitfall:
        'Even a full record of past results can\'t guarantee future gains.',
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
    'Where can I take a complaint that hasn\'t been solved?',
    'A charge has appeared twice on your statement. You\'ve already asked the '
    'provider for help, but nothing has changed.',
    'Keep your records and the provider\'s reply. Eligible securities '
    'complaints can go to SEBI\'s SCORES portal, where you can track them.',
    'Keep the dates, messages and reference number together in one place.',
    'verify_registration',
    number: 77,
    simple: 'Keep a copy of the bill, your complaint and the reply.',
    deeper:
        'First, give the service provider a chance to respond, and keep the '
        'records. SCORES handles eligible complaints. SmartODR supports '
        'dispute resolution through its own published process. Check the '
        'current eligibility and steps on the official sites.',
    steps: [
      'Keep your documents and dates.',
      'Raise the issue with the provider.',
      'If it\'s still not resolved, check whether you\'re eligible to use '
      'SCORES, SEBI\'s complaint portal.',
    ],
    prediction: 'What amount can you point to in the records?',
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
        'Two debits of ₹250 appear for a single ₹250 service. Your statement '
        'and receipt show the extra ₹250 you\'re asking about.',
    pitfall:
        'The SmartODR dispute process has its own eligibility rules and fees. '
        'Check the current steps before you start.',
    sources: [_scores, _smartOdr],
  ),
  Guide(
    'account_safety',
    'What would I actually be approving when I enter this code?',
    'Someone offers you a refund and asks you to enter your UPI PIN.',
    'Read what your own payment screen says is happening. A caller can say '
    '"refund" while the screen is really asking you to approve a payment. '
    'Trust what the official screen says over what a caller tells you.',
    'Trust the action on the official screen over a caller\'s description.',
    'impersonation',
    number: 78,
    simple: 'Read the screen to see who pays whom.',
    deeper:
        'A caller may describe a refund while the official screen asks for a '
        'payment. A TPIN can also approve an action involving your '
        'securities. Keep all your codes private, and check what is actually '
        'being requested in the official service.',
    steps: [
      'An approval request arrives that you weren\'t expecting.',
      'Read the amount and who would receive it.',
      'If you don\'t recognise the request, decline it and contact the '
      'provider.',
    ],
    prediction: 'Which way would the money move?',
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
        'The caller promises ₹500 back. But your screen says "Pay ₹500". If '
        'you approve it, ₹500 would go out of your account.',
    pitfall:
        'Keep your OTPs, depository TPINs and UPI PINs private. You never '
        'need a UPI PIN to receive money.',
    sources: [_awareness, _payments, _dematApproval],
  ),
];
