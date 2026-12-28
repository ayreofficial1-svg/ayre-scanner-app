import 'package:ayre_scanner/data/market/market_models.dart';
import 'package:ayre_scanner/features/learning/models/lesson_models.dart';

part 'catalog_foundations.dart';
part 'catalog_risk.dart';
part 'catalog_research.dart';
part 'catalog_analysis.dart';
part 'catalog_mind.dart';
part 'catalog_derivatives.dart';
part 'catalog_safety.dart';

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

/// The worked case can lead into a principle or demonstrate it afterwards.
/// A prediction with a reveal keeps the case beside the learner’s decision.
enum StudyLayout { ledger, timeline, compare, evidence, sequence, scale }

class Study {
  const Study.ledger(
    this.title,
    this.rows,
    this.insight, {
    this.intro,
    this.lead = false,
  }) : layout = StudyLayout.ledger,
       values = const [];

  const Study.timeline(
    this.title,
    this.rows,
    this.insight, {
    this.intro,
    this.lead = false,
  }) : layout = StudyLayout.timeline,
       values = const [];

  const Study.compare(
    this.title,
    this.rows,
    this.insight, {
    this.intro,
    this.lead = false,
  }) : layout = StudyLayout.compare,
       values = const [];

  const Study.evidence(
    this.title,
    this.rows,
    this.insight, {
    this.intro,
    this.lead = false,
  }) : layout = StudyLayout.evidence,
       values = const [];

  const Study.sequence(
    this.title,
    this.rows,
    this.insight, {
    this.intro,
    this.lead = false,
  }) : layout = StudyLayout.sequence,
       values = const [];

  const Study.scale(
    this.title,
    this.rows,
    this.insight, {
    this.intro,
    this.lead = false,
    required this.values,
  }) : layout = StudyLayout.scale;

  final StudyLayout layout;
  final String title;
  final String? intro;
  final List<(String, String)> rows;
  final String insight;
  final bool lead;
  final List<num> values;

  Iterable<String> get text sync* {
    yield title;
    if (intro case final line?) yield line;
    for (final (label, detail) in rows) {
      yield label;
      yield detail;
    }
    yield insight;
  }
}

/// Writing and review checklist for the bundled course
///
/// * Start with the reader’s question. Use everyday, active language suitable
///   for grades 6–8, one idea and at most two new terms per step.
/// * Reuse glossary spelling and explain the plain meaning first. Check the
///   first linked term and its aliases in context.
/// * Work through one small rupee example. Recompute it independently and
///   check the illustration, prediction, daily card and practice explanation.
/// * Give one caution, state where comparisons break down and put formulas
///   and edge cases in optional detail. Avoid personal advice.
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
    required this.study,
    required this.prediction,
    required this.activity,
    required this.simple,
    required this.deeper,
    required this.pitfall,
    required this.example,
    this.scene,
    this.opensWithLab = false,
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
  final Study study;

  // A short decision and its reveal share one section. The activity link
  // and saved control names stay the same as for a full simulator.
  final (String, String)? scene;

  /// The lab teaches the worked example directly, with its own controls.
  final bool opensWithLab;

  final String prediction;
  final String activity;
  final String simple;
  final String deeper;
  final String pitfall;
  final String example;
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
  ..._foundationsGuides,
  ..._riskGuides,
  ..._researchGuides,
  ..._analysisGuides,
  ..._mindGuides,
  ..._derivativesGuides,
  ..._safetyGuides,
];
