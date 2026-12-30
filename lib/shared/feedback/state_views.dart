import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show SystemUiOverlayStyle;

import 'package:ayre_scanner/shared/animations/pressable_scale.dart';
import 'package:ayre_scanner/shared/components/ayre_components.dart';
import 'package:ayre_scanner/shared/icons/ayre_icons.dart';
import 'package:ayre_scanner/shared/theme/app_theme.dart';

import 'busy_indicator.dart';

export 'busy_indicator.dart';

/// What a data section is currently showing. Every data-driven surface in the
/// app resolves to exactly one of these, and each section resolves its own —
/// a failed weekly report never takes the recommendations down with it.
enum DataPhase {
  loading,
  ready,

  /// Request succeeded, zero items. Calm — this is not a failure.
  empty,

  /// Request failed, timed out, returned something unusable, or the device is
  /// offline. All of these read identically to the user; the distinction only
  /// matters for logging and retry behind the service layer.
  failed,
}

/// The action verbs of Spec §14.5, which are **not** interchangeable.
///
/// The app used to have one `retryLabel` string that each call site filled in
/// by hand, which is exactly how a codebase ends up offering "Retry" for an
/// expired session and "Try again" for a dropped connection on adjacent
/// screens. Making the verb an enum means the choice is made once per *kind of
/// state* rather than once per screen, and a wrong one is visible in review as
/// a mismatched pair rather than a plausible-looking string.
///
/// The distinction each verb carries:
///
/// * [tryAgain] — the request failed. Repeat it. The default for [DataPhase.failed].
/// * [retry] — the connection failed, not the request. There is nothing to
///   repeat until the device is back; this re-tests that.
/// * [refreshNow] — nothing failed. The data on screen is real but behind, and
///   this fetches a newer copy.
/// * [signInAgain] — the session, not the data, is the problem. No amount of
///   refetching fixes it.
enum StateAction {
  tryAgain('Try again'),
  retry('Retry'),
  refreshNow('Refresh now'),
  signInAgain('Sign in again', AyreGlyph.lock),
  viewReports('View weekly reports', AyreGlyph.report);

  const StateAction(this.label, [this.glyph = AyreGlyph.refresh]);

  final String label;
  final AyreGlyph glyph;
}

/// How a state panel reads: which glyph, which tone, and which verb its action
/// carries. One row per state in the Spec's §14.1 table.
///
/// Failure is never red-toned. Red means "the market went down", never "the
/// app broke" — a rule the app has always held, now enforced here rather than
/// per call site.
enum StatePreset {
  /// Succeeded, nothing to show. Calm and complete — not a degraded state.
  empty,

  /// Succeeded, and the user's own filters excluded everything. Distinct from
  /// [empty]: there *is* data, and the action is theirs to take, not the
  /// app's to retry.
  noResults,

  /// The request failed. Covers timeout, malformed response and server error
  /// alike — the taxonomy behind it matters for logging, never to the reader.
  failed,

  /// The device has no connection. Distinct from [failed] because the action
  /// is different: there is nothing to re-request until the device is back.
  offline,

  /// Authenticated call rejected. No status code, no crash, one clear action.
  sessionExpired,

  /// The data on screen is real but behind (Spec §10.5 "stale, still
  /// useful"). Amber plate, "Refresh now"; never blocks the content it sits
  /// beside.
  stale,

  /// Failed in a way retrying will not fix (Spec §10.5 "permanent error").
  /// Calm like every fault, but offers no retry button unless the caller
  /// supplies a handler.
  permanent;

  AyreGlyph get glyph => switch (this) {
    StatePreset.empty => AyreGlyph.empty,
    StatePreset.noResults => AyreGlyph.search,
    StatePreset.failed => AyreGlyph.disconnected,
    StatePreset.offline => AyreGlyph.offline,
    StatePreset.sessionExpired => AyreGlyph.lock,
    StatePreset.stale => AyreGlyph.delayed,
    StatePreset.permanent => AyreGlyph.about,
  };

