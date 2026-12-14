import '../services/market_models.dart';
import 'lesson_models.dart';

const _app = 'Using Investee';
const _math = 'Risk and returns';
const _market = 'Market basics';
const _derivatives = 'Derivatives';
const _habits = 'Trading behaviour';
const _safety = 'Investor protection';

const _sebiRegistration = LessonReference(
  'Check registration with SEBI',
  'https://investor.sebi.gov.in/Investor-support.html',
);
const _sebiProfitability = LessonReference(
  'SEBI profitability study',
  'https://www.sebi.gov.in/sebi_data/attachdocs/aug-2026/1787233506209.pdf',
  asOf: '2026-08-20',
);
const _sebiBehaviour = LessonReference(
  'SEBI trading behaviour study',
  'https://www.sebi.gov.in/sebi_data/attachdocs/aug-2026/1787233601328.pdf',
  asOf: '2026-08-20',
);

Course _lesson(
  String key,
  String title,
  String category,
  String body,
  List<LessonQuestion> questions, {
  bool lab = false,
  List<LessonReference> references = const [],
}) => Course(
  id: 'guide/$key',
  title: title,
  category: category,
  body: body,
  widgetKey: lab ? key : null,
  questions: questions,
  references: references,
);

final List<Course> bundledLessons = List.unmodifiable([
  _lesson('levels', 'Entry, stop and exit', _app,
    'The entry is the starting price used in an example. The stop is a level that marks where the idea would be reconsidered. The target exit is a level used to measure the possible gain. Drag the sliders to see how changing one level affects the distances and risk to reward. Actual prices and fills can differ.',
    const [
      LessonQuestion('Which level is the starting point for the percentages?', ['Stop', 'Entry', 'Exit'], 1, 'The example measures moves from the entry price.'),
      LessonQuestion('What happens to the planned loss per share if the stop moves farther below the same entry?', ['It gets larger', 'It stays the same', 'It always becomes zero'], 0, 'A wider distance means more planned loss per share.'),
      LessonQuestion('What does the exit level describe here?', ['A guaranteed future price', 'The time of the next announcement', 'A target used in the example'], 2, 'A target is a reference level. The market may never reach it.'),
    ], lab: true),
  _lesson('risk_win_rate', 'Risk, reward and win rate', _app,
    'Risk to reward compares what an example trade could lose with what it could gain. If the average win is R times the average loss, the break-even win rate before costs is 1 ÷ (1 + R).\n\nIllustrative example\nWith a 1 to 2 ratio, roughly one win in three offsets two losses of the same size before costs.',
    const [
      LessonQuestion('About what win rate breaks even at a 1 to 2 ratio before costs?', ['20%', '33%', '67%'], 1, 'One gain of two units balances two one-unit losses.'),
      LessonQuestion('What usually happens to the break-even win rate when costs are added?', ['It rises', 'It always falls', 'It becomes irrelevant'], 0, 'Costs reduce gains and make losses larger.'),
      LessonQuestion('What should R be based on when reviewing past results?', ['The number of trades', 'The market index level', 'The average win divided by the average loss'], 2, 'What actually happened can differ from planned levels.'),
    ], lab: true),
  _lesson('gap_stop', 'When price gaps past a stop', _app,
    'A gap happens when the next available price is well away from the previous price. If price opens below a stop in a long example, the stop may trigger at the open and a market order may fill at a worse price. A stop-limit order can go unfilled. A stop is a trigger, so the final loss can exceed the planned loss.',
    const [
      LessonQuestion('Can a stop-market order fill below its stop after a downward gap?', ['Yes', 'Only on holidays', 'It must fill exactly at the stop'], 0, 'A stop-market order seeks the next available price after it triggers.'),
      LessonQuestion('What can happen to a stop-limit order when price gaps past its limit?', ['The exchange pays the difference', 'It can remain unfilled', 'It always fills immediately'], 1, 'A limit controls the acceptable price and can prevent a fill.'),
      LessonQuestion('Which number determines the actual price in these examples?', ['The previous close alone', 'The stop level alone', 'The actual fill price'], 2, 'The fill is the price at which the order actually executes.'),
    ], lab: true),
  _lesson('price_path', 'Three possible price paths', _app,
    'The same starting levels can lead to very different outcomes. Play a fictional path to see price hit the stop, hit the exit target, or stay between them. In this simplified example the first level reached determines the result. Real orders can fill differently or go unfilled.',
    const [
      LessonQuestion('What result is shown if neither level is touched?', ['Untouched', 'Target reached', 'Stop reached'], 0, 'The path never crosses either level.'),
      LessonQuestion('Why does the order of price moves matter?', ['It changes the date added', 'A stop could be hit before a later rebound', 'It changes the stock symbol'], 1, 'A later move does not undo what happened earlier.'),
      LessonQuestion('What does this price path represent?', ['An exchange feed', 'A forecast', 'A made-up series of prices'], 2, 'It is a way to explore possible outcomes.'),
    ], lab: true),
  _lesson('recommendation_card', 'Read a recommendation card', _app,
    'A recommendation card identifies the stock and shows the analyst’s idea, price levels and publication date. Tap each field on the example card. The rationale describes the reason for the idea. The prices give it context and the date tells you when it was published.',
    const [
      LessonQuestion('Where would you look to understand the reason for the idea?', ['Date added', 'Rationale', 'Symbol'], 1, 'The rationale explains the reasoning behind the card.'),
      LessonQuestion('What does the symbol identify?', ['The stock', 'An order number', 'The holding period'], 0, 'A symbol is the short name used to identify a listed security.'),
      LessonQuestion('What does Date added tell you?', ['Your purchase date', 'A deadline to trade', 'When the recommendation was added'], 2, 'It gives context about when the analyst published the idea.'),
    ], lab: true),
  _lesson('weekly_report_card', 'Read a Weekly Report card', _app,
    'The Weekly Report records past outcomes on the reported ideas, including losing ones. A target or stop-loss outcome labels what happened. Rupee profit or loss and percentage return show the result in different units. The duration measures the time between the recorded dates and the trade label describes the example shown.',
    const [
      LessonQuestion('Does a Weekly Report only list winners?', ['Yes', 'Yes, unless a stock is suspended', 'No, it also lists losers'], 2, 'A useful report includes losses alongside gains.'),
      LessonQuestion('Which field shows a result relative to entry price?', ['Percentage return', 'Trade label', 'Duration'], 0, 'The same rupee change can mean different returns on different entry prices.'),
      LessonQuestion('What does duration describe?', ['The quantity bought', 'How long the reported idea was open', 'The size of the stop'], 1, 'Duration uses the recorded start and end dates.'),
    ], lab: true),
  _lesson('exit_updates', 'Exit calls and updates', _app,
    'A pick update changes the information about an idea already published in the app. An exit call records a closing update about an idea. Read the latest card and its dates to see what changed. These notices describe published research and do not confirm that any order was placed or filled in your account.',
    const [
      LessonQuestion('What does a pick update change?', ['Your brokerage password', 'An existing published idea', 'Your exchange settlement cycle'], 1, 'Updates refer back to a pick that was already published.'),
      LessonQuestion('Where should you check whether your own order filled?', ['Your broker’s order history', 'The title of a notice', 'The glossary'], 0, 'Your broker records actual orders and fills.'),
      LessonQuestion('What helps you tell which information is most recent?', ['The card colour', 'The stock’s logo', 'The publication and update dates'], 2, 'Dates help you put published information in order.'),
    ]),
  _lesson('rationale', 'How to read a rationale', _app,
    'Read the idea once, then ask four questions. What is the claim? What information supports it? What would weaken it? Is the information still current? A short statement can be clear and still leave important questions open. Write down the assumptions before drawing conclusions.',
    const [
      LessonQuestion('Which question helps you understand how an idea could go wrong?', ['What would weaken it?', 'How many letters are in the symbol?', 'What colour was the card?'], 0, 'Looking for contrary evidence helps you understand risk.'),
      LessonQuestion('What makes a reason easier to evaluate?', ['More confident wording', 'A clear claim with evidence', 'A promise of success'], 1, 'A specific claim can be checked against the evidence.'),
      LessonQuestion('Why check the date?', ['Dates control fills', 'Newer text is always right', 'The information may have changed'], 2, 'Old information can become less useful.'),
    ]),
  _lesson('potential_return', 'What potential return means', _app,
    'Potential return is the percentage distance from the entry to the target exit. Subtract entry from exit, divide by entry, then multiply by 100. It answers how far apart two levels are. It gives no probability of hitting the target and leaves out costs and the price you actually get.\n\nIllustrative example\nEntry ₹100 and target ₹110 are 10% apart.',
    const [
      LessonQuestion('What does the percentage measure?', ['Distance between levels', 'Chance of reaching the target', 'Number of trading days'], 0, 'The calculation uses two prices and says nothing about probability.'),
      LessonQuestion('What goes in the denominator?', ['Exit price', 'Entry price', 'Number of shares'], 1, 'The entry is the starting point for the change.'),
      LessonQuestion('What can make an actual return different?', ['The spelling of the symbol', 'The card colour', 'Fill prices and costs'], 2, 'Actual fills and costs change the result.'),
    ]),
  _lesson('loss_recovery', 'Loss and recovery', _math,
    'A percentage loss makes the amount you start from smaller. To get back to where you began, the next gain has to be a larger percentage. Divide the loss fraction by the fraction of money left to find the recovery gain.\n\nIllustrative example\nA 10% loss needs about an 11.1% gain to recover. A 50% loss needs a 100% gain.',
    const [
      LessonQuestion('How much gain restores a 50% loss?', ['25%', '50%', '100%'], 2, 'After losing half, the remaining amount must double.'),
      LessonQuestion('Why does a 10% gain fall short after a 10% loss?', ['It is measured on a smaller amount', 'The exchange rounds it away', 'Losses reset the date'], 0, 'The gain starts from the reduced balance.'),
      LessonQuestion('What happens to the recovery gain as the loss gets larger?', ['It always falls', 'It grows faster', 'It stays fixed'], 1, 'There is less money left to grow back from.'),
    ], lab: true),
  _lesson('expectancy', 'Average results and losing streaks', _math,
    'Expectancy is the average result implied by your inputs. Multiply the chance of winning by the average win, then subtract the chance of losing times the average loss. The simulator uses these same chances on 100 fictional trades. Even with a 60% chance of winning each trade, losses can arrive in a row.',
    const [
      LessonQuestion('Can a positive average include several losses in a row?', ['Yes', 'Only if the math is wrong', 'No'], 0, 'An average over many trades cannot describe the order of individual results.'),
      LessonQuestion('Which two inputs matter in addition to win rate?', ['Market hours and tax year', 'Average win and average loss', 'Symbol and expiry month'], 1, 'The size of wins and losses matters as much as their frequency.'),
      LessonQuestion('What changes each time you run the same model?', ['The assumptions you entered', 'The exchange rules', 'The random sequence of outcomes'], 2, 'The same chances can produce different runs.'),
    ], lab: true),
  _lesson('position_size', 'Position size and planned risk', _math,
    'In this example, multiply capital by the selected risk percentage to get a rupee budget. Divide the budget by the entry-to-stop distance per share and round down to whole shares. Cash available can further limit the quantity. A gap, fees or a different fill can make actual losses larger.',
    const [
      LessonQuestion('What happens if the stop distance increases while the risk budget stays the same?', ['Quantity usually falls', 'Quantity doubles automatically', 'Risk per share falls'], 0, 'A larger loss per share uses more of the same budget.'),
      LessonQuestion('Why round the example share quantity down?', ['A fraction is a tax', 'It keeps planned loss within the budget', 'It changes the stock’s price'], 1, 'Rounding up could exceed the planned amount.'),
      LessonQuestion('Which element could push loss above the planned amount?', ['A shorter stock symbol', 'A later date on the card', 'A gap through the stop'], 2, 'A worse fill can increase the loss per share.'),
    ], lab: true),
  _lesson('cost_drag', 'What costs do to a trade', _math,
    'Gross profit is the result before costs. Deduct brokerage, securities transaction tax (STT), goods and services tax (GST), stamp duty and estimated slippage to see what remains. A real trade can have other charges too. The amounts in this lesson are fictional. Actual charges depend on the broker, product and date.',
    const [
      LessonQuestion('When do you subtract costs to calculate a net result?', ['After finding the gross result', 'After a profit is guaranteed', 'Only after a losing trade'], 0, 'Both profitable and losing trades can incur costs.'),
      LessonQuestion('What does slippage mean?', ['A tax account', 'A different fill price from the one expected', 'A change in the share count'], 1, 'The actual price may differ from the expected one.'),
      LessonQuestion('Where should you check your own charges?', ['The sample sliders', 'A friend’s old screenshot', 'Your dated broker fee schedule and contract note'], 2, 'Actual costs vary and should be checked for the trade concerned.'),
    ], lab: true),
  _lesson('small_sample', 'What a short streak can hide', _math,
    'Try flipping a fair coin a few times. Several heads in a row can show up even when heads and tails have the same chance. A handful of good or bad trades can also be misleading. A larger sample gives you more to review, and conditions can change over time.',
    const [
      LessonQuestion('Do three heads prove a fair coin became biased?', ['Yes', 'No', 'Only on the first flip'], 1, 'Short streaks can happen by chance.'),
      LessonQuestion('What is the chance of tails next in this independent coin model?', ['50%', '0%', '100%'], 0, 'Earlier flips do not change the next flip in this model.'),
      LessonQuestion('What does a short winning streak tell you?', ['A strategy can never lose', 'The next result is certain', 'A few outcomes went well'], 2, 'A short run alone cannot establish a dependable edge.'),
    ], lab: true),
  _lesson('compounding', 'Compounding and drawdown', _math,
    'With compounding, each percentage change applies to the latest balance. A drawdown is how far that balance has fallen from its highest point so far. Two paths with the same final balance can feel quite different if one falls much farther along the way.',
    const [
      LessonQuestion('What balance does the next percentage apply to?', ['The original balance forever', 'The latest balance', 'The highest price of any stock'], 1, 'Compounding uses the amount you have at the time of each change.'),
      LessonQuestion('What does drawdown compare the balance with?', ['Its previous peak', 'The calendar date', 'Its next-day value'], 0, 'Drawdown measures the decline from a high already reached.'),
      LessonQuestion('Can two paths end at the same value and have different drawdowns?', ['Only when there are fees', 'Never', 'Yes'], 2, 'The route to the ending value can be different.'),
    ], lab: true),
  _lesson('diversification', 'Concentration and diversification', _math,
    'Putting all the example money into one idea makes the result depend heavily on that idea. Splitting it across five ideas can reduce the effect of one poor result. If the ideas move together, they can still all fall. This lesson compares that kind of exposure using fictional outcomes.',
    const [
      LessonQuestion('What can spreading the same amount across several ideas reduce?', ['The effect of one idea’s loss', 'All possible losses', 'The number of companies listed on an exchange'], 0, 'Each idea then represents less of the whole.'),
      LessonQuestion('What if all five ideas move together?', ['They must make a profit', 'They can still all lose value', 'Their prices stop moving'], 1, 'Shared exposures matter even when the names are different.'),
      LessonQuestion('What does an equal split mean?', ['Equal results', 'An equal chance of profit for each', 'The same starting amount in each idea'], 2, 'Equal weights describe allocation, not outcomes.'),
    ], lab: true),
  _lesson('trading_day', 'From pre-open to settlement', _market,
    'Pre-open helps the exchange find an opening price. Continuous trading follows during the session, then the market closes. Settlement is the transfer of cash and securities after a trade. In a regular T+1 equity example, that happens one settlement business day after the trade date. Some trades follow different cycles. Circuit rules can limit price moves or pause trading.',
    const [
      LessonQuestion('What does T stand for in T+1?', ['Trade date', 'Tax month', 'Target price'], 0, 'T is the day the trade was made.'),
      LessonQuestion('What is transferred at settlement?', ['Only a watchlist', 'Cash and securities', 'A password'], 1, 'Settlement completes the exchange between buyer and seller.'),
      LessonQuestion('What can a market-wide circuit do?', ['Guarantee a fill', 'Erase prior trades', 'Temporarily pause trading'], 2, 'Circuit breakers can pause a market when moves reach preset levels.'),
    ], lab: true, references: const [
      LessonReference('NSE on T+0 and T+1 settlement', 'https://www.nseindia.com/products-services/t0-settlement-cycle'),
    ]),
  _lesson('order_types', 'Order types and fills', _market,
    'A market order seeks an available price. A limit order sets an acceptable price. SL usually means a stop-limit order, while SL-M typically turns into a market order after the trigger. A broker’s GTT can place an order when a condition is met. Whether it fills depends on the resulting order and market. Names and availability can vary.',
    const [
      LessonQuestion('Which order sets a price limit?', ['Market', 'Limit', 'Any order placed at noon'], 1, 'A limit order controls the acceptable price and may go unfilled.'),
      LessonQuestion('Which normally becomes a market order after its trigger?', ['SL-M', 'SL limit', 'An untriggered GTT'], 0, 'The M in SL-M stands for market.'),
      LessonQuestion('Does a triggered GTT guarantee execution?', ['Yes', 'Only when a notification arrives', 'No'], 2, 'Triggering an instruction is separate from filling the order.'),
    ], lab: true),
  _lesson('candlesticks', 'Read a candlestick', _market,
    'A candle summarises prices over a period. The open is the first price and the close is the last. The high and low show the extremes. The body connects the open and close, and the wicks extend toward the high and low.',
    const [
      LessonQuestion('What does the body show?', ['Open and close', 'High and volume', 'The settlement date'], 0, 'The body connects the opening and closing prices.'),
      LessonQuestion('Which price is the highest reached in the period?', ['Open', 'Close', 'High'], 2, 'High is the upper extreme of the candle.'),
      LessonQuestion('Can two candles look the same even if the prices moved in different orders?', ['Never', 'Yes', 'Only if both are daily candles'], 1, 'The four prices do not capture every move inside the period.'),
    ], lab: true),
  _lesson('support_trend', 'Support, resistance and trend', _market,
    'Support is an area where price has tended to stop falling. Resistance is an area where it has tended to stop rising. A trend describes the general direction of a series of prices. Move the lines on a fictional chart to see how the same data can support different interpretations.',
    const [
      LessonQuestion('What does a support area describe?', ['A guaranteed floor', 'An area where declines have paused before', 'An order from the exchange'], 1, 'A price can pass through a support area.'),
      LessonQuestion('What does an upward trend describe?', ['A general past direction', 'The exact next price', 'A promised return'], 0, 'A trend describes the path you are looking at.'),
      LessonQuestion('Why treat a line as an approximation?', ['Past prices are secret', 'A chart can only show one price', 'Real prices rarely turn at the exact same level'], 2, 'An area is often more meaningful than a single exact tick.'),
    ], lab: true),
  _lesson('corporate_actions', 'Splits, bonus shares and dividends', _market,
    'A split increases the number of shares and adjusts the price per share. A bonus issue gives eligible holders extra shares. A dividend is a distribution to shareholders. Charts and reference levels may be adjusted around these events so the before-and-after figures can be compared fairly.',
    const [
      LessonQuestion('What normally changes in a stock split?', ['Shares held and price per share', 'The investor’s password', 'The company’s revenue by the same ratio'], 0, 'The same ownership can be divided into more shares.'),
      LessonQuestion('What is a dividend?', ['An order type', 'A distribution to shareholders', 'A stop trigger'], 1, 'Companies can distribute part of their cash to eligible shareholders.'),
      LessonQuestion('Why check whether a chart is adjusted?', ['It changes where you can log in', 'It predicts all future moves', 'A price jump may reflect a corporate action'], 2, 'An adjustment helps make historical prices comparable.'),
    ]),
  _lesson('news_gaps', 'Results, news and price gaps', _market,
    'Companies publish financial results on a schedule. Other news can arrive unexpectedly, including while the market is closed. Participants may change the prices at which they are willing to trade. On reopening, the first available price can be far from the previous close. Check the original company filing before relying on a screenshot or headline.',
    const [
      LessonQuestion('When can information arrive?', ['Only during the open session', 'During or outside market hours', 'Only at settlement'], 1, 'Markets can reprice information released overnight.'),
      LessonQuestion('What creates an opening gap?', ['An opening price away from the last close', 'Two reports published on the same page', 'A new broker password'], 0, 'The first trade can be separated from the preceding close.'),
      LessonQuestion('Which is the best source for what a company announced?', ['A forwarded message', 'A cropped chart', 'The original company or exchange filing'], 2, 'The original filing provides the full context.'),
    ]),
  _lesson('holding_styles', 'Different holding periods', _market,
    'An intraday position opens and closes in the same session. Delivery means the shares settle into the account. Swing trading usually describes holding over several sessions, while positional trading describes a longer holding period. These labels describe time and settlement. They do not determine whether an idea is suitable or profitable.',
    const [
      LessonQuestion('Which describes opening and closing within one session?', ['Positional', 'Intraday', 'Delivery'], 1, 'Intraday refers to a single trading day.'),
      LessonQuestion('What does delivery describe?', ['Shares settling into the account', 'The colour of a candle', 'A phone notification'], 0, 'Delivery concerns ownership and settlement.'),
      LessonQuestion('What can a position held overnight face?', ['No price change', 'A guaranteed stop fill', 'An opening gap'], 2, 'Prices can reopen away from the previous close.'),
    ]),
  _lesson('fundamentals', 'P/E, ROE, debt and two ways to study a stock', _market,
    'P/E compares price per share with earnings per share. ROE compares profit with shareholders’ equity. Debt is money the business owes. Fundamental analysis looks at the business and its accounts. Technical analysis looks at past prices and trading activity. Each answers different questions, and neither makes an outcome certain.',
    const [
      LessonQuestion('What does P/E compare price with?', ['Earnings', 'Debt alone', 'The number of trading days'], 0, 'P/E is price divided by earnings per share.'),
      LessonQuestion('What is useful to check alongside a high ROE?', ['The logo', 'The level of debt and how equity is measured', 'The closing time'], 1, 'A small equity base or high borrowing can affect ROE.'),
      LessonQuestion('Which source is usually part of technical analysis?', ['A company’s tax return', 'A regulator registration form', 'A series of past prices'], 2, 'Technical analysis studies price and trading activity.'),
    ]),
  _lesson('indices', 'Indices, market cap and sectors', _market,
    'An index is a basket of securities used as a market reference. Nifty 50 and Sensex are examples in India. Market capitalisation is the share price times the number of outstanding shares. A sector groups businesses with similar activities. An index move can differ from the move in any one stock.',
    const [
      LessonQuestion('Which of these is an index?', ['Market cap', 'Nifty 50', 'A single brokerage account'], 1, 'Nifty 50 tracks a basket of stocks.'),
      LessonQuestion('How is market cap calculated?', ['Share price × outstanding shares', 'Share price ÷ market hours', 'Revenue minus costs'], 0, 'It is the market value of the company’s outstanding shares.'),
      LessonQuestion('What does a sector group?', ['All orders at the same price', 'All shares with the same logo', 'Businesses with related activities'], 2, 'Sector labels group firms by their business activities.'),
    ]),
  _lesson('option_label', 'Decode an option label', _derivatives,
    'A label can combine the action, expiry, strike price and option type. Tap those parts on the fictional label. CE is a call option label and PE is a put option label in the examples. A label can omit details such as the exact expiry date or lot size, which come from the contract specification.',
    const [
      LessonQuestion('What does the strike tell you?', ['The contract reference price', 'The premium the buyer paid', 'The broker’s fee'], 0, 'The strike is a contract price used to determine its payoff.'),
      LessonQuestion('What does PE mean in these labels?', ['Pre-open', 'Put option', 'Price estimate'], 1, 'PE identifies a put option.'),
      LessonQuestion('Where are the exact expiry and lot size specified?', ['In the app logo', 'In a report title alone', 'In the current contract specification'], 2, 'Shorthand labels can leave out important contract details.'),
    ], lab: true),
  _lesson('option_payoff', 'An option buyer’s payoff', _derivatives,
    'Payoff is the contract’s value at expiry. For a buyer, subtract the premium paid to find the result before fees and taxes. A long call has value above its strike and a long put below its strike. In a simple standalone option purchase the contract loss is limited to the premium before costs. Some settlement arrangements can create separate obligations.',
    const [
      LessonQuestion('What must you deduct from a buyer’s payoff to get profit before fees?', ['Expiry date', 'Premium paid', 'Strike a second time'], 1, 'The premium was paid up front.'),
      LessonQuestion('When does a call have positive payoff at expiry?', ['When the underlying finishes above strike', 'Whenever the premium is positive', 'Only when it finishes below strike'], 0, 'A call’s intrinsic value is the amount above strike, if any.'),
      LessonQuestion('Can an option have a positive payoff and still give the buyer a loss?', ['No', 'Only with a stop order', 'Yes, if the payoff is smaller than the premium'], 2, 'Payoff and profit are different measures.'),
    ], lab: true),
  _lesson('time_decay', 'Why time value can fall', _derivatives,
    'An option premium can include intrinsic value and extra value for uncertainty before expiry. Time decay describes the tendency for that extra value to shrink as expiry approaches, with other things held steady. The exercise uses a simple made-up curve. Real premiums also respond to price and expected volatility.',
    const [
      LessonQuestion('Which part is left at expiry in this example?', ['Intrinsic value, if any', 'Guaranteed time value', 'The original premium'], 0, 'There is no remaining time in the model at expiry.'),
      LessonQuestion('Does time decay mean the whole premium must fall every day?', ['Yes', 'No, other inputs can change too', 'Only when an app sends a notification'], 1, 'Price and volatility can change the premium in either direction.'),
      LessonQuestion('What does the slider model hold steady?', ['The number of users', 'The device clock', 'The other pricing inputs'], 2, 'Keeping other inputs fixed makes the effect of time easier to see.'),
    ], lab: true),
  _lesson('leverage_lots', 'Exposure, margin and lot size', _derivatives,
    'A lot is the number of units in one contract. Notional exposure is the value of those underlying units. Margin is the amount a broker or clearing system requires to hold a position. Exposure can be much larger than margin, so a small market move can be large relative to the amount set aside. Contract sizes and margin rules can change.',
    const [
      LessonQuestion('How do you find the example exposure for one lot?', ['Multiply price by units in the lot', 'Divide price by the expiry date', 'Use margin alone'], 0, 'The number of units determines the total reference value.'),
      LessonQuestion('Does margin always cap the possible loss?', ['Yes', 'No', 'Only if the symbol is an index'], 1, 'Margin is collateral. Losses in some contracts can exceed it.'),
      LessonQuestion('Where should you look for a real contract’s current lot size?', ['An old lesson', 'A guessing game', 'The current exchange contract specification'], 2, 'The official specification can change over time.'),
    ], lab: true),
  _lesson('futures_options', 'Futures, options, margin and expiry', _derivatives,
    'A futures contract creates obligations for both sides. An option gives its buyer a right under the contract, with obligations for the seller if it is exercised. Margin helps support those obligations. Mark-to-market (MTM) means updating gains and losses as prices change. Expiry is when the contract ends, under its settlement rules.',
    const [
      LessonQuestion('What does the buyer of an option receive?', ['A guaranteed profit', 'A right under the contract', 'Permanent ownership of a company'], 1, 'The right has defined terms and an expiry.'),
      LessonQuestion('What does mark-to-market do?', ['Updates the position value using market prices', 'Replaces the strike price', 'Cancels all losing trades'], 0, 'Changes in market value can affect what must be paid or received.'),
      LessonQuestion('What should you read to understand settlement?', ['The card colour', 'The order of glossary terms', 'The contract specifications'], 2, 'Cash and physical settlement rules are contract-specific.'),
    ]),
  _lesson('sebi_derivatives', 'What SEBI found about F&O losses', _derivatives,
    'SEBI’s August 2026 profitability study found that 87.7% of individual equity derivatives traders in its analysis made a net loss in FY26, compared with 90.9% in FY25 (about 91%). Net results include transaction costs.\n\nA separate SEBI study looked at people active in every year from FY22 to FY26. Within that group, 65.6% lost money in each year and 0.5% made a profit in each year. These are results for defined groups in a past period. They do not give any one person’s chance of winning.',
    const [
      LessonQuestion('What does the 87.7% figure describe?', ['The share of individuals in the FY26 analysis with net losses', 'The expected return of a trade', 'The margin required on every position'], 0, 'It is a historical share of loss-makers after costs.'),
      LessonQuestion('Which people were in the five-year comparison?', ['Every person who traded once', 'Traders active in each year from FY22 to FY26', 'Only people who made a profit'], 1, 'The comparison follows the same continuously active group.'),
      LessonQuestion('What does the 0.5% figure measure?', ['The tax on an order', 'Everyone who ever had a winning year', 'The share of that group profitable in all five years'], 2, 'It describes repeat profitability within that study group.'),
    ], references: const [_sebiProfitability, _sebiBehaviour]),
  _lesson('behavior_scenarios', 'What would you do?', _habits,
    'Price moves can make it hard to stick to a decision. Use the fictional scenarios to recognise loss aversion, fear of missing out, overconfidence, sunk cost and revenge trading. Notice how moving or removing a stop changes the plan before you learn the outcome.',
    const [
      LessonQuestion('What is fear of missing out (FOMO)?', ['Feeling pressure to join because others seem to be gaining', 'Understanding a contract’s expiry', 'Checking a source before acting'], 0, 'Social pressure can make a decision feel more urgent than it is.'),
      LessonQuestion('Which is an example of sunk-cost thinking?', ['Checking what changed', 'Staying only because you already spent time or money', 'Noting an error in your journal'], 1, 'Past spending cannot be recovered by itself.'),
      LessonQuestion('What can moving a stop farther away change?', ['The original market open', 'A past fill', 'The amount exposed to loss'], 2, 'Moving a limit in the plan changes the risk of the example.'),
    ], lab: true),
  _lesson('pretrade_checklist', 'Check an idea before using it', _habits,
    'Use the checklist to make the assumptions visible. The checks cover the source, the purpose of the example, the possible loss, costs and what could invalidate the idea. A completed checklist means the questions were considered. It does not rate the idea or tell you what to do.',
    const [
      LessonQuestion('What does checking off every item mean?', ['The trade will win', 'You considered each question', 'The price is fixed'], 1, 'The tool is a record of review, not an outcome prediction.'),
      LessonQuestion('Why include possible costs?', ['They can change the net result', 'They guarantee liquidity', 'They determine the stock’s name'], 0, 'Fees and slippage can make a result look different after costs.'),
      LessonQuestion('What should invalidate an idea in a thoughtful review?', ['A chart colour', 'The number of checks alone', 'Evidence that undermines the reason behind it'], 2, 'An idea should be evaluated against its own assumptions.'),
    ], lab: true),
  _lesson('trade_journal', 'Keep a personal trade journal', _habits,
    'Use this journal to reflect on an illustrative trade or a decision. Record what you expected, what happened and what you learned. Looking at a group of entries can reveal patterns, such as changing the plan when stressed. Your entries stay on this device in the app. Leave out passwords, account numbers and other sensitive details.',
    const [
      LessonQuestion('What is useful to record alongside the outcome?', ['The original reasoning', 'A broker password', 'An OTP'], 0, 'You can compare the decision you made with what you knew then.'),
      LessonQuestion('Why review more than one journal entry?', ['To guarantee future returns', 'To see patterns across decisions', 'To change the past results'], 1, 'Patterns are easier to see across several entries.'),
      LessonQuestion('Which detail belongs outside the journal?', ['A lesson you learned', 'A fictional price', 'Your login code'], 2, 'Credentials and one-time codes should never go in notes.'),
    ], lab: true),
  _lesson('averaging_down', 'When averaging down can hide risk', _habits,
    'Averaging down means adding units after price has fallen, lowering the average purchase cost per unit. It also increases the total amount exposed. A lower average cost can feel like progress even if the reason for the original idea has weakened. Look at the new total exposure and the current evidence separately.',
    const [
      LessonQuestion('What may happen to total exposure when more units are added?', ['It grows', 'It always falls', 'It becomes zero'], 0, 'There are more units exposed to price changes.'),
      LessonQuestion('Does a lower average cost repair a weakened rationale?', ['Always', 'No', 'Only if there are no fees'], 1, 'The rationale depends on evidence, not average purchase cost.'),
      LessonQuestion('What does averaging down change?', ['A past publication date', 'The company’s earnings', 'The average cost and quantity held'], 2, 'Buying extra units affects the mix of acquisition prices.'),
    ]),
  _lesson('losing_streak', 'Make sense of a losing streak', _habits,
    'A losing streak can occur through chance, changing conditions or problems in the way decisions were made. Review the complete record, including costs and what the plan said at the time. Separate results you could not control from choices you can learn from. A short streak alone cannot tell you which explanation is right.',
    const [
      LessonQuestion('What is a useful first step when reviewing a streak?', ['Review the full record and the plan', 'Ignore every losing result', 'Treat the next win as certain'], 0, 'The full record gives you context about outcomes and decisions.'),
      LessonQuestion('Which factor might a review uncover?', ['Guaranteed recovery', 'Changes in fills or costs', 'A fixed next outcome'], 1, 'Execution and costs can explain part of a change in results.'),
      LessonQuestion('What does a short losing streak prove by itself?', ['The market will reverse tomorrow', 'Every decision was poor', 'Very little about the underlying cause'], 2, 'Several causes can produce the same short sequence.'),
    ]),
  _lesson('scams', 'Spot scams and unsolicited tips', _safety,
    'A message promising guaranteed returns can be a warning sign. So can pressure to act immediately, requests to send money to a personal account, or a Telegram or WhatsApp group asking to install an app. A social media following, profit screenshot or claimed registration number is easy to copy. Check the person and the offer through official sources.',
    const [
      LessonQuestion('Which claim is a warning sign?', ['Guaranteed returns with no risk', 'Read the document yourself', 'Check registration independently'], 0, 'No marketing claim removes market risk.'),
      LessonQuestion('What should you do with a registration number in a forwarded message?', ['Trust it automatically', 'Match it with the official register', 'Send a login code to confirm it'], 1, 'Verify the number and identity through an independent source.'),
      LessonQuestion('Why is a profit screenshot weak evidence?', ['Screenshots show every loss', 'It verifies the sender’s registration', 'It can be edited or show only selected results'], 2, 'A screenshot does not establish accuracy, identity or track record.'),
    ], references: const [_sebiRegistration]),
  _lesson('verify_registration', 'Verify an analyst or adviser', _safety,
    'Open SEBI’s official intermediary register. Look up the legal name and registration number. Check that the entry is current, that the registration category fits the service offered, and that the contact details match. A Research Analyst (RA) publishes research. An Investment Adviser (IA) provides advice based on a client’s circumstances.',
    const [
      LessonQuestion('Which details should match the official register?', ['A profile photo only', 'Name, number, category and contact details', 'The size of the person’s audience'], 1, 'Matching multiple details helps identify the actual registered person or firm.'),
      LessonQuestion('Where should you verify registration?', ['SEBI’s official register', 'A forwarded payment link', 'An anonymous account'], 0, 'Open the official source independently.'),
      LessonQuestion('What can registration confirm?', ['A guaranteed return', 'An exact future price', 'The person or firm’s registered status and category'], 2, 'Registration identifies the regulated role.'),
    ], references: const [_sebiRegistration]),
  _lesson('match_roles', 'Who does what in the market?', _safety,
    'A broker executes client orders. A Research Analyst (RA) publishes research. An Investment Adviser (IA) provides individual advice. A portfolio manager manages a client’s portfolio under an agreement. Some businesses have more than one registration, so check which role applies to the service you are using.',
    const [
      LessonQuestion('Who normally places exchange orders on a client’s behalf?', ['Research Analyst', 'Broker', 'A news reader'], 1, 'A broker handles order execution for clients.'),
      LessonQuestion('Who gives advice tailored to a client’s goals and situation?', ['An Investment Adviser', 'An exchange’s closing auction', 'Any person in a chat group'], 0, 'Personalised advice is the Investment Adviser’s role.'),
      LessonQuestion('Which role manages a portfolio under an agreement?', ['Research Analyst', 'Broker only', 'Portfolio manager'], 2, 'Portfolio management is a distinct service.'),
    ], lab: true, references: const [_sebiRegistration]),
  _lesson('complaints', 'How to raise a complaint', _safety,
    'Start with the company or intermediary and keep copies of your messages and records. For eligible securities market complaints you can use SEBI’s SCORES portal to lodge and track a complaint. SmartODR offers online dispute resolution for eligible disputes. Open Investee’s Grievance screen for the contact details and official links.',
    const [
      LessonQuestion('Who should you normally contact first?', ['The company or intermediary concerned', 'A random message group', 'The person with the biggest following'], 0, 'Give the service provider a chance to address the problem and keep the records.'),
      LessonQuestion('What is SCORES used for?', ['Placing trades', 'Tracking eligible securities complaints', 'Storing login passwords'], 1, 'SCORES is SEBI’s complaint redress system.'),
      LessonQuestion('What does SmartODR offer?', ['Guaranteed refunds', 'Tax calculations', 'Online resolution of eligible disputes'], 2, 'SmartODR supports dispute resolution through its published process.'),
    ], references: const [
      LessonReference('SEBI’s SCORES portal', 'https://scores.sebi.gov.in/'),
      LessonReference('SEBI’s SmartODR guide', 'https://investor.sebi.gov.in/smart_orr.html'),
    ]),
  _lesson('account_safety', 'Protect OTPs, TPINs and UPI PINs', _safety,
    'An OTP is a one-time security code. A depository TPIN can authorise a securities action. A UPI PIN can authorise money leaving your account. Use those codes only in the official screen for the action you started. A caller, screen-sharing request or “receive money” link can be used to trick people into authorising something else.',
    const [
      LessonQuestion('Where should you enter an OTP for an action you started?', ['The official app or website for that action', 'A reply to a support caller', 'A public group chat'], 0, 'A code authorises an action and should stay with the intended service.'),
      LessonQuestion('What can a UPI PIN authorise?', ['A guaranteed credit', 'A payment out of your account', 'A SEBI registration check'], 1, 'Read the official payment screen and amount before authorising anything.'),
      LessonQuestion('What should you do with a request to share your TPIN?', ['Share it if the logo looks right', 'Post it in your trade journal', 'Keep it private and verify through the official service'], 2, 'A TPIN can authorise an action over securities.'),
    ]),
  _lesson('tax_basics', 'Capital gains and F&O income', _safety,
    'STCG means short-term capital gain. LTCG means long-term capital gain. For shares held as investments, the tax category depends on rules that apply to the security and how long it was held. Eligible exchange-traded F&O activity is generally dealt with as business income in India. Tax rates, definitions and filing rules depend on the tax year and your circumstances. Use official guidance for your year or ask a qualified tax professional.',
    const [
      LessonQuestion('Which detail helps distinguish STCG from LTCG?', ['How long the investment was held', 'Whether the app was open', 'The candle colour on the final day'], 0, 'The applicable holding period is part of the distinction.'),
      LessonQuestion('How is eligible exchange-traded F&O activity generally treated?', ['As a dividend', 'As business income', 'Always as a long-term capital gain'], 1, 'Derivatives and investment holdings can fall under different tax categories.'),
      LessonQuestion('What should you check before relying on a tax rate?', ['A friend’s report from another year', 'A fictional calculator input', 'Official guidance for the relevant tax year'], 2, 'Rates and rules can change between years and may depend on your situation.'),
    ], references: const [
      LessonReference('Income Tax Department guidance by tax year', 'https://www.incometax.gov.in/iec/foportal/help/all-topics/e-filing-services/objective-and-scope-new-act-faq'),
      LessonReference('Income Tax Act, 2025', 'https://www.incometax.gov.in/iec/foportal/newdownloads/income-tax-act-2025'),
    ]),
  _lesson('myth_fact', 'Market myths and facts', _habits,
    'Read the statement on each card and decide if it is a myth or a fact. Reveal the explanation, then swipe or use the buttons to move on. The cards revisit common misunderstandings about returns, stops, streaks, order fills and guaranteed-profit claims.',
    const [
      LessonQuestion('Which statement is a fact?', ['A target guarantees a return', 'A stop trigger and a fill are separate events', 'A streak guarantees the next outcome'], 1, 'After a trigger, market conditions and the order type affect the fill.'),
      LessonQuestion('What does a guaranteed-return claim deserve?', ['An independent check', 'An immediate payment', 'A shared OTP'], 0, 'Guarantees are a common warning sign in unsolicited offers.'),
      LessonQuestion('What does a short winning streak establish?', ['A certain outcome next time', 'That the position cannot lose', 'Only that some recent outcomes were wins'], 2, 'A short sample is not enough to establish an advantage.'),
    ], lab: true),
]);

Course? bundledLesson(String key) {
  for (final course in bundledLessons) {
    if (course.id == 'guide/$key') return course;
  }
  return null;
}
