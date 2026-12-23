# Learn design review

The question that guided the revision was whether a learner could open a lesson at any point, understand the task, and choose the next action without guessing. This review covers the Flutter source, the bundled curriculum and practice cards. It draws on published guidance and research. There was no live app session or learner study.

## 1. Lesson structure

The old template gave a short warning a whole page and put an optional question inside the activity. Some readers saw that question before the full worked solution. [Cornell’s guidance on outcomes](https://teaching.cornell.edu/setting-learning-outcomes) connects the learner’s goal with the activity and assessment. [Microsoft Learn’s module structure](https://learn.microsoft.com/en-us/training/modules/identify-technical-debt/) illustrates how a knowledge check and summary can follow instruction.

The 78 bundled lessons now use five steps. The opening poses the problem. The key idea explains the rule and models it in small steps. An activity lets the learner change something or inspect evidence. The worked example brings the calculation and its limitation together. The recap offers a question before showing the takeaway. The check is optional. Published lessons keep their authored sequence.

## 2. Course navigation

The old Continue card appeared above unrelated sections. Courses and an individual path could suggest different lessons. A daily preview could displace the starting point. [Duolingo’s guided path](https://blog.duolingo.com/new-duolingo-home-screen-design/) illustrates a recommended sequence, while [edX’s resume flow](https://support.edx.org/hc/en-us/articles/360000396027-Return-to-where-you-were-working-in-a-course) retains access to the course outline.

Courses and each path share one entry card and selection rule. The card names the destination, time and saved step when available. A learner can still browse, search, open an activity directly or review a completed lesson. A prerequisite appears only where the catalog identifies a specific dependency.

## 3. Page transitions

A page turn previously triggered another entrance effect on the content. A distant jump could be disorienting, and in continuous mode a short lesson could select its final step on first layout. [W3C guidance on motion](https://www.w3.org/WAI/WCAG22/Understanding/animation-from-interactions.html) and [focus order](https://www.w3.org/WAI/WCAG22/Understanding/focus-order.html) informed the reader changes.

An adjacent page turn uses one transition. Reduced motion and distant jumps go straight to the destination. The reader guards against overlapping button-driven transitions, keeps inactive pages out of focus and announces the current step. Contents lets readers jump to a heading or switch between pages and scrolling. The same navigation controls work in both modes.

## 4. Button labels and sizing

Previously the full-width button borrowed the destination heading, including “Work it out” for a passive example. The first back arrow could cross a lesson boundary. [W3C’s consistent identification guidance](https://www.w3.org/WAI/WCAG22/Understanding/consistent-identification.html) supports stable control names. [GOV.UK button guidance](https://design-system.service.gov.uk/components/button/) recommends naming the action. [Android accessibility guidance](https://developer.android.com/guide/topics/ui/accessibility/apps) recommends a minimum 48 dp touch target.

Previous and Next move one step. The header back button leaves the lesson. Finish lesson records completion and offers the next available lesson, practice or the path. Next steps reopens those choices in the same visit. The forward button uses a 38 dp minimum visible height with Material’s padded touch target and room for text to grow.

## 5. Content organisation

Generic activity titles made the outline hard to scan. Notes, practice, suggested reading and competing next-lesson links crowded the recap. The [US Web Design System step indicator](https://designsystem.digital.gov/components/step-indicator/) separates orientation from movement. [W3C guidance on descriptive headings](https://www.w3.org/WAI/WCAG22/Techniques/general/G130) supports headings that identify the task.

Each activity now has an action heading such as “Match a bid to an offer”. The step count and highlighted position orient the reader. Notes, sources and related reading expand on request. The bookmark remains in the header. Contents includes reading preferences, note editing, practice and the path.

## 6. Explanation quality

The earlier help sheet repeated instructions about using the sheet and called extra context a precise definition. A learner entering halfway could miss the only link to a definition. [W3C’s concise text guidance](https://www.w3.org/WAI/WCAG2/supplemental/patterns/o3p05-succinct-text/) recommends one point at a time. The [NSW Centre for Education Statistics and Evaluation](https://education.nsw.gov.au/about-us/education-data-and-research/cese/publications/practical-guides-for-educators/cognitive-load-theory-in-practice) recommends worked models and reducing material that competes for attention.

Explain opens with the relevant idea. Its second level names the actual supporting material, including a worked example from an activity. Key terms are available on demand. Each step links the first occurrence of a term so a reader returning midway can reach the definition.

## 7. Worked examples and accuracy

The [Institute of Education Sciences practice guide](https://ies.ed.gov/ncee/wwc/PracticeGuide/1) recommends combining examples and problem solving and connecting concrete representations to abstract ideas. The review used that principle to compare the scenario, values, interactive controls, explanation and questions for each guide.

- **Ownership.** Holding two shares while the total rises from 100 to 200 changes the stake from 2% to 1%. The check changes the numbers so the learner has to apply the rule.
- **Correlation.** A single day of offsetting gains and losses could only show a combined result. The activity now holds one series fixed and compares four matching dates against positive, negative and zero linear relationships. The example distinguishes a short sample from a prediction. See [Penn State’s introduction to correlation](https://online.stat.psu.edu/stat200/Lesson12).
- **Order execution.** The loss example distinguishes a planned exit, an order trigger and the price available for execution. See [Investor.gov on stop and stop-limit orders](https://www.investor.gov/introduction-investing/general-resources/news-alerts/alerts-bulletins/investor-bulletins-15).
- **Financial statements and options.** The revised examples distinguish earning revenue from collecting cash and separate a premium’s intrinsic value from time value. See [SEC financial statements guidance](https://www.sec.gov/about/reports-publications/beginners-guide-financial-statements) and [Options Industry Council pricing guidance](https://www.optionseducation.org/optionsoverview/options-pricing).
- **Historical results.** The two research lessons identify the sample and period. The relevant SEBI tables are in the [profitability study, page 47](https://www.sebi.gov.in/sebi_data/attachdocs/aug-2026/1787233506209.pdf#page=47) and the [behaviour study, page 35](https://www.sebi.gov.in/sebi_data/attachdocs/aug-2026/1787233601328.pdf#page=35).

## 8. Comprehension and feedback

The old prediction prompt could repeat an answer without explaining it. A lesson practice link could open the full catalog, and a swipe could change a review date. [IES retrieval practice guidance](https://ies.ed.gov/ncee/wwc/PracticeGuide/1) supports active recall. [Butler, Godbole and Marsh](https://eric.ed.gov/?id=EJ1007933) found explanatory feedback improved performance on new inference questions in their experiments. [W3C status message guidance](https://www.w3.org/WAI/WCAG22/Understanding/status-messages.html) informs how feedback is announced.

The check and flashcards share answer choices, an explicit reveal and an explanation. Practice opens the current lesson’s cards. If the learner has answered or revealed the recap question, that card goes last. A review date is shown before a signed-in learner advances. Missed and revealed cards can be retried together. Question IDs and existing schedules are retained.

## Progress and limits

Opening a final step saves a position. Only Finish lesson records a new local completion. Existing completions remain intact. A saved caution now opens at the end of the worked example. An exact local place takes precedence over a published completion fraction, which can only estimate the step. An activity shortcut preserves any saved position until the learner moves to another step. Guests can read lessons without saving progress.

The changes were reviewed in source. Screen-reader announcements, layout at large text sizes, animation smoothness, persistence and learner outcomes remain unverified on a running device.