  StateAction get action => switch (this) {
    // An empty section has nothing to act on; the verb only applies if a
    // caller passes a handler anyway, and then repeating the request is the
    // honest description of what happens.
    StatePreset.empty => StateAction.tryAgain,
    StatePreset.noResults => StateAction.tryAgain,
    StatePreset.failed => StateAction.tryAgain,
    StatePreset.offline => StateAction.retry,
    StatePreset.sessionExpired => StateAction.signInAgain,
    StatePreset.stale => StateAction.refreshNow,
    StatePreset.permanent => StateAction.tryAgain,
  };

  /// True where the state is the app's to recover from, which drives the
  /// weight of the glyph tone — a calm empty section shouldn't read as
  /// urgently as a broken one.
  bool get isFault => switch (this) {
    StatePreset.empty || StatePreset.noResults || StatePreset.stale => false,
    StatePreset.failed ||
    StatePreset.offline ||
    StatePreset.sessionExpired ||
    StatePreset.permanent => true,
  };

  /// Reserve the error tone for failures, not empty or saved content.
  Color toneOf(AppThemeTokens t) => switch (this) {
    StatePreset.failed || StatePreset.permanent => t.negativeText,
    StatePreset.offline || StatePreset.stale => t.neutralText,
    _ => t.foregroundMuted,
  };

  /// The plate behind the glyph.
  Color plateOf(AppThemeTokens t) => switch (this) {
    StatePreset.failed || StatePreset.permanent => t.negativeSoft,
    StatePreset.offline || StatePreset.stale => t.neutralSoft,
    _ => t.surfaceRaised,
  };
}

/// The shared state panel. One layout, one visual family — only the glyph, the
/// tone and the copy change per context.
///
/// Empty and failed are deliberately **not** interchangeable: empty uses a
/// calm, complete outline glyph, failed uses the broken-line "disconnected"
/// glyph, so the two are distinguishable at a glance rather than by reading
/// the text.
class StatePanel extends StatelessWidget {
  const StatePanel({
    super.key,
    required this.headline,
    required this.message,
    this.preset = StatePreset.failed,
    this.glyph,
    this.compact = false,
    this.onRetry,
    this.retrying = false,
    this.action,
    this.retryLabel,
    this.primaryAction = false,
    this.pullToRefreshHint = false,
  });

  /// The calm, successful-but-empty variant.
  const StatePanel.empty({
    super.key,
    required this.headline,
    required this.message,
    this.glyph,
    this.compact = false,
    this.onRetry,
    this.retrying = false,
    this.action,
    this.retryLabel,
    this.primaryAction = false,
    this.pullToRefreshHint = true,
  }) : preset = StatePreset.empty;

  /// The user's filters excluded everything. Not a failure and not an empty
  /// feed — the data exists, the query is too narrow.
  const StatePanel.noResults({
    super.key,
    this.headline = 'Nothing matches these filters',
    this.message = 'Try removing a filter.',
    this.glyph,
    this.compact = false,
    this.onRetry,
    this.retrying = false,
    this.action,
    this.retryLabel,
    this.primaryAction = false,
    this.pullToRefreshHint = false,
  }) : preset = StatePreset.noResults;

  /// The request failed — distinct glyph, explicit "Try again".
  const StatePanel.failed({
    super.key,
    required this.headline,
    required this.message,
    this.glyph,
    this.compact = false,
    this.onRetry,
    this.retrying = false,
    this.action,
    this.retryLabel,
    this.primaryAction = false,
    this.pullToRefreshHint = false,
  }) : preset = StatePreset.failed;

  /// The device has no connection. "Retry" the connection, not the request.
  const StatePanel.offline({
    super.key,
    this.headline = 'You’re offline',
    this.message = 'Showing what was last saved.',
    this.glyph,
    this.compact = false,
    this.onRetry,
    this.retrying = false,
    this.action,
    this.retryLabel,
    this.primaryAction = false,
    this.pullToRefreshHint = false,
  }) : preset = StatePreset.offline;

