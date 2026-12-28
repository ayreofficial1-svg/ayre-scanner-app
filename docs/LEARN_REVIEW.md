# Learn design review

This review covers the 78 lessons in the bundled Flutter catalogue, the seven paths, their activity entry points and both reading modes. It draws on public learning materials, product documentation, studies and accessibility guidance consulted before editing. Product examples show design choices. The studies help explain when those choices might help. Neither establishes a learning outcome for Investee.

## What changed for readers

- **Find the next lesson.** Courses and the selected path use the same suggested lesson and saved place. Each path names a learning outcome and shows completion alongside progress. Topic headings break up long lists. A daily preview uses a smaller illustration so the question appears sooner.
- **Follow an example.** The previous five steps separated the opening question, explanation, activity, worked case and recap. Continuous reading is now the default when there is no saved preference. Pages remain available in Contents. In both modes the case, figures and interpretation stay together. A narrow screen can scroll within a section.
- **Try a decision.** Sixteen short lessons start with the situation, a prediction and a way to reveal the working in place. The remaining 62 combine the question, explanation and worked case in the opening section, then offer the activity. Some lead with a concrete case and others define a term first. The caution follows the activity.
- **Check understanding.** The last section puts an optional question before the takeaway. The reader can still use Explain, open a definition, save a note, see sources or return to practice. Opening this section alone does not earn a completion.
- **Keep earlier work.** Guide keys, numbered lessons, question identities and the original activity field prefixes stay in place. Older opening, idea and example links resolve to the first section. A saved caution goes to the activity. Old offsets can only approximate a location after content moves. A saved choice of pages or scrolling takes precedence over the default.

## Research and design decisions

### Navigation and lesson structure

