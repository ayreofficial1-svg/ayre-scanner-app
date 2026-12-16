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
    'Start with a share, then follow an order from a quote to settlement.',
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
    'See how a change in price, timing or costs affects the same amount of money.',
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
    'Read a recommendation, follow its updates and understand a Weekly Report.',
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
    'Follow a fictional business from its first sale to the ratios in a research report.',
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
    'Explore how emotion, memory and incomplete evidence shape financial decisions.',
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
    'Unpack a contract, explore the buyer’s payoff and see what happens at expiry.',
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
    'Recognise misleading claims, check who you are dealing with and know where to raise a concern.',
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
    'Further reading from the research desk.',
    [],
    [],
  ),
];

const _sebiRegistration = LessonReference(
  'Check registration with SEBI',
  'https://www.sebi.gov.in/sebiweb/other/OtherAction.do?doRecognised=yes',
);
const _sebiProfitability = LessonReference(
  'SEBI profitability study',
  'https://www.sebi.gov.in/sebi_data/attachdocs/aug-2026/1787233506209.pdf',
  asOf: '2026-08-20',
);
const _sebiBehaviour = LessonReference(
  'SEBI trading behaviour study',
  'https://www.sebi.gov.in/sebi_data/attachdocs/aug-2026/1787233601328.pdf',
  asOf: '2026-08-20',
);

const _awareness = LessonReference(
  'SEBI investor awareness',
  'https://investor.sebi.gov.in/awareness-messages.html',
);
const _securities = LessonReference(
  'SEBI guide to the securities market',
  'https://investor.sebi.gov.in/pdf/reference-material/languages/english/SM%20Booklet_English_SEBI%20-%20Final_8ap%202022_low.pdf',
);
const _orders = LessonReference(
  'NSE trading and order matching',
  'https://www.nseindia.com/static/trade/continuous-markets-FAQs',
);

