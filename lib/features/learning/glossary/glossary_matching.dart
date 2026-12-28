part of 'learning_glossary.dart';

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
