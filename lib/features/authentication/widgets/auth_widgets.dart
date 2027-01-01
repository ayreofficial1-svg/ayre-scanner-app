import 'dart:math' as math;

import 'package:flutter/material.dart';

import 'package:ayre_scanner/features/authentication/services/auth_validators.dart';
import 'package:ayre_scanner/shared/animations/change_transition.dart';
import 'package:ayre_scanner/shared/animations/pressable_scale.dart';
import 'package:ayre_scanner/shared/components/ayre_components.dart'
    show AyreButton, AyreButtonKind, AyreFeedbackIcon;
import 'package:ayre_scanner/shared/components/ayre_logo.dart';
import 'package:ayre_scanner/shared/icons/ayre_icons.dart';
import 'package:ayre_scanner/shared/icons/finance_icons.dart';
import 'package:ayre_scanner/shared/layout/ayre_masthead.dart';
import 'package:ayre_scanner/shared/layout/responsive.dart';
import 'package:ayre_scanner/shared/theme/app_theme.dart';

/// Wait for validation messages to lay out and disabled inputs to re-enable.
/// A field can already have focus when submitting from the keyboard.
void focusInvalidField(FocusNode node) {
  WidgetsBinding.instance.addPostFrameCallback((_) {
    final context = node.context;
    if (context == null || !context.mounted || !node.canRequestFocus) return;
    node.requestFocus();
    Scrollable.of(context, axis: Axis.vertical).position.ensureVisible(
      context.findRenderObject()!,
      alignment: .35,
      duration: MediaQuery.disableAnimationsOf(context)
          ? Duration.zero
          : AppMotion.controlChange,
      curve: AppMotion.ease,
    );
  });
}

/// A labelled text field for the sign-in flow: persistent label, a 6 gap, then a
/// card-filled 55-high field with a 1px line, radius 13, a 20 leading glyph and
/// 15/600 content. Password fields are obscured by default with a show/hide
/// toggle and never autocorrect. Focus is a 2px brand outline; an error is a
/// negative outline with plain-language text below.
class AuthField extends StatefulWidget {
  const AuthField({
    super.key,
    required this.label,
    required this.controller,
    this.focusNode,
    this.hint,
    this.errorText,
    this.password = false,
    this.keyboardType,
    this.textInputAction = TextInputAction.next,
    this.autofillHints,
    this.textCapitalization = TextCapitalization.none,
    this.onChanged,
    this.onSubmitted,
    this.enabled = true,
    this.icon,
  });

  final String label;
  final TextEditingController controller;
  final FocusNode? focusNode;
  final String? hint;
  final String? errorText;
  final bool password;
  final TextInputType? keyboardType;
  final TextInputAction textInputAction;
  final Iterable<String>? autofillHints;
  final TextCapitalization textCapitalization;
  final ValueChanged<String>? onChanged;
  final ValueChanged<String>? onSubmitted;
  final bool enabled;

  /// Leading glyph. Defaults to lock (password), mail (email keyboard) or
  /// profile.
  final FinanceGlyph? icon;

  @override
  State<AuthField> createState() => _AuthFieldState();
}

class _AuthFieldState extends State<AuthField> {
  bool _hidden = true;