  /// An authenticated call was rejected. Calm and plain: no status code, no
  /// crash, one clear action.
  const StatePanel.sessionExpired({
    super.key,
    this.headline = 'You’ve been signed out',
    this.message = 'Sign in again to continue.',
    this.glyph,
    this.compact = false,
    this.onRetry,
    this.retrying = false,
    this.action,
    this.retryLabel,
    this.primaryAction = false,
    this.pullToRefreshHint = false,
  }) : preset = StatePreset.sessionExpired;

  /// The data shown is behind. Pair with the stale content, not instead of it.
  const StatePanel.stale({
    super.key,
    this.headline = 'Showing earlier data',
    this.message = 'This may be out of date. Pull down to refresh.',
    this.glyph,
    this.compact = true,
    this.onRetry,
    this.retrying = false,
    this.action,
    this.retryLabel,
    this.primaryAction = false,
    this.pullToRefreshHint = false,
  }) : preset = StatePreset.stale;

  /// A failure retrying will not fix. No retry button unless [onRetry] is set.
  const StatePanel.permanent({
    super.key,
    required this.headline,
    required this.message,
    this.glyph,
    this.compact = false,
    this.onRetry,
    this.retrying = false,
    this.action,
    this.retryLabel,
    this.primaryAction = false,
    this.pullToRefreshHint = false,
  }) : preset = StatePreset.permanent;

  final String headline;
  final String message;

  /// Which row of the §14.1 table this is. Drives the glyph, the tone and the
  /// action verb unless individually overridden.
  final StatePreset preset;

  /// Overrides [StatePreset.glyph]. Rarely right — the glyph is how a reader
  /// tells these apart without reading, so a screen-specific one breaks the
  /// pattern the rest of the app teaches.
  final AyreGlyph? glyph;

  /// Section-level states sit inside a longer feed and use tighter padding
  /// than a whole-screen state.
  final bool compact;

  /// An explicit action, for surfaces with no natural pull-to-refresh.
  final VoidCallback? onRetry;
  final bool retrying;

  /// Overrides [StatePreset.action]. Use where the button genuinely does
  /// something other than what the preset implies.
  final StateAction? action;

  /// A literal label, overriding [action] and the preset both. Reserved for
  /// actions outside the §14.5 verb set — "Clear filters" on a
  /// [StatePanel.noResults], say, which is neither a retry nor a refresh.
  final String? retryLabel;

  /// Fill the available width when this is the page's main recovery action.
  final bool primaryAction;

  /// Inline "pull down to try again" text, where the gesture is the mechanism.
  final bool pullToRefreshHint;

  /// The button's label, resolved through the three levels of override.
  String get resolvedActionLabel =>
      retryLabel ?? (action ?? preset.action).label;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    // Ink-toned, not red. Faults use the muted ink; the stale state is the one
    // amber plate. Each state differs by glyph as well as tone (never colour
    // alone).
    final tone = preset.toneOf(t);

