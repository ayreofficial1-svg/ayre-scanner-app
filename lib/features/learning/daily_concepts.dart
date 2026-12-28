import 'package:ayre_scanner/features/learning/catalog/learning_catalog.dart';

class DailyConcept {
  const DailyConcept(this.topic, this.headline);

  final String topic;
  final String headline;
}

// Spread each subject evenly around the full cycle. The midpoint of each
// lesson's slot keeps shorter paths interleaved right through the final week.
List<DailyConcept> _buildRotation() {
  final byKey = {for (final guide in guides) guide.key: guide};
  final slots = <({double position, int subject, DailyConcept concept})>[];
  for (final (index, subject) in subjects.indexed) {
    final topics = subject.order;
    for (final (i, key) in topics.indexed) {
      final guide = byKey[key]!;
      slots.add((
        position: (i + 0.5) / topics.length,
        subject: index,
        concept: DailyConcept(key, guide.title),
      ));
    }
  }
  slots.sort((a, b) {
    final order = a.position.compareTo(b.position);
    return order == 0 ? a.subject.compareTo(b.subject) : order;
  });
  return List<DailyConcept>.unmodifiable(slots.map((slot) => slot.concept));
}

final dailyConcepts = _buildRotation();

// Flutter and the native reminder use the local calendar date represented as
// a day number, so crossing a daylight-saving boundary never changes the topic.
final dailyStartDay =
    _dayNumber(DateTime.utc(2026, 12, 14)) -
    dailyConcepts.indexWhere((c) => c.topic == 'loss_recovery');

int _dayNumber(DateTime day) =>
    DateTime.utc(day.year, day.month, day.day).millisecondsSinceEpoch ~/
    Duration.millisecondsPerDay;

DailyConcept conceptFor(DateTime day) {
  final today = _dayNumber(day);
  return dailyConcepts[(today - dailyStartDay) % dailyConcepts.length];
}
