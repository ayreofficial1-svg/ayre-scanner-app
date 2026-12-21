import 'package:flutter/foundation.dart' show defaultTargetPlatform;
import 'package:flutter/material.dart';

import '../legal/legal_content.dart';
import '../services/subscription_models.dart';
import '../services/subscription_service.dart';
import '../theme/app_theme.dart';
import '../widgets/ayre_components.dart';
import '../widgets/ayre_icons.dart';
import 'trial_offer.dart';

enum OnboardingExit { createAccount, signIn, startTrial }

/// Keep account access and optional notification intent separate from billing.
class OnboardingBenefits extends StatelessWidget {
  const OnboardingBenefits({
    super.key,
    required this.notifications,
    required this.onChanged,
  });

  final bool notifications;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AyreCard(
          padding: const EdgeInsets.all(AppSpace.md),
          child: Column(
            children: [
              const _Benefit(
                glyph: AyreGlyph.learn,
                title: 'Free with your account',
                text: 'Read weekly reports, take lessons and practise with '
                    'calculators and the glossary.',
              ),
              Padding(
                padding: const EdgeInsets.symmetric(vertical: AppSpace.s13),
                child: Divider(height: 1, color: t.hairline),
              ),
              const _Benefit(
                glyph: AyreGlyph.document,
                title: 'With a subscription',
                text: 'See current recommendations, the analyst’s reasoning '
                    'and alerts when an idea changes.',
              ),
            ],
          ),
        ),
        const SizedBox(height: AppSpace.s13),
        MergeSemantics(
          child: Row(
            children: [
              Expanded(
                child: Text(
                  'Let me know when there’s a new recommendation.',
                  style: AppTypo.rowLabel(t),
                ),
              ),
              const SizedBox(width: AppSpace.sm),
              AyreSwitch(value: notifications, onChanged: onChanged),
            ],
          ),
        ),
        const SizedBox(height: AppSpace.s13),
        Text(kResearchDisclosure, style: AppTypo.meta(t)),
      ],
    );
  }
}

class _Benefit extends StatelessWidget {
  const _Benefit({required this.glyph, required this.title, required this.text});

  final AyreGlyph glyph;
  final String title;
  final String text;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 36,
          height: 36,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: t.accentSoft,
            borderRadius: AppShape.field,
          ),
          child: AyreIcon(glyph, color: t.accentInk, size: 20),
        ),
        const SizedBox(width: AppSpace.sm),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Semantics(header: true, child: Text(title, style: AppTypo.rowLabel(t))),
              const SizedBox(height: AppSpace.xxs),
              AyreText(text, style: AppTypo.body(t, color: t.foregroundMuted)),
            ],
          ),
        ),
      ],
    );
  }
}

class OnboardingStart extends StatelessWidget {
  const OnboardingStart({
    super.key,
    required this.preview,
    required this.onFinish,
  });

  final bool preview;
  final ValueChanged<OnboardingExit> onFinish;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final store = SubscriptionService.instance;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: t.surface,
        border: Border(top: BorderSide(color: t.hairline)),
      ),
      child: SafeArea(
        top: false,
        child: ContentWidth(
          maxWidth: 512,
          child: Padding(
            padding: EdgeInsets.fromLTRB(
              AppSpace.gutterOf(context),
              AppSpace.md,
              AppSpace.gutterOf(context),
              AppSpace.sm,
            ),
            child: preview
                ? _actions(context, null)
                : ListenableBuilder(
                    listenable: store,
                    builder: (context, _) => _actions(context, eligibleTrial(store)),
                  ),
          ),
        ),
      ),
    );
  }

  Widget _actions(BuildContext context, SubscriptionPlan? offer) {
    final t = context.tokens;
    final store = SubscriptionService.instance;
    final showTrial = preview || offer != null;
    final checking = store.operation == SubscriptionOperation.loadingPlans;
    final unknown = !preview && !checking && store.plans.isEmpty;
    final String detail;
    if (preview) {
      detail = 'Preview only. These buttons close the introduction. '
          'No trial or payment will start.';
    } else if (offer != null) {
      detail = 'Create your account, then confirm the offer in the store. '
          '${_billingTerms(offer)}';
    } else if (checking) {
      detail = 'Checking free trial availability. You can create a free account now.';
    } else if (unknown) {
      detail = 'We couldn’t check offers. Try again or check your eligibility '
          'under View plans on Home after you sign in.';
    } else {
      detail = 'No subscription needed. You can review plans and prices on Home.';
    }

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (showTrial || unknown) ...[
          Text(
            preview ? 'Free trial preview' : offer?.offer ?? 'Looking for a free trial?',
            style: AppTypo.rowLabel(t, color: t.isDark ? t.highlight : t.accentInk),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: AppSpace.xxs),
        ],
        Semantics(
          liveRegion: true,
          child: AyreText(
            detail,
            textAlign: TextAlign.center,
            style: AppTypo.meta(t),
          ),
        ),
        const SizedBox(height: AppSpace.sm),
        if (showTrial) ...[
          AyreButton(
            label: preview ? 'Start a Free Trial' : offer!.purchaseLabel,
            onPressed: () {
              if (!preview &&
                  eligibleTrial(store, selectionId: offer!.selectionId) == null) {
                return;
              }
              onFinish(OnboardingExit.startTrial);
            },
          ),
          TextButton(
            style: TextButton.styleFrom(
              foregroundColor: t.link,
              minimumSize: const Size.square(AppSpace.minTarget),
            ),
            onPressed: () => onFinish(OnboardingExit.createAccount),
            child: const Text('Create a free account instead', textAlign: TextAlign.center),
          ),
        ] else ...[
          AyreButton(
            label: 'Create a free account',
            onPressed: () => onFinish(OnboardingExit.createAccount),
          ),
          if (unknown)
            TextButton(
              style: TextButton.styleFrom(
                foregroundColor: t.link,
                minimumSize: const Size.square(AppSpace.minTarget),
              ),
              onPressed: store.loadPlans,
              child: const Text('Check again'),
            ),
        ],
      ],
    );
  }

  String _billingTerms(SubscriptionPlan plan) {
    if (plan.billingCycles == 1) return 'This prepaid plan doesn’t renew.';
    if (plan.billingCycles != null) {
      return 'Billing ends after ${plan.billingCycles} paid periods.';
    }
    return switch (defaultTargetPlatform) {
      TargetPlatform.iOS || TargetPlatform.macOS =>
        'Renews automatically. Cancel in Apple subscriptions at least '
            '24 hours before the trial ends to avoid a charge.',
      TargetPlatform.android =>
        'Renews automatically. Cancel in Google Play before the trial ends '
            'to avoid a charge.',
      _ => 'Renews automatically. Cancel in your store account before '
          'the trial ends to avoid a charge.',
    };
  }
}
