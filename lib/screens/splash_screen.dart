import 'package:flutter/material.dart';

import '../theme/app_theme.dart';
import '../widgets/ayre_logo.dart';
import '../widgets/busy_indicator.dart';

const _tagline = 'Market research and recommendations.';

TextStyle _taglineStyle(AppThemeTokens t) => AppTypo.ui(
  fontSize: 13,
  fontWeight: FontWeight.w600,
  color: t.foregroundMuted,
);

/// Keep the lockup stationary while account and preferences load.
class AyreSplashScreen extends StatelessWidget {
  const AyreSplashScreen({super.key, this.status = 'Starting sign-in…'});

  final String status;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: context.tokens.background,
      body: AyreLoadingFrame(
        loading: true,
        overMast: false,
        semanticsLabel: status,
        child: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: EdgeInsets.symmetric(
                horizontal: AppSpace.gutterOf(context),
              ),
              child: const _SplashMark(),
            ),
          ),
        ),
      ),
    );
  }
}

class _SplashMark extends StatelessWidget {
  const _SplashMark();

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        const LogoMark(placement: LogoPlacement.splash),
        const SizedBox(height: AppSpace.s21),
        Text(_tagline, textAlign: TextAlign.center, style: _taglineStyle(t)),
      ],
    );
  }
}