  FinanceGlyph get _glyph =>
      widget.icon ??
      (widget.password
          ? FinanceGlyph.lock
          : widget.keyboardType == TextInputType.emailAddress
          ? FinanceGlyph.mail
          : FinanceGlyph.profile);

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final hasError = widget.errorText != null;
    final iconColor = !widget.enabled
        ? t.textDisabled
        : hasError
        ? t.negativeText
        : t.foregroundMuted;
    final compact =
        MediaQuery.sizeOf(context).width < 360 ||
        MediaQuery.sizeOf(context).height < 740 ||
        MediaQuery.textScalerOf(context).scale(16) > 18;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ExcludeSemantics(
          child: Text(widget.label, style: AppTypo.fieldLabel(t)),
        ),
        const SizedBox(height: 6),
        Semantics(
          label: widget.label,
          textField: true,
          child: TextField(
            controller: widget.controller,
            focusNode: widget.focusNode,
            enabled: widget.enabled,
            obscureText: widget.password && _hidden,
            enableSuggestions: !widget.password,
            autocorrect: false,
            keyboardType: widget.keyboardType,
            textInputAction: widget.textInputAction,
            textCapitalization: widget.textCapitalization,
            autofillHints: widget.autofillHints,
            style: AppTypo.fieldValue(
              t,
              color: widget.enabled ? t.textPrimary : t.textDisabled,
            ),
            cursorColor: t.accentInk,
            onChanged: widget.onChanged,
            onSubmitted: widget.onSubmitted,
            decoration: InputDecoration(
              hintText: compact || widget.password ? null : widget.hint,
              hintMaxLines: 4,
              hintStyle: AppTypo.fieldValue(t, color: t.foregroundSubtle),
              error: hasError
                  ? Semantics(
                      liveRegion: true,
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Icon(
                            Icons.error_outline,
                            size: 16,
                            color: t.negativeText,
                          ),
                          const SizedBox(width: AppSpace.s8),
                          Expanded(
                            child: AyreText(
                              widget.errorText!,
                              style: AppTypo.hint(t, color: t.negativeText),
                            ),
                          ),
                        ],
                      ),
                    )
                  : null,
              filled: true,
              fillColor: t.surface,
              contentPadding: const EdgeInsets.symmetric(
                horizontal: AppSpace.md,
                vertical: AppSpace.md,
              ),
              prefixIcon: Padding(
                padding: const EdgeInsetsDirectional.only(
                  start: AppSpace.md,
                  end: 10,
                ),
                child: FinanceIcon(_glyph, size: 20, color: iconColor),
              ),
              prefixIconConstraints: const BoxConstraints(
                minWidth: 46,
                minHeight: 20,
              ),
              suffixIcon: widget.password
                  ? IconButton(
                      style: IconButton.styleFrom(
                        minimumSize: const Size.square(AppSpace.minTarget),
                      ),
                      tooltip: _hidden ? 'Show password' : 'Hide password',
                      icon: ChangeTransition.blink(
                        change: _hidden,
                        child: FinanceIcon(
                          _hidden ? FinanceGlyph.eye : FinanceGlyph.eyeOff,
                          size: 20,
                          color: widget.enabled ? t.foregroundMuted : t.textDisabled,
                        ),
                      ),
                      onPressed: widget.enabled
                          ? () => setState(() => _hidden = !_hidden)
                          : null,
                    )
                  : null,
            ),
          ),
        ),
      ],
    );
  }
}

/// Keep the countdown in readable ink. Only the transition to ready is live.
class ResendStatus extends StatefulWidget {
  const ResendStatus({super.key, required this.seconds})
    : label = null,
      onPressed = null,
      busy = false,
      kind = AyreButtonKind.primary;

  const ResendStatus.button({
    super.key,
    required String this.label,
    required this.seconds,
    required this.onPressed,
    required this.busy,
    this.kind = AyreButtonKind.primary,
  });

  final String? label;
  final int seconds;
  final VoidCallback? onPressed;
  final bool busy;
  final AyreButtonKind kind;

  @override
  State<ResendStatus> createState() => _ResendStatusState();
}

class _ResendStatusState extends State<ResendStatus> {
  bool _ready = false;

  @override
  void didUpdateWidget(ResendStatus oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.busy || widget.seconds > 0) {
      _ready = false;
    } else if (oldWidget.seconds > 0) {
      _ready = true;
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final label = widget.label;
    final ready = Semantics(
      liveRegion: true,
      child: Text(
        'You can resend now.',
        textAlign: TextAlign.center,
        style: AppTypo.hint(t),
      ),
    );
    if (label == null) {
      if (widget.seconds <= 0 && !_ready) return const SizedBox.shrink();
      return Padding(
        padding: const EdgeInsets.only(top: AppSpace.s8),
        child: _ready
            ? ready
            : Text(
                'Resend in ${widget.seconds}s',
                textAlign: TextAlign.center,
                style: AppTypo.hint(t),
              ),
      );
    }
    if (widget.seconds > 0 && !widget.busy) {
      final wait = '${widget.seconds} ${widget.seconds == 1 ? 'second' : 'seconds'}';
      return Semantics(
        label: '$label in $wait',
        button: true,
        enabled: false,
        excludeSemantics: true,
        child: Container(
          constraints: const BoxConstraints(minHeight: AppShape.controlHeight),
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpace.md,
            vertical: AppSpace.sm,
          ),
          decoration: BoxDecoration(
            color: t.surfaceRaised,
            border: Border.all(color: t.hairline),
            borderRadius: AppShape.button,
          ),
          child: Wrap(
            alignment: WrapAlignment.spaceBetween,
            runAlignment: WrapAlignment.center,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: AppSpace.s8,
            runSpacing: AppSpace.xxs,
            children: [
              Text(label, style: AppTypo.rowLabel(t, color: t.foregroundMuted)),
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  AyreIcon(AyreGlyph.delayed, size: 17, color: t.foregroundMuted),
                  const SizedBox(width: AppSpace.xxs),
                  Flexible(child: Text('In $wait', style: AppTypo.bodyStrong(t))),
                ],
              ),
            ],
          ),
        ),
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AyreButton(
          label: label,
          busy: widget.busy,
          kind: widget.kind,
          onPressed: widget.onPressed,
        ),
        if (_ready && widget.onPressed != null) ...[
          const SizedBox(height: AppSpace.s8),
          ready,
        ],
      ],
    );
  }
}

