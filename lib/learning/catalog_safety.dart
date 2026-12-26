part of 'learning_catalog.dart';

const _safetyGuides = [
  Guide(
    'scams',
    'How do I spot a suspicious investment offer?',
    '“Deposit ₹2,000 now and earn ₹500 every day, guaranteed.” The sender '
        'gives you five minutes to decide.',
    'A guaranteed trading profit and pressure to pay quickly are separate '
        'warning signs. Pause and check the offer through an official source '
        'you find yourself.',
    'Give yourself time to verify the sender, the claim and the payment details.',
    'impersonation',
    number: 73,
    activityTitle: 'Inspect the rest of the message',
    simple: 'Nobody can promise you a daily profit from share trading.',
    deeper:
        'A screenshot can leave out losses or charges. It also tells you '
        'little about who produced it. Trace the offer to the firm using '
        'contact details you find independently.',
    study: Study.scale(
      'How large is the promise?',
      [('Your deposit', '₹2,000'), ('Promised daily profit', '₹500')],
      '₹500 ÷ ₹2,000 = 25% of your deposit in just one day.',
      values: [2000, 500],
      lead: true,
    ),
    prediction: 'Which parts would still worry you if the promised profit were smaller?',
    activity:
        'Ask for the full record behind a screenshot of gains. The guarantee '
        'and the deadline both deserve scrutiny. If someone asks you to pay '
        'a personal account, use an independent official contact to check '
        'who should receive any payment.',
    example:
        'A group guarantees ₹500 daily on a ₹2,000 deposit. ₹500 ÷ ₹2,000 × '
        '100 = 25% every day. The promise of certainty is a warning sign even '
        'if the sender later quotes a much smaller gain.',
    pitfall: 'Even a genuine screenshot can show only the winning trades.',
    checkedOn: '2026-12-16',
    sources: [_scamCheck, _sebiRegistration],
  ),
  Guide(
    'verify_registration',
    'Does a real registration number prove who sent a message?',
    'An account asks you to pay ₹2,000. Its name and registration number '
        'match a real firm. Who can confirm whether the firm asked for the fee?',
    'A registration record identifies the firm. Anyone can copy those '
        'details into a message. Check the service being offered and confirm '
        'the request through a contact you find independently.',
    'Verify the firm, its role and the request separately.',
    'match_roles',
    number: 74,
    activityTitle: 'Examine a second request',
    simple: 'A real number can appear in a fake message.',
    deeper:
        'A research analyst registration covers research services. If a '
        'sender offers a plan tailored to your finances, check whether the '
        'provider also has the appropriate investment adviser registration.',
    study: Study.sequence(
      'Checking the ₹2,000 fee',
      [
        (
          'Find the firm',
          'Open SEBI’s register yourself. Match the number and legal name.',
        ),
        (
          'Check its role',
          'Read the registration category and current status. Is the firm listed for this service?',
        ),
        (
          'Confirm the bill',
          'Call the listed contact. In this case the firm says it sent no request.',
        ),
      ],
      'The firm was genuine, but the person asking for payment had copied its details.',
    ),
    prediction:
        'Which details match the register, and which need a separate check?',
    activity:
        'The fictional Lotus Research entry lists a Research Analyst with '
        'reference 001 and a phone number ending in 84.\n\n'
        'The sender repeats the name and number but offers a personal plan '
        'and gives a different number ending in 98. Check the service '
        'category and ask about the fee using the independently listed '
        'contact.',
    example:
        'An account using a registered firm’s name asks for a ₹2,000 fee. You '
        'call the number in the official register. The firm confirms it sent '
        'no request. The registration was real, but the fee request was '
        'fraudulent.',
    pitfall:
        'SEBI registration doesn’t mean SEBI endorses an analyst’s '
        'recommendations. Registration, exchange enlistment and NISM '
        'certification give no assurance of returns.',
    checkedOn: '2026-12-16',
    sources: [_analystRegister, _sebiRegistration, _scamCheck, _researchRoles],
  ),
  Guide(
    'impersonation',
    'Can a familiar logo hide a fake request?',
    'A renewal reminder looks just like the ones you usually get. This time '
        'it sends you to a new payment link.',
    'Phishing uses a trusted identity to trick you into paying or sharing '
        'private information. Leave the link unopened. Open the official app '
        'yourself or reach the provider through a contact you already trust.',
    'Verify an unexpected request through a channel you choose yourself.',
    'verify_registration',
    number: 75,
    activityTitle: 'Check the renewal notice',
    scene: (
      'Fictional message · “Your renewal is due today. Pay ₹500 using this new link.” It shows a logo you know.',
      'Reveal the provider’s record',
    ),
    simple: 'Anyone can copy a logo.',
    deeper:
        'An encrypted connection can still lead to a fake site. Even if the '
        'browser shows a padlock, check the address and open the official '
        'service independently.',
    study: Study.compare(
      'Two versions of the same bill',
      [('Message', '₹500 due today'), ('Official app', '₹0 due')],
      'Your subscription is active, so leave the link unopened and report '
          'the message to the provider through its official app.',
    ),
    prediction:
        'Where could you check the amount due without opening the link?',
    activity:
        'Open the official app independently. In this example the provider '
        'confirms the subscription is active and nothing is due.',
    example:
        'A “renew now” message requests ₹500. You open the provider’s app '
        'yourself and find your subscription is active with ₹0 due. Leave the '
        'message link unopened and report the request through the official '
        'app.',
    pitfall:
        'The support number printed in a suspicious message may connect '
        'you straight back to the sender.',
    checkedOn: '2026-12-16',
    sources: [_sebiRegistration, _awareness],
  ),
  Guide(
    'performance_claims',
    'What’s missing from a screenshot of winning trades?',
    'A post celebrates three wins. Before judging the result, which other '
        'trades would you want to see?',
    'Win rate tells you how often trades won. Divide wins by all trades '
        'over the same period. To find the money left over, add the gains, '
        'subtract the losses and account for costs.',
    'Ask for the full period, the size of each gain and loss, and all costs.',
    'survivorship',
    number: 76,
    activityTitle: 'Put the full record together',
    scene: (
      'A screenshot shows three gains of ₹20 each. The full record also lists a loss of ₹80.',
      'Put the missing loss back',
    ),
    simple: 'One large loss can outweigh several small wins.',
    deeper:
        'Compare records with the same start and end dates. A screenshot '
        'can show real gains while omitting other trades or the charges '
        'paid to make them.',
    study: Study.ledger(
      'Three wins in four trades',
      [
        ('Three wins', '3 × ₹20 = +₹60'),
        ('Missing loss', '−₹80'),
        ('Before costs', '−₹20'),
        ('Total charges', '−₹8'),
        ('Net result', '−₹28'),
      ],
      'The win rate was 3 ÷ 4 = 75%, yet the single loss outweighed all '
          'three gains.',
      intro: 'Suppose the four trades cost ₹8 in total.',
    ),
    prediction:
        'What’s the win rate, and did the trades make money before costs?',
    activity:
        'Three wins out of four give a 75% win rate. Subtracting ₹80 from '
        '₹60 leaves a ₹20 loss before costs. A further ₹8 in charges brings '
        'the loss to ₹28.',
    example:
        'Three wins of ₹20 and one loss of ₹80 give a 75% win rate. Yet ₹60 − '
        '₹80 leaves a ₹20 loss. If the four trades cost ₹8 in total, the net '
        'loss grows to ₹28.',
    pitfall: 'Even a full record of past results can’t guarantee future gains.',
    sources: [_awareness],
  ),
  Guide(
    'complaints',
    'Where can I take an unresolved complaint?',
    'You bought one service and see two charges. What details would help '
        'the provider trace the extra payment?',
    'Start with the provider’s grievance contact and keep the reply and '
        'reference number. SEBI’s SCORES portal lets you file and track eligible '
        'unresolved complaints. SMART ODR offers a separate online process for '
        'eligible disputes.',
    'Keep the evidence, your complaint and the provider’s reply together.',
    'verify_registration',
    number: 77,
    activityTitle: 'Follow the complaint',
    simple: 'Keep a copy of the bill, your complaint and the reply.',
    deeper:
        'Identify who charged you before writing. A research subscription '
        'query goes to the research provider. A brokerage charge goes to the '
        'broker. Include the relevant dates and any earlier correspondence.',
    study: Study.evidence(
      'A duplicate charge',
      [
        ('Invoice', 'One service at ₹250.'),
        ('Statement', 'Two debits of ₹250 each, for a total of ₹500.'),
        (
          'Your complaint',
          '“I paid ₹500 for one ₹250 service. Please review the extra ₹250.”',
        ),
      ],
      'Attach the invoice and both transaction references so the provider '
          'can match the payments.',
      lead: true,
    ),
    prediction:
        'If the provider’s reply leaves the issue open, what can you do next?',
    activity:
        'Explain the extra ₹250 to the provider’s grievance team. Save your '
        'complaint and reference number.\n\n'
        'For an eligible unresolved complaint, use SEBI’s SCORES portal to '
        'file the details and follow the replies.\n\n'
        'SMART ODR is a separate option for eligible disputes. Check its '
        'deadlines, conditions and possible fees.',
    example:
        'The invoice shows ₹250. Two ₹250 debits total ₹500. The disputed '
        'difference is ₹500 − ₹250 = ₹250. Include the two transaction '
        'references and the invoice in your complaint.',
    pitfall:
        'SMART ODR has its own eligibility rules, deadlines and possible '
        'fees. Check the current terms before choosing that route.',
    sources: [_scores, _smartOdr],
  ),
  Guide(
    'account_safety',
    'What would I approve by entering this code?',
    'A caller offers a ₹500 refund. Your payment app says “Pay ₹500” '
        'and asks for your UPI PIN. Which way would the money move?',
    'Check the action, amount and recipient in the official service. A UPI '
        'PIN can authorise a payment. You never need to enter it to receive '
        'money. Decline unexpected payment requests.',
    'Approve only an action you started and understand in the official service.',
    'impersonation',
    number: 78,
    activityTitle: 'Decode three requests',
    simple: 'Read the payment screen to see who pays whom.',
    deeper:
        'A one-time password (OTP) can authorise a login or transaction. A '
        'depository TPIN can help authorise a transfer of shares. Keep these '
        'codes private and use the official process yourself.',
    study: Study.compare(
      'Follow the ₹500',
      [
        ('Promised refund', 'You receive ₹500'),
        ('Payment request', 'You send ₹500'),
      ],
      'The screen lists you as the payer and the caller as the recipient, '
          'so approving would take ₹500 out of your account.',
      lead: true,
    ),
    prediction:
        'What action could each caller be trying to get you to approve?',
    activity:
        'An OTP could approve a login or transaction. A depository TPIN '
        'could allow shares to move out of your demat account. A UPI PIN '
        'could authorise a payment.\n\n'
        'Keep all three private. Open the official service yourself and '
        'verify the action before entering a code.',
    example:
        'A caller promises ₹500 back. Your payment screen lists you as the '
        'payer and the caller as the recipient. Approving would reduce your '
        'balance by ₹500. Decline and check the refund through the provider’s '
        'official service.',
    pitfall:
        'Even if someone knows your account details, never read out an OTP, '
        'depository TPIN or UPI PIN.',
    sources: [_awareness, _payments, _dematApproval],
  ),
];