const _settlement = LessonReference(
  'NSE Clearing settlement calendar rules',
  'https://www.nseclearing.in/introduction',
);
const _sameDay = LessonReference(
  'NSE Clearing optional T+0 settlement',
  'https://www.nseclearing.in/t0-settlement-cycle',
);
const _terms = LessonReference(
  'NSE individual stock contracts and lot sizes',
  'https://www.nseindia.com/static/products-services/equity-derivatives-individual-securities',
);
const _margin = LessonReference(
  'NSE Clearing margin rules',
  'https://www.nseclearing.in/risk-management/equity-derivatives/margins',
);
const _mtm = LessonReference(
  'NSE Clearing daily settlement',
  'https://www.nseclearing.in/clearing-settlement/equity-derivatives/settlement-mechanism',
);
const _scamCheck = LessonReference(
  'SEBI scam checklist',
  'https://investor.sebi.gov.in/spot-any-scam.html',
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
    this.prediction,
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
  final String? prediction;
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
    'What do I own when I buy a share?',
    'You buy two shares in a bakery. How much of the bakery is yours?',
    'A share gives you a small piece of a company. Your slice depends on how many pieces there are in all.',
    'Your share count only makes sense next to the total.',
    'corporate_actions',
    simple: 'Two pieces out of 100 give you twice as much as two out of 200.',
    deeper:
        'A split divides existing shares among the same owners. An issue to someone else can reduce your percentage because you keep the same number while the total rises.',
    example:
        'Two ₹50 shares cost ₹100. With 100 equal shares in total, you own 2%. If the bakery issues another 100 and you keep two, you own 1%.',
    pitfall:
        'Owning part of the bakery gives you no right to take bread from its shelves.',
    prediction: 'What happens to your slice if the bakery issues more shares?',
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
    'You want a share at ₹99. The cheapest seller wants more.',
    'What buyers want is demand. What sellers offer is supply. A stock exchange matches their orders when the prices meet.',
    'The last traded price changes when a buyer and seller agree on a new price.',
    'order_types',
    simple: 'The price changes when a buyer and seller agree on a new amount.',
    deeper:
        'The most recent match may already be out of date. A quote can disappear before the next order arrives. Even if the last price is ₹100, there may be nobody willing to trade at ₹100 now.',
    example:
        'At ₹99 against ₹101 there’s no trade. If you accept ₹101 and the seller is still there, the next trade is at ₹101.',
    pitfall:
        'The last trade can stay on screen long after the seller has gone.',
    prediction: 'If the seller asks for more, has the last trade changed?',
    sources: [_securities],
  ),
  Guide(
    'demat',
    'Where do my shares go after I buy them?',
    'Your broker says “order placed”, but your holdings are empty.',
    'You send an order through a trading account. A seller has to agree to the trade. Once the shares arrive, your demat account holds them for you.',
    'Your trading account sends the order and your demat account holds the shares.',
    'trading_day',
    simple: 'One account sends the request. The other holds what you bought.',
    deeper:
        'An order acknowledgement can appear even when the trade is still waiting for a match. Compare the execution confirmation with the later statement of holdings. Settlement holidays can change the date on which you see the shares.',
    example:
        'You order three shares at ₹50. Only two trade, so ₹100 buys two shares before fees and two reach your account after settlement.',
    pitfall:
        'An order receipt tells you the broker got the request. Look for the trade confirmation to see what actually matched.',
    prediction: 'If only two shares trade, how many arrive?',
    checkedOn: '2026-12-16',
    sources: [_securities, _settlement],
  ),
  Guide(
    'liquidity',
    'Why do I see two prices for one share?',
    'You want 30 shares. Only ten shares are available at the best price.',
    'Buyers name what they’ll pay and sellers name what they want. The highest offer to buy is the best bid. The lowest offer to sell is the best ask.',
    'Liquidity is how easily you can trade the size you want near the quoted price.',
    'order_types',
    simple: 'The price on screen may cover only a few shares.',
    deeper:
        'A narrow spread tells you about the nearest bid and ask. It tells you little about the prices available for a large order. Adding up the quantity at each price gives a clearer picture.',
    example:
        'You buy 10 at ₹100 and 20 at ₹102. The total is ₹3,040, so you pay about ₹101.33 per share.',
    pitfall:
        'Even a small gap between bid and ask can hide a shortage of shares at those prices.',
    prediction: 'Can you buy all 30 at the first price?',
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
    'trading_day',
    'When do the shares actually arrive?',
    'You buy on Friday. Does the transfer happen on Saturday?',
    'You agree on the price when you trade. The later handover of money and shares is called settlement.',
    'T is trade day and +1 means the next settlement business day.',
    'demat',
    simple: 'You agree on the sale first. Money and shares change hands later.',
    deeper:
        'Pre-open helps find an opening price. During trading, circuit breakers can pause the market. Settlement follows the trade on the cycle that applies to it.',
    example:
        'Five shares at ₹80 cost ₹400 before fees. On a regular T+1 cycle a Friday trade settles on Monday if it’s the next settlement day.',
    pitfall:
        'Holidays can push that date back. Eligible trades may use an optional same-day cycle called T+0.',
    checkedOn: '2026-12-16',
    sources: [_settlement, _sameDay],
  ),
  Guide(
    'order_types',
    'Why did my order wait?',
    'Imagine shopping for vegetables. You can accept the seller’s price or say “₹40 a kilo at most”.',
    'You can take the best prices available now with a market order. Or you can set a ceiling with a buy limit order. If no seller agrees, you wait.',
    'A fill is the part of an order that actually trades.',
    'liquidity',
    simple: 'You can ask for the best price now or name the most you’ll pay.',
    deeper:
        'A stop-limit sends a limit order once triggered. A stop-market seeks the available price instead. A broker’s GTT can send an order when a condition is met. Available order types vary.',
    example:
        'A seller wants ₹42. A market order for one share could pay ₹42, while your ₹40 limit waits for a cheaper offer.',
    pitfall:
        'Unlike a single stall, the order book can change while you send an order. You may get only part of what you asked for.',
    sources: [_orders],
  ),
  Guide(
    'volume',
    'Does a busy day mean big price swings?',
    'You see more shares trade today, yet the price barely moves.',
    'Volume counts the shares traded. Volatility tells you how much prices tend to move.',
    'Activity and the size of a price move can go in different directions.',
    'candlesticks',
    simple: 'A thousand shares can trade at exactly the same price.',
    deeper:
        'One wide price range gives a clue about that day. Measuring volatility over time means looking at a series of changes. A busy session tells you little about what comes next.',
    example:
        'On Monday 800 shares trade between ₹99 and ₹101. On Tuesday only 200 trade, but prices range from ₹94 to ₹106.',
    pitfall:
        'One wide range alone tells you little about how prices usually move.',
    prediction: 'Which day has the wider range?',
    pair: (
      first: 'Monday volume',
      a: 800,
      second: 'Tuesday volume',
      b: 200,
      unit: ' shares',
    ),
  ),
  Guide(
    'candlesticks',
    'What can one candle tell me?',
    'You can see a day of trading in one shape. Where did the price start and finish?',
    'The thick body joins the opening and closing prices. The thin lines, called wicks, reach the high and low.',
    'Read the body for the start and finish, then the wicks for the full range.',
    'price_path',
    simple: 'The thick part shows where trading started and ended.',
    deeper:
        'A long wick tells you a price was reached. It cannot tell you how long the market stayed there or which extreme came first. The body connects only the opening and closing prices.',
    example:
        'A share opens at ₹100 and closes at ₹106. Wicks out to ₹110 and ₹96 show a ₹14 range.',
    pitfall:
        'A candle leaves out the order of the trades. Either extreme could have come first.',
  ),
  Guide(
    'support_trend',
    'Why do two people draw different lines?',
    'You see a price bounce twice in the same area. Will it happen again?',
    'You might mark the area where falls have paused as support. Someone else may draw their line at a different bounce. An area where rises stalled is resistance.',
    'A line describes what happened and prices can cross it.',
    'news_gaps',
    simple: 'A line on an old chart can’t tell you where a fall will end.',
    deeper:
        'An area can be more meaningful than a single exact tick. Prices can move through a support area. The pattern also depends on the time window chosen for the chart.',
    example:
        'You see bounces at ₹99 and ₹101. A line at ₹100 sketches that area, even if the next price falls to ₹96.',
    pitfall:
        'The direction you see, called a trend, can change when you zoom out.',
  ),
  Guide(
    'news_gaps',
    'How can a price jump overnight?',
    'You saw ₹100 at the close. There were no trades overnight.',
    'News can change what people will pay before the market opens. A jump between trades is a gap.',
    'A price can skip levels when new orders meet.',
    'gap_stop',
    simple: 'If nobody trades in between, the price can jump in one step.',
    deeper:
        'A headline often leaves out the assumptions in the original filing. An opening price reflects many participants, so a single announcement may explain only part of the move.',
    example:
        'A bakery reports higher costs after the close at ₹100. The first morning trade at ₹94 leaves a ₹6 gap.',
    pitfall:
        'A headline alone cannot tell you why every buyer changed their price.',
    prediction: 'Did a trade have to happen at ₹97?',
  ),
  Guide(
    'corporate_actions',
    'Did a share split cost me half my money?',
    'Your share price halves and your share count doubles.',
    'Cut the same pizza into twice as many slices. A share split works the same way. Each share becomes several smaller ones.',
    'Compare the value of all your shares across a split.',
    'shares',
    simple: 'Twice as many slices can still make just one pizza.',
    deeper:
        'For a two-for-one split the adjusted price halves because there are twice as many units. Comparing a raw pre-split price with an adjusted price can look like a loss.',
    example:
        'One ₹200 share splits into two. At an adjusted ₹100 each, your two shares still total ₹200.',
    pitfall:
        'Unlike pizza slices, shares keep trading. The actual price can move after the split.',
    prediction: 'What changes if the number of slices doubles?',
  ),
  Guide(
    'bonus_issue',
    'Do bonus shares make me richer?',
    'Your company gives you another share for each one you own.',
    'A company may give you extra shares in a bonus issue. Each eligible owner gets the same number of new shares for each share held.',
    'More units alone do not create more value.',
    'corporate_actions',
    simple: 'Everyone gets extra shares in the same proportion.',
    deeper:
        'For a one-for-two bonus, two shares become three. A ₹120 holding spread over three shares has a theoretical value of ₹40 per share.',
    example:
        'You have two ₹60 shares. A one-for-one bonus gives you four shares at a theoretical ₹30 each, still ₹120 in total.',
    pitfall:
        'A bonus adds shares, while a split divides existing ones. Neither guarantees the next market price.',
    prediction: 'What happens to the value of your whole holding?',
  ),
  Guide(
    'dividend',
    'Where does a dividend come from?',
    'Money arrives in your account even though you kept your shares.',
    'A company can share cash with eligible owners. That payment is a cash dividend.',
    'Count both the cash and the change in share value.',
    'bonus_issue',
    simple: 'The company sends some of its cash to owners.',
    deeper:
        'Eligibility depends on the company’s record date and the settlement schedule. A past payment gives no assurance of another one.',
    example:
        'You hold ten shares and the company pays ₹3 each. You receive ₹30 before any tax.',
    pitfall:
        'The company has less cash after the payment and the share price can adjust too.',
    prediction: 'How much cash comes from ten shares?',
  ),
  Guide(
    'indices',
    'Why did my share fall while the index rose?',
    'Your company fell today, but a whole basket of shares went up.',
    'An index tracks a basket using rules. Each company’s weight decides how much its move counts.',
    'A bigger weight gives the same percentage move more influence.',
    'diversification',
    simple: 'When one company counts for more, it can pull the whole group up.',
    deeper:
        'A weighted index adds each return after multiplying it by its share of the basket. A price index can differ from a total return index that includes dividends.',
    example:
        'In a ₹100 basket the ₹80 portion rises 10% and the ₹20 portion falls 10%. The ₹8 gain outweighs the ₹2 loss.',
    pitfall:
        'Unlike your own shopping basket, an index follows set rules about which companies belong and when weights change.',
    prediction: 'Which side moves the basket more?',
  ),
  Guide(
    'market_cap',
    'Is the higher-priced share a bigger company?',
    'You’re comparing a ₹20 share with a ₹50 share.',
    'Imagine adding up the price of every share in the company. The total is its market cap, short for market capitalisation.',
    'Multiply price by the number of shares outstanding.',
    'indices',
    simple: 'Count all the shares and multiply by the price of one.',
    deeper:
        'Some indices count only shares available for public trading. This free-float value can be much smaller than the full market cap.',
    example:
        'A company with 100 shares at ₹20 is worth ₹2,000 on the market. Another with 20 shares at ₹50 is worth ₹1,000.',
    pitfall:
        'This measures the market value of equity. What the company owes also matters when valuing the whole business.',
    prediction: 'Which company has the bigger market cap?',
    formula: 'Market cap = price × shares outstanding',
  ),
  Guide(
    'sectors',
    'Why can several companies react to one event?',
    'Two airlines report higher fuel bills on the same day.',
    'A sector groups businesses that do similar work. They can share a cost or depend on the same customers.',
    'A shared cost can affect several companies in different amounts.',
    'correlation',
    simple: 'Businesses that do similar work can face the same problem.',
    deeper:
        'Two airlines may set prices in advance for different amounts of fuel. Their costs can react to the same change at different times.',
    example:
        'A ₹2 rise per litre adds ₹200 to one airline’s bill for 100 litres. Another using 50 litres pays ₹100 more.',
    pitfall:
        'Different contracts or ticket prices can soften the impact for one company.',
    prediction: 'Do the airlines pay the same extra amount?',
  ),
  Guide(
    'holding_styles',
    'How long does a trade last?',
    'You buy in the morning. What changes if you still own the shares tonight?',
    'An intraday trade opens and closes in one session. A delivery purchase lets you hold shares beyond the session.',
    'Holding overnight adds the risk of a gap.',
    'trading_day',
    simple:
        'Keeping a share overnight means living with tomorrow’s opening price.',
    deeper:
        'Delivery concerns ownership and settlement. Holding overnight also exposes a position to changes before the next opening. The name of a holding style alone says little about its risk.',
    example:
        'A ₹100 share ends at ₹103 and opens next day at ₹96. Selling at the close gives ₹3 before costs, while holding shows a ₹4 loss at the open.',
    pitfall: 'A closing price can change before the next chance to trade.',
    prediction: 'Who sees the next morning’s change?',
  ),
  Guide(
    'long_short',
    'Why can the same rise help one person and hurt another?',
    'You own a book. Your friend owes someone a copy. Now it costs more.',
    'When you own a share you are long. Selling a share you don’t own at the time of sale is going short.',
    'A price rise helps the long side and hurts the short side.',
    'holding_styles',
    simple: 'A higher price helps if you own a share and hurts if you owe one.',
    deeper:
        'A borrowed unit must be returned under the agreement. The price can rise far beyond the original sale price, so an uncovered short position can lose more than the proceeds. Costs and market rules also matter.',
    example:
        'You buy at ₹100 and the share rises to ₹110. You are ahead ₹10, while buying back a short sale from ₹100 costs ₹10 extra before fees.',
    pitfall:
        'Unlike borrowing a book, a short sale has market rules and delivery duties. The cost of buying back can rise far above the sale price.',
    prediction: 'Who pays more when the price rises?',
    sources: [
      LessonReference(
        'SEBI framework for short selling',
        'https://www.sebi.gov.in/legal/circulars/jan-2024/framework-for-short-selling_80448.html',
      ),
    ],
  ),
  Guide(
    'index_investing',
    'What does a regular fund payment buy?',
    'You invest the same amount twice and get more units the second time.',
    'An index fund tries to follow an index. A regular way to put money into a fund is a systematic investment plan, or SIP.',
    'The fund sets what you own and the SIP sets when you pay in.',
    'indices',
    simple: 'A fixed amount buys more units when each one costs less.',
    deeper:
        'A regular contribution schedule cannot prevent losses. A fund can also differ from its index because of expenses and tracking differences. Active trading adds its own timing, selection and trading costs.',
    example:
        '₹500 buys 20 units at ₹25 each. Another ₹500 buys 25 at ₹20 each.',
    pitfall:
        'Costs can leave the fund behind its index and a regular schedule cannot prevent a loss.',
    prediction: 'When the price falls, do you get more units or fewer?',
    pair: (
      first: 'First instalment',
      a: 20,
      second: 'Later instalment',
      b: 25,
      unit: ' units',
    ),
    sources: [
      LessonReference(
        'SEBI on index mutual funds',
        'https://investor.sebi.gov.in/index_mutual_fund.html',
      ),
      LessonReference(
        'SEBI financial education booklet',
        'https://investor.sebi.gov.in/pdf/downloadable-documents/Financial%20Education%20Booklet%20-%20English.pdf#page=31',
      ),
    ],
  ),
  Guide(
    'levels',
    'When would I get in and get out?',
    'You buy at ₹100. Where would you get out if the price fell or rose?',
    'You get in at your entry price. Your stop is where you plan to get out to limit a loss. Your planned exit price is where you hope to sell for a gain.',
    'The risk-to-reward ratio compares your planned loss with your possible gain.',
    'gap_stop',
    simple:
        'Set out what you pay, where you would cut a loss and where you hope to sell.',
    deeper:
        'The planned exit price is also called a target. If your possible gain is twice your planned loss, you can write the risk-to-reward ratio as 1 to 2.',
    example:
        'You get in at ₹100. A ₹90 stop puts ₹10 per share at risk. A ₹120 exit price would give you ₹20, twice the planned loss.',
    pitfall:
        'A stop is a plan. A price jump can take you past it, as the next example shows.',
    formula: 'Risk = ₹100 − ₹90 = ₹10\nReward = ₹120 − ₹100 = ₹20',
  ),
  Guide(
    'gap_stop',
    'Why did my stop sell lower than I set?',
    'You set a stop at ₹90. The next trade is at ₹84.',
    'Reaching the stop can trigger an order. The price you actually get depends on who is willing to trade.',
    'A trigger starts the order and a fill sets the actual price.',
    'order_types',
    simple: 'You can only sell at a price a buyer will pay.',
    deeper:
        'A market order may match several buyers at different prices. The average fill depends on how many shares each buyer takes.',
    example:
        'You buy at ₹100 and plan for a ₹10 loss. A market order that fills at ₹84 loses ₹16 per share before fees.',
    pitfall:
        'A stop with a price limit may stay unfilled if the market jumps past that limit.',
  ),
  Guide(
    'potential_return',
    'What does potential return measure?',
    'You see a percentage next to a recommendation. Is it a chance of success?',
    'Start with your entry price. Work out how far the price would have to rise to reach your planned exit price. That rise as a percentage of your entry price is the potential return.',
    'The percentage tells you how far the price would have to move.',
    'levels',
    simple: 'The number measures the size of a possible gain.',
    deeper:
        'The entry price is the base. If you divide by the exit price you measure the move back from the finish instead.',
    example:
        'From ₹100 to ₹120 the gap is ₹20. Dividing ₹20 by ₹100 gives 20%.',
    pitfall:
        'The calculation assumes both prices are available and leaves out costs.',
    prediction: 'Does a larger percentage make the move more likely?',
    formula: '(Exit price − entry price) ÷ entry price × 100',
  ),
  Guide(
    'price_path',
    'What if both the stop and exit price appear on one day?',
    'The price touched both levels while you were away.',
    'Follow the prices in order. If you got out at your stop, a later rise to your planned exit price can no longer change your result.',
    'The order of events matters as much as the prices.',
    'candlesticks',
    simple: 'After you sell, a later rise no longer changes your result.',
    deeper:
        'Two days can have the same high, low, opening and closing prices. You need time-stamped trades or a stated rule to resolve the order of touches.',
    example:
        'From ₹100 the price trades at ₹90, then ₹120. If you got out at ₹90, the later rise cannot undo the ₹10 loss.',
    pitfall: 'A day’s high and low alone cannot tell you which came first.',
  ),
  Guide(
    'recommendation_card',
    'How do I read a recommendation card?',
    'You open Investee and see three prices next to a company.',
    'The card shows the research team’s entry price, stop and planned exit price. The note below explains the reasoning.',
    'Read the prices alongside the reason and the date.',
    'rationale',
    simple:
        'The three prices describe a plan. Nothing has been bought for you.',
    deeper:
        'It is easy to focus on a large percentage and skip the rationale. Check the evidence and when the analyst published the recommendation. A newer update can change the context of the original card.',
    example:
        'At a ₹100 entry price, a ₹90 stop is ₹10 lower. A ₹120 exit price is ₹20 higher.',
    pitfall: 'Opening a recommendation places no order in your account.',
  ),
  Guide(
    'rationale',
    'What makes a recommendation worth examining?',
    'A report says a bakery could sell more bread. What backs that up?',
    'The reason behind a recommendation is its rationale. Separate what has happened from what still needs to happen.',
    'Look for the fact, the assumption and what would change the conclusion.',
    'research_limits',
    simple: 'What must happen for the forecast to work?',
    deeper:
        'Restating the claim in confident language adds no evidence. A specific claim is easier to check. Look for information that points the other way and for changes since the statement was published.',
    example:
        'Two cafés sign up for ₹500 of bread each month. That could add ₹1,000 in sales if both start ordering.',
    pitfall:
        'A signed agreement alone does not say when the orders will start.',
    prediction: 'What happens to this month’s extra sales if both cafés delay?',
  ),
  Guide(
    'research_limits',
    'Can careful research still miss the mark?',
    'You read a careful forecast. Then the company loses a customer.',
    'Research uses the evidence available on a date. The result depends on what happens after that date.',
    'Check what the forecast depends on and when it was written.',
    'rationale',
    simple: 'New facts can change the answer.',
    deeper:
        'An analyst can explain a company without knowing a particular reader’s finances. Treat the assumptions, evidence, publication date and later updates as parts of the same record.',
    example:
        'A report expects ₹1,000 in sales. Losing a ₹200 order leaves ₹800 if everything else stays the same.',
    pitfall:
        'Even a sound calculation can use an assumption that later changes.',
    prediction: 'How much of the forecast survives the cancellation?',
  ),
  Guide(
    'disclosures',
    'Who wrote the report and what interests do they have?',
    'A research firm covers a bakery that also pays it for services.',
    'The author may have a reason to favour the bakery. A note that tells you about links like this is called a disclosure.',
    'Check the author, the date and any ties alongside the evidence.',
    'verify_registration',
    simple: 'Who wrote it, and who pays them?',
    deeper:
        'A registration number alone cannot tell you whether an assumption is sound. Look for the source of each estimate, the period it covers and any relationships described. Keep later corrections alongside the original report.',
    example:
        'The bakery pays the firm ₹5,000 for a separate service. That relationship matters when you read its sales forecast.',
    pitfall:
        'A disclosed link alone cannot prove whether the forecast is sound.',
    prediction: 'Can the payment tell you whether the forecast is right?',
    sources: [
      LessonReference(
        'SEBI Research Analysts Regulations',
        'https://www.sebi.gov.in/legal/regulations/nov-2025/securities-and-exchange-board-of-india-research-analysts-regulations-2014-last-amended-on-november-25-2025-_98248.html',
      ),
    ],
  ),
  Guide(
    'exit_updates',
    'What does an exit update change?',
    'The company delays a project and Investee closes its recommendation.',
    'An exit update records when the research team ends a recommendation. Your broker tracks your own orders separately.',
    'A closed recommendation leaves your own holdings unchanged.',
    'weekly_report_card',
    simple: 'The report can close while you still own the share.',
    deeper:
        'A notice can arrive while the original card is still familiar. Compare dates and the symbol. Your broker’s records are the place to confirm whether any personal orders were actually filled.',
    example:
        'The report records an exit price of ₹110 after a ₹100 entry price. You still hold the share when it falls to ₹98.',
    pitfall: 'A notification can arrive after the price has moved.',
    prediction: 'Does the update sell your shares?',
  ),
  Guide(
    'weekly_report_card',
    'How do I read a Weekly Report?',
    'A weekly result shows that a price was reached. What does that mean for you?',
    'The Weekly Report follows published recommendations under its stated rules. Each row shows the recorded outcome for one recommendation.',
    'Read the dates, prices and quantity behind each result.',
    'personal_results',
    simple: 'The report uses the prices in its own record.',
    deeper:
        'A useful report includes losses alongside gains. The same rupee change can mean different returns on different entry prices. Check the recorded start and end dates before comparing how long two recommendations took.',
    example:
        'A move from ₹100 to ₹110 is ₹10 per share. For a sample quantity of five the gain is ₹50 before costs.',
    pitfall: 'A level may have been touched without your order filling there.',
  ),
  Guide(
    'personal_results',
    'Why does my result differ from the report?',
    'You sold at the same price as the report but earned less.',
    'Your result starts with the prices you actually got. Your quantity and costs matter too.',
    'Use your trade record to work out your own result.',
    'weekly_report_card',
    simple: 'What you paid affects what you made.',
    deeper:
        'Applying a displayed return to an entire account assumes the same price, quantity and timing. Check the actual execution record and amounts charged before comparing the two figures.',
    example:
        'The report shows ₹100 to ₹110, a 10% gain. Buying at ₹105 gives you ₹5, or about 4.76%, before costs.',
    pitfall: 'A report cannot see your broker’s fills or charges.',
    prediction: 'What happens to your gain when your entry price rises?',
    pair: (
      first: 'Reported gain',
      a: 10,
      second: 'Different fill',
      b: 4.76,
      unit: '%',
    ),
  ),
  Guide(
    'absolute_return',
    'Can two equal gains have different returns?',
    'You and a friend each gain ₹50 but start with different amounts.',
    'Your gain is the change in rupees. A percentage return compares that change with the money you started with.',
    'The same gain makes a bigger percentage on a smaller base.',
    'annualised',
    simple: 'Earning ₹50 means more if you started with less.',
    deeper:
        'A percentage hides the starting size unless you know the amount invested. A rupee figure hides the scale of the change. Compare both figures over the same period, with the same treatment of costs.',
    example: '₹50 on ₹500 gives 10%. The same ₹50 on ₹1,000 gives 5%.',
    pitfall:
        'Comparing returns across different lengths of time can mislead you.',
    prediction: 'Whose ₹50 gain is a bigger percentage?',
    pair: (
      first: 'Gain on ₹500',
      a: 10,
      second: 'Gain on ₹1,000',
      b: 5,
      unit: '%',
    ),
    formula: 'Gain ÷ starting amount × 100',
  ),
  Guide(
    'risk_win_rate',
    'Can I lose more often than I win and still break even?',
    'You finish three trades with only one gain.',
    'Your win rate counts how often you gain. The size of each gain and loss decides what’s left.',
    'Count the rupees as well as the wins.',
    'expectancy',
    simple: 'One big gain can cover two small losses.',
    deeper:
        'Let R be the average gain divided by the average loss size. With R equal to two, one win covers two losses before costs.',
    example:
        'Two losses of ₹10 use up one gain of ₹20. One win in three breaks even before costs.',
    pitfall: 'Fees and gaps can turn that balance into a loss.',
    formula: 'Break-even win rate = 1 ÷ (1 + R)',
  ),
  Guide(
    'loss_recovery',
    'Why does losing half take a 100% gain to undo?',
    'You start with ₹100 and lose half. What do you have to earn now?',
    'You have ₹50 left. The next gain is measured against that smaller amount.',
    'The smaller the amount left, the larger the gain needed to recover.',
    'compounding',
    simple: 'Getting ₹50 back when you have ₹50 means doubling it.',
    deeper:
        'Adding a loss percentage to a later gain percentage treats the two starting amounts as equal. The second change starts from the reduced balance. That smaller base is what makes recovery steeper.',
    example:
        'To get back to ₹100 you must earn ₹50 on ₹50. That means doubling your money, a 100% gain.',
    pitfall: 'A 50% rise would add just ₹25 and leave you at ₹75.',
    formula: 'Gain needed = amount lost ÷ amount left × 100',
  ),
  Guide(
    'compounding',
    'Why don’t equal rises and falls cancel out?',
    'You gain 20% in one month and lose 20% the next.',
    'Each change acts on the new balance. This is compounding.',
    'Each percentage change has a new starting point.',
    'annualised',
    simple: 'You earn or lose money on the amount you have now.',
    deeper:
        'An ending figure can hide a deep drop along the way. Drawdown measures the decline from a high already reached. Compare the path and the lowest point alongside the final balance.',
    example:
        '₹100 grows to ₹120. Losing 20% of ₹120 takes away ₹24, leaving ₹96.',
    pitfall:
        'A drop from a previous peak is a drawdown. Measuring from the starting amount can hide that drop.',
  ),
  Guide(
    'annualised',
    'What does a return per year mean?',
    'You see one number for a two-year result. Did you earn that every year?',
    'Imagine your money grew at the same rate each year. The rate that gets you to the same final amount is the annualised return.',
    'A yearly rate smooths out the path between two amounts.',
    'compounding',
    simple:
        'Imagine the same rate every year leading to the same final amount.',
    deeper:
        'Dividing a multi-year gain by the number of years misses the compounding. Also check for deposits and withdrawals. A change in the account balance can include new money as well as investment gains.',
    example:
        'At 10% a year, ₹1,000 earns ₹100 in year one. Year two earns ₹110 on ₹1,100, leaving ₹1,210.',
    pitfall: 'The actual years could have included losses along the way.',
    prediction: 'Which year earns more rupees at the same rate?',
    pair: (
      first: 'First year gain',
      a: 100,
      second: 'Second year gain',
      b: 110,
      unit: '₹',
    ),
  ),
  Guide(
    'small_sample',
    'What can a short winning run hide?',
    'A fair coin lands heads four times in a row. What happens next?',
    'A short run can look very different from the pattern over many tries. The few results you saw form a small sample.',
    'A few outcomes can give a misleading picture.',
    'expectancy',
    simple: 'A few tries can make a rare result look common.',
    deeper:
        'Earlier flips do not change the next flip in this independent model. After a streak, it is tempting to think the opposite result is due. Each fresh flip still has the same chances.',
    example:
        'In a game paying ₹1 for heads and costing ₹1 for tails, four heads give you ₹4. A later run of four tails uses it up.',
    pitfall:
        'A fair coin has fixed odds and independent flips. Real market conditions can change.',
  ),
  Guide(
    'expectancy',
    'What does an average result leave out?',
    'Two sets of trades end at the same amount. One has a long losing run.',
    'Imagine repeating the same game many times. The average you would expect to gain or lose per try is called expectancy.',
    'An average says little about the next result or the path to it.',
    'losing_streak',
    simple: 'Share the total gain or loss equally across all the tries.',
    deeper:
        'An average over many trades cannot describe the order of individual results. Even the same chances can produce very different runs. Real conditions can also change between one observation and the next.',
    example:
        'Four gains of ₹20 bring in ₹80. Six losses of ₹10 leave ₹20 across ten tries, an average gain of ₹2.',
    pitfall: 'The order of losses can be painful even with a positive average.',
    formula: '(Total gains − total losses) ÷ number of attempts',
  ),
  Guide(
    'position_size',
    'How does share count change my planned loss?',
    'You set aside ₹100 for a possible loss. How many shares fit that plan?',
    'The number of shares you hold is your position size. With twice as many shares, the same price drop costs you twice as much.',
    'Planned loss grows with both the distance to the stop and the share count.',
    'gap_stop',
    simple: 'Twice the shares means twice the loss for the same fall.',
    deeper:
        'Rounding the quantity up can exceed the amount set aside. A worse fill increases the loss per share. The calculation describes a hypothetical budget under specific assumptions.',
    example:
        'With an entry price of ₹100 and a stop at ₹95, you plan for a ₹5 loss per share. A ₹100 loss budget covers 20 shares before costs.',
    pitfall: 'A gap can make the real loss larger than the budget.',
    formula: 'Shares = loss budget ÷ planned loss per share, rounded down',
  ),
  Guide(
    'cost_drag',
    'Where did my gain go?',
    'You sold for more than you paid, but your balance went down.',
    'Your gross result comes before costs. What stays after costs is the net result.',
    'Costs can turn a small gain into a loss.',
    'personal_results',
    simple: 'What you keep is what you made less what you spent.',
    deeper:
        'The price you get may differ from the one you expected. That difference is called slippage. Your broker’s contract note shows the actual trade price and charges.',
    example:
        'You earn ₹20 before fees and pay ₹25 in costs. Your net result is a ₹5 loss.',
    pitfall: 'Charges vary by broker, product and date.',
  ),
  Guide(
    'diversification',
    'What if all my shares fall together?',
    'You own five companies and all depend on the same customer.',
    'Spreading money across different sources of risk is diversification. Several names can still leave you exposed to one event.',
    'Count the risks you share across holdings.',
    'correlation',
    simple: 'Five companies can all depend on one thing.',
    deeper:
        'Equal weights describe the starting allocation. Each holding can still produce a different gain or loss. Five companies in one industry may respond to the same shock.',
    example:
        'You have ₹100 in each of five shares. A 10% fall in one costs ₹10, while the same fall in all five costs ₹50.',
    pitfall:
        'Even unrelated companies can fall together in a broad market drop.',
  ),
  Guide(
    'correlation',
    'How closely do my shares move together?',
    'You notice two shares often rise on the same days.',
    'Line up the daily returns on your two shares. Do they tend to rise and fall together or move in opposite directions? Correlation measures how closely those moves are linked.',
    'Compare many moves over the same dates.',
    'diversification',
    simple: 'Do the two prices tend to rise and fall together?',
    deeper:
        'A relationship measured during calm months can change in a crisis. Correlation describes the sample you measured. It cannot guarantee how two holdings will move when conditions change.',
    example:
        'One ₹100 share rises ₹5 while another falls ₹5. Together they still total ₹200 on that day.',
    pitfall:
        'One day is too short to establish a pattern, and old patterns can change.',
    prediction: 'What happens to the combined amount if the changes cancel?',
  ),
  Guide(
    'tax_basics',
    'Why can two gains have different tax treatment?',
    'You make the same amount on shares and on a futures contract.',
    'Selling shares held as investments can create a capital gain. How long you held them helps decide whether it’s short term or long term.',
    'Identify the type of income before looking up any rate.',
    'holding_styles',
    simple: 'How you made the money matters as much as how much you made.',
    deeper:
        'Short-term and long-term capital gains are often called STCG and LTCG. Eligible exchange-traded F&O carried on as a business generally falls under non-speculative business income. The legal conditions and tax year matter.',
    example:
        'You buy a share at ₹100 and sell at ₹130. That ₹30 difference and a ₹30 futures gain may belong in different tax categories.',
    pitfall:
        'The tax year, your circumstances and the transaction matter. Check official guidance for that year or ask a qualified tax professional.',
    prediction: 'Do equal rupee gains always belong in the same category?',
    checkedOn: '2026-12-16',
    sources: [
      LessonReference(
        'Income Tax Department on share sales',
        'https://www.incometaxindia.gov.in/en/sale-of-shares',
      ),
      LessonReference(
        'Income-tax Act, 2025 · specified derivative transactions',
        'https://www.incometaxindia.gov.in/documents/20117/43006/Income-tax-Act-2025_2026_2026-08-25_10-41-45_a1d3cd_en.pdf/b6240d88-c54c-d2b6-04ee-5703d0bcde4f#page=92',
      ),
      LessonReference(
        'Income Tax Department guidance by tax year',
        'https://www.incometax.gov.in/iec/foportal/help/all-topics/e-filing-services/objective-and-scope-new-act-faq',
      ),
    ],
  ),
  Guide(
    'fundamentals',
    'Why would I study both a business and its chart?',
    'Your bakery earns more this year, yet its share price falls.',
    'Studying sales and profits is fundamental analysis. Studying past prices and trading activity is technical analysis.',
    'The business and the chart answer different questions.',
    'revenue',
    simple: 'One view follows the company. The other follows its share price.',
    deeper:
        'A company report can explain why its costs went up. A chart shows what happened to its share price and trading volume. The chart alone cannot tell you why the costs rose.',
    example:
        'Profit grows from ₹100 to ₹120, up 20%. The share falls from ₹100 to ₹90, down 10%.',
    pitfall: 'The price may already reflect hopes for even faster growth.',
    prediction: 'Must the share rise when profit grows?',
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
    'You run a bakery and the till is full. How much did you earn?',
    'Sales bring in revenue. What’s left after expenses and tax is net profit.',
    'Follow each rupee of sales through the costs.',
    'cash_flow',
    simple: 'Start with sales and take away all the bills.',
    deeper:
        'Mixing revenue with profit hides what it costs to run a business. A discount can bring in more customers and more sales while leaving less profit on each loaf. Compare both the total and the margin.',
    example:
        'You sell ₹1,000 of bread. Costs and taxes total ₹850, leaving ₹150 or 15% of sales.',
    pitfall: 'A sale booked today may bring in cash next month.',
    prediction: 'What remains after all the bills?',
    pair: (first: 'Revenue', a: 1000, second: 'Expenses', b: 850, unit: '₹'),
    formula: 'Net margin = net profit ÷ revenue × 100',
  ),
  Guide(
    'balance_sheet',
    'What does the company own and owe?',
    'Your bakery owns an oven but still owes money on it.',
    'The bakery’s oven and cash are assets. The bills and loans it still owes are liabilities.',
    'Subtract what’s owed from what’s owned to find equity.',
    'debt',
    simple: 'What’s left for the owners after paying what’s owed?',
    deeper:
        'A valuable machine can count as an asset while doing little to pay tomorrow’s electricity bill. Distinguish resources the company can use quickly from those tied up for years.',
    example:
        'The bakery owns ₹1,000 of assets and owes ₹400. That leaves ₹600 for the owners on the books, called equity.',
    pitfall:
        'A balance sheet shows one date and book values can differ from sale prices.',
    prediction: 'How much belongs to the owners on paper?',
    pair: (first: 'Liabilities', a: 400, second: 'Equity', b: 600, unit: '₹'),
    formula: 'Assets = liabilities + equity',
  ),
  Guide(
    'cash_flow',
    'Can a profitable shop run out of cash?',
    'You delivered bread today but the café will pay next month.',
    'You can record a sale when you deliver the bread, even if the café pays later. Your cash flow tracks when the money actually moves.',
    'Check when money arrives as well as when a sale is recorded.',
    'revenue',
    simple: 'A customer can owe you money you can’t spend yet.',
    deeper:
        'Cash can also rise because a company took out a loan. Follow the source of the money before drawing conclusions about demand from customers. Compare operating cash flow with profit over several periods.',
    example:
        'You bill ₹100 and pay ₹60 for supplies now. You show ₹40 profit but your cash falls ₹60 until you get paid.',
    pitfall: 'A loan can bring in cash even when sales are weak.',
    prediction: 'Did cash go up on the day you made the sale?',
  ),
  Guide(
    'pe',
    'How much am I paying for ₹1 of profit?',
    'You know a share price and want to compare it with what the company earns.',
    'How much do you pay for each ₹1 of yearly profit? Divide the share price by the yearly profit per share. That gives you the price-to-earnings ratio, or P/E.',
    'A P/E needs both a price and a period of earnings.',
    'roe',
    simple: 'How much does each rupee of yearly profit cost you?',
    deeper:
        'If yearly profit per share drops from ₹10 to ₹5 while price stays at ₹200, P/E rises from 20 to 40. A higher ratio need not come from a higher price.',
    example:
        'A ₹200 share with ₹10 of yearly profit per share has a P/E of 20. You pay ₹20 for each ₹1 of yearly profit.',
    pitfall:
        'A one-off gain can flatter earnings, and a loss makes this comparison unhelpful.',
    prediction:
        'How much would you pay per rupee of profit if earnings halved?',
    pair: (
      first: 'Original P/E',
      a: 20,
      second: 'P/E if profit halves',
      b: 40,
      unit: '×',
    ),
    formula: 'P/E = share price ÷ earnings per share',
  ),
  Guide(
    'roe',
    'Why does the same profit give two different ROEs?',
    'Two shops earn the same amount with different sums of owners’ money.',
    'Compare the shop’s profit with the owners’ money in the business. Profit as a percentage of their average equity is return on equity, or ROE.',
    'Read ROE alongside the amount the company owes.',
    'debt',
    simple: 'How much profit did the owners’ money earn?',
    deeper:
        'A small equity base or high borrowing can raise ROE without improving sales. Unusually small or negative equity can make the figure hard to interpret. Read it alongside debt and cash flow.',
    example:
        '₹60 profit on ₹600 of average equity gives 10%. The same ₹60 on ₹300 gives 20%.',
    pitfall:
        'Borrowing can shrink the owners’ share of funding and lift ROE while adding risk.',
    prediction: 'Which shop shows the larger ROE?',
    pair: (
      first: 'ROE on ₹600 equity',
      a: 10,
      second: 'ROE on ₹300 equity',
      b: 20,
      unit: '%',
    ),
    formula: 'ROE = profit ÷ average equity × 100',
  ),
  Guide(
    'debt',
    'Can the business cover its interest bill?',
    'A bakery borrows for an oven. Its interest bill stays the same as sales slow.',
    'Borrowed money is debt. Interest coverage shows how many times operating profit could cover interest.',
    'A fixed bill takes more of a smaller profit.',
    'balance_sheet',
    simple: 'How many times could the profit pay the interest bill?',
    deeper:
        'Paying interest is only part of the picture. A loan may also have a large amount due at the end. Look at the repayment dates and cash available alongside the coverage calculation.',
    example:
        'A ₹30 profit before interest and tax covers ₹10 interest three times. At ₹15 it covers the bill only 1.5 times.',
    pitfall:
        'Interest is only part of the bill. The company may also owe a loan repayment.',
    prediction: 'What happens to coverage if profit halves?',
    pair: (
      first: 'Original coverage',
      a: 3,
      second: 'After profit falls',
      b: 1.5,
      unit: '×',
    ),
  ),
  Guide(
    'results',
    'Sales went up, so why did profit fall?',
    'Your bakery sold more bread this quarter and earned less.',
    'Compare the same quarter a year apart. Look at what changed in both sales and costs.',
    'Extra costs can swallow all the extra sales.',
    'cash_flow',
    simple: 'You can sell more and keep less if costs grow faster.',
    deeper:
        'A one-time sale can flatter profit for one quarter. Compare ordinary operations, cash and the notes to the accounts. Make sure both columns use the same units and cover the same set of businesses.',
    example:
        'Sales climb from ₹1,000 to ₹1,200. Costs climb from ₹900 to ₹1,140, so profit falls from ₹100 to ₹60.',
    pitfall:
        'A one-time gain can hide a weaker business. Check the notes and compare the same set of companies.',
    prediction: 'Did the extra ₹200 of sales cover the extra costs?',
    pair: (
      first: 'Earlier quarter profit',
      a: 100,
      second: 'This quarter profit',
      b: 60,
      unit: '₹',
    ),
    sources: [
      LessonReference(
        'A guide to financial statements',
        'https://www.sec.gov/about/reports-publications/beginners-guide-financial-statements',
      ),
    ],
  ),
  Guide(
    'behavior_scenarios',
    'What changes when I move my stop out of fear?',
    'Your share nears the stop and you hope it will bounce.',
    'Moving the stop changes the loss in your plan. Write down what new evidence, if any, changed your mind.',
    'Name the change in risk before judging the outcome.',
    'averaging_down',
    simple: 'Waiting longer to sell can put more money at risk.',
    deeper:
        'Moving your stop farther away changes your planned loss even if the share price stays still. A note about why you moved it can help you tell new evidence from fear of losing.',
    example:
        'At a ₹100 entry price a stop at ₹95 risks ₹5. Moving it to ₹90 doubles the planned loss to ₹10.',
    pitfall: 'A bounce afterwards can hide how much extra risk you took.',
  ),
  Guide(
    'confirmation_bias',
    'Why do I keep seeing good news about a share I like?',
    'You remember an upbeat forecast but skip a warning in the same report.',
    'Good news stands out when it fits what you already believe. Giving that news more weight while ignoring a warning is confirmation bias.',
    'Ask which fact could change your view.',
    'rationale',
    simple: 'It’s easy to skip news you don’t want to hear.',
    deeper:
        'Reading several articles based on the same announcement can feel like independent confirmation. Trace the information back to its source and compare the headline with the longer record, including periods that contradict it.',
    example:
        'You spot ₹100 in extra sales and overlook ₹120 in extra costs. Together those changes cut profit by ₹20.',
    pitfall:
        'Fresh headlines can also crowd out older evidence. That pull towards recent events is recency bias.',
    prediction: 'Did higher sales improve profit here?',
  ),
  Guide(
    'averaging_down',
    'Does a lower average price mean less risk?',
    'You buy a second share after the price falls. Your average goes down.',
    'Buying more at a lower price reduces the average cost per share. This is averaging down.',
    'A lower average can come with more money at risk.',
    'position_size',
    simple: 'A lower cost per share can mean a bigger total bet.',
    deeper:
        'With more units, each future price change affects a larger amount. Changing the average purchase price also leaves the original evidence about the company untouched.',
    example:
        'One share at ₹100 and another at ₹80 cost ₹180 together, or ₹90 each. A further ₹10 fall now costs ₹20.',
    pitfall:
        'The reason for the fall may have changed the value of the business.',
    prediction: 'How much does the next ₹10 fall cost?',
  ),
  Guide(
    'losing_streak',
    'Does a losing run make a win due?',
    'You have lost several times in a row and feel tempted to raise the amount.',
    'Imagine a game where each round starts fresh. Even after three losses, your chance of winning the next round stays the same.',
    'A losing run alone gives you no claim on a win.',
    'small_sample',
    simple: 'You can lose again even after several losses.',
    deeper:
        'Focusing only on the latest result can hide a change in execution or costs. Compare the recorded reasons, available evidence and fills across the whole sample.',
    example:
        'Three losses of ₹10 leave you down ₹30. Doubling the next amount to ₹20 would take the loss to ₹50 if that round also went wrong.',
    pitfall:
        'Markets can change and trades can share risks, unlike independent game rounds.',
    prediction: 'What could doubling the next amount do to your loss?',
  ),
  Guide(
    'outcome_bias',
    'Can a poor decision still make money?',
    'You acted on a rumour and the share rose.',
    'Using the result alone to judge a choice is outcome bias. Revisit what you knew at the time.',
    'Judge the evidence separately from the result.',
    'losing_streak',
    simple: 'A lucky result can come from a bad guess.',
    deeper:
        'After the outcome is known, details that point towards it become easier to remember. An earlier note about expectations and uncertainty helps separate what was knowable from what became obvious later.',
    example:
        'A rumour leads to a purchase at ₹100 and a sale at ₹110. The ₹10 gain gives you no proof that the rumour was true.',
    pitfall: 'Knowing the ending can make an uncertain choice seem obvious.',
    prediction: 'Does earning ₹10 prove the rumour?',
  ),
  Guide(
    'survivorship',
    'Who is missing from this success story?',
    'You read about businesses still trading after five years. Where did the others go?',
    'Studying only those left at the end creates survivorship bias. The missing cases can change the result.',
    'Find out who was there at the start.',
    'sebi_derivatives',
    simple: 'Include the shops that shut down.',
    deeper:
        'A list of today’s successful businesses leaves out firms that disappeared. Even beautifully accurate figures for the remaining group can give a distorted picture if the question was about everyone who started.',
    example:
        'Of 100 shops, 60 still trade and earn ₹10 each. If the other 40 each lost ₹20 before closing, the combined result is a ₹200 loss.',
    pitfall:
        'Missing cases can have many different outcomes. You need their records to count them fairly.',
    prediction: 'Can the full group lose money while every survivor gains?',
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
    'Which market claims sound too certain?',
    'You hear that a share must bounce because it has fallen so far.',
    'A claim can sound convincing when it leaves out the starting point. Try changing one number.',
    'Try a small example before trusting a broad claim.',
    'performance_claims',
    simple: 'Change a number and see if the claim still works.',
    deeper:
        'A short sample cannot establish a dependable advantage. Guarantees deserve scrutiny, and an order trigger alone cannot guarantee a fill. Check the conditions hidden behind simple claims.',
    example:
        'A ₹100 share falls to ₹50. A 50% rise now adds ₹25 and leaves it at ₹75.',
    pitfall: 'Words such as “always” can hide a condition you need to check.',
  ),
  Guide(
    'pretrade_checklist',
    'What could I be overlooking?',
    'You have a recommendation and want to see what your plan assumes.',
    'A checklist gives you a place to flag an open question. You can return to it later.',
    'Use a checklist to remember what still needs checking.',
    'rationale',
    simple: 'Write down what you still need to find out.',
    deeper:
        'Suppose you get in at ₹100 and set your stop at ₹90. A fill at ₹84 would mean losing ₹16 per share before costs. Recording that possibility shows why the planned loss might be too low.',
    example:
        'At a ₹100 entry price and ₹90 stop, the plan allows ₹10 per share. What would a fill at ₹84 change?',
    pitfall: 'Checking every row cannot remove market risk.',
  ),
  Guide(
    'trade_journal',
    'What did I think before I knew the result?',
    'You remember the price move but have forgotten why you expected it.',
    'A journal lets you put your reasons and feelings beside what happened. You can compare them later.',
    'A note made today protects the original reasoning from hindsight.',
    'outcome_bias',
    simple: 'Write what you expect before you see the result.',
    deeper:
        'Comparing several dated entries can reveal patterns that a single good or bad outcome would hide. Separate what you expected from what you learnt later.',
    example:
        'You expected sales of ₹500 and the company reported ₹420. A note about the missing ₹80 gives you something specific to revisit.',
    pitfall:
        'Keep private account details and security codes out of your notes.',
  ),
  Guide(
    'futures_options',
    'What do I agree to in a futures contract?',
    'You agree today on a price for a later date. What happens if the price changes?',
    'With a futures contract, both sides agree on a price today and settle later. The share or index it follows is called the underlying.',
    'Both sides have obligations until the position is closed or settled.',
    'option_label',
    simple: 'Both sides make a promise about a future price.',
    deeper:
        'A futures buyer and seller both have obligations. By contrast, an option buyer pays for a right and the seller takes on the matching duty.',
    example:
        'You buy a futures contract at ₹100 per unit and the final price is ₹94. The total loss before costs is ₹6 per unit.',
    pitfall:
        'You may have to pay for losses along the way, even before the contract ends.',
    prediction: 'Can the buyer simply walk away from that loss?',
    checkedOn: '2026-12-16',
    sources: [_terms, _mtm],
  ),
  Guide(
    'mark_to_market',
    'Why did money leave before expiry?',
    'You still hold your futures contract, but its price has fallen since yesterday.',
    'The exchange works out the gain or loss each day. This daily reset is called mark-to-market.',
    'Each day’s settlement price becomes the next starting point.',
    'leverage_lots',
    simple: 'Each day you count the change since the last price check.',
    deeper:
        'For a buyer, a fall from ₹100 to ₹97 costs ₹3 per unit. A rise to ₹99 brings back ₹2. Across ten units, the net loss is ₹10 before fees.',
    example:
        'On ten units you bought at ₹100, a settlement price of ₹97 means a ₹30 loss. A rise from ₹97 to ₹99 next day adds back ₹20.',
    pitfall: 'An open position can need more funds before it ends.',
    prediction: 'Where does the second day’s calculation start?',
    formula: 'Buyer’s daily result = (new price − prior price) × units',
    checkedOn: '2026-12-16',
    sources: [_mtm],
  ),
  Guide(
    'call_put',
    'What do a call and a put let me do?',
    'Imagine paying a booking fee to keep a price open until a set date.',
    'The fee you pay is called the premium. A call gives you the right to buy at a set price. A put gives you the right to sell at that price.',
    'A call locks in a buying price and a put locks in a selling price.',
    'option_payoff',
    simple: 'A call lets you buy. A put lets you sell.',
    deeper:
        'A ₹100 put is worth ₹10 at expiry if the underlying ends at ₹90. A ₹4 premium would leave ₹6 before other costs. A seller’s losses can be much larger than the premium.',
    example:
        'You pay ₹4 per unit for a call to buy at ₹100. At ₹110 on expiry that right is worth ₹10, leaving ₹6 after the premium.',
    pitfall:
        'Unlike a simple booking, the option gives the seller a duty. If the buyer uses the right, the seller may owe cash or shares.',
    prediction: 'How much is left after paying for the call?',
    checkedOn: '2026-12-16',
    sources: [_terms],
  ),
  Guide(
    'option_label',
    'What do the letters on an option ticket mean?',
    'You see a name, a date, a price and two letters on one line.',
    'The date tells you when the contract ends, called expiry. The fixed price in the contract is the strike.',
    'Read the underlying, expiry, strike and type together.',
    'futures_options',
    simple: 'Read the name, end date, fixed price and type.',
    deeper:
        'PE on an option contract identifies a put. The strike is the contract price used to work out its payoff. Check the full specification because short labels can omit the exact date and number of units.',
    example:
        'On a ₹100 CE ticket, CE means a call with a ₹100 strike. The same ticket marked PE is a put.',
    pitfall:
        'The strike is separate from the premium you pay. Contracts with other expiry dates can have different prices.',
    checkedOn: '2026-12-16',
    sources: [_terms],
  ),
  Guide(
    'moneyness',
    'How much is the right itself worth today?',
    'Your call lets you buy below the current share price.',
    'The value from that price advantage alone is intrinsic value. The rest of the premium is time value in this example.',
    'Compare the strike with the current price before subtracting the premium.',
    'option_payoff',
    simple: 'What is the right worth if you use today’s price?',
    deeper:
        'A call can finish above its strike and still lose money for its buyer. Compare the value received with the premium originally paid. The words “in the money” refer only to the relationship with the strike.',
    example:
        'At ₹108 a ₹100 call has ₹8 of intrinsic value. If the premium is ₹12, the extra ₹4 is time value.',
    pitfall:
        'A positive price advantage can still be smaller than the premium paid.',
    prediction: 'How much of the ₹12 is extra?',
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
    'The share ends above your call’s strike. Have you earned back the fee?',
    'What the option is worth at expiry is the payoff. Subtract the premium to get the buyer’s result before other costs.',
    'The break-even price includes the premium.',
    'time_decay',
    simple: 'What’s left after you take away the fee?',
    deeper:
        'A call can have positive value above the strike without covering its premium. Payoff measures the value delivered by the contract. Profit also takes account of what the buyer paid and the costs incurred.',
    example:
        'A call with a ₹100 strike costs ₹6. At ₹104 the payoff is ₹4, leaving a ₹2 loss, and at ₹106 you break even.',
    pitfall:
        'The buyer can lose the whole premium. Delivery duties and costs can add to the cash needed at expiry.',
    formula:
        'Call payoff = greater of ₹0 and (final price − strike)\nBuyer’s result = payoff − premium',
    checkedOn: '2026-12-16',
    sources: [_terms],
  ),
  Guide(
    'time_decay',
    'Why can my option lose value as time passes?',
    'A month leaves more time for a price move than a day does.',
    'With fewer days left, there’s less time for the price to move. The part you paid for that time can melt away. This is time decay.',
    'At expiry there’s no time value left.',
    'moneyness',
    simple: 'Less time means fewer chances for the price to move.',
    deeper:
        'Holding other inputs fixed helps isolate time. In a real market, the underlying price and expected volatility can change too. A premium may rise even as the time to expiry falls.',
    example:
        'Suppose a ₹10 premium includes ₹6 for time. If that part shrinks to ₹2 and the other ₹4 stays fixed, the price falls to ₹6.',
    pitfall:
        'The curve shows one example with faster decay near expiry. Other prices and market expectations can change the shape.',
  ),
  Guide(
    'implied_volatility',
    'Why might an option get cheaper after big news?',
    'You paid more for a call before results came out. Now the uncertainty has eased.',
    'Imagine working backwards from the option price. A model estimates how much movement would explain that price. The estimate is called implied volatility.',
    'Expected movement gives no direction for the next move.',
    'time_decay',
    simple: 'People may pay more when they expect a bigger move.',
    deeper:
        'A high reading is sometimes taken as a signal of a fall. It describes the size of the variation implied by a model. The result depends on the model, the expiry and the premium used.',
    example:
        'With the share still at ₹100, the option premium falls from ₹8 to ₹5. That ₹3 drop could reflect less expected movement.',
    pitfall:
        'Time and other inputs also move option prices. A change in premium alone cannot tell you the cause.',
    prediction: 'Can the option price fall while the share stays still?',
    pair: (
      first: 'Before announcement',
      a: 8,
      second: 'After announcement',
      b: 5,
      unit: '₹',
    ),
    sources: [
      LessonReference(
        'Options Industry Council on option prices',
        'https://www.optionseducation.org/referencelibrary/faq/option-price-behavior',
      ),
    ],
  ),
  Guide(
    'leverage_lots',
    'How far does a ₹1 move reach?',
    'Your deposit is small, yet your balance changes quickly.',
    'The contract covers a set number of units called a lot. Money or other assets set aside to back the position are called margin.',
    'Every unit in the lot feels the price change.',
    'contract_settlement',
    simple: 'A ₹1 change counts once for every unit.',
    deeper:
        'Margin is collateral. Losses on some contracts can exceed it. A changed lot size also changes the amount exposed for each contract, so check the current specification before interpreting a quoted figure.',
    example:
        'At ₹100 each, 50 units give ₹5,000 of exposure. Even with ₹1,000 in margin, a ₹1 move changes the result by ₹50.',
    pitfall:
        'Losses can exceed margin. Lot sizes and margin requirements change, so use the current contract file and margin rules.',
    checkedOn: '2026-12-16',
    sources: [_terms, _margin],
  ),
  Guide(
    'contract_settlement',
    'What might I owe at expiry?',
    'The contract ends tomorrow. Will cash or shares change hands?',
    'Cash settlement moves a price difference. Physical settlement can require paying for or delivering the underlying shares.',
    'Read the settlement method before interpreting the amount due.',
    'leverage_lots',
    simple: 'You might need to pay for all the shares.',
    deeper:
        'A small premium or margin deposit can hide a much larger delivery obligation. The contract’s settlement method, deadlines, funds and delivery rules matter. The example leaves out fees and any additional exchange or broker requirements.',
    example:
        'Taking delivery of 20 units at ₹100 needs ₹2,000. A cash difference of ₹5 per unit would be ₹100.',
    pitfall:
        'A small premium can sit alongside a large payment or delivery duty. Check the contract and broker deadlines.',
    prediction: 'Which settlement needs the full purchase amount?',
    checkedOn: '2026-12-16',
    sources: [_terms, _mtm],
  ),
  Guide(
    'sebi_derivatives',
    'How many people lost money in SEBI’s study?',
    'You see a winning screenshot. How common were losses across the group?',
    'In August 2026, SEBI looked at people who traded equity derivatives. After costs, 90.9% of those who traded in FY25 lost money. In FY26 that figure was 87.7%.',
    'Read the period and the costs behind a loss figure.',
    'sebi_behaviour',
    simple: 'Most people in this study lost money after costs.',
    deeper:
        'SEBI’s profitability study dated 20 August 2026 measures net results after transaction costs. The gap between the two annual loss shares is 3.2 percentage points.',
    example:
        'For example, ₹100 of trading gains with ₹120 in costs leaves a ₹20 net loss. This illustrates how costs are counted.',
    pitfall:
        'The study covers particular traders and years. It cannot give your personal odds.',
    prediction: 'Does a gain before costs always count as a net gain?',
    checkedOn: '2026-12-16',
    sources: [_sebiProfitability],
  ),
  Guide(
    'sebi_behaviour',
    'Who kept making money across five years?',
    'You see a five-year statistic. Who stayed in the group for all five years?',
    'SEBI’s August 2026 study followed people who traded equity derivatives every year from FY22 to FY26. Of those people, 65.6% lost money in all five years. Just 0.5% made money in all five.',
    'A profit overall is different from a profit in every year.',
    'survivorship',
    simple:
        'Making money across five years doesn’t mean making money each year.',
    deeper:
        'Table 16 in SEBI’s 20 August 2026 behaviour study looks at traders present in all five years. The remaining traders had a mix of outcomes, so the two percentages need not add to 100%.',
    example:
        'Imagine a ₹100 gain in year one and a ₹10 loss in year two. Even with ₹90 left over, you did not gain every year.',
    pitfall:
        'This group leaves out people who stopped trading or missed a year.',
    prediction: 'Does a positive total mean every year was profitable?',
    checkedOn: '2026-12-16',
    sources: [_sebiBehaviour],
  ),
  Guide(
    'scams',
    'What’s wrong with this money message?',
    'A stranger promises you daily gains if you pay within minutes.',
    'A guaranteed market return and pressure to hurry are warning signs. Inspect the message before trusting the sender.',
    'Pause and check the offer through an independent official source.',
    'impersonation',
    simple: 'A stranger cannot promise you a sure profit.',
    deeper:
        'A screenshot cannot establish accuracy, identity or a track record. Check the person through an independent source. A guaranteed-return claim deserves particular scrutiny because market risk remains.',
    example:
        'A group promises ₹500 every day for a ₹2,000 deposit. That would mean 25% of the deposit each day with no risk, a claim the sender cannot guarantee.',
    pitfall: 'A profit screenshot can be edited or leave out losses.',
    prediction: 'Which part of the promise deserves a closer look?',
    checkedOn: '2026-12-16',
    sources: [_scamCheck, _sebiRegistration],
  ),
  Guide(
    'impersonation',
    'Can a real name appear in a fake message?',
    'Someone uses a familiar logo and asks you to pay through a new link.',
    'A scammer can copy real contact details. A message designed to steal money or private information is called phishing.',
    'Find the provider’s official contact independently.',
    'verify_registration',
    simple: 'Anyone can copy a logo.',
    deeper:
        'Following the link in a suspicious message can take you to another page controlled by the sender. Use an independent official directory or a known contact, especially when a message requests payment or an approval.',
    example:
        'A message asks for ₹500 to renew a service. The provider’s published contact confirms no payment is due, so the request could cost you ₹500.',
    pitfall:
        'A link in the message may lead to another page run by the same sender.',
    prediction: 'Would a familiar logo prove who sent the request?',
    checkedOn: '2026-12-16',
    sources: [_sebiRegistration, _awareness],
  ),
  Guide(
    'performance_claims',
    'Which results didn’t make the screenshot?',
    'You see three winning trades and no losses.',
    'A list of winners can leave out losing trades or fees. Ask which dates and results went into it.',
    'Look for the whole period, the losses and the costs.',
    'survivorship',
    simple: 'A list of wins may leave out bigger losses.',
    deeper:
        'An impressive winning percentage can hide the size of losses. Look for a complete set of results, an explanation of fees and consistent start and end dates. A screenshot alone cannot establish a track record.',
    example:
        'Three gains of ₹20 add up to ₹60. One missing loss of ₹80 turns the total into a ₹20 loss before costs.',
    pitfall:
        'Even a full record of past results cannot guarantee future gains.',
    prediction: 'Can a single missing trade reverse the total?',
    pair: (
      first: 'Combined gains',
      a: 60,
      second: 'Loss magnitude',
      b: 80,
      unit: '₹',
    ),
    sources: [_awareness],
  ),
  Guide(
    'account_safety',
    'What would this code approve?',
    'Someone offers a refund and asks you to enter your UPI PIN.',
    'Read the action on your own payment screen. A caller can describe a refund while asking you to approve a payment.',
    'Trust the action on the official screen over a caller’s description.',
    'impersonation',
    simple: 'Read the screen to see who pays whom.',
    deeper:
        'A caller may describe a refund while the official screen asks for payment. A TPIN can also authorise an action over securities. Keep codes private and check the actual request in the official service.',
    example:
        'The caller promises ₹500 back. The screen says “Pay ₹500”, so approving it could send ₹500 out.',
    pitfall:
        'Keep OTPs, depository TPINs and UPI PINs private. Receiving money needs no UPI PIN.',
    prediction: 'Which way would the money move?',
    sources: [_awareness],
  ),
  Guide(
    'match_roles',
    'Who writes the report and who sends my order?',
    'You see the same brand on research and trading screens.',
    'A Research Analyst publishes research. A broker sends your order to the exchange.',
    'Match the service you receive to the provider’s role.',
    'verify_registration',
    simple: 'Writing a report and placing an order are separate jobs.',
    deeper:
        'A broker handles execution. Personalised investment advice is an adviser’s role, and portfolio management is a distinct service. Check who is providing each service even if the same brand appears on several screens.',
    example:
        'A report discusses a share at ₹100. Only a separate order through your broker can lead to buying two shares for ₹200 before charges.',
    pitfall:
        'Personal advice is a different service from research. An Investment Adviser considers your circumstances.',
    checkedOn: '2026-12-16',
    sources: [_sebiRegistration],
  ),
  Guide(
    'verify_registration',
    'Does this registration belong to the sender?',
    'Someone sends you a real registration number and a payment request.',
    'Use SEBI’s register to match the legal name, current status and type of service. Compare the contact details too.',
    'Contact the firm through a channel you find independently.',
    'match_roles',
    simple: 'A real number can appear in a fake message.',
    deeper:
        'Opening a directory from a link supplied by the sender can lead back to the sender. Open the official source independently. Registration identifies the regulated role, and the contact must match too.',
    example:
        'A sender asks for ₹2,000 using a registered firm’s name. The listed firm says it never asked for the fee, so paying could cost you ₹2,000.',
    pitfall:
        'A copied number can belong to someone else. Registration also gives no guarantee of returns.',
    prediction: 'Is the registration number enough to confirm the sender?',
    checkedOn: '2026-12-16',
    sources: [
      LessonReference(
        'SEBI register of Research Analysts',
        'https://sebi.gov.in/sebiweb/other/OtherAction.do?doRecognisedFpi=yes&intmId=14',
      ),
      _sebiRegistration,
      _scamCheck,
    ],
  ),
  Guide(
    'complaints',
    'Where can I take an unresolved complaint?',
    'A charge appears twice. You have already asked the provider for help.',
    'Keep the records and the reply. Eligible securities complaints can go to SEBI’s SCORES portal for tracking.',
    'Keep the dates, messages and reference number together.',
    'verify_registration',
    simple: 'Keep a copy of the bill, your complaint and the reply.',
    deeper:
        'Give the service provider an opportunity to respond and keep the records. SCORES handles eligible complaints. SmartODR supports dispute resolution through its own published process. Check the current eligibility and steps on the official sites.',
    example:
        'Two ₹250 debits appear for one ₹250 service. Your statement and receipt show the extra ₹250 you’re asking about.',
    pitfall:
        'The SmartODR dispute process has its own eligibility and fees. Check the current steps before starting.',
    prediction: 'What amount can you point to in the records?',
    sources: [
      LessonReference('SEBI’s SCORES portal', 'https://scores.sebi.gov.in/'),
      LessonReference(
        'SEBI’s SmartODR guide',
        'https://investor.sebi.gov.in/smart_orr.html',
      ),
    ],
  ),
];
