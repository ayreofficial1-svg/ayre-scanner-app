part of 'learning_catalog.dart';

const _mindGuides = [
  Guide(
    'behavior_scenarios',
    'How can feelings change a trade plan?',
    'Asha bought ten shares at ₹100 each. At ₹97, she wants to lower her '
        'stop loss from ₹95 to ₹90 to give the price time to recover.',
    'A loss can feel more painful than an equal gain feels good. This is '
        'loss aversion. When a change feels urgent, ask what evidence has changed '
        'and work out the cost of being wrong.',
    'Name the feeling, check the evidence and measure the change in risk.',
    'averaging_down',
    number: 52,
    activityTitle: 'Five decisions under pressure',
    simple: 'Asha’s new plan allows an extra ₹5 loss on every share.',
    deeper:
        'Time or money you’ve spent and can’t recover is a sunk cost. If you '
        'spent eight hours studying a new shop, a delay to its opening still '
        'changes the sales forecast. The hours are gone either way.',
    study: Study.scale(
      'Asha’s planned loss on ten shares',
      [('Sell at ₹95', '10 × ₹5 = ₹50'), ('Sell at ₹90', '10 × ₹10 = ₹100')],
      'Her planned loss doubles while the share price stays at ₹97.',
      intro: 'Assume each sale goes through at the chosen price, before costs.',
      values: [50, 100],
      lead: true,
    ),
    prediction: 'In each story, what changes when you try another option?',
    activity:
        'Asha can change the stop loss while the market price stays at ₹97. '
        'With no stop in place, a fall to ₹80 would leave her down ₹20 per '
        'share.\n\n'
        'Dev sees one claim forwarded up to 18 times. Trace it to the '
        'original source.\n\n'
        'Noor remembers two wins. Look back further and the record shows '
        'five wins in ten trades.\n\n'
        'Maya can’t recover the hours spent researching a shop. A delayed '
        'opening still changes her forecast.\n\n'
        'Ravi wants to recover ₹100. If the price falls ₹4, the new loss '
        'ranges from ₹40 on ten shares to ₹160 on forty.',
    example:
        'You bought ten shares at ₹100. A sale at ₹95 would lose ₹5 each, or '
        '₹50. Moving the planned exit to ₹90 doubles the planned loss to ₹100 '
        'even if the current price stays at ₹97. A gap or charges could '
        'increase the loss further.',
    pitfall:
        'A price gap can push the sale below the stop. Even if the price '
        'later recovers, the decision still exposed you to a larger loss.',
  ),
  Guide(
    'confirmation_bias',
    'Why do I keep noticing the good news?',
    'You expect a company’s profit to rise. A headline about higher sales '
        'catches your eye. How much attention do you give the footnotes?',
    'Confirmation bias means giving more weight to facts that fit your '
        'belief. Test your forecast by looking for a fact that could overturn it.',
    'Write down what would change your mind, then look for that evidence.',
    'rationale',
    number: 53,
    activityTitle: 'Read past the headline',
    scene: (
      'Your favourite company sold ₹100 more this month. A footnote says its costs rose by ₹120.',
      'Include the footnote',
    ),
    simple: 'It’s easy to skip evidence that challenges a favourite idea.',
    deeper:
        'Five articles may all quote the same announcement. Trace the story '
        'to its source, then look for independent evidence. Comparing the '
        'same figures over several months can reveal a different trend.',
    study: Study.ledger(
      'What happened to profit?',
      [
        ('Extra sales', '+₹100'),
        ('Extra costs', '−₹120'),
        ('Change in profit', '−₹20'),
      ],
      'Costs rose by more than sales, so the headline was true even as '
          'profit fell.',
    ),
    prediction:
        'How much did profit change if everything else stayed the same?',
    activity:
        'Extra sales added ₹100. Higher costs took away ₹120. That leaves '
        'profit ₹20 lower than last month.',
    example:
        'A headline reports ₹100 of extra sales. A footnote reports ₹120 of '
        'extra costs. With everything else unchanged, ₹100 − ₹120 = −₹20. The '
        'headline was accurate, yet the full report shows profit fell.',
    pitfall:
        'If one good week overshadows a poor year simply because it came '
        'last, that’s another bias called recency bias.',
  ),
  Guide(
    'averaging_down',
    'Does a lower average cost mean less risk?',
    'You paid ₹100 for one share. Now it trades at ₹80. What would buying '
        'one more share do to the ₹20 loss?',
    'Buying more below your average cost is called averaging down. Divide '
        'the total spent by the new share count to find the new average.',
    'Multiply a possible next drop by every share you would own.',
    'position_size',
    number: 54,
    activityTitle: 'Change the size of the holding',
    simple: 'Owning more shares makes each price move matter more.',
    deeper:
        'The second share costs exactly what it is worth at the moment you '
        'buy it. Adding it spreads the original ₹20 loss across two shares. '
        'Your records now show a ₹10 loss per share.',
    study: Study.compare(
      'At a market price of ₹80',
      [
        ('One share', '₹100 spent\n₹80 value'),
        ('Two shares', '₹180 spent\n₹160 value'),
      ],
      'The average falls to ₹180 ÷ 2 = ₹90 per share, but the holding is '
          'still worth ₹20 less than you paid.',
    ),
    prediction: 'Add one share. How much would a further ₹10 fall cost you?',
    activity:
        'With one extra share, a ₹10 fall costs ₹20 across the pair. Add '
        'two shares instead and the same fall costs ₹30 across all three. '
        'These amounts come on top of the original ₹20 loss.',
    example:
        'You pay ₹100 for one share and ₹80 for another. Your average cost is '
        '₹180 ÷ 2 = ₹90. At a price of ₹80 the pair is worth ₹160, still ₹20 '
        'below cost. A further ₹10 fall adds ₹20 to that loss because you now '
        'own two shares.',
    pitfall:
        'Ask why the price fell. A lower average cost won’t repair a change '
        'in the business itself.',
  ),
  Guide(
    'losing_streak',
    'Is a win due after three losses?',
    'You’ve lost ₹10 in each of three rounds. Raising the next stake to '
        '₹20 feels like a way to catch up.',
    'In a game with independent rounds and fixed odds, each round starts '
        'fresh. The previous losses have no effect on your next chance of winning.',
    'Check what the losses had in common before drawing conclusions.',
    'small_sample',
    number: 55,
    activityTitle: 'Investigate the same losing streak',
    simple: 'You can lose again, even after several losses in a row.',
    deeper:
        'Compare dates, shared news, order sizes and actual prices with the '
        'original plan. A single event could explain losses in several '
        'holdings, while a larger order might explain the size of one loss.',
    study: Study.compare(
      'If the fourth round is another loss',
      [('Stake ₹10', '₹40 lost in all'), ('Stake ₹20', '₹50 lost in all')],
      'Doubling the stake adds ₹10 to the possible loss without improving '
          'the odds.',
      intro: 'You’re already down 3 × ₹10 = ₹30.',
    ),
    prediction:
        'What would you check to tell chance, market conditions and your '
        'own decisions apart?',
    activity:
        'Chance can produce a run of losses even with fixed odds.\n\n'
        'Market conditions can change for several holdings at once. Compare '
        'the dates with major news.\n\n'
        'Your decisions can affect the damage. Compare order sizes, prices '
        'and charges with your plan.',
    example:
        'Three losses of ₹10 each leave you ₹30 down. Now you double the next '
        'amount to ₹20 to catch up. If that round also goes wrong, your total '
        'loss becomes ₹30 + ₹20 = ₹50.',
    pitfall:
        'Real trades can share risks, and market conditions can change. '
        'The game only illustrates what happens when odds stay fixed.',
  ),
  Guide(
    'outcome_bias',
    'Can a poor decision still make money?',
    'A friend says a tip was reliable because the share price rose. What '
        'could you have checked before the trade?',
    'Outcome bias means judging a decision by how it turned out. A careful '
        'choice can end badly, and a guess can pay off. Review the information '
        'available when you decided.',
    'Judge your reasons separately from your results.',
    'losing_streak',
    number: 56,
    activityTitle: 'Review a trade made on a rumour',
    scene: (
      'You bought at ₹100 after hearing a rumour. You sold at ₹110 before anyone had checked whether the story was true.',
      'Separate evidence from result',
    ),
    simple: 'A lucky result can come from a bad guess.',
    deeper:
        'Write down what you expect and what you doubt before a decision. '
        'Later, cover the result and read the original note. Would you still '
        'trust the evidence if the share had fallen?',
    study: Study.evidence('What the records can prove', [
      ('Trade record', '₹110 − ₹100 = ₹10 gained before charges.'),
      (
        'Source of the tip',
        'Nobody had checked the rumour by the time you sold.',
      ),
    ], 'The gain is real, but the price could have risen for many reasons.'),
    prediction: 'Does a gain prove that the tip was true?',
    activity:
        'The sale establishes a ₹10 gain before charges. Verifying the '
        'rumour would require a separate source, such as a company filing.',
    example:
        'Two buyers each pay ₹100 and sell at ₹110. One checked a company '
        'filing. The other relied on an unverified message. Both earned ₹10 '
        'before charges. Only their records show who checked the claim before '
        'acting.',
    pitfall:
        'Once you know the ending, it’s easy to forget the doubts you had '
        'when you made the choice.',
  ),
  Guide(
    'survivorship',
    'Who is missing from this success story?',
    'Five years after 100 shops opened, a survey asks only the owners who '
        'are still in business how much they earned.',
    'Survivorship bias creeps in when you draw conclusions about everyone '
        'who started by looking only at those who remain. Find the original '
        'list and follow each shop, including the ones that closed.',
    'Match the group you measure to the question you want to answer.',
    'sebi_derivatives',
    number: 57,
    activityTitle: 'Rebuild the survey',
    scene: (
      'A survey finds that 60 open shops earned ₹10 each. It missed '
          '40 shops that closed after losing ₹20 each.',
      'Bring back the closed shops',
    ),
    simple: 'Count the shops that shut down too.',
    deeper:
        'A survey of open shops can tell you how the survivors did. If you '
        'want to know what happened to someone starting a shop five years '
        'ago, you also need the records of those who closed.',
    study: Study.ledger(
      'All 100 shops together',
      [
        ('60 open shops', '60 × ₹10 = +₹600'),
        ('40 closed shops', '40 × −₹20 = −₹800'),
        ('Combined result', '−₹200'),
      ],
      'The survivors averaged a ₹10 gain, while the original group averaged '
          'a ₹2 loss per shop.',
    ),
    prediction: 'Did the original group gain or lose money overall?',
    activity:
        'The 60 open shops made ₹600 in total. The 40 closed shops lost ₹800. '
        'Across all 100 shops, that’s a loss of ₹200.',
    example:
        'The 60 shops still open earned ₹600 together, an average gain of ₹10. '
        'The 40 that closed lost ₹800 together. Across all 100 shops, ₹600 − '
        '₹800 = −₹200. The original group averaged a ₹2 loss per shop.',
    pitfall:
        'Closing a shop doesn’t tell you how much its owner made or lost. '
        'Use the actual records for each shop.',
  ),
  Guide(
    'myth_fact',
    'How can I test a market claim?',
    '“The share has lost half its value. It must bounce back on the next '
        'trade.” Can you imagine a different ending?',
    'Words like “must” and “always” make a claim easy to test. One '
        'plausible exception is enough to disprove a guarantee. Look for the '
        'assumption that the speaker left out.',
    'Test a confident claim with a small example where it might fail.',
    'performance_claims',
    number: 58,
    activityTitle: 'Myth or fact?',
    simple: 'Change a number or a condition and see if the claim still works.',
    deeper:
        'Watch for hidden conditions in order instructions too. A stop price '
        'determines when an order can trigger. The buyers available when it '
        'triggers affect how much you receive.',
    study: Study.timeline(
      'One possible price path',
      [
        ('Earlier', 'The share traded at ₹100.'),
        ('Now', 'It trades at ₹50, half the earlier price.'),
        (
          'Next trade',
          'The company loses a major customer and the price falls to ₹40.',
        ),
      ],
      'The claim overlooks the possibility that fresh news could push the '
          'price lower.',
      lead: true,
    ),
    prediction: 'For each claim, choose a verdict and check the reasoning.',
    activity:
        'A 10% potential return describes a target. The price may never '
        'reach it.\n\n'
        'A stop can trigger at ₹90 and a market order can sell at ₹88. A '
        'stop-limit order may stay open.\n\n'
        'After ₹100 falls to ₹50, a 50% rise takes it only to ₹75.\n\n'
        'A gain of ₹12 less ₹15 in costs leaves a ₹3 loss.\n\n'
        'Two wins in an independent game leave the next odds unchanged.\n\n'
        'A group’s promise of guaranteed profits can’t remove market risk.',
    example:
        'A share falls from ₹100 to ₹50. The company then loses a major '
        'customer and the next trade is at ₹40. This possible path is enough '
        'to disprove the claim that a steep fall guarantees an immediate '
        'recovery.',
    pitfall:
        'Showing that something can happen tells you nothing about how often '
        'it will happen.',
  ),
  Guide(
    'pretrade_checklist',
    'What might my trade plan be missing?',
    'You budget for a ₹50 loss. Your calculation assumes all five shares '
        'will sell at exactly ₹90. What if the next trade is at ₹84?',
    'A checklist helps you turn a vague concern into a question you can '
        'answer. Start with one assumption, change it and calculate the effect '
        'on the whole trade.',
    'Mark gaps in the plan and write down what you still need to check.',
    'rationale',
    number: 59,
    activityTitle: 'Check six parts of a plan',
    simple: 'Write down what you still need to find out.',
    deeper:
        'Other assumptions can change a result too. A potential gain of ₹20 '
        'with ₹8 in charges leaves ₹12. A different sale price could reduce '
        'that amount again.',
    study: Study.sequence(
      'What if the price skips my stop?',
      [
        (
          'Start with the plan',
          'Buy five shares at ₹100. Selling at ₹90 would lose 5 × ₹10 = ₹50.',
        ),
        ('Allow for a gap', 'At ₹84 the loss is ₹16 per share, or ₹80 in all.'),
        (
          'Flag the difference',
          'That’s ₹30 more than planned, before charges.',
        ),
      ],
      'One question for review is how much the sale would cost after charges.',
    ),
    prediction:
        'Which parts could you explain to someone else without guessing?',
    activity:
        'Use a real or fictional plan. Check who wrote it, what supports it '
        'and what could change your mind.\n\n'
        'Consider order prices, total risk, shared risks across holdings and '
        'any pressure to act. Mark each item as Considered or Needs review. '
        'You can save the questions in your journal.',
    example:
        'Five shares bought at ₹100 with a planned exit at ₹90 put ₹50 at risk '
        'before costs. A sale at ₹84 loses ₹16 per share, or ₹80 in total. The '
        'gap adds ₹30 to the planned loss.',
    pitfall:
        'Completing the checklist records your review. The trade still '
        'carries risk.',
  ),
  Guide(
    'trade_journal',
    'What did I expect before I knew the result?',
    'A café opens late and sales miss the forecast. A month later, will you '
        'remember what you assumed about opening day?',
    'A journal keeps your original reasoning intact. Date your forecast, '
        'record the evidence and describe any pressure you felt. Add the result '
        'later as a separate note.',
    'Compare your original forecast with the result and pick one assumption '
        'to investigate.',
    'outcome_bias',
    number: 60,
    activityTitle: 'Write a note for your future self',
    simple: 'Write down what you expect before you see the result.',
    deeper:
        'Read a few dated notes together. Which feeling came up most often '
        'this week? Compare what you did on those days with the decisions '
        'you made when you felt calm.',
    study: Study.timeline(
      'Two entries from a café journal',
      [
        ('1 June', '“I expect ₹500 in sales if both cafés open on time.”'),
        ('30 June', '“Sales reached ₹420. One café opened late.”'),
      ],
      'The notes give you a question to investigate. How much of the ₹80 '
          'shortfall came from the delay?',
      lead: true,
    ),
    prediction:
        'What do you expect to happen, and what would change your mind?',
    activity:
        'Write a sentence about a real or fictional decision. Include the '
        'reason for your forecast and, if useful, how you felt. Keep the '
        'first note when you add what happened later.\n\n'
        'For a weekly reflection, look for a feeling that appears in more '
        'than one entry and compare the decisions.\n\n'
        'Investee keeps notes in app preferences on this device for this '
        'account, without adding its own encryption. They stay here when '
        'you sign out and don’t sync across devices. Deleting an entry '
        'removes it here. Deleting your account here clears this device’s '
        'journal, and clearing app data can erase it too.',
    example:
        'Before results, you write “I expect ₹500 in sales if both cafés open '
        'on time.” Later you add “Sales were ₹420. One café opened late.” You '
        'now have an ₹80 shortfall and a specific question to investigate. How '
        'much came from the delay?',
    pitfall:
        'Keep private account details and security codes out of your notes.',
  ),
];