[Duolingo’s home screen redesign](https://blog.duolingo.com/new-duolingo-home-screen-design/) integrates review along a recommended route. [Microsoft Learn’s cloud module](https://learn.microsoft.com/en-us/training/modules/describe-cloud-compute/) shows objectives, prerequisites and an ordered outline. [Khan Academy’s mastery model](https://support.khanacademy.org/hc/en-us/articles/115002552631-What-are-Course-and-Unit-Mastery) distinguishes course and unit achievement. Here, the primary action resumes one lesson, while the path and all-lessons list stay accessible. Progress means lessons completed. It makes no claim about mastery.

[Brilliant](https://brilliant.org/about/) couples visual problem solving with feedback. [Seeing Theory’s probability chapter](https://seeing-theory.brown.edu/basic-probability/index.html) keeps a changing experiment near the concept and notation. [Apple Education’s tutorial](https://education.apple.com/learning-center/T029312A-en_US) pairs an action with a visual. [Codecademy’s accessibility guidance](https://www.codecademy.com/article/accessibility-on-the-platform) distinguishes instructions, workspace, output and feedback. In Learn, a reader can change a price and see the result with its units, or reveal the meaning of a sentence directly below it. The activity has a specific name in Contents.

### Financial education examples

[Zerodha Varsity’s candlestick lesson](https://zerodha.com/varsity/chapter/multiple-candlestick-patterns-part-1/) ties an interpretation to particular candles. [IG Academy’s technical analysis course](https://www.ig.com/en/learn-to-trade/ig-academy/the-basics-of-technical-analysis) connects chart examples to questions. [Fidelity’s moving average guide](https://www.fidelity.com/learning-center/trading-investing/technical-analysis/technical-indicator-guide/ma) keeps definition, behaviour, caution and calculation together. [Investor.gov’s compound interest calculator](https://www.investor.gov/financial-tools-calculators/calculators/compound-interest-calculator) makes assumptions and units explicit. These examples informed the two possible price paths, labelled fields on fictional recommendations, and the distinction between a reference price and a personal fill.

### How much to show together

[Schroeder and Cenkci on spatial contiguity](https://doi.org/10.1007/s10648-018-9435-9) and [Noetel and colleagues’ overview of multimedia research](https://journals.sagepub.com/doi/10.3102/00346543211052329) support placing related material together and signalling what matters. [Rey and colleagues’ review of segmentation](https://doi.org/10.1007/s10648-018-9456-4) reports learning benefits alongside added study time. It gives no universal screen count. The reader uses changes in the learner’s task as boundaries. A new calculation line, a warning or a single definition can stay with the material it explains.

The [Institute of Education Sciences practice guide](https://ies.ed.gov/ncee/WWC/PracticeGuide/1) recommends connecting abstract and concrete representations and interleaving worked examples with problems. [Barbieri and colleagues](https://doi.org/10.1007/s10648-023-09745-1) review worked examples in mathematics. [Alfieri and colleagues](https://www.tandfonline.com/doi/full/10.1080/00461520.2013.775712) examine case comparison. The layout follows the operation. A running calculation has aligned amounts and a total. A choice has matched alternatives. A sequence numbers actions, a timeline preserves dates, a scale compares magnitudes and an evidence list separates claims from supporting facts.

[Yang and colleagues on classroom quizzing](https://pubmed.ncbi.nlm.nih.gov/33683913/) and [Wisniewski and colleagues on feedback](https://pubmed.ncbi.nlm.nih.gov/32038429/) informed the short question before the recap and explanatory feedback. The learner can attempt, reveal or skip a question. Completing a lesson does not require guessing correctly.

### Type, hierarchy and access

- [Nielsen Norman Group on scanning](https://www.nngroup.com/articles/layer-cake-pattern-scanning/) and [visual hierarchy](https://www.nngroup.com/articles/principles-visual-design/) informed the descriptive headings and smaller cover art. [W3C headings and labels](https://www.w3.org/WAI/WCAG22/Understanding/headings-and-labels.html) informed semantic headings and control names.
- [USWDS typography](https://designsystem.digital.gov/components/typography/) and [table guidance](https://designsystem.digital.gov/components/table/) informed left-aligned reading copy and right-aligned figures. The reader reuses Manrope, the product’s 16-point reading style with a 1.55 line height, screen gutters, surfaces and themed colours. Tabular numerals help align rupee values.
- [GOV.UK spacing](https://design-system.service.gov.uk/styles/spacing/) and [accordion guidance](https://design-system.service.gov.uk/components/accordion/) informed the shorter gaps within an explanation and larger breaks between sections. Additional equations, walkthroughs, notes and sources can expand. The main explanation and caution remain available without opening those panels.
- [W3C reflow](https://www.w3.org/WAI/WCAG22/Understanding/reflow.html), [text spacing](https://www.w3.org/WAI/WCAG22/Understanding/text-spacing.html) and [complex images](https://www.w3.org/WAI/tutorials/images/complex/) informed stacked comparisons, wrapping definitions and text alongside charts. [Android touch guidance](https://developer.android.com/guide/topics/ui/accessibility/apps) informed 48 dp targets. These are design references. Accessibility on a device remains unverified.

### Financial context

The accounting examples distinguish profit, assets and cash using the [SEC’s financial statements guide](https://www.sec.gov/about/reports-publications/beginners-guide-financial-statements). Premium, payoff and settlement use the Options Industry Council’s [pricing overview](https://www.optionseducation.org/optionsoverview/options-pricing) and [long call example](https://www.optionseducation.org/strategies/all-strategies/long-call), plus [NSE Clearing’s settlement description](https://www.nseclearing.in/clearing-settlement/equity-derivatives/settlement-mechanism). The role and verification examples draw on [SEBI’s analyst guidance](https://investor.sebi.gov.in/research_analyst.html) and [scam indicators](https://investor.sebi.gov.in/spot-any-scam.html).

The two SEBI examples concern different populations. The [annual profitability study, page 47](https://www.sebi.gov.in/sebi_data/attachdocs/aug-2026/1787233506209.pdf#page=47) covers traders active in each year. The [trading behaviour study](https://www.sebi.gov.in/reports-and-statistics/research/aug-2026/study-trading-behaviour-of-individual-traders-in-the-equity-derivatives-segment-fy25-fy26-_103836.html) also looks at a group active across all five years. For the latter, the official landing page was available and a [text copy of table 16](https://www.scribd.com/document/1078849301/1787233601328) was consulted because the official PDF could not be read during research. The lesson retains the primary source link. Dates in the catalogue are carried over from the source material. This design review gives no regulatory sign-off.

## Lesson-by-lesson review

Each row identifies the main design choice for that lesson. The links open the corresponding catalogue source. The activity and correction appear in the same reading flow.

### [Foundations](../lib/features/learning/catalog/catalog_foundations.dart)

| No. | Lesson | Teaching decision |
| --- | --- | --- |
| 1 | How much of a company do I own? | Compare two ownership percentages for the same two shares, then vary only the total share count. |
| 2 | What changes the last traded price? | Separate a waiting bid, the standing offer and the next match on a timeline. |
| 3 | How much can I buy at the price I see? | Price the two fills separately before revealing the total cost and average price. |
| 4 | Does a busy day mean big price swings? | Put Monday and Tuesday side by side so volume and the width of the price range can disagree. |
| 5 | Where do my shares go after I buy? | Track three ordered shares through partial matching, payment and delivery. |
| 6 | Who does what in a trading app? | Contrast the report and the trade confirmation before matching each role to its job. |
| 7 | Why did my order have to wait? | Follow one limit order through a wait and partial fills, then change the order terms. |
| 8 | When will my shares arrive? | Place the weekend and the Monday holiday between Friday’s trade and Tuesday’s settlement. |
| 9 | Who gains when the price rises? | Reverse the same two prices to show the long and short results. |
| 10 | What changes when I hold a share overnight? | Compare selling at the close with holding through a lower opening price. |
| 11 | What can one candle on a chart tell me? | Show two orders of high and low that yield the same candle before changing its body and wicks. |
| 12 | Why do chart lines change when I zoom out? | Identify which lows come into view when the chart covers a longer period. |
| 13 | How can a price jump overnight? | Subtract the close from the next open, then use the close as the percentage base. |
| 14 | Why did my share fall when the index went up? | Add the two weighted changes in rupees so opposing percentage moves need not cancel. |
| 15 | How do I compare company sizes? | Pair share count with price in each column before comparing company values. |
| 16 | Why can the same news affect a whole sector? | Compare two airlines’ extra bills for the same increase in fuel price. |
| 17 | What does a regular fund payment buy? | Keep the payment constant, change the unit price and total the units purchased. |
| 18 | Did a share split halve my money? | Align the share counts and adjusted prices on either side of the split. |
| 19 | Do bonus shares make me richer? | Apply the bonus ratio to an existing holding before checking the ownership percentage. |
| 20 | What happens when I receive a dividend? | Combine the cash payment and the remaining holding before judging the overall change. |

### [Risk and money](../lib/features/learning/catalog/catalog_risk.dart)

| No. | Lesson | Teaching decision |
| --- | --- | --- |
| 21 | How much could I gain for each ₹1 at risk? | Measure the two distances from entry and show the ratio beside the adjustable levels. |
| 22 | Why did my share sell below the stop? | Follow the intended exit, gap and actual sale in time order. |
| 23 | Which came first, my stop or my target? | Hold the high and low fixed and compare two sequences that reach different exits first. |
| 24 | What does a 20% potential return mean? | Use the same target for two buyers and give each buyer a separate denominator. |
| 25 | Can one win cover two losses? | Sum one win and two losses, then change the amounts in the activity. |
| 26 | Why does losing half take a 100% gain to undo? | Start with a halving, then show why a fall to ₹25 takes a much larger gain to reverse. |
| 27 | Can two equal gains give different returns? | Hold the gain and period fixed and compare the two starting amounts. |
| 28 | How many shares fit a ₹100 risk budget? | Check the loss budget and available cash separately before choosing the share count. |
| 29 | Where did my gain go? | Use the actual fill once, then subtract charges from the gross gain. |
| 30 | What can a short winning streak hide? | Compare four flips and 100 flips in one possible sequence, then explore new samples. |
| 31 | What does an average result leave out? | Weight each possible result before comparing the average with individual outcomes. |
| 32 | Why don’t a 20% rise and a 20% fall cancel? | Carry the closing balance into the following month before comparing two growth paths. |
| 33 | What does annualised return mean? | Show where the second year’s extra ₹10 comes from and relate it to a yearly rate. |
| 34 | What if all my shares fall together? | Use the same scale for a decline in one holding and a decline across all five. |
| 35 | How closely do my shares move together? | Pair A and C by date, then keep A fixed while choosing another series. |
| 36 | Why can two gains be taxed differently? | Match each gain to the records needed to understand its tax treatment. |

### [Read the research](../lib/features/learning/catalog/catalog_research.dart)

| No. | Lesson | Teaching decision |
| --- | --- | --- |
| 37 | How do I read a recommendation card? | Compare the recommended entry with a later fill, then inspect fields on the sample card. |
| 38 | What makes a recommendation worth a closer look? | Separate confirmed orders, timing assumptions and forecast sales in a short note. |
| 39 | Who wrote this report, and what’s in it for them? | Check the analyst’s payment and the evidence for sales growth as separate questions. |
| 40 | Can careful research still turn out wrong? | Distinguish a cancelled order from a cost increase and name the metric each changes. |
| 41 | How do I read a weekly report? | Read one dated row before comparing two exits in the report walkthrough. |
| 42 | Why is my result different from the report? | Show the report and personal returns with each starting price beside its bar. |
| 43 | What does an exit update change? | Keep the analyst’s recorded exit and the unsold share visible together. |

### [Financial analysis](../lib/features/learning/catalog/catalog_analysis.dart)

| No. | Lesson | Teaching decision |
| --- | --- | --- |
| 44 | What can a share chart tell me about a business? | Contrast the bakery’s year in its accounts with the year on its share chart. |
| 45 | How much of each sale does a company keep? | Reconcile sales, costs and net profit before adjusting the margin. |
| 46 | Sales went up, so why did profit fall? | Line up corresponding festival quarters to explain how profit fell while sales rose. |
| 47 | What does a company own and what does it owe? | Show the simultaneous increase in cash and debt when a loan arrives. |
| 48 | Can a profitable shop run out of cash? | Put delivery, the supplier payment and the customer’s payment on their actual dates. |
| 49 | How much am I paying for each ₹1 of profit? | Move from annual earnings to earnings per share and then to the price multiple. |
| 50 | How much did the owners’ equity earn? | Average the opening and closing equity figures before computing the yearly return. |
| 51 | Can the business afford its interest? | Compare earnings with the interest bill and identify the principal still owed. |

### [Mind and habits](../lib/features/learning/catalog/catalog_mind.dart)

| No. | Lesson | Teaching decision |
| --- | --- | --- |
| 52 | How can feelings change a trade plan? | Show Asha’s changing planned loss while the current price stays fixed. |
| 53 | Why do I keep noticing the good news? | Put the cost footnote back beside the sales headline before interpreting profit. |
| 54 | Does a lower average cost mean less risk? | Compare the holding before and after another purchase at the lower price. |
| 55 | Is a win due after three losses? | Keep the previous losses fixed and vary the fourth stake without changing the odds. |
| 56 | Can a poor decision still make money? | Separate proof of a gain from the evidence available when the decision was made. |
| 57 | Who is missing from this success story? | Restore the closed shops to the survey before calculating the average result. |
| 58 | How can I test a market claim? | Use a further fall as a counterexample to a guaranteed recovery. |
| 59 | What might my trade plan be missing? | Carry an assumed exit and a gap scenario into a checklist of missing information. |
| 60 | What did I expect before I knew the result? | Keep the dated forecast separate from the later observation and the follow-up question. |

### [Derivatives](../lib/features/learning/catalog/catalog_derivatives.dart)

| No. | Lesson | Teaching decision |
| --- | --- | --- |
| 61 | What does a futures contract commit me to? | Contrast the two sides of one contract under the same price move. |
| 62 | Why did my futures balance change overnight? | Reconcile two daily settlements with the total change on the position. |
| 63 | What do a call and a put actually let me do? | Match each right with a favourable expiry price and deduct the buyer’s premium. |
| 64 | How do I read an option label? | Decode a short order label and distinguish it from a separately quoted premium. |
| 65 | How much of an option’s price is intrinsic value? | Separate the call’s price advantage from its time value and compare the put. |
| 66 | How can a call pay out and still lose money? | Deduct the premium from a positive payoff and identify the break-even price. |
| 67 | What happens to an option as time runs out? | Hold the share price steady through three dates, then look at the at-the-money illustration. |
| 68 | Why might a call get cheaper after big news? | Compare two premiums with an unchanged share price and name the other changing inputs. |
| 69 | How can a ₹1 move in the price affect me so much? | Relate the same move to a full lot, the exposure and the deposit. |
| 70 | What might I owe at expiry? | Compare delivery and cash settlement for the same economic payoff. |
| 71 | How common were losses in SEBI’s study? | Show one trader moving into loss after charges before viewing two annual samples. |
| 72 | Who actually kept making money across five years? | Use a fictional five-year record to separate a positive total from five profitable years. |

### [Stay safe](../lib/features/learning/catalog/catalog_safety.dart)

| No. | Lesson | Teaching decision |
| --- | --- | --- |
| 73 | How do I spot a suspicious investment offer? | Translate the promised daily amount into a percentage before inspecting the forwarded message. |
| 74 | Does a real registration number prove who sent a message? | Match the firm, service and contact details independently before trusting a payment request. |
| 75 | Can a familiar logo hide a fake request? | Contrast the renewal message with the balance in the official app. |
| 76 | What’s missing from a screenshot of winning trades? | Restore the missing loss before comparing the win rate with the net amount. |
| 77 | Where can I take an unresolved complaint? | Reconcile one invoice with two debits and distinguish complaint tracking from dispute resolution. |
| 78 | What would I approve by entering this code? | Trace who would pay whom before examining requests for authorisation codes. |

## Review boundaries

The review used source inspection and independent local layout sketches. The sketches used the catalogue copy and Manrope to inspect all 78 worked examples at a 390-pixel reference width. A second pass examined lessons 9–16, 33–40 and 65–72 at 320 pixels with enlarged type and a dark palette. Separate sketches covered the home view and opening sections for ownership and liquidity. The sketches used approximate spacing and stand-ins for artwork and controls. They informed changes to equation wrapping, ledger widths, progress alignment, metadata and wording.

The app was never run, built or tested. Device rendering, gesture behaviour, screen-reader output and saved-place restoration remain unverified. A published edition can replace a bundled lesson. The reader keeps explicitly authored steps in order and combines short legacy blocks where possible. Individually reviewing a server-only edition would require its content.
