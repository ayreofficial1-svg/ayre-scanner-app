# Investee motion and haptic feedback

This review covers the Flutter UI. The timing values are design choices for this app. They have not been measured on a device.

## What changed

| Area | Finding | Response |
| --- | --- | --- |
| Launch and introduction | A fixed splash interval could hold up a ready screen. The logo could also disappear before startup finished. | Keep the launch artwork visible only while real work is pending. Drive the onboarding indicator from the page position and pause covered artwork. |
| Presses and choices | A quick tap could resolve within one frame. Adding a checkmark could shift nearby filter chips. | Give even short taps a visible release without delaying the callback. Keep the hit area fixed, reserve checkmark space and move the switch thumb inside its track. |
| Navigation | Rapid tab changes, page pushes and sheets need different spatial cues. | Blend peer tabs, keep the previous detail page still during custom transitions and lift full-screen dialogs. Preserve native back gestures. Mute hidden tab trees and the duplicate header used for measurement. |
| Waiting and retry | Every skeleton bar could keep painting a moving gradient. A spinner could change a button’s size. | Show placeholders immediately. After 320 ms, a group shares two soft pulses, then rests. Preserve button dimensions, block repeat submission and announce busy states. Keep pull-to-refresh feedback separate from background loading. |
| Home, signals and reports | A whole report could transition at once. Swapping notes of different heights could shift content below the carousel. | Build report rows lazily, limit initial entrances, and show one date at a time. Size the carousel to the tallest of up to five notes. Drive the note positions and indicator from one interruptible animation. |
| Learning and practice | A moving scrubber could rebuild a whole diagram even when its data had not changed. Rapid updates could leave digits rolling behind the selected value. | Paint the thumb continuously, advance discrete plots by day or trade, clip retained illustrations and skip intermediate rolls. Keep the answer and its explanation visible and announce the result. |
| Account and subscription | Generic impacts could obscure the difference between a changed selection and an action result. A confirmation could disappear during an announcement. | Pair outcome feedback with visible text. Keep purchase confirmation open with a Done button when accessible navigation is on. |

## Timing and touch

The shared values live in [AppMotion](../lib/shared/theme/motion.dart). Presses take 72 ms in and 140 ms out. Controls settle in 170 ms. Tab content fades in 160 ms and its marker travels in 190 ms. Detail pages enter in 280 ms and leave in 230 ms. Sheets use 260 ms and 210 ms. Card entrances travel 5 logical pixels over 220 ms, with at most 48 ms of stagger. A first chart reveal takes 380 ms. Deliberate teaching sequences have their own playback controls.

[AppHaptics](../lib/shared/feedback/app_haptics.dart) requests native selection, success and error patterns. Selection clicks within 80 ms of the last click are discarded. Only sliders with eight or fewer intervals and no playback clock request clicks. Background refresh, animation frames, cancelled gestures and continuous scrubbing stay quiet.

**Settings → Interactions → Haptic feedback** defaults on and is stored on the device. Visual motion and tactile feedback are independent preferences. Hardware and system settings determine what is felt. Flutter maps [success](https://api.flutter.dev/flutter/services/HapticFeedback/successNotification.html) and [error](https://api.flutter.dev/flutter/services/HapticFeedback/errorNotification.html) to Android notification haptics from API 30. Earlier versions retain the visual result.

## Research behind the choices

- Nielsen Norman Group’s [motion guidance](https://www.nngroup.com/articles/animation-purpose-ux/), [timing research](https://www.nngroup.com/articles/animation-duration/) and [progress indicator guidance](https://www.nngroup.com/articles/progress-indicators/) informed immediate press feedback, shorter repeated transitions and delayed placeholder motion.
- [Apple’s iPhone gesture examples](https://developer.apple.com/videos/play/wwdc2018/803/) informed cancellation, reversal and velocity-sensitive settling. The [Material Reply case study](https://codelabs.developers.google.com/codelabs/material-motion-flutter) illustrates the distinction between switching destinations and entering detail.
- Duolingo’s [answer feedback](https://blog.duolingo.com/building-character/) and [interactive math diagrams](https://blog.duolingo.com/developing-math/) informed the small result glyph and data-driven illustrations. The existing type, palette and iconography remain the visual vocabulary.
- [Apple](https://developer.apple.com/design/human-interface-guidelines/playing-haptics) and [Android](https://developer.android.com/develop/ui/views/haptics/haptics-principles) recommend matching tactile cues to events and using them sparingly. In this app a changed choice, a saved note and a failed submission have distinct meanings.
- WCAG guidance on [interaction animation](https://www.w3.org/WAI/WCAG22/Understanding/animation-from-interactions.html) and [drag alternatives](https://www.w3.org/WAI/WCAG22/Understanding/dragging-movements.html) informed static feedback and button alternatives. The app combines Flutter’s [disableAnimations](https://api.flutter.dev/flutter/widgets/MediaQueryData/disableAnimations.html) and [Reduce Motion](https://api.flutter.dev/flutter/dart-ui/AccessibilityFeatures/reduceMotion.html) signals.
- Flutter’s [performance guidance](https://docs.flutter.dev/perf/best-practices), [CustomPainter](https://api.flutter.dev/flutter/rendering/CustomPainter-class.html), [CustomClipper](https://api.flutter.dev/flutter/rendering/CustomClipper-class.html) and [TickerMode](https://api.flutter.dev/flutter/widgets/TickerMode-class.html), together with [Android’s overdraw guidance](https://developer.android.com/topic/performance/rendering/overdraw), informed the retained chart layers, limited opacity effects and muted hidden screens.

## Device validation still needed

No app run, build, test, visual preview or device profiling was performed. Source inspection cannot establish frame times, energy use or tactile quality.

1. Compare cold and cached launches, long waits, failed requests and repeated retries. Check that the logo never blanks, skeletons settle and busy controls keep their size.
2. On a lower-end Android phone and a high-refresh device, inspect UI and raster times separately in [Flutter DevTools](https://docs.flutter.dev/tools/devtools/performance). Allow about 16.7 ms per frame at 60 Hz and 8.3 ms at 120 Hz. Check rapid tab reversals, long report scrolls, interrupted carousel drags, lesson scrubbing and idle frames after leaving Learn.
3. Change Reduce Motion while a detail page is open. Try large text, right-to-left layout, keyboard navigation, TalkBack and VoiceOver. Verify the final values, retry states, answers and purchase result remain understandable without movement or touch cues.
4. Compare haptics on supported iOS and Android hardware with the preference on and off. Check repeated selections, cancellations, fast slider changes, backgrounding during a save and a return to the app after a store operation.
