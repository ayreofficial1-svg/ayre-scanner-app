class LessonBlock {
  const LessonBlock({this.body = '', this.widgetKey});

  final String body;
  final String? widgetKey;

  static LessonBlock? tryParse(Object? raw) {
    if (raw is String && raw.trim().isNotEmpty) {
      return LessonBlock(body: raw.trim());
    }
    if (raw is! Map) return null;
    final body = _text(raw['body'] ?? raw['text']) ?? '';
    final widgetKey = _text(raw['widget']);
    if (body.isEmpty && widgetKey == null) return null;
    return LessonBlock(body: body, widgetKey: widgetKey);
  }

  Map<String, Object> toJson() => {
    if (body.isNotEmpty) 'body': body,
    'widget': ?widgetKey,
  };
}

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
