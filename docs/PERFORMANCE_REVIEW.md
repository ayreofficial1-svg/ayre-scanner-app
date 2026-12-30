# Investee performance review

This pass reduces work on the existing Flutter screens. It adds no packages. The review used source inspection only. Startup time, frame times, memory, battery impact and visual parity have yet to be measured on a device.

## Home recommendations

I compared the loading path in `ba3f558`, `863b535`, `94705b6` and `e4e4cd9` with the working tree. The existing saved preview and live request could already run together. I found no new wait for weekly reports or an extra delay in the network client. The following paths can make a difference, depending on when the user returns and what the device has saved.

| Finding | Change and limits |
| --- | --- |
| The first board request waited for the Home widget to mount. | Native Firebase setup overlaps local setup. An unchanged account no longer rewrites the owner key. After ownership and recommendation access are established, the app starts the live read and any eligible saved preview before building Home. The screen can take over that same request. There is no extra wait on the splash screen. |
| Subscribing to access changes before sign-in could start a six-second timeout too early. It could discard a valid saved feed on a slow launch. | Start the timeout only once an account is attached. Ignore results from an earlier subscription session. Keep locked access, withdrawal, verification and ownership checks in place. |
| A quick return could restart a pending read. Revision `863b535` reloaded on activation and `e4e4cd9` also deactivated Home under a detail page. | Reuse a pending request only for the same board, account, source and notification state. Refresh after a completed read, a newer alert, a publication, an explicit pull or a background return. A newer request from another board takes precedence. |
| An eligible saved copy might be visible when email verification becomes necessary. | Remove the preview and prevent an offline fallback from restoring it. A saved copy never counts as a new publication. |
| Building Home constructed the entire Learn catalogue. | Resolve the linked lessons on demand. Keep the original subject order, lesson identities, saved places and bookmark aliases. |
| The first live card started at zero opacity during a 220 ms entrance. | Keep its short rise with the text visible from the first frame. The following cards keep their stagger. A saved preview still appears without an entrance. |

The earliest available content depends on the account. A verified returning reader with a matching saved copy can see it while the server checks for changes. With no usable copy, a current response is still needed. The exact cause and size of a slowdown on a specific device cannot be determined from source alone.

## Launch and motion

