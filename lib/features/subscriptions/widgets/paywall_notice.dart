part of 'paywall_widgets.dart';

/// An inline status with an optional next action and a persistent error state.
class PaywallNotice extends StatelessWidget {
  const PaywallNotice({
    super.key,
    required this.message,
    this.glyph = AyreGlyph.about,
    this.error = false,
    this.actionLabel,
    this.actionBusy = false,
    this.onAction,
  });

  final String message;
  final AyreGlyph glyph;
  final bool error;
  final String? actionLabel;
  final bool actionBusy;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    return Semantics(
      container: true,
      liveRegion: true,
      child: AyreCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: AppShape.iconTileSize,
                  height: AppShape.iconTileSize,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: error ? t.negativeSoft : t.surfaceRaised,
                    borderRadius: AppShape.field,
                  ),
                  child: AyreIcon(
                    glyph,
                    size: 22,
                    color: error ? t.negativeText : t.foregroundMuted,
                  ),
                ),
                const SizedBox(width: AppSpace.s13),
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.only(top: AppSpace.xs),
                    child: AyreText(
                      message,
                      style: AppTypo.bodyStrong(
                        t,
                        color: error ? t.negativeText : t.textPrimary,
                      ),
                    ),
                  ),
                ),
              ],
            ),
            if (actionLabel != null) ...[
              const SizedBox(height: AppSpace.s13),
              AyreButton(
                label: actionLabel!,
                busy: actionBusy,
                kind: AyreButtonKind.outline,
                expand: false,
                onPressed: onAction,
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// A text-style action row (Restore purchases).
class PaywallTextAction extends StatelessWidget {
  const PaywallTextAction({
    super.key,
    required this.label,
    required this.onTap,
    this.busy = false,
    this.compact = false,
  });

  final String label;
  final VoidCallback? onTap;
  final bool busy;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final enabled = onTap != null && !busy;
    final ink = enabled ? t.link : t.textDisabled;
    final style = compact
        ? AppTypo.fieldLabel(t, color: ink)
        : AppTypo.rowLabel(t, color: ink);
    return Semantics(
      button: true,
      enabled: enabled,
      label: busy ? '$label, in progress' : label,
      liveRegion: busy,
      onTap: enabled ? onTap : null,
      excludeSemantics: true,
      child: PressableScale(
        onTap: enabled ? onTap : null,
        child: ConstrainedBox(
          constraints: const BoxConstraints(
            minWidth: AppSpace.minTarget,
            minHeight: AppSpace.minTarget,
          ),
          child: Center(
            widthFactor: compact ? 1 : null,
            child: AyreActionContent(
              busy: busy,
              child: AyreText(
                label,
                textAlign: TextAlign.center,
                style: style.copyWith(
                  decoration: enabled ? TextDecoration.underline : null,
                  decorationColor: ink,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
