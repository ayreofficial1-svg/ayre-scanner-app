import 'package:flutter/material.dart';

import 'package:ayre_scanner/shared/components/ayre_components.dart';
import 'package:ayre_scanner/shared/feedback/state_views.dart';
import 'package:ayre_scanner/shared/formatting/figure.dart';
import 'package:ayre_scanner/shared/icons/ayre_icons.dart';
import 'package:ayre_scanner/shared/theme/app_theme.dart';

/// Check time describes the data fetch, not the date of a publication.
class SavedCopyNotice extends StatelessWidget {
  const SavedCopyNotice({
    super.key,
    required this.checking,
    required this.onRetry,
    this.checkedAt,
    this.label = 'Saved copy',
    this.announce = true,
  });

  final bool checking;
  final VoidCallback? onRetry;
  final DateTime? checkedAt;
  final String label;
  final bool announce;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final local = checkedAt?.toLocal();
    // Wrap the complete time onto the next line instead of leaving AM or PM alone.
    final time = local == null
        ? null
        : TimeOfDay.fromDateTime(local)
              .format(context)
              .replaceAll(' ', '\u00a0');
    final checked = local == null
        ? null
        : 'Last checked ${formatDisplayDate(local)} ·\u00a0$time';
    final detail = AppTypo.meta(t, color: t.neutralText);
    final message = Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(top: 2),
          child: AyreIcon(AyreGlyph.history, size: 18, color: t.neutralText),
        ),
        const SizedBox(width: AppSpace.s8),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(label, style: AppTypo.bodyStrong(t, color: t.neutralText)),
              Text(
                checking ? 'Checking for updates…' : 'Couldn’t check for updates.',
                style: detail,
              ),
              if (checked != null) ...[
                const SizedBox(height: AppSpace.xxs),
                AyreText(checked, style: detail),
              ],
            ],
          ),
        ),
      ],
    );
    final retry = TextButton(
      onPressed: checking ? null : onRetry,
      style: TextButton.styleFrom(
        minimumSize: const Size.square(AppSpace.minTarget),
        foregroundColor: t.neutralText,
      ),
      child: AyreActionContent(busy: checking, child: const Text('Retry')),
    );
    return Semantics(
      liveRegion: announce,
      container: true,
      child: AyreCard(
        radius: AppRadius.control,
        color: t.neutralSoft,
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpace.s13,
          vertical: AppSpace.s8,
        ),
        child: LayoutBuilder(
          builder: (context, bounds) {
            if (onRetry == null) return message;
            if (bounds.maxWidth < 18 * MediaQuery.textScalerOf(context).scale(14)) {
              return Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [message, retry],
              );
            }
            return Row(
              children: [
                Expanded(child: message),
                const SizedBox(width: AppSpace.xs),
                retry,
              ],
            );
          },
        ),
      ),
    );
  }
}