The earlier Android launch background had no logo and the iOS launch image was transparent. Flutter also needed an image to decode. Android, iOS and web now show the existing mark and Manrope wordmark before Flutter draws. The Flutter splash paints the mark directly. The progress line, wording and screen duration are unchanged. Native launch colours follow the device until the saved theme loads. Android 12 and later own the icon area, which can change the logo scale slightly. See [Flutter launch screens](https://docs.flutter.dev/platform-integration/android/splash-screen) and [Android splash behaviour](https://developer.android.com/develop/ui/views/launch/splash-screen).

Motion uses the app's existing timings and reduced-motion preference. It adds no loading timers or package dependencies.

| Interaction | What moves |
| --- | --- |
| Tab change | On phones the selected icon rises into a green circle and the bar curves beneath it. Labels and touch targets stay fixed. The side rail keeps its sliding marker. |
| Change week | The new summary moves in from the older or newer side. The old figures disappear immediately. A data refresh does not replay it. |
| Learn | The leading content responds to a section change. The next flashcard and progress bar move together. The completion check responds on first completion. |
| Appearance and account | A short shift confirms a changed theme caption, text-size caption or verification status. The password eye blinks without animating field contents. |

Source review covered Home and alert navigation, startup, account and subscription changes, offline copies, report selection, Learn progress, notifications, Settings, text scaling and reduced motion. The Forest palette, Home mast and time, company-first stock labels, recommendation gauge, per-share format, Getting Started illustrations and testing controls retain their existing presentation.

## Where work was reduced

| Area | Change | Behavior retained |
| --- | --- | --- |
| Launch | Start the version lookup alongside local setup. Only device registration waits for that result. Skip unnecessary deletion calls for absent, retired feeds. | Local migrations and account isolation still precede screen access. Settings and Support receive late version updates. |
| Navigation | Share label measurements between the dock and its page clearance. Reuse dock and rail measurements across selections. Combine same-frame route notifications and rebuild the shell when Home crosses its root boundary. | Visited stacks, Android Back, reselect, notification routes and page fades remain in place. Window, font and text changes invalidate measurements. |
| Scrolling | Create tab row wrappers on demand. Reuse the current week's column measurements and summary, and each mounted recommendation's latest text overflow result. Skip unnecessary text formatting for single words and prices. | Tutorial anchors still mount eagerly. Report columns still consider collapsed rows. Company names, tickers and the recommendation gauge keep their presentation. |
| Settings and account | Listen for the preference or account field each control displays. Ordinary typing before validation and the verification countdown update fewer widgets. | Theme and text size still apply across the app. Password checks, explicit permission requests and testing controls retain their existing behavior. |
| Notifications | Separate the saved alert list from its read marker. Only delivery preferences trigger registration work among the settings switches. | Opening history still clears the bell and keeps the visit's New badges. |
| Learn | Index terms once per visited lesson step and sort glossary entries once per open screen. Separate static chart artwork and fixed controls from moving content. Reuse handle measurements during a drag. | Search ranking, explanations, chart timing, replay, scrubbing and reduced motion remain available. |
| Data | Build typed models in the existing worker for large live feeds. Reuse the weekly list after a successful read or save when its stored content and owner still match. | The one-hour report lifetime, manual refresh, server validation, access checks and live recommendation fetches remain in place. |
| Memory and background work | A single [weak reference](https://api.dart.dev/dart-core/WeakReference-class.html) lets Dart release report rows when unused. Hidden recommendation boards wait for activation or resume to retry after verification. | A missing in-memory list falls back to normal decoding. Clearing the cache also clears reuse. No additional polling is scheduled. |

## How the references informed the changes

[Awesome Flutter](https://github.com/Solido/awesome-flutter) provided the index for comparing approaches with Investee's existing components.

| Reference | Decision for Investee |
| --- | --- |
| [Provider selectors](https://github.com/rrousselGit/provider/blob/master/packages/provider/lib/src/selector.dart) | Apply the same principle of observing just the changing value with Flutter's built-in listeners. |
| [AutoRoute tab navigation](https://github.com/Milad-Akarie/auto_route_library/blob/master/auto_route/lib/src/router/widgets/auto_tabs_router.dart) | Keep the existing lazy navigators and reduce the work around them when a tab or route changes. |
| [Super Sliver List](https://github.com/superlistapp/super_sliver_list) and [Staggered Animations](https://github.com/The-ring-io/flutter_staggered_animations) | Retain Flutter's lazy lists and the existing first-appearance behavior. Avoid new row-height estimates or replaying animations as rows return. |
| [Simple Animations](https://github.com/felixblaschke/simple_animations), [Shimmer](https://github.com/hnvn/flutter_shimmer) and [FL Chart](https://github.com/imaNNeo/fl_chart) | Retain the current animation controllers and custom painters. Keep fixed content outside per-frame updates. Leave placeholders and the stock speedometer untouched. |
| [Cached Network Image](https://github.com/Baseflow/flutter_cached_network_image) and [Flutter asset sizing](https://api.flutter.dev/flutter/widgets/Image/Image.asset.html) | Stock logos already use a shared local manifest and size-aware decoding. A network image cache would not address this path. |
| [Flutter performance practices](https://docs.flutter.dev/perf/best-practices) and [background parsing](https://docs.flutter.dev/cookbook/networking/background-parsing) | Limit rebuilds and move model conversion alongside JSON decoding at the existing 65,536-character threshold. |

## What remains unmeasured

For a future device comparison, use the same device, account, saved data and refresh rate for both revisions. Compare cold sign-in, rapid tab changes, a long report scroll, returning to Reports, a settings toggle and Learn playback. Check the two themes and three text sizes, including a change while a chart or report is open.

The [Flutter profiling guide](https://docs.flutter.dev/perf/ui-performance) and [DevTools Performance view](https://docs.flutter.dev/tools/devtools/performance) describe how to compare frame creation and drawing separately. A display refresh takes about 16.67 ms at 60 Hz, 11.11 ms at 90 Hz and 8.33 ms at 120 Hz. These are reference intervals. No frame-rate result is claimed.
