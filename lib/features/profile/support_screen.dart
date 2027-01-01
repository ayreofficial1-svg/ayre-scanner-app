import 'package:flutter/material.dart';

import 'package:ayre_scanner/core/device/device_info.dart';
import 'package:ayre_scanner/features/onboarding/onboarding_flow.dart';
import 'package:ayre_scanner/shared/components/ayre_components.dart';
import 'package:ayre_scanner/shared/feedback/device_action.dart';
import 'package:ayre_scanner/shared/icons/ayre_icons.dart';
import 'package:ayre_scanner/shared/layout/ayre_page_header.dart';
import 'package:ayre_scanner/shared/theme/app_theme.dart';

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

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    return AyrePageScaffold(
      title: 'Help and support',
      children: [
        const AccountGroupLabel('Contact'),
        AyreCard(
          padding: const EdgeInsets.all(AppSpace.md),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  AyreIcon(AyreGlyph.mail, color: t.accentInk),
                  const SizedBox(width: AppSpace.s8),
                  Expanded(
                    child: Text(
                      'Email support',
                      style: AppTypo.sectionHeading(t),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppSpace.s8),
              SelectableText(kSupportAddress, style: AppTypo.bodyStrong(t)),
              const SizedBox(height: AppSpace.md),
              DeviceAction.copy(
                kSupportAddress,
                selectable: true,
                builder: (invoke, busy) => AyreButton(
                  label: 'Copy email address',
                  glyph: AyreGlyph.copy,
                  busy: busy,
                  onPressed: busy ? null : invoke,
                ),
              ),
              const SizedBox(height: AppSpace.md),
              Text(
                'Tell us what you were doing, what happened and what you expected.',
                style: AppTypo.body(t, color: t.foregroundMuted),
              ),
              ValueListenableBuilder<String?>(
                valueListenable: DeviceInfo.versionListenable,
                builder: (context, version, _) {
                  if (version == null || version.trim().isEmpty) {
                    return const SizedBox.shrink();
                  }
                  return Padding(
                    padding: const EdgeInsets.only(top: AppSpace.xs),
                    child: AyreText(
                      'App version ${DeviceInfo.versionLabel}',
                      style: AppTypo.hint(t),
                    ),
                  );
                },
              ),
            ],
          ),
        ),
        const SizedBox(height: AppSpace.sectionGap),
        const AccountGroupLabel('Getting started'),
        RowGroup.account(
          children: [
            SettingRow(
              glyph: AyreGlyph.course,
              title: 'Replay introduction',
              subtitle:
                  'Three short pages about stock picks and weekly reports.',
              onTap: () => Navigator.of(context, rootNavigator: true).push(
                terminalRoute<void>(
                  builder: (_) => const OnboardingFlow.replay(),
                ),
              ),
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
        const SectionLabel(label: 'Testing', eyebrow: true),
        RowGroup(
          children: [
            SettingRow(
              glyph: AyreGlyph.learn,
              title: 'Replay onboarding',
              subtitle: 'Preview all four pages and compare prices. No account changes.',
              onTap: () => _previewOnboarding(context),
            ),
          ],
        ),
      ],
    );
  }
}
