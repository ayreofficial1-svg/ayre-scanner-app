import 'package:flutter/material.dart';

import '../services/onboarding_store.dart';
import '../theme/app_theme.dart';
import 'ayre_components.dart';

/// A tab's tip is consumed only by its own "Got it" button. HomeShell builds
/// all tab roots up front, so merely mounting a tip must not mark it seen.
class FirstUseTip extends StatelessWidget {
  const FirstUseTip.home({super.key})
    : _id = 'home',
      _message = 'New recommendations and updates appear here. '
          'Alerts are under the bell.';

  const FirstUseTip.reports({super.key})
    : _id = 'reports',
      _message = 'Tap the week to see earlier reports.';

  const FirstUseTip.learn({super.key})
    : _id = 'learn',
      _message = 'Start with the daily concept, or pick a path.';

  final String _id;
  final String _message;

  @override
  Widget build(BuildContext context) {
    final store = OnboardingStore.instance;
    final tip = ListenableBuilder(
      listenable: store,
      builder: (context, _) {
        if (!store.loaded || store.firstUseTipsSeen.contains(_id)) {
          return const SizedBox.shrink();
        }
        final t = context.tokens;
        final message = Text(_message, style: AppTypo.body(t));
        final dismiss = TextButton(
          style: TextButton.styleFrom(
            foregroundColor: t.accentInk,
            minimumSize: const Size.square(AppSpace.minTarget),
          ),
          onPressed: () => store.dismissTip(_id),
          child: const Text('Got it'),
        );
        return Padding(
          padding: const EdgeInsets.only(bottom: AppSpace.cardGap),
          child: AyreCard(
            radius: AppRadius.control,
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpace.s13,
              vertical: AppSpace.s8,
            ),
            child: LayoutBuilder(
              builder: (context, constraints) {
                if (constraints.maxWidth <
                    MediaQuery.textScalerOf(context).scale(13) * 18) {
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [message, dismiss],
                  );
                }
                return Row(
                  children: [
                    Expanded(child: message),
                    const SizedBox(width: AppSpace.s8),
                    dismiss,
                  ],
                );
              },
            ),
          ),
        );
      },
    );
    return AnimatedSize(
      duration: MediaQuery.disableAnimationsOf(context)
          ? Duration.zero
          : AppMotion.controlChange,
      curve: AppMotion.easeInOut,
      alignment: Alignment.topCenter,
      child: tip,
    );
  }
}
