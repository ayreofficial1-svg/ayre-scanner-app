enum BlockKind {
  hook, idea, play, pitfall,
  paragraph, heading, illustration, formula, comparison, timeline, lab,
  definition, takeaway, reference, callout, example,
}

const toolKeys = {'trade_journal', 'pretrade_checklist'};

/// Only known educational widgets can be selected by a published article.
const supportedLabs = {
  'levels', 'risk_win_rate', 'gap_stop', 'price_path', 'recommendation_card',
  'weekly_report_card', 'loss_recovery', 'expectancy', 'position_size',
  'cost_drag', 'small_sample', 'compounding', 'diversification', 'trading_day',
  'order_types', 'candlesticks', 'support_trend', 'option_label',
  'option_payoff', 'time_decay', 'leverage_lots', 'behavior_scenarios',
  'match_roles', 'myth_fact',
};

String? lessonWidget(Object? raw) {
  final key = _text(raw);
  return supportedLabs.contains(key) ? key : null;
}

class LessonBlock {
  const LessonBlock({
    this.id,
    this.art,
    this.kind = BlockKind.paragraph,
    this.body = '',
    this.widgetKey,
    this.reference,
  });

  final String? id;
  final String? art;
  final BlockKind kind;
  final String body;
  final String? widgetKey;
  final LessonReference? reference;

  static LessonBlock? tryParse(Object? raw) {
    if (raw is String && raw.trim().isNotEmpty) {
      return LessonBlock(body: raw.trim());
    }
    if (raw is! Map) return null;
    final body = _text(raw['body'] ?? raw['text']) ?? '';
    final key = lessonWidget(raw['widget'] ?? raw['widgetKey'] ?? raw['widget_key']);
    final art = _text(raw['art'] ?? raw['hero_key'] ?? raw['hero']);
    final type = raw['kind'] ?? raw['type'];
    final source = LessonReference.tryParse(raw['reference']);
    if (body.isEmpty && key == null && source == null && art == null) return null;
    final kind = BlockKind.values.firstWhere(
      (kind) => kind.name == type,
      orElse: () => BlockKind.paragraph,
    );
    return LessonBlock(
      id: _text(raw['id']),
      art: art,
      kind: kind,
      body: body,
      widgetKey: key,
      reference: source,
    );
  }

  Map<String, Object> toJson() => {
    'id': ?id,
    'art': ?art,
    'type': kind.name,
    if (body.isNotEmpty) 'body': body,
    'widget': ?widgetKey,
    'reference': ?reference?.toJson(),
  };
}

/// A published step can be as small as {id, label, hero_key, text, interaction}.
/// Richer steps may add blocks, a plain-language hint and a deeper explanation.
/// Visuals are local identifiers only. Unknown widgets are never executed.
class LessonPage {
  const LessonPage(this.id, this.label, this.blocks, {this.heroKey, this.simple, this.deeper});
  final String id;
  final String label;
  final String? heroKey;
  final String? simple;
  final String? deeper;
  final List<LessonBlock> blocks;

  static List<LessonPage> parseList(Object? raw) {
    if (raw is! List) return const [];
    final result = <LessonPage>[];
    final ids = <String>{};
    for (final (i, step) in raw.take(20).indexed) {
      if (step is! Map) continue;
      final id = _text(step['id']) ?? 'step-${i + 1}';
      final hero = _text(step['hero_key'] ?? step['hero'] ?? step['art']);
      final content = _text(step['body'] ?? step['text']);
      final widget = lessonWidget(step['interaction'] ?? step['widget'] ?? step['widget_key']);
      final blocks = [
        if (content != null) LessonBlock(body: content),
        ...parseLessonItems(step['blocks'], LessonBlock.tryParse, limit: 12),
        if (widget != null) LessonBlock(kind: BlockKind.lab, widgetKey: widget),
      ];
      if ((blocks.isEmpty && hero == null) || !ids.add(id)) continue;
      result.add(LessonPage(
        id, _text(step['label'] ?? step['title']) ?? 'Step ${result.length + 1}',
        blocks, heroKey: hero, simple: _text(step['simple']), deeper: _text(step['deeper']),
      ));
    }
    return result;
  }

  Map<String, Object> toJson() => {
    'id': id, 'label': label, 'hero_key': ?heroKey, 'simple': ?simple, 'deeper': ?deeper,
    'blocks': blocks.map((e) => e.toJson()).toList(),
  };
}

// Retain wire compatibility with earlier published articles and cache entries.
class LessonQuestion {
  const LessonQuestion(this.prompt, this.options, this.answer, this.explanation);

  final String prompt;
  final List<String> options;
  final int answer;
  final String explanation;

  static LessonQuestion? tryParse(Object? raw) {
    if (raw is! Map) return null;
    final prompt = _text(raw['question'] ?? raw['prompt']);
    final options = raw['options'];
    final answer = raw['correct_index'] ?? raw['answer'];
    final explanation = _text(raw['explanation']);
    if (prompt == null ||
        explanation == null ||
        options is! List ||
        options.length < 2 ||
        options.length > 5 ||
        options.any((option) => _text(option) == null) ||
        answer is! int ||
        answer < 0 ||
        answer >= options.length) {
      return null;
    }
    return LessonQuestion(
      prompt,
      options.cast<String>().map((option) => option.trim()).toList(),
      answer,
      explanation,
    );
  }

  Map<String, Object> toJson() => {
    'question': prompt,
    'options': options,
    'correct_index': answer,
    'explanation': explanation,
  };
}

/// Optional source or a dated fact supplied by the lesson publisher.
class LessonReference {
  const LessonReference(this.label, this.url, {this.asOf, this.detail});

  final String label;
  final String url;
  final String? asOf;
  final String? detail;

  Uri? get uri {
    final parsed = Uri.tryParse(url);
    return parsed != null &&
            parsed.scheme == 'https' &&
            parsed.host.isNotEmpty &&
            parsed.userInfo.isEmpty
        ? parsed
        : null;
  }

  static LessonReference? tryParse(Object? raw) {
    if (raw is! Map) return null;
    final label = _text(raw['label']);
    final url = _text(raw['url']);
    final date = _text(raw['as_of']);
    final detail = _text(raw['detail']);
    if (label == null || url == null) return null;
    final asOf = date != null && DateTime.tryParse(date) != null ? date : null;
    if (detail != null && asOf == null) return null;
    final reference = LessonReference(label, url, asOf: asOf, detail: detail);
    return reference.uri == null ? null : reference;
  }

  Map<String, Object> toJson() => {
    'label': label,
    'url': url,
    'as_of': ?asOf,
    'detail': ?detail,
  };
}

List<T> parseLessonItems<T>(
  Object? raw,
  T? Function(Object?) parse, {
  required int limit,
}) => raw is List
    ? raw.map(parse).whereType<T>().take(limit).toList(growable: false)
    : const [];

String? _text(Object? value) =>
    value is String && value.trim().isNotEmpty ? value.trim() : null;
