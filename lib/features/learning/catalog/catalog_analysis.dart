part of 'learning_catalog.dart';

const _analysisGuides = [
  Guide(
    'fundamentals',
    'What can a share chart tell me about a business?',
    'A bakery reports a better year. What would you check to see how '
        'much it earned and what buyers paid for a share?',
    'Fundamental analysis looks at the business through its sales, '
        'expenses, assets and debts. Technical analysis studies patterns in '
        'share prices and trading volume.',
    'Use the accounts to check earnings and the chart to check prices. '
        'The two can move in different directions.',
    'revenue',
    number: 44,
    activityTitle: 'Compare profit and share price',
    scene: (
      'The bakery’s profit rose from ₹100 to ₹120. The share price started at ₹100 and ended at ₹90.',
      'Compare the changes',
    ),
    simple:
        'The accounts show what the business earned. The chart shows what '
        'buyers paid for its shares.',
    deeper:
        'A company’s report can explain why its costs went up. A chart shows '
        'what happened to the share price and how much was traded. But the '
        'chart alone can’t tell you why the costs rose.',
    study: Study.compare(
      'The same year in two records',
      [
        ('Accounts', '₹20 more profit\nUp 20%'),
        ('Share chart', '₹10 less per share\nDown 10%'),
      ],
      'The bakery earned more while buyers paid less per share. The '
          'chart alone can’t explain why.',
    ),
    prediction: 'By what percentage did each figure change?',
    activity:
        'Profit went up while the price went down. Buyers may have been '
        'hoping for even higher earnings.',
    example:
        'Annual profit rose from ₹100 to ₹120, a 20% increase. Over the same '
        'period the share price went from ₹100 to ₹90, a 10% fall. The '
        'accounts confirm the profit change. The chart alone can’t tell you '
        'why buyers paid less.',
    pitfall:
        'Buyers may have expected even faster profit growth. That’s '
        'one possible explanation to investigate.',
  ),
  Guide(
    'revenue',
    'How much of each sale does a company keep?',
    'Your bakery sells 20 cakes at ₹50 each. After paying for ingredients, '
        'other expenses and tax, what’s left?',
    'Revenue is the value of recorded sales, including those customers '
        'pay for later. In this bakery, subtract expenses and tax to get net '
        'profit. Net margin expresses that profit as a percentage of revenue.',
    'A 15% net margin means the bakery keeps ₹15 of every ₹100 in sales '
        'as profit.',
    'cash_flow',
    number: 45,
    activityTitle: 'Calculate the profit margin',
    simple: 'Start with your sales, then take away all the bills.',
    deeper:
        'If you mix up revenue with profit, you can’t see what it costs to '
        'run the business. A discount might bring in more customers and more '
        'sales, but leave you with less profit on each loaf. So compare both '
        'the total and the margin.',
    study: Study.ledger(
      'The bakery’s daily accounts',
      [
        ('Sales revenue', '20 × ₹50 = ₹1,000'),
        ('Expenses and tax', '−₹850'),
        ('Net profit', '₹150'),
      ],
      'Divide the ₹150 profit by ₹1,000 in sales to find the net margin '
          'of 15%.',
      lead: true,
    ),
    prediction:
        'At ₹1,000 in sales, how low would costs and tax need to go for '
        'a 20% net margin?',
    activity:
        'Change the expenses and tax. At ₹800, ₹200 remains and the margin is '
        '20%. At ₹850, it’s 15%. At ₹1,000, the whole amount goes towards '
        'bills and profit is zero.',
    example:
        'The bakery sells 20 cakes at ₹50 each, recording ₹1,000 in revenue. '
        'Expenses and tax total ₹850, leaving ₹150 profit. Divide ₹150 by '
        '₹1,000 and multiply by 100. The 15% net margin means it keeps ₹15 per '
        '₹100 of sales.',
    formula: 'Net margin = net profit ÷ revenue × 100',
    pitfall: 'A sale recorded today may bring in the cash only next month.',
  ),
  Guide(
    'results',
    'Sales went up, so why did profit fall?',
    'Festival orders brought the bakery ₹200 more in sales this year. '
        'Profit still fell by ₹40.',
    'Compare the same quarter in both years to account for seasonal peaks. '
        'Subtract costs from sales for each quarter, then compare the changes '
        'in rupees.',
    'Profit falls when the additional costs exceed the extra sales.',
    'cash_flow',
    number: 46,
    activityTitle: 'Compare two quarters',
    simple: 'You can sell more and still keep less, if your costs grow faster.',
    deeper:
        'Compare changes in rupees alongside percentages. Profit rising from '
        '₹2 to ₹3 is a 50% increase, yet the gain is only ₹1. The starting '
        'amount explains why a small change can produce a large percentage.',
    study: Study.compare(
      'The festival quarter',
      [
        ('Last year', '₹1,000 − ₹900\n₹100 profit'),
        ('This year', '₹1,200 − ₹1,140\n₹60 profit'),
      ],
      'Costs rose ₹240, absorbing all ₹200 of extra sales and ₹40 of '
          'the previous profit.',
      intro: 'Subtract each quarter’s costs from its sales.',
    ),
    prediction:
        'At ₹1,200 in sales, what cost would leave the same ₹100 profit '
        'as last year?',
    activity:
        'Last year, ₹1,000 in sales less ₹900 in costs left ₹100. This year’s '
        'sales are ₹1,200. At ₹1,100 of costs, the bakery earns the same ₹100 '
        'as last year. Lower costs leave more than ₹100, and higher costs '
        'leave less.',
    example:
        'Sales go up from ₹1,000 to ₹1,200, a rise of ₹200. But costs go up '
        'from ₹900 to ₹1,140, a rise of ₹240. So profit falls from ₹100 to '
        '₹60.',
    pitfall:
        'A one-time gain from selling land can lift reported profit. Look in '
        'the notes to see what the bakery earned from normal operations.',
    sources: [_statements],
  ),
  Guide(
    'balance_sheet',
    'What does a company own and what does it owe?',
    'The bakery borrows ₹100 to help pay for a new oven. As soon as '
        'the cash arrives, are the owners ₹100 richer?',
    'A balance sheet records what the business owns and owes on one date. '
        'Assets include cash and equipment. Liabilities include loans and '
        'unpaid bills. Assets minus liabilities gives the owners’ equity '
        'on the books.',
    'Borrowing cash increases both assets and liabilities by the same '
        'amount, leaving equity unchanged.',
    'debt',
    number: 47,
    activityTitle: 'Find the owners’ equity',
    simple:
        'Equity is what the owners have on paper after subtracting '
        'everything the bakery owes.',
    deeper:
        'A valuable machine counts as an asset, but it does little to pay '
        'tomorrow’s electricity bill. So it helps to separate things the '
        'company can use quickly from things that are tied up for years.',
    study: Study.compare(
      'When the ₹100 loan arrives',
      [
        ('Before', '₹1,000 − ₹400\n₹600 equity'),
        ('After', '₹1,100 − ₹500\n₹600 equity'),
      ],
      'The extra ₹100 in the bank is matched by ₹100 of new debt.',
      intro: 'Subtract liabilities from assets at each point in time.',
    ),
    prediction:
        'Now compare shops with the same ₹1,000 of assets. How much '
        'equity does a shop with ₹700 in liabilities have?',
    activity:
        'Compare two balance sheets with the same ₹1,000 of assets. One owes '
        '₹400 and shows ₹600 in equity. The other owes ₹700 and shows ₹300. '
        'You’re comparing two funding arrangements. A fresh cash loan would '
        'also change the assets.',
    example:
        'Assets of ₹1,000 less liabilities of ₹400 leave ₹600 equity. Now the '
        'bakery borrows ₹100 in cash. Assets rise to ₹1,100 and liabilities '
        'rise to ₹500. Equity remains ₹600 because both sides grew by the same '
        'amount.',
    formula: 'Assets = liabilities + equity',
    pitfall:
        'A balance sheet shows just one date, and the values in the books can '
        'differ from the price you’d get if you sold the items.',
  ),
  Guide(
    'cash_flow',
    'Can a profitable shop run out of cash?',
    'Your bakery delivers bread to a café on credit. The flour supplier '
        'wants payment today.',
    'The bakery records the sale when it delivers the bread. Until the '
        'café pays, the amount it owes is a receivable. Cash flow tracks '
        'when money actually enters or leaves the bank.',
    'Compare the delivery and payment dates. A profitable sale can '
        'still leave the bakery short of cash today.',
    'revenue',
    number: 48,
    activityTitle: 'Follow the cash',
    scene: (
      'Your bakery delivers ₹100 of bread to a café today. You pay ₹60 '
          'for supplies now. The café pays you next month.',
      'Compare profit and cash',
    ),
    simple: 'A customer can owe you money that you can’t spend yet.',
    deeper:
        'Money owed by customers is recorded as receivables. If that balance '
        'rises while cash from operations falls, check whether customers are '
        'taking longer to pay. Borrowing can temporarily hide a cash shortage.',
    study: Study.timeline(
      'One sale across two months',
      [
        (
          'Today',
          '₹100 in sales less ₹60 in supplies gives ₹40 profit. '
              'Only the ₹60 payment leaves the bank.',
        ),
        (
          'Next month',
          'The café pays ₹100. Cash rises and the customer '
              'no longer owes you anything.',
        ),
      ],
      'Across both months, cash is up ₹40. The payment settles the '
          'original sale, so you record revenue only once.',
    ),
    prediction: 'How much profit did you earn today, and how did cash change?',
    activity:
        'Your cash falls by ₹60 today, even though on paper you’ve made a '
        '₹40 profit. The café still owes you the money.',
    example:
        'You deliver ₹100 of bread in March and pay ₹60 for supplies that '
        'month. March shows ₹40 profit but a ₹60 cash outflow. The café pays '
        '₹100 in April. Cash across both months is now up ₹40, with no second '
        'sale to record.',
    pitfall:
        'A loan can put cash in the bank even when sales are weak. '
        'Check where incoming cash came from.',
  ),
  Guide(
    'pe',
    'How much am I paying for each ₹1 of profit?',
    'The bakery earned ₹1,000 for its ordinary shareholders this year. '
        'How does that compare with the ₹200 price of one share?',
    'First find basic earnings per share (EPS). Divide profit available '
        'to ordinary shareholders by the weighted average number of ordinary '
        'shares over the year. The price-to-earnings ratio (P/E) compares '
        'one share’s price with its annual EPS.',
    'Divide the share price by annual EPS. Use the same earnings period '
        'when comparing P/E ratios.',
    'roe',
    number: 49,
    activityTitle: 'Change earnings per share',
    simple: 'How much does each rupee of yearly profit cost you?',
    deeper:
        'If the share count changes, basic EPS gives each count weight '
        'according to how long it applied. For 100 shares in the first half of '
        'a year and 200 in the second half, the average is 150. An unusual '
        'one-time gain can also distort EPS.',
    study: Study.sequence(
      'From the whole bakery to one share',
      [
        ('Count the shares', 'There were 100 ordinary shares all year.'),
        ('Find annual EPS', '₹1,000 ÷ 100 = ₹10 per share.'),
        ('Find P/E', '₹200 ÷ ₹10 = 20 times earnings.'),
      ],
      'At this price, you pay ₹20 for each ₹1 of yearly earnings.',
      lead: true,
    ),
    prediction:
        'The share still costs ₹200. If EPS halves to ₹5, what happens '
        'to the P/E?',
    activity:
        'Change annual EPS from ₹10 to ₹5. The P/E rises from 20 to 40 even '
        'though the price didn’t move. Raise EPS to ₹20 and the ratio falls '
        'to 10.',
    example:
        'A ₹200 share earns ₹10 of profit per share in a year. ₹200 ÷ ₹10 '
        'gives a P/E of 20. That means you’re paying ₹20 for each ₹1 of '
        'yearly profit.',
    formula: 'P/E = share price ÷ earnings per share',
    pitfall:
        'When EPS is zero, the division is undefined. With a loss, a negative '
        'ratio can’t tell you the price paid per ₹1 of profit.',
  ),
  Guide(
    'roe',
    'How much did the owners’ equity earn?',
    'The bakery earned ₹60 this year. Its owners’ equity was ₹500 '
        'in January and ₹700 at year end. Which figure should you use?',
    'Return on equity (ROE) measures net profit as a percentage of '
        'average equity over the same period. One way to estimate that '
        'average is to take the midpoint of opening and closing equity.',
    'The same profit gives a higher ROE on a smaller equity base. Check '
        'how much the business owes, too.',
    'debt',
    number: 50,
    activityTitle: 'Compare returns on equity',
    simple: 'How much profit did the owners’ money earn?',
    deeper:
        'If the owners’ share of the money is small, or the company borrows '
        'a lot, ROE can look high even if sales haven’t improved. When '
        'equity is very small or negative, the figure becomes hard to read. '
        'So look at ROE together with debt and cash flow.',
    study: Study.ledger('One year at the bakery', [
      ('Average equity', '(₹500 + ₹700) ÷ 2'),
      ('Equity used for ROE', '₹600'),
      ('Net profit', '₹60'),
      ('Return on equity', '₹60 ÷ ₹600 = 10%'),
    ], 'The bakery earned ₹10 per ₹100 of average equity this year.'),
    prediction:
        'A second shop earns the same ₹60 on ₹300 of average equity. '
        'How do the two returns compare?',
    activity:
        'Keep profit at ₹60. Reduce average equity from ₹600 to ₹300 and ROE '
        'doubles. The shops still earned exactly the same rupees.',
    example:
        'A shop opens the year with ₹500 equity and ends with ₹700. Its '
        'average equity is ₹600. A ₹60 profit gives 10% ROE. A second shop '
        'with the same profit on ₹300 average equity earns 20% ROE.',
    formula: 'ROE = profit ÷ average equity × 100',
    pitfall:
        'A business financed mostly with debt can show a high ROE on its small '
        'equity base. Check whether its earnings can also cover interest.',
  ),
  Guide(
    'debt',
    'Can the business afford its interest?',
    'The bakery borrows ₹100 for an oven at 10% simple interest for one '
        'year. How far will its ₹30 of earnings before interest and tax go?',
    'The ₹100 borrowed is the principal. Interest is the cost of using '
        'that money. Divide earnings before interest and tax by the interest '
        'expense for the same period to measure interest coverage.',
    'Interest coverage shows how many times earnings cover interest. '
        'Repaying the principal takes cash too.',
    'balance_sheet',
    number: 51,
    activityTitle: 'Check interest coverage',
    simple: 'How many times over could the profit pay the interest?',
    deeper:
        'A payment due tomorrow needs cash. If the bakery repays ₹100 of '
        'principal from its bank account, cash and debt each fall by ₹100. '
        'That repayment reduces what it owes. It is separate from the interest '
        'expense.',
    study: Study.scale(
      'Earnings against the yearly bill',
      [
        ('Earnings before interest and tax', '₹30'),
        ('Interest on ₹100 at 10%', '₹10'),
      ],
      '₹30 ÷ ₹10 gives coverage of 3 times. The bakery still owes the '
          '₹100 principal.',
      values: [30, 10],
    ),
    prediction:
        'Keep interest at ₹10. If earnings halve to ₹15, how '
        'many times can they cover the bill?',
    activity:
        'Hold interest at ₹10 and move earnings before interest and tax from '
        '₹30 to ₹15. Coverage falls from 3 times to 1.5 times. At ₹10 it’s '
        'exactly once, and at zero there are no earnings to cover the bill.',
    example:
        'The bakery earns ₹30 before interest and tax. With ₹10 interest, '
        'coverage is ₹30 ÷ ₹10 = 3 times. If earnings fall to ₹15, coverage '
        'falls to 1.5 times. The bakery still owes the original ₹100 until it '
        'repays the principal.',
    pitfall:
        'Even with enough earnings, the bakery needs cash in the bank '
        'when payment falls due.',
  ),
];
