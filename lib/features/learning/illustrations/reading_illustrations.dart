import 'dart:math' as math;

import 'package:flutter/material.dart';

import 'package:ayre_scanner/features/learning/labs/lab_memory.dart';
import 'package:ayre_scanner/features/learning/labs/lab_widgets.dart';
import 'package:ayre_scanner/features/learning/lessons/story_choice.dart';
import 'package:ayre_scanner/features/learning/widgets/learn_design.dart';
import 'package:ayre_scanner/shared/icons/ayre_icons.dart';
import 'package:ayre_scanner/shared/theme/app_theme.dart';

import 'risk_graphics.dart';

part 'research_examples.dart';
part 'share_ownership.dart';
part 'markets_and_contracts.dart';
part 'returns_and_costs.dart';

/// Each key is the same stable topic suffix used by the bundled catalogue.
Widget? readingIllustration(String key) => switch (key) {
  'exit_updates' => const _Timeline(
    heading: 'One recommendation, two dates',
    steps: [
      (
        AyreGlyph.document,
        '3 Jun · Recommendation is live',
        'The recommendation gives an entry price of ₹100. It says sales could rise if new stores open on time.',
      ),
      (
        AyreGlyph.history,
        '10 Jun · New information',
        'The company delays the store openings by six months.',
      ),
      (
        AyreGlyph.document,
        '10 Jun · Exit update',
        'The analyst closes the recommendation at ₹110. Your broker has no sell order from you, so you still own the share.',
      ),
    ],
  ),
  'rationale' => const _AnnotatedText(
    title: 'A research note, line by line',
    instruction: 'Tap each sentence to see what job it does in the argument.',
    lines: [
      (
        '“The bakery could sell more bread this quarter.”',
        'Claim',
        'The analyst expects sales to grow.',
      ),
      (
        '“Last month it signed two new cafés as customers.”',
        'Evidence',
        "The signings are a fact you can check against the company’s own announcement.",
      ),
      (
        '“Both cafés expect to begin ordering this month.”',
        'Assumption',
        'The sales estimate only works if the orders actually start when expected.',
      ),
      (
        '“If both openings slip to next quarter, the extra sales will have to wait.”',
        'What could weaken the claim',
        "If the cafés start later, there’s no longer a reason to expect those sales this quarter.",
      ),
    ],
  ),
  'potential_return' => const _DistanceAndChance(),
  'correlation' => const _PairedReturns(),
  'corporate_actions' => const _ShareChanges(0),
  'bonus_issue' => const _ShareChanges(1),
  'dividend' => const _ShareChanges(2),
  'news_gaps' => const _Timeline(
    heading: 'What happens overnight?',
    steps: [
      (
        AyreGlyph.sun,
        'When the market closes · ₹100',
        'The last trade of the day is at ₹100.',
      ),
      (
        AyreGlyph.moon,
        'After the market closes · New results',
        'The company reports an unexpected rise in costs. That changes what some buyers are willing to pay.',
      ),
      (
        AyreGlyph.sun,
        'When the market next opens · ₹94',
        'The first trade is ₹6 below the close. In this example, nobody traded at any of the prices in between.',
      ),
    ],
  ),
  'holding_styles' => const _HoldingPeriods(),
  'indices' => const _Basket(),
  'market_cap' => const _MarketCap(),
  'sectors' => const _MarketMap(),
  'call_put' => const _Contract(option: true),
  'mark_to_market' => const _DailyChange(),
  'sebi_behaviour' => const _ResearchFigures(continuous: true),
  'futures_options' => const _Contract(),
  'sebi_derivatives' => const _ResearchFigures(),
  'averaging_down' => const _AverageCost(),
  'losing_streak' => const _SameSequence(),
  'scams' => const _AnnotatedText(
    title: 'A fictional forwarded message',
    instruction: 'Tap each line to reveal a warning sign.',
    lines: [
      (
        '“All my followers earned 20% last month.”',
        'Missing information',
        'A screenshot might show only the winners, leave out charges, or have been edited.',
      ),
      (
        '“Deposit ₹2,000. Your ₹500 daily profit is guaranteed.”',
        'A promise of certainty',
        "No one can control what the market returns, so a sender can’t truly guarantee profits.",
      ),
      (
        '“Only five minutes left to join.”',
        'Time pressure',
        'A deadline leaves you less time to check the claim yourself.',
      ),
      (
        '“Send the fee to my personal account.”',
        'Payment details',
        "The name of a genuine firm can be copied. Check who you’re paying using contact details from the official register.",
      ),
    ],
  ),
  'verify_registration' => const _AnnotatedText(
    title: 'Message from “Lotus Research”',
    instruction:
        'This fictional register lists Lotus Research as a research analyst, '
        'reference 001. Its phone number ends in 84. What differs in the message?',
    lines: [
      (
        '“Lotus Research · 001”',
        'A matching name can be copied',
        "Look up the legal name and number in the official directory. The message alone can’t prove who sent it.",
      ),
      (
        '“I’ll create a plan just for you.”',
        'The service is different',
        'This register entry is for research. Personal investment advice is a different service.',
      ),
      (
        '“Call the number ending 98 to pay ₹2,000.”',
        'The phone number is different',
        "The register shows a number ending in 84. Check the request using contact details that you’ve found independently.",
      ),
    ],
  ),
  'complaints' => const _Timeline(
    heading: 'Where to take a concern',
    independentLast: true,
    steps: [
      (
        AyreGlyph.mail,
        'Start with the provider',
        'Suppose a ₹250 fee appears twice. Tell the provider what happened, and keep the receipt, the statement and the complaint number.',
      ),
      (
        AyreGlyph.report,
        'SCORES · Complaints',
        'If your complaint is eligible and still unresolved, you can file it on SEBI’s complaint portal and track the replies there.',
      ),
      (
        AyreGlyph.mail,
        'Separate route · SMART ODR',
        'Before using online dispute resolution, check who can use it and whether any fees apply.',
      ),
    ],
  ),
  'account_safety' => const _AnnotatedText(
    title: 'What would this request let someone do?',
    instruction: 'Tap a message to see the action behind it.',
    lines: [
      (
        '“Read me the code that just arrived.”',
        'One-time password',
        "That code may be what approves a login or a payment. Read the message that came with it to see what it’s for, and keep the code to yourself.",
      ),
      (
        '“Share your TPIN to update your profile.”',
        'Depository authorisation',
        "A TPIN can authorise a transfer of securities. Keep it private, and use the depository’s official process for actions you start yourself.",
      ),
      (
        '“Enter your UPI PIN to receive a refund.”',
        'Payment approval',
        "You don’t need your UPI PIN to receive money. A request to approve a payment could send money out of your account.",
      ),
    ],
  ),
  'tax_basics' => const _TaxGuide(),
  _ => null,
};
