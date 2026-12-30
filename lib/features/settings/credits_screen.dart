import 'package:flutter/material.dart';

import 'package:ayre_scanner/shared/components/ayre_components.dart';
import 'package:ayre_scanner/shared/feedback/device_action.dart';
import 'package:ayre_scanner/shared/icons/ayre_icons.dart';
import 'package:ayre_scanner/shared/layout/ayre_page_header.dart';
import 'package:ayre_scanner/shared/theme/app_theme.dart';

class CreditsScreen extends StatelessWidget {
  const CreditsScreen({super.key});

  static final _instagram = Uri.parse('instagram://user?username=guricreates');
  static final _profile = Uri.parse('https://www.instagram.com/guricreates/');
  static final _tickerLogos = Uri.parse(
    'https://www.allinvestview.com/tools/ticker-logos/',
  );

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    Widget credit(String attribution, String link, Uri url, {Uri? app}) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(attribution, style: AppTypo.reading(t)),
          DeviceAction.link(
            url,
            app: app,
            builder: (onTap, busy) => Align(
              alignment: AlignmentDirectional.centerStart,
              child: Semantics(
                link: true,
                label: link,
                onTap: busy ? null : onTap,
                excludeSemantics: true,
                child: TextButton.icon(
                  onPressed: busy ? null : onTap,
                  style: TextButton.styleFrom(
                    foregroundColor: t.link,
                    minimumSize: const Size.square(AppSpace.minTarget),
                    padding: const EdgeInsets.symmetric(vertical: AppSpace.s8),
                  ),
                  icon: AyreIcon(
                    AyreGlyph.external,
                    size: 18,
                    color: t.accentInk,
                  ),
                  label: Text(
                    link,
                    style: AppTypo.bodyStrong(t, color: t.link).copyWith(
                      decoration: TextDecoration.underline,
                      decorationColor: t.link,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      );
    }

    return AyrePageScaffold(
      title: 'Credits',
      children: [
        AyreCard(
          padding: const EdgeInsets.all(AppSpace.md),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              credit(
                'App logo by Gurkirat Singh',
                '@guricreates on Instagram',
                _profile,
                app: _instagram,
              ),
              Divider(color: t.hairline, height: AppSpace.s21),
              credit(
                'Company logos by AllInvestView',
                'AllInvestView',
                _tickerLogos,
              ),
            ],
          ),
        ),
      ],
    );
  }
}
