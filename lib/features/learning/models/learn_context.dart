enum LearnContext {
  recommendations(
    'Understanding recommendations',
    'Entry is the starting price.\n\n'
    'The target is where the analyst hopes the price will go.\n\n'
    'A stop loss is a plan to exit if it falls. The actual sale price can differ.',
    'recommendation_card',
    related: {
      'levels': 'Compare planned loss and gain',
      'potential_return': 'Distance to the target',
      'rationale': 'Reasons and assumptions',
    },
  ),
  reports(
    'How to read this report',
    'The outcome shows whether the analyst reported a target or stop loss hit. '
        'An unclassified outcome means a return is available without that label.\n\n'
        'The percentage shows the change from entry. The rupee amount shows '
        'the gain or loss per share before costs.\n\n'
        'Unavailable means the report didn’t supply that detail. The week ending '
        'date isn’t necessarily the date the stock was sold.',
    'weekly_report_card',
    related: {
      'personal_results': "Compare prices, sizes and costs",
      'option_label': 'Read an options contract',
    },
  ),
  registration(
    'How to verify a registration',
    'Compare the name, registration number, category and contact details '
    'with SEBI’s official register.',
    'verify_registration',
  ),
  updates(
    'Understanding recommendation alerts',
    'An exit update means the analyst has closed the recommendation. '
    'If you own the shares, you decide whether to exit (sell).',
    'exit_updates',
    related: {
      'potential_return': 'From entry to target',
    },
  );

  const LearnContext(this.title, this.summary, this.key, {this.related = const {}});
  final String title;
  final String summary;
  final String key;

  // Keep the extra explanations beside their lesson links, outside quick help.
  final Map<String, String> related;
}
