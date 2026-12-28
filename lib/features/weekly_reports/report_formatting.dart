part of 'ayre_weekly_report.dart';

// ─── Formatting ────────────────────────────────────────────────────────────

/// One day, one month, and cross-year weeks share the same day-first style.
String formatWeekRange(
  DateTime start,
  DateTime end, {
  bool abbreviated = false,
  bool showYear = true,
  bool multiline = false,
  String separator = ' – ',
}) {
  const months = [
    'January', 'February', 'March', 'April', 'May', 'June',
    'July', 'August', 'September', 'October', 'November', 'December',
  ];
  String date(DateTime value, {required bool year}) {
    if (abbreviated) return formatDisplayDate(value, includeYear: year);
    final day = '${value.day} ${months[value.month - 1]}';
    return year ? '$day ${value.year}' : day;
  }

  final crossYear = start.year != end.year;
  final last = date(end, year: showYear || crossYear);
  if (DateUtils.isSameDay(start, end)) return last;
  if (DateUtils.isSameMonth(start, end)) {
    // On two lines, keep the day span together above the month and year.
    final endLabel = multiline ? last.replaceFirst(' ', '\n') : last;
    return '${start.day}$separator$endLabel';
  }
  final first = date(start, year: crossYear);
  return multiline ? '$first\nto $last' : '$first$separator$last';
}

String _weekdayRange(DateTime start, DateTime end) {
  const days = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
  String date(DateTime value) =>
      '${days[value.weekday - 1]}, ${formatDisplayDate(value, includeYear: false)}';
  if (DateUtils.isSameDay(start, end)) return date(start);
  return '${date(start)} – ${date(end)}';
}

String _compactRupees(num value) {
  final decimals = value == value.roundToDouble() ? 0 : 2;
  return '₹${formatPrice(value, decimals: decimals)}';
}

String _absoluteDelta(num value, {required bool percent}) {
  if (value != 0 && value.abs() < 0.01) {
    return percent ? 'less than 0.01%' : 'less than ₹0.01';
  }
  return percent
      ? '${value.abs().toStringAsFixed(2)}%'
      : _compactRupees(value.abs());
}

String _reportPercent(num value) {
  if (value != 0 && value.abs() < 0.01) {
    return value > 0 ? 'Gain <0.01%' : 'Loss <0.01%';
  }
  return formatDelta(value);
}

/// A signed rupee amount — "+₹4,200" / "−₹700". Whole-rupee amounts render
/// without decimals; anything with a fractional part keeps two, same
/// rounding [formatPrice] itself uses everywhere else.
String _formatSignedRupees(num value) {
  if (value != 0 && value.abs() < 0.01) {
    return value > 0 ? 'Gain <₹0.01' : 'Loss <₹0.01';
  }
  final sign = value > 0 ? '+' : (value < 0 ? '−' : '');
  return '$sign${_compactRupees(value.abs())}';
}
