/// Shared wording for alerts shown or saved by the app.
class NotificationCopy {
  const NotificationCopy._();

  static ({String title, String body}) signal({
    required String stock,
    bool revised = false,
    num? potentialReturnPct,
  }) {
    final heading = revised ? 'Revised' : 'New';
    final body = potentialReturnPct != null && potentialReturnPct.isFinite
        ? 'Potential return · ${_percentage(potentialReturnPct)}.'
        : 'Open Recommendations for details.';
    return (title: '$heading · $stock', body: body);
  }

  static String exitTitle(String stock) =>
      stock.isEmpty ? 'Exit update' : 'Exit update · $stock';

  // Older entries store the company in the title, not in a separate field.
  static String savedSignalTitle(String title, {required bool revised}) {
    if (RegExp(
      r'^\d+ new recommendations$',
      caseSensitive: false,
    ).hasMatch(title)) {
      return title;
    }
    final stock = title
        .replaceFirst(
          RegExp(
            r'^(new|revised)( recommendation)?\s*[:·]\s*',
            caseSensitive: false,
          ),
          '',
        )
        .trim();
    final event = revised ? 'Revised' : 'New';
    return stock.isEmpty ? '$event recommendation' : '$event · $stock';
  }

  // Older pushes may have the stock only in the notification title.
  static String exitStock(
    String title, {
    String name = '',
    String symbol = '',
  }) {
    final separator = title.indexOf(RegExp('[:·]'));
    final fromTitle = separator < 0
        ? ''
        : title.substring(separator + 1).trim();
    final stock = name.isEmpty ? fromTitle : name;
    // Prefer the symbol when the full name would exceed the title budget.
    if (symbol.isNotEmpty && (stock.isEmpty || exitTitle(stock).length > 40)) {
      return symbol;
    }
    return stock;
  }

  static String exitBody(String body) => body
      .replaceAll('Exit price hit', 'Target hit')
      .replaceAll('Target reached', 'Target hit')
      .replaceAll('Stop loss reached', 'Stop loss hit')
      .replaceAll('Stop hit', 'Stop loss hit')
      .replaceAll('Open Alerts', 'Open Alert history');

  static ({String title, String body}) exitSignal({
    required String stock,
    required num profit,
    String? outcome,
  }) {
    // A gain or loss alone doesn't tell us which level was hit.
    final label = switch (outcome) {
      'target' || 'target_hit' => 'Target hit',
      'stop_loss' || 'stop_loss_hit' => 'Stop loss hit',
      _ => profit < 0 ? 'Loss' : profit > 0 ? 'Gain' : 'No change',
    };
    final amount = profit != 0 && profit.abs() < 0.01
        ? '${profit > 0 ? '↑' : '↓'} <₹0.01'
        : '${_direction(profit)}${formatRupees(profit.abs())}';
    return (
      title: exitTitle(stock),
      body:
          '$label $amount. '
          'Open Alert history for details.',
    );
  }

  static String _percentage(num value) {
    if (value != 0 && value.abs() < 0.01) {
      return value > 0 ? 'Gain <0.01%' : 'Loss <0.01%';
    }
    return '${_direction(value)}${value.abs().toStringAsFixed(2)}%';
  }

  static String _direction(num value) => value > 0
      ? '↑ +'
      : value < 0
      ? '↓ −'
      : '';

  /// `₹2,850`, `₹120.50`, `₹1,23,456` — Indian grouping, decimals only when
  /// the amount actually has paise.
  static String formatRupees(num value) {
    final negative = value < 0;
    final abs = value.abs();
    final whole = abs.truncate();
    final paise = ((abs - whole) * 100).round();
    var rupees = whole;
    var p = paise;
    if (p == 100) {
      rupees += 1;
      p = 0;
    }
    final digits = rupees.toString();
    String grouped;
    if (digits.length <= 3) {
      grouped = digits;
    } else {
      final head = digits.substring(0, digits.length - 3);
      final tail = digits.substring(digits.length - 3);
      final pairs = RegExp(r'(\d)(?=(\d\d)+$)');
      grouped = '${head.replaceAllMapped(pairs, (m) => '${m[1]},')},$tail';
    }
    final decimals = p == 0 ? '' : '.${p.toString().padLeft(2, '0')}';
    return '${negative ? '−' : ''}₹$grouped$decimals';
  }

  /// Reads a number out of a push `data` value (always a string there).
  static num? parseAmount(Object? raw) {
    if (raw == null) return null;
    return num.tryParse(raw.toString().replaceAll(',', '').trim());
  }
}
