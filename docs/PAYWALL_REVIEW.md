# Investee paywall design review

The subscription adds current stock recommendations, the reasoning behind them and optional alerts. The redesign gives people a way to inspect that research before choosing how often to pay. Weekly reports and Learn remain available for free.

## 1. Show the product on Home

**Lead with a fictional example.** The previous three-column price table looked different from a published pick. The new compact view uses the same candlestick divider, price formatting, colors and stop-loss shield. The full example uses the actual recommendation card. Both read the fictional Fablegrove example from Learn. Neither displays a publication date, a live recommendation or a claim about returns.

[Baymard's usability research](https://baymard.com/research-articles/highlight-saas-ui) found that abstractions made services harder to evaluate. Its research covers software websites, so the closer mobile analogues matter too. [Apple's design talk](https://developer.apple.com/videos/play/tech-talks/803/) shows how Sleep Cycle introduced paid Trends in context. [CoinStats' growth lead](https://qonversion.io/blog/subscription-app-monetization-lessons) reports that a demonstration of the actual interface outperformed their promotional video. That account supports showing the research itself. It doesn't establish a need for video.

**Name the useful difference.** People discussing [Indian equity research services](https://www.reddit.com/r/IndianStockMarket/comments/1m3qgsx/looking_for_good_equity_research_subscription/) raised concerns about stale recommendations and unclear entry prices. [Investors considering Tickertape Pro](https://www.reddit.com/r/IndianStockMarket/comments/1pwp9f2/is_tickertape_pro_worth_it_for_serious_investors/) wanted to know which paid tools they would use. Those anecdotes informed the copy about current picks, analyst reasoning and updates. They don't establish how common these concerns are.

## 2. Keep Plans easy to scan

**Put one short explanation before pricing.** A [mobile eye-tracking study of 193 interfaces](https://userinterfaces.aalto.fi/mobile-saliency/resources/mobile-saliency.pdf) found a strong bias toward text and the top left. [Nielsen Norman Group's visual design principles](https://www.nngroup.com/articles/principles-visual-design/) informed the leading headline, the spacing between groups and the prominent full charge. The Manrope type, forest green, saffron notch and lens illustration already belong to Investee. A [randomized study with 281 participants](https://www.frontiersin.org/journals/psychology/articles/10.3389/fpsyg.2023.1113842/full) links stronger aesthetics to perceived usability. It didn't measure subscription sales.

**Make the deeper preview optional.** Home's lesson remains available. From Plans, the example opens in a sheet with the analyst's rationale, full price panel and expandable risk comparison. Closing it preserves the plan choice. People returning from registration with a choice go straight to review without a second preview link. This applies [progressive disclosure](https://www.nngroup.com/articles/progressive-disclosure/) to sample detail while leaving payment terms visible. The [Strava, Fishbrain and Headspace examples](https://www.revenuecat.com/blog/growth/ugly-paywalls-conversion-testing) illustrate the value of a short decision screen.

## 3. Compare real charges

**Keep all eligible durations visible.** [Mojo](https://www.revenuecat.com/blog/growth/mojo-60-percent-arpu-growth-five-months) increased annual plan share by placing monthly behind a link. [Dark Noise](https://www.revenuecat.com/blog/engineering/how-i-successfully-migrated-my-indie-app-to-revenuecat-paywalls) reported more initial conversions and higher churn after surfacing more choices. These experiments measured different outcomes. [A meta-analysis covering 7,202 participants](https://doi.org/10.1016/j.jcps.2014.08.002) found that decision difficulty and uncertainty affect choice overload. Investee's plans share the same benefits. One explanation followed by comparable billing periods removes a redundant feature grid.

**Put the full charge first.** [Apple](https://developer.apple.com/app-store/subscriptions/) and [Google Play](https://support.google.com/googleplay/android-developer/answer/9900533?hl=en) give more weight to the amount billed than a monthly equivalent. A secondary saving appears only where the existing comparison can establish a comparable monthly baseline. Home shows a single real offer or an unambiguous monthly offer when available. India list prices are labeled as reference figures and cannot initiate a purchase.

## 4. Make consent and recovery clear

**Explicit selection precedes purchase.** The store determines eligibility, trials and introductory prices. Shared terms appear once above the list. Mixed offers explain their own schedules. Selection reveals the exact offer, charge timing and cancellation terms beside the action. A changed offer needs a fresh choice. Prepaid purchases use a distinct label. The free exit, restore, terms, privacy policy and research notice stay accessible.

[Blinkist's product lead](https://subscriptionleague.com/episode/blinkist-using-transparency-to-increase-your-conversion-rate-with-eveline-moczko) describes trial anxiety and a reminder experiment. [App users on Reddit](https://www.reddit.com/r/iosapps/comments/1s608pf/hot_take_ios_app_pricing_should_be_boring_and/) describe frustration with unclear pricing. Investee explains the transition without promising reminders. Apple's [cancellation instructions](https://support.apple.com/en-us/118428) and [billing terms](https://www.apple.com/in/legal/internet-services/itunes/in/terms-en.html) inform the Apple-specific text.

## Review and measurement

Standalone mockups at 320 and 390 logical pixels informed the compact price bands, optional illustration, shorter trial line and spacing. The layout uses wrapping controls, a check mark as well as color, and 48-pixel minimum tap targets in line with [Flutter's accessibility guidance](https://docs.flutter.dev/ui/accessibility/ui-design-and-styling). This was a visual and source review. The app was not run, built or tested. The store product ID in `lib/features/subscriptions/subscription_config.dart` remains a placeholder.

[RevenueCat's 2026 benchmark](https://www.revenuecat.com/state-of-subscription-apps) reports median day-35 download-to-paid rates of 10.7% with hard paywalls and 2.1% with freemium access. These are different groups of apps. The figures cannot predict a redesign's effect on Investee. Keeping free research available also gives returning readers a reason to revisit.

For a future experiment, compare the old and new designs with prices, eligibility and access rules held constant. Randomize by eligible account and track the first confirmed paid charge within 35 days of exposure. Separate Home, direct and registration entry points. Track support requests, refunds, first renewals and net revenue per exposed account alongside conversion. Exclude restores and testing accounts from new purchases. No analytics or experiment code was added.