    return Semantics(
      container: true,
      child: AyreCard(
        padding: EdgeInsets.symmetric(
          horizontal: AppSpace.gutterOf(context),
          vertical: compact ? AppSpace.s13 : AppSpace.md,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Container(
              padding: EdgeInsets.all(compact ? 11 : 15),
              decoration: BoxDecoration(
                color: preset.plateOf(t),
                // A rounded square, not the card's own 18px radius and not a
                // circle — §7 reserves circles for avatars and the toggle knob.
                borderRadius: BorderRadius.circular(AppRadius.iconTile),
              ),
              child: AyreIcon(
                glyph ?? preset.glyph,
                size: compact ? 20 : 24,
                color: tone,
              ),
            ),
            const SizedBox(height: AppSpace.s13),
            Text(
              headline,
              textAlign: TextAlign.center,
              style: compact ? AppTypo.cardTitle(t) : AppTypo.sectionTitle(t),
            ),
            const SizedBox(height: AppSpace.xs),
            Text(message, textAlign: TextAlign.center, style: AppTypo.body(t)),
            if (onRetry != null) ...[
              const SizedBox(height: AppSpace.s13),
              AyreButton(
                label: resolvedActionLabel,
                glyph: (action ?? preset.action).glyph,
                kind: primaryAction
                    ? AyreButtonKind.primary
                    : AyreButtonKind.outline,
                expand: primaryAction,
                busy: retrying,
                onPressed: onRetry,
              ),
            ] else if (pullToRefreshHint) ...[
              const SizedBox(height: AppSpace.sm),
              // Phase 4: shortened from "Pull down to try again" — the one
              // shared location for this hint, used across every empty state
              // in the app that sets `pullToRefreshHint`.
              Text(
                'Pull to refresh',
                textAlign: TextAlign.center,
                style: AppTypo.meta(t),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// The calm, whole-section state (redesign plan §2.3): no card chrome, just a
/// small glyph, a bold one-line message, a muted one-line explanation and a
/// small circular refresh control, all centered on the page.
///
/// [StatePanel] is a card with a labelled button — right for a section inside
/// a dense feed, and it stays that. This is the quieter composition for a
/// screen whose *whole* body is empty or failed (Learn's library), where a
/// boxed error block reads as louder than the situation deserves.
///
/// The same rules carry over: the glyph is the preset's (so empty and failed
/// stay distinguishable without reading), it is ink-toned and never red, and
/// the control's accessible name is the preset's §14.5 verb ("Try again"),
/// because the visible control is icon-only.
class CalmStatePanel extends StatelessWidget {
  const CalmStatePanel({
    super.key,
    required this.headline,
    required this.message,
    this.preset = StatePreset.empty,
    this.onRetry,
    this.retrying = false,
    this.illustration,
  });

  /// Succeeded, nothing to show.
  const CalmStatePanel.empty({
    super.key,
    required this.headline,
    required this.message,
    this.onRetry,
    this.retrying = false,
    this.illustration,
  }) : preset = StatePreset.empty;

  /// The request failed.
  const CalmStatePanel.failed({
    super.key,
    required this.headline,
    required this.message,
    this.onRetry,
    this.retrying = false,
  }) : preset = StatePreset.failed,
       illustration = null;

  final String headline;
  final String message;
  final StatePreset preset;
  final Widget? illustration;

  /// Shown as the circular refresh control when non-null.
  final VoidCallback? onRetry;
  final bool retrying;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final tone = preset.toneOf(t);

    return Semantics(
      container: true,
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpace.lg,
          vertical: AppSpace.s13,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            illustration ??
                Container(
                  padding: const EdgeInsets.all(15),
                  decoration: BoxDecoration(
                    color: preset.plateOf(t),
                    borderRadius: BorderRadius.circular(AppRadius.iconTile),
                  ),
                  child: AyreIcon(preset.glyph, size: 24, color: tone),
                ),
            const SizedBox(height: AppSpace.s8),
            Text(
              headline,
              textAlign: TextAlign.center,
              style: AppTypo.sectionTitle(t),
            ),
            const SizedBox(height: AppSpace.xxs),
            ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 233),
              child: Text(
                message,
                textAlign: TextAlign.center,
                style: AppTypo.subtitle(t),
              ),
            ),
            if (onRetry != null) ...[
              const SizedBox(height: AppSpace.s13),
              if (retrying)
                const SizedBox.square(
                  dimension: AppSpace.minTarget,
                  child: Center(
                    child: AyreBusyIndicator(
                      semanticsLabel: 'Refreshing',
                      size: 18,
                      strokeWidth: 2,
                    ),
                  ),
                )
              else
                _RefreshDot(
                  label: preset == StatePreset.empty
                      ? 'Refresh'
                      : preset.action.label,
                  onTap: onRetry!,
                ),
            ],
          ],
        ),
      ),
    );
  }
}

