import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../onboarding/onboarding_flow.dart';
import '../services/device_info.dart';
import '../theme/app_theme.dart';
import '../widgets/ayre_components.dart';
import '../widgets/ayre_icons.dart';
import '../widgets/ayre_page_header.dart';

const String kSupportAddress = 'support@ayrescanner.app';

/// A real destination for Help and Support: the address to write to, copyable
/// without leaving the app, the build details a reply will ask for, and the
/// introduction for anyone who would like to see it again.
class SupportScreen extends StatelessWidget {
  const SupportScreen({super.key, this.onPreviewTutorial});

  final VoidCallback? onPreviewTutorial;

  void _previewOnboarding(BuildContext context) {
    Navigator.of(context, rootNavigator: true).push(
      terminalRoute<void>(
        fullscreenDialog: true,
        builder: (_) => const OnboardingFlow.preview(),
      ),
    );
  }

  Future<void> _copy(
    BuildContext context,
    String text,
    String confirmation,
  ) async {
    await Clipboard.setData(ClipboardData(text: text));
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(confirmation)),
      snackBarAnimationStyle: AppMotion.snackBarStyleOf(context),
    );
  }

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    return AyrePageScaffold(
      title: 'Help and support',
      children: [
        Text(
          'Write to the team with what you were doing and what you expected '
          'instead. Including the app version below helps us fix it faster.',
          style: AppTypo.reading(t),
        ),
        const SizedBox(height: AppSpace.sectionGap),
        const SectionLabel(label: 'Getting started', eyebrow: true),
        RowGroup(
          children: [
            SettingRow(
              glyph: AyreGlyph.course,
              title: 'Replay introduction',
              subtitle: 'Explore stock recommendations and weekly reports.',
              onTap: () => Navigator.of(context, rootNavigator: true).push(
                terminalRoute<void>(
                  builder: (_) => const OnboardingFlow.replay(),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: AppSpace.sectionGap),
        const SectionLabel(label: 'Testing', eyebrow: true),
        RowGroup(
          children: [
            SettingRow(
              glyph: AyreGlyph.learn,
              title: 'Replay onboarding',
              subtitle: 'Preview all four pages and compare sample plans. No account changes.',
              onTap: () => _previewOnboarding(context),
            ),
            if (onPreviewTutorial != null)
              SettingRow(
                glyph: AyreGlyph.play,
                title: 'App tutorial',
                subtitle: 'Try a sample alert and explore the four tabs.',
                onTap: onPreviewTutorial,
              ),
          ],
        ),
        const SizedBox(height: AppSpace.sectionGap),
        const SectionLabel(label: 'Contact', eyebrow: true),
        RowGroup(
          children: [
            SettingRow(
              glyph: AyreGlyph.mail,
              title: kSupportAddress,
              subtitle: 'Tap to copy the support address',
              trailing: AyreIcon(
                AyreGlyph.copy,
                size: 16,
                color: t.foregroundMuted,
              ),
              onTap: () => _copy(context, kSupportAddress, 'Address copied'),
            ),
            SettingRow(
              glyph: AyreGlyph.about,
              title: 'Version',
              subtitle: '${DeviceInfo.versionLabel} · Tap to copy',
              trailing: AyreIcon(
                AyreGlyph.copy,
                size: 16,
                color: t.foregroundMuted,
              ),
              onTap: () =>
                  _copy(context, DeviceInfo.versionLabel, 'Version copied'),
            ),
          ],
        ),
      ],
    );
  }
}