/// Errors have an explicit glyph and a live-region message.
class AuthMessage extends StatelessWidget {
  const AuthMessage({super.key, required this.message, this.glyph, this.notice = false});

  final String message;

  final bool notice;
  final AyreGlyph? glyph;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final success = glyph == AyreGlyph.check;
    return Semantics(
      liveRegion: true,
      container: true,
      child: Container(
        padding: const EdgeInsets.all(AppSpace.md),
        decoration: BoxDecoration(
          color: success
              ? t.positiveSoft
              : glyph != null || notice
              ? t.surfaceRaised
              : t.negativeSoft,
          border: Border.all(color: t.hairline),
          borderRadius: AppShape.field,
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.only(top: 1),
              child: AyreFeedbackIcon(
                key: ValueKey(message),
                child: glyph != null
                    ? AyreIcon(glyph!, size: 16, color: success ? t.positiveText : t.accentInk)
                    : Icon(
                        notice ? Icons.info_outline : Icons.error_outline,
                        size: 18,
                        color: notice ? t.foregroundMuted : t.negativeText,
                      ),
              ),
            ),
            const SizedBox(width: AppSpace.sm),
            Expanded(
              child: AyreText(
                message,
                style: AppTypo.bodyStrong(t, color: t.textPrimary),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Live password checklist with ticks.
class PasswordChecklist extends StatelessWidget {
  const PasswordChecklist({
    super.key,
    required this.check,
    required this.hasPassword,
    required this.canCompareEmail,
  });

  final PasswordCheck check;
  final bool hasPassword;
  final bool canCompareEmail;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final rules = [
      _Row(
        ok: hasPassword ? check.length : null,
        text: '${PasswordCheck.minLength}–${PasswordCheck.maxLength} characters',
      ),
      _Row(ok: hasPassword ? check.upper : null, text: '1 uppercase letter'),
      _Row(ok: hasPassword ? check.lower : null, text: '1 lowercase letter'),
      _Row(ok: hasPassword ? check.number : null, text: '1 number'),
      _Row(
        ok: canCompareEmail && check.length ? check.notEmail : null,
        text: 'Different from your email',
      ),
    ];
    final met = rules.where((rule) => rule.ok == true).length;
    return Container(
      decoration: BoxDecoration(
        color: t.accentSoft,
        borderRadius: AppShape.field,
      ),
      padding: const EdgeInsets.all(AppSpace.s13),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Wrap(
            alignment: WrapAlignment.spaceBetween,
            spacing: AppSpace.s8,
            children: [
              Text('Password requirements', style: AppTypo.fieldLabel(t)),
              Text('$met of ${rules.length} met', style: AppTypo.hint(t)),
            ],
          ),
          LayoutBuilder(
            builder: (context, bounds) {
              final half = (bounds.maxWidth - AppSpace.s8) / 2;
              final labelStyle = AppTypo.fieldLabel(t);
              final pairsFit = rules.take(4).every(
                (rule) => singleLineTextWidth(context, rule.text, labelStyle) <=
                    half - _Row.indent,
              );
              if (!pairsFit) return Column(children: rules);
              return Wrap(
                spacing: AppSpace.s8,
                children: [
                  for (final rule in rules.take(4)) SizedBox(width: half, child: rule),
                  rules.last,
                ],
              );
            },
          ),
          if (!check.special) ...[
            const SizedBox(height: AppSpace.s8),
            Text(
              'Optional tip · Add a special character.',
              style: AppTypo.hint(t),
            ),
          ],
        ],
      ),
    );
  }
}

class _Row extends StatelessWidget {
  const _Row({required this.ok, required this.text});

  static const indent = AppSpace.md + AppSpace.xxs;
  final bool? ok;
  final String text;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final style = ok == false
        ? AppTypo.fieldLabel(t)
        : AppTypo.hint(t, color: ok == true ? t.textPrimary : t.foregroundMuted);
    final firstLineHeight =
        MediaQuery.textScalerOf(context).scale(style.fontSize!) * style.height!;
    final indicator = ok == true
        ? FinanceIcon(
            FinanceGlyph.check,
            size: 14,
            color: t.positiveText,
            strokeWidth: 2,
          )
        : Container(
            width: ok == null ? 6 : 12,
            height: ok == null ? 6 : 12,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: ok == null ? t.foregroundMuted : null,
              border: ok == null ? null : Border.all(color: t.foregroundMuted),
            ),
          );
    return Padding(
      padding: const EdgeInsets.only(top: AppSpace.xxs + 1),
      child: Semantics(
        label: ok == null ? text : '$text, ${ok == true ? 'met' : 'not met'}',
        excludeSemantics: true,
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(
              width: AppSpace.md,
              height: math.max(16, firstLineHeight),
              child: Center(
                child: MediaQuery.disableAnimationsOf(context)
                    ? indicator
                    : AnimatedSwitcher(
                        duration: AppMotion.buttonPress,
                        switchInCurve: AppMotion.ease,
                        child: indicator,
                      ),
              ),
            ),
            const SizedBox(width: AppSpace.xxs),
            Expanded(child: AyreText(text, style: style)),
          ],
        ),
      ),
    );
  }
}

