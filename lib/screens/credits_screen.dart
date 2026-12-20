import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../theme/app_theme.dart';
import '../widgets/ayre_components.dart';
import '../widgets/ayre_icons.dart';
import '../widgets/ayre_page_header.dart';

class CreditsScreen extends StatelessWidget {
  const CreditsScreen({super.key});

  static final _instagram = Uri.parse('instagram://user?username=guricreates');
  static final _profile = Uri.parse('https://www.instagram.com/guricreates/');
  static final _tickerLogos = Uri.parse(
    'https://www.allinvestview.com/tools/ticker-logos/',
  );

  Future<void> _open(BuildContext context, Uri web, {Uri? app}) async {
    for (final uri in [?app, web]) {
      try {
        if (await launchUrl(uri, mode: LaunchMode.externalApplication)) return;
      } catch (_) {
        // A missing app handler should still allow the web link to open.
      }
    }
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Couldn’t open $web')),
      snackBarAnimationStyle: AppMotion.snackBarStyleOf(context),
    );
  }

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    Widget credit(String attribution, String link, VoidCallback onTap) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(attribution, style: AppTypo.reading(t)),
          Semantics(
            link: true,
            label: link,
            onTap: onTap,
            excludeSemantics: true,
            child: TextButton.icon(
              onPressed: onTap,
              style: TextButton.styleFrom(
                foregroundColor: t.accentInk,
                minimumSize: const Size.square(AppSpace.minTarget),
                padding: const EdgeInsets.symmetric(vertical: AppSpace.s8),
              ),
              icon: AyreIcon(AyreGlyph.external, size: 18, color: t.accentInk),
              label: Text(link),
            ),
          ),
        ],
      );
    }

    return AyrePageScaffold(
      title: 'Credits',
      children: [
        AyreCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              credit(
                'App logo: designed by Gurkirat Singh',
                '@guricreates on Instagram',
                () => _open(context, _profile, app: _instagram),
              ),
              Divider(color: t.hairline, height: AppSpace.s21),
              credit(
                'Ticker logos by AllInvestView',
                'AllInvestView',
                () => _open(context, _tickerLogos),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
