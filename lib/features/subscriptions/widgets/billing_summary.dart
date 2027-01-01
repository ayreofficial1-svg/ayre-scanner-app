part of 'paywall_widgets.dart';

/// The actual charge and cancellation conditions stay beside the purchase
/// button. Never show generic renewal text when there is no purchasable plan.
class BillingSummary extends StatelessWidget {
  const BillingSummary({super.key, required this.plan, this.action});
  final SubscriptionPlan plan;
  final Widget? action;

  String get _terms {
    final trial = plan.trial != null;
    final timing = trial ? 'after the trial' : 'when you confirm';
    final store = switch (defaultTargetPlatform) {
      TargetPlatform.iOS || TargetPlatform.macOS => 'Apple',
      TargetPlatform.android => 'Google Play',
      _ => 'Your store',
    };
    final charge = '$store charges you $timing.';
    if (plan.billingCycles == 1) return '$charge Prepaid. Does not renew.';
    if (plan.billingCycles case final count?) {
      return '$charge Billing ends after $count regular payments, one per billing period.';
    }
    if (defaultTargetPlatform == TargetPlatform.iOS ||
        defaultTargetPlatform == TargetPlatform.macOS) {
      return '$charge Renews automatically. '
          'Cancel in Apple Account settings at least 24 hours before '
          '${trial ? 'the trial or ' : ''}the current period ends. '
          'Apple may charge up to 24 hours before renewal.';
    }
    final where = defaultTargetPlatform == TargetPlatform.android
        ? 'Google Play subscriptions'
        : 'your store settings';
    final deadline = trial ? 'the trial ends to avoid a charge' : 'renewal';
    return '$charge Your plan renews automatically. Cancel in $where before $deadline.';
  }

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final trial = plan.trial;
    final introductory = plan.introductoryPrice;
    // Use the store's full localised amounts for every paid phase, including
    // offers where a discounted period follows a free trial.
    final charges = [
      if (trial != null)
        (trial, plan.currencyCode == 'INR' ? '₹0 today' : 'Free today'),
      if (introductory != null)
        (trial != null ? 'After the trial' : 'When you confirm', introductory),
      (
        introductory != null
            ? 'After the offer'
            : trial != null
            ? 'After the trial'
            : 'When you confirm',
        plan.renewalPrice,
      ),
    ];
    return AyreCard(
      padding: const EdgeInsets.all(AppSpace.s13),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Semantics(
            liveRegion: true,
            container: true,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (final (index, (timing, amount)) in charges.indexed) ...[
                  if (index > 0) Divider(height: AppSpace.lg, color: t.hairline),
                  Wrap(
                    spacing: AppSpace.s8,
                    runSpacing: AppSpace.xxs,
                    alignment: WrapAlignment.spaceBetween,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      AyreText(timing, style: AppTypo.bodyStrong(t)),
                      AyreText(amount, style: AppTypo.value(t, fontSize: 17)),
                    ],
                  ),
                ],
                const SizedBox(height: AppSpace.s8),
                AyreText(_terms, style: AppTypo.hint(t)),
              ],
            ),
          ),
          if (action case final button?) ...[
            const SizedBox(height: AppSpace.s13),
            button,
          ],
        ],
      ),
    );
  }
}

class PaywallFooter extends StatelessWidget {
  const PaywallFooter({super.key, this.restore});

  /// Restore moves up next to the store status if access is uncertain.
  final Widget? restore;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const HairlineDivider(),
        Wrap(
          alignment: WrapAlignment.center,
          spacing: AppSpace.md,
          children: [
            ?restore,
            _FooterLink(
              label: 'Terms',
              onTap: () => _open(context, (_) => const TermsScreen()),
            ),
            _FooterLink(
              label: 'Privacy policy',
              onTap: () => _open(context, (_) => const PrivacyPolicyScreen()),
            ),
          ],
        ),
        const ResearchDisclosure(),
      ],
    );
  }

  void _open(BuildContext context, WidgetBuilder builder) {
    Navigator.of(context).push(terminalRoute<void>(builder: builder));
  }
}

class _FooterLink extends StatelessWidget {
  const _FooterLink({required this.label, required this.onTap});

  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    return Semantics(
      link: true,
      label: label,
      onTap: onTap,
      excludeSemantics: true,
      child: PressableScale(
        onTap: onTap,
        child: ConstrainedBox(
          constraints: const BoxConstraints(
            minWidth: AppSpace.minTarget,
            minHeight: AppSpace.minTarget,
          ),
          child: Align(
            widthFactor: 1,
            alignment: Alignment.centerLeft,
            child: Text(
              label,
              style: AppTypo.fieldLabel(t, color: t.link).copyWith(
                decoration: TextDecoration.underline,
                decorationColor: t.link,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