/// A plain text action (13/800 accent) with a ≥48 hit area, for the
/// "Forgot password?" and "Sign in" links.
class AuthTextLink extends StatelessWidget {
  const AuthTextLink({super.key, required this.label, required this.onTap});

  final String label;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    return Semantics(
      link: true,
      enabled: onTap != null,
      label: label,
      onTap: onTap,
      excludeSemantics: true,
      child: PressableScale(
        onTap: onTap,
        scale: 1,
        shape: AppShape.field,
        child: ConstrainedBox(
          constraints: const BoxConstraints(
            minHeight: AppSpace.minTarget,
            minWidth: AppSpace.minTarget,
          ),
          child: Center(
            widthFactor: 1,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: AppSpace.xs),
              child: AyreText(
                label,
                style:
                    AppTypo.ui(
                      fontSize: 13,
                      fontWeight: FontWeight.w800,
                      color: onTap == null ? t.textDisabled : t.link,
                    ).copyWith(
                      decoration: onTap == null
                          ? null
                          : TextDecoration.underline,
                    ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Shared page frame for the sign-in screens: a full-bleed mast carrying the
/// brand, back control, title and subtitle, over a scrollable form body.
///
/// The body keeps a centred maximum width on wide windows, dismisses the
/// keyboard on drag and never locks the form to a fixed canvas — everything
/// scrolls. While the keyboard is up the mast drops to its compact height.
class AuthScaffold extends StatelessWidget {
  const AuthScaffold({
    super.key,
    required this.children,
    required this.title,
    this.subtitle,
    this.showBack = false,
    this.tone = AyreMastTone.standard,
  });

  final List<Widget> children;
  final String title;
  final String? subtitle;
  final bool showBack;
  final AyreMastTone tone;

  static const double _maxWidth = 480;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final p = tone.paletteOf(t);
    final gutter = AppSpace.gutterOf(context);
    final media = MediaQuery.of(context);
    final compact = media.viewInsets.bottom > 0 || media.size.height < 480;
    final titleStyle = AppTypo.pageTitle(t, color: p.ink).copyWith(
      fontSize: media.size.width < 360 ? 26 : 29,
      height: 1.17,
    );

    final mastChild = Align(
      alignment: Alignment.topCenter,
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: _maxWidth - 2 * gutter),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              children: [
                if (showBack) ...[
                  MastIconButton(
                    palette: p,
                    semanticLabel: 'Back',
                    onTap: () => Navigator.of(context).maybePop(),
                    child: AyreIcon(AyreGlyph.back, size: 20, color: p.ink),
                  ),
                  const SizedBox(width: AppSpace.xs),
                ],
                Flexible(child: LogoMark(placement: LogoPlacement.auth, color: p.ink)),
              ],
            ),
            SizedBox(height: compact ? AppSpace.s8 : AppSpace.s13),
            Semantics(header: true, child: Text(title, style: titleStyle)),
            if (subtitle != null) ...[
              const SizedBox(height: AppSpace.xs),
              AyreText(subtitle!, style: AppTypo.subtitle(t, color: p.muted)),
            ],
          ],
        ),
      ),
    );

    return Scaffold(
      backgroundColor: t.background,
      body: SingleChildScrollView(
        keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Use the shorter Forest diagonal and let the title and subtitle
            // determine the height, including when the text wraps.
            AyreMasthead.tab(
              tone: tone,
              height: 0,
              padding: EdgeInsetsDirectional.fromSTEB(
                gutter,
                compact ? AppSpace.s8 : math.max(AppSpace.s8, 29 - media.padding.top),
                gutter,
                0,
              ),
              child: mastChild,
            ),
            SafeArea(
              top: false,
              bottom: false,
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: _maxWidth),
                  child: Padding(
                    padding: EdgeInsets.fromLTRB(
                      gutter,
                      compact ? AppSpace.s8 : AppSpace.md,
                      gutter,
                      AppSpace.s34 + media.padding.bottom,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: children,
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