/// The small circular refresh control behind [CalmStatePanel]. 48 pt — the
/// app's minimum target.
class _RefreshDot extends StatelessWidget {
  const _RefreshDot({required this.label, required this.onTap});

  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    return Semantics(
      button: true,
      label: label,
      onTap: onTap,
      excludeSemantics: true,
      child: Tooltip(
        message: label,
        child: PressableScale(
          onTap: onTap,
          shape: AppShape.field,
          child: Container(
            width: AppSpace.minTarget,
            height: AppSpace.minTarget,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: t.surface,
              borderRadius: AppShape.field,
              border: Border.all(color: t.textPrimary),
            ),
            child: AyreIcon(AyreGlyph.refresh, size: 18, color: t.textPrimary),
          ),
        ),
      ),
    );
  }
}

/// A slim, dismissable top banner for a device-level disconnection.
/// Deliberately non-blocking (§14.3): the app keeps showing the last data it
/// has rather than replacing every screen with an error.
class OfflineBanner extends StatelessWidget {
  const OfflineBanner({super.key, required this.onDismiss});

  final VoidCallback onDismiss;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: AppTheme.overlayStyleOver(
        t.neutralSoft,
        Theme.of(context).brightness,
      ),
      child: Material(
        color: t.neutralSoft,
        child: SafeArea(
          bottom: false,
          child: Padding(
            padding: EdgeInsets.symmetric(
              horizontal: AppSpace.gutterOf(context),
              vertical: AppSpace.xxs,
            ),
            child: Row(
              children: [
                AyreIcon(AyreGlyph.offline, size: 18, color: t.neutralText),
                const SizedBox(width: AppSpace.sm),
                Expanded(
                  child: AyreText(
                    'You’re offline. Showing what was last saved.',
                    // Body copy stays in `textPrimary`: the amber carries the
                    // state via the glyph (`neutralText`) and the wash.
                    style: AppTypo.bodyStrong(t),
                  ),
                ),
                const SizedBox(width: AppSpace.sm),
                Semantics(
                  button: true,
                  label: 'Dismiss offline notice',
                  child: PressableScale(
                    onTap: onDismiss,
                    borderRadius: AppRadius.pill,
                    // 48x48 hit box, glyph centred, so the dismiss target meets
                    // the app's minimum without growing the glyph.
                    child: SizedBox(
                      width: AppSpace.minTarget,
                      height: AppSpace.minTarget,
                      child: Center(
                        child: AyreIcon(
                          AyreGlyph.close,
                          size: 16,
                          color: t.neutralText,
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// A freshness stamp — "AS OF hh:mm", always the time the data is from, fresh
/// or stale. The clock is a figure, so it takes the numeric face. It keeps a
/// [FittedBox] (a D-9 exception): it sits in a narrow trailing slot and its
/// truncation would hide the data's age.
///
/// It always draws the clock, fresh or stale. A stale feed is signalled by
/// the LIVE chip being omitted — never by the word "Delayed" on the stamp
/// (v5 plan §4).
class FreshnessStamp extends StatelessWidget {
  const FreshnessStamp({super.key, required this.asOf, this.stale = false});

  final DateTime? asOf;

  /// Retained only so existing call sites keep compiling. It no longer
  /// changes what is drawn.
  final bool stale;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    if (asOf == null) return const SizedBox.shrink();
    // Shrinks instead of overflowing: this sits in a narrow trailing slot, and
    // at a large text scale the stamp is wider than the slot allows.
    return FittedBox(
      fit: BoxFit.scaleDown,
      alignment: Alignment.centerRight,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text('As of', style: AppTypo.label(t, color: t.foregroundMuted)),
          const SizedBox(width: AppSpace.xs),
          AyreText(_clock(asOf!), style: AppTypo.valueSmall(t)),
        ],
      ),
    );
  }

  static String _clock(DateTime at) {
    final local = at.toLocal();
    return '${local.hour.toString().padLeft(2, '0')}:'
        '${local.minute.toString().padLeft(2, '0')}';
  }
}
