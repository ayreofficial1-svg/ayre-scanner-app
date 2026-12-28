import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import 'package:ayre_scanner/shared/theme/app_theme.dart';

import 'onboarding_sample_data.dart';

/// From inspection to a price map to the weekly report. The small labels in
/// the diagrams repeat figures that are also set in scalable text below.
class OnboardingArt extends StatelessWidget {
  const OnboardingArt({super.key, required this.index, required this.reveal})
    : assert(index >= 0 && index < 3);

  final int index;
  final Animation<double> reveal;

  @override
  Widget build(BuildContext context) {
    final (paper, detail) = switch (index) {
      0 => (_market, _lens),
      1 => (_zones, _levels),
      _ => (_calendar, _results),
    };
    const stock = OnboardingSamples.recommendation;
    final settle = reveal.drive(CurveTween(curve: AppMotion.ease));
    return ExcludeSemantics(
      child: SizedBox.expand(
        child: FittedBox(
          fit: BoxFit.contain,
          child: SizedBox(
            width: 360,
            height: 210,
            child: Stack(
              fit: StackFit.expand,
              children: [
                _drawing(paper),
                if (index == 0)
                  SlideTransition(
                    position: Tween(
                      begin: const Offset(.035, 0),
                      end: Offset.zero,
                    ).animate(settle),
                    child: _drawing(detail),
                  )
                else
                  ClipRect(
                    clipper: index == 1 ? _Trace(settle, 145, 235) : _Trace(settle, 68, 294),
                    child: _drawing(detail),
                  ),
                if (index == 1) ...[
                  _label('₹${stock.exitPrice}', 280, 33),
                  _label('₹${stock.entry}', 280, 129),
                  _label('₹${stock.stop}', 280, 177),
                ],
                if (index == 2)
                  for (final (i, day) in const [
                    'Mon',
                    'Tue',
                    'Wed',
                    'Thu',
                    'Fri',
                  ].indexed)
                    _label(day, 49.0 + i * 48, 54, width: 44, size: 13),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _label(String text, double x, double y, {double width = 55, double size = 19}) =>
      Positioned(
        left: x,
        top: y - 12,
        width: width,
        height: 24,
        child: Center(
          child: Text(
            text,
            textDirection: TextDirection.ltr,
            textScaler: TextScaler.noScaling,
            style: AppTypo.num(
              fontSize: size,
              fontWeight: FontWeight.w800,
              color: const Color(0xFF0F3D2E),
              height: 1,
            ),
          ),
        ),
      );
}

/// Reveal just the paths, leaving prices and day labels readable throughout.
/// Coordinates are in the fixed 360 × 210 SVG viewport. Reclip at paint time.
class _Trace extends CustomClipper<Rect> {
  _Trace(this.progress, this.start, this.end) : super(reclip: progress);

  final Animation<double> progress;
  final double start;
  final double end;

  @override
  Rect getClip(Size size) => Rect.fromLTRB(
    0, 0, start + (end - start) * progress.value, size.height,
  );

  @override
  bool shouldReclip(_Trace old) =>
      old.progress != progress || old.start != start || old.end != end;
}

class PlanIllustration extends StatelessWidget {
  const PlanIllustration({super.key});

  @override
  Widget build(BuildContext context) =>
      ExcludeSemantics(child: _drawing(_reports, viewBox: '0 0 210 158'));
}

Widget _drawing(String shapes, {String viewBox = '0 0 360 210'}) => RepaintBoundary(
  child: SvgPicture.string(
    '<svg xmlns="http://www.w3.org/2000/svg" viewBox="$viewBox">$shapes</svg>',
  ),
);

// The faint ruled field, hollow candles, paper-white highlights and saffron
// marks echo the recommendation range divider and the notch on Investee cards.
const _grid = '''
<path d="M24 36H336M24 70H336M24 104H336M24 138H336M24 172H336M44 22V186M78 22V186M112 22V186M146 22V186M180 22V186M214 22V186M248 22V186M282 22V186M316 22V186" stroke="#41715B" stroke-width="1" fill="none"/>
<path d="M18 52V34H36M324 34H342V52M18 156V174H36M324 174H342V156" stroke="#8BB59B" stroke-width="2" fill="none"/>
''';

const _market =
    '''
$_grid
<path d="M24 142L55 126L86 131L117 109L148 112L179 101L210 73L241 58L272 79L303 88L336 61V172H24Z" fill="#295E47" opacity=".55"/>
<path d="M24 142L55 126L86 131L117 109L148 112L179 101L210 73L241 58L272 79L303 88L336 61" fill="none" stroke="#6CA886" stroke-width="1.6"/>
<g fill="none" stroke-linecap="round">
<path d="M34 102V157M80 102V146M241 33V93M310 59V112" stroke="#98D3AD" stroke-width="2"/>
<path d="M34 121V141M80 115V129M241 44V70M310 75V97" stroke="#98D3AD" stroke-width="10" stroke-linecap="butt"/>
<path d="M57 85V136M264 39V88M287 55V115M333 34V90" stroke="#D8DED0" stroke-width="2"/>
<path d="M52 97H62V120H52ZM259 52H269V73H259ZM282 69H292V104H282ZM328 46H338V73H328Z" fill="#164735" stroke="#D8DED0" stroke-width="2"/>
</g>
<path d="M47 190H79M286 22H304M36 190H41M310 22H316" stroke="#85A896" stroke-width="2"/>
''';

// An enlarged section of the chart, with the marker centred over the
// candle being examined. The lens is an optical crop, not a second panel.
const _lens = '''
<path d="M207 139L268 193" stroke="#082F26" stroke-width="31" stroke-linecap="round"/>
<circle cx="158" cy="97" r="80" fill="#092F28"/>
<g transform="translate(155 89) rotate(42)">
<path fill="#C9C8AE" d="M68 -9H104V9H68Z"/>
<path fill="#FFF5D9" d="M68 -9H104V0H68Z"/>
<rect x="92" y="-15" width="72" height="30" rx="13" fill="#F78D30"/>
<path fill="#FFB449" d="M92 0V-3Q92 -15 104 -15H151Q164 -15 164 -3V0Z"/>
<path d="M104 -15V15M112 -15V15M148 -15V15" stroke="#143D30" stroke-width="3"/>
<path d="M119 -8H139" stroke="#FFF1BD" stroke-width="3" stroke-linecap="round"/>
</g>
<circle cx="155" cy="89" r="79" fill="#FFA139"/>
<path d="M76 89A79 79 0 0 1 234 89H76Z" fill="#FFCC72"/>
<circle cx="155" cy="89" r="70" fill="#11392D" stroke="#FFF3CF" stroke-width="3"/>
<circle cx="155" cy="89" r="64" fill="#1D5542"/>
<path d="M101 55H209M91 89H219M101 123H209M121 35V143M155 25V153M189 35V143" stroke="#477760" stroke-width="1.5"/>
<path d="M98 117L126 94L155 106L184 76L213 63" fill="none" stroke="#9EBFA0" stroke-width="2"/>
<path d="M103 82V116M130 57V126M183 47V104M209 72V111" stroke="#DBE9DA" stroke-width="2.5"/>
<path d="M97 92H109V107H97ZM123 76H137V110H123ZM203 81H215V96H203Z" fill="#174734" stroke="#F7F5EF" stroke-width="2.5" stroke-linejoin="round"/>
<rect x="176" y="60" width="14" height="31" rx="1.5" fill="#93DBAA"/>
<path d="M155 45V137" stroke="#FFAF45" stroke-width="3"/>
<rect x="146" y="68" width="18" height="48" rx="2" fill="#FFA139"/>
<path d="M146 91V68H164V91Z" fill="#FFCB6E"/>
<path d="M139 73V61H150M160 123H171V111" fill="none" stroke="#FFEBBE" stroke-width="2"/>
<path d="M105 64A56 56 0 0 1 132 38M141 35L146 34" fill="none" stroke="#F9F5E8" stroke-linecap="round" stroke-width="3.5"/>
''';

// The ₹120, ₹100 and ₹90 levels are spaced in proportion to the sample.
const _zones = '''
<path fill="#20563F" d="M23 33H237V129H23Z"/>
<path fill="#393F31" d="M23 129H237V177H23Z"/>
<path d="M42 22V188M81 22V188M120 22V188M159 22V188M198 22V188M237 22V188M23 65H237M23 97H237M23 153H237" stroke="#64876A" opacity=".42"/>
<path d="M17 33H246" stroke="#8AD9A8" stroke-width="2.2"/>
<path d="M17 129H246" stroke="#FFC063" stroke-width="2.2"/>
<path d="M17 177H246" stroke="#F5A88C" stroke-width="2.2"/>
<g stroke="#B5D9BC" stroke-width="2">
<path d="M34 113V159M70 95V140M106 68V115M142 113V143"/>
<path d="M30 128H38V149H30ZM66 104H74V125H66ZM102 81H110V94H102ZM138 118H146V136H138Z" fill="#B5D9BC"/>
</g>
<g stroke="#F4F0E6" stroke-width="2">
<path d="M52 102V148M88 77V109M124 82V128"/>
<path d="M48 109H56V130H48ZM84 85H92V98H84ZM120 93H128V114H120Z" fill="#174634"/>
</g>
<path fill="#A7E4B9" d="M241 33L254 15H330Q341 15 341 26V40Q341 51 330 51H254Z"/>
<path fill="#FFBE5F" d="M241 129L254 111H330Q341 111 341 122V136Q341 147 330 147H254Z"/>
<path fill="#FFB9A3" d="M241 177L254 159H330Q341 159 341 170V184Q341 195 330 195H254Z"/>
<g stroke="#0F3D2E" fill="none" stroke-width="2.4" stroke-linejoin="round" stroke-linecap="round">
<circle cx="267" cy="33" r="9"/><circle cx="267" cy="33" r="4"/>
<path d="M270 120H276V138H270M257 129H269M264 124L269 129L264 134"/>
<path d="M267 167L275 170Q276 181 267 187Q258 181 259 170ZM264 176H270"/>
</g>
''';

const _levels = '''
<path d="M159 129L174 100L185 108L201 70L211 77L226 33" stroke="#98E7B0" stroke-width="3.2" fill="none" stroke-linejoin="round" stroke-linecap="round"/>
<path d="M159 129L185 156L201 147L226 177" stroke="#FFB39D" stroke-width="3.2" fill="none" stroke-linejoin="round" stroke-dasharray="6 6" stroke-linecap="round"/>
<circle cx="226" cy="33" r="6.5" fill="#144332" stroke="#98E7B0" stroke-width="3.2"/>
<path d="M220 171H232V183H220Z" fill="#153E31" stroke="#FFB39D" stroke-width="3"/>
<circle cx="159" cy="129" r="14" fill="#FFB449" opacity=".28"/>
<circle cx="159" cy="129" r="8.5" fill="#FFA139" stroke="#FFF4DC" stroke-width="3"/>
''';

const _calendar = '''
<path d="M22 73H339M12 81H29M318 145H352M35 166H15M82 200H276" stroke="#5F9478" stroke-width="1.8"/>
<rect x="49" y="36" width="259" height="157" rx="14" fill="#092D24"/>
<rect x="47" y="31" width="263" height="157" rx="13" fill="#7DA98E"/>
<rect x="44" y="26" width="269" height="157" rx="13" fill="#C0D5BB"/>
<rect x="41" y="20" width="275" height="157" rx="13" fill="#F8F5E9"/>
<path fill="#FFB64F" d="M41 35Q41 20 56 20H301Q316 20 316 35V69H41Z"/>
<path d="M41 69H316" stroke="#DA8730" stroke-width="2.5"/>
<path d="M71 31V14M119 31V14M167 31V14M215 31V14M263 31V14" stroke="#103C2D" stroke-width="11" stroke-linecap="round"/>
<path d="M70 29V13M118 29V13M166 29V13M214 29V13M262 29V13" stroke="#E4E9CF" stroke-width="4.5" stroke-linecap="round"/>
<path d="M71 79V166M119 79V166M167 79V166M215 79V166M263 79V166" stroke="#CDD6C8" stroke-width="1.6"/>
<path d="M53 130H303" stroke="#84A18E" stroke-dasharray="4 5" stroke-width="1.5"/>
<path d="M284 17H303V48L293.5 41L284 48Z" fill="#0D4435"/>
''';

const _results = '''
<path d="M71 141L92 119L106 134L119 130" fill="none" stroke="#7E9B8B" stroke-width="3.5" stroke-linejoin="round"/>
<path d="M119 130L141 111L167 119L193 99L215 107L246 93L263 88" fill="none" stroke="#196344" stroke-width="4.7" stroke-linejoin="round" stroke-linecap="round"/>
<path d="M119 130L146 144L167 138L191 141L215 151" fill="none" stroke="#B74A32" stroke-width="4.7" stroke-linejoin="round" stroke-linecap="round"/>
<circle cx="119" cy="130" r="7" fill="#FFAE42" stroke="#113D31" stroke-width="3"/>
<circle cx="263" cy="88" r="8" fill="#F8F5E9" stroke="#196344" stroke-width="3.8"/>
<circle cx="263" cy="88" r="3" fill="#196344"/>
<rect x="208" y="144" width="14" height="14" rx="2" fill="#B74A32"/>
<path d="M279 88H291M285 82V94" stroke="#196344" stroke-width="3" stroke-linecap="round"/>
<path d="M232 151H244" stroke="#B74A32" stroke-width="3" stroke-linecap="round"/>
''';

// The same marked research sheets at the much smaller plan-header size.
const _reports = '''
<g transform="translate(105 82) rotate(-14)">
<rect x="-79" y="-52" width="146" height="101" rx="11" fill="#77AA89"/>
<rect x="-77" y="-52" width="150" height="103" rx="11" fill="#B5CEAB" transform="rotate(11)"/>
</g>
<g transform="translate(118 80) rotate(8)">
<rect x="-74" y="-52" width="148" height="107" rx="12" fill="#082F27"/>
<rect x="-74" y="-56" width="148" height="105" rx="12" fill="#F8F5E9"/>
<path d="M-56 -28H14" stroke="#0F3D2E" stroke-width="9" stroke-linecap="round"/>
<path d="M29 -57H52V-14L40 -22L29 -14Z" fill="#FF9933"/>
<path d="M-56 31H55M-37 -6V30M-3 -6V30M31 -6V30" stroke="#C0D3BD" stroke-width="3"/>
<path d="M-55 19L-30 2L-12 13L11 -5L33 10L54 -5" fill="none" stroke="#166348" stroke-width="7" stroke-linecap="round" stroke-linejoin="round"/>
<circle cx="54" cy="-5" r="7" fill="#FF9933" stroke="#0F3D2E" stroke-width="3"/>
</g>
''';
