import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../theme/app_theme.dart';
import 'lesson_stage.dart' show AyreSlider;

/// The reader has its own paper and linework, with the app's financial colours.
class LearnColors {
  LearnColors.of(BuildContext context)
      : dark = Theme.of(context).brightness == Brightness.dark,
        gain = context.tokens.positiveText,
        loss = context.tokens.negativeText;

  final bool dark;
  final Color gain;
  final Color loss;
  Color get paper => dark ? const Color(0xff101a15) : const Color(0xfff6f6f0);
  Color get surface => dark ? const Color(0xff1c2b22) : const Color(0xffeeefe6);
  Color get ink => dark ? const Color(0xffe2e9de) : const Color(0xff29332d);
  Color get muted => dark ? const Color(0xffb0c3b5) : const Color(0xff52675b);
  Color get line => dark ? const Color(0xff41594a) : const Color(0xffc9d4c7);
  Color get sage => dark ? const Color(0xff294637) : const Color(0xffdce8d8);
  Color get forest => dark ? const Color(0xffb4dbb6) : const Color(0xff173d2d);
  Color get gold => dark ? const Color(0xffd5be8e) : const Color(0xff946222);

  Color tint(String subject) {
    final base = switch (subject) {
      'risk' => const Color(0xffd29933),
      'app' => const Color(0xff398981),
      'analysis' => const Color(0xff617ea8),
      'psychology' => const Color(0xff986a9c),
      'derivatives' => const Color(0xffbf7255),
      'safety' => const Color(0xff608d9c),
      _ => const Color(0xff698873),
    };
    return Color.alphaBlend(base.withValues(alpha: dark ? 0.26 : 0.14), paper);
  }

  TextStyle title([double size = 32]) => TextStyle(
    fontFamily: 'Georgia',
    fontFamilyFallback: const ['serif', 'Manrope'],
    fontSize: size,
    height: 1.13,
    fontWeight: FontWeight.w600,
    letterSpacing: -0.65,
    color: forest,
  );

  TextStyle get reading => AppTypo.ui(fontSize: 17, height: 1.55, color: ink);
  TextStyle get label => AppTypo.ui(
    fontSize: 16,
    fontWeight: FontWeight.w700,
    height: 1.35,
    color: ink,
  );
  TextStyle get meta => AppTypo.ui(
    fontSize: 12.5,
    fontWeight: FontWeight.w600,
    height: 1.45,
    color: muted,
  );
}

void showLearnPage(BuildContext context, Widget page) {
  Navigator.of(context).push(terminalRoute<void>(builder: (_) => page));
}

class LearnPage extends StatelessWidget {
  const LearnPage({
    super.key,
    required this.title,
    required this.child,
    this.actions = const [],
  });

  final String title;
  final Widget child;
  final List<Widget> actions;

  @override
  Widget build(BuildContext context) {
    final c = LearnColors.of(context);
    return Scaffold(
      backgroundColor: c.paper,
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 680),
            child: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  child: Row(
                    children: [
                      BackButton(color: c.forest),
                      Expanded(
                        child: Semantics(
                          header: true,
                          child: ConstrainedBox(
                            constraints: BoxConstraints(
                              maxHeight: (MediaQuery.sizeOf(context).height * 0.20)
                                  .clamp(48.0, 128.0).toDouble(),
                            ),
                            child: SingleChildScrollView(
                              primary: false,
                              child: Text(title, style: c.label),
                            ),
                          ),
                        ),
                      ),
                      ...actions,
                    ],
                  ),
                ),
                Expanded(child: child),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class LearnList extends StatelessWidget {
  const LearnList({super.key, required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final gutter = AppSpace.gutterOf(context);
    return ListView.builder(
      padding: EdgeInsets.fromLTRB(gutter, 8, gutter, 36),
      keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
      itemCount: children.length,
      itemBuilder: (context, index) => children[index],
    );
  }
}

class LearnHeading extends StatelessWidget {
  const LearnHeading(this.text, {super.key, this.action, this.onTap});

  final String text;
  final String? action;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 26, bottom: 8),
      child: Wrap(
        alignment: WrapAlignment.spaceBetween,
        crossAxisAlignment: WrapCrossAlignment.center,
        spacing: 12,
        children: [
          Semantics(
            header: true,
            child: Text(text, style: LearnColors.of(context).title(23)),
          ),
          if (action != null)
            TextButton(
              onPressed: onTap,
              style: TextButton.styleFrom(minimumSize: const Size(48, 48)),
              child: Text(action!),
            ),
        ],
      ),
    );
  }
}

/// Flexible editorial row with no fixed height or truncation.
class LearnRow extends StatelessWidget {
  const LearnRow({
    super.key,
    required this.title,
    required this.onTap,
    this.leading,
    this.subtitle,
    this.trailing,
  });

  final String title;
  final String? subtitle;
  final Widget? leading;
  final Widget? trailing;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = LearnColors.of(context);
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        child: Container(
          constraints: const BoxConstraints(minHeight: 56),
          decoration: BoxDecoration(
            border: Border(bottom: BorderSide(color: c.line, width: 0.7)),
          ),
          padding: const EdgeInsets.symmetric(vertical: 13),
          child: Row(
            children: [
              if (leading != null) ...[leading!, const SizedBox(width: 13)],
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title, style: c.label),
                    if (subtitle != null) ...[
                      const SizedBox(height: 4),
                      Text(subtitle!, style: c.meta),
                    ],
                  ],
                ),
              ),
              const SizedBox(width: 6),
              trailing ?? Icon(Icons.chevron_right, color: c.muted, size: 20),
            ],
          ),
        ),
      ),
    );
  }
}

/// A single disclosure pattern for controls, notes and privacy details.
/// Hidden controls keep their values without receiving focus or touch events.
class LearnDisclosure extends StatefulWidget {
  const LearnDisclosure({
    super.key, required this.title, required this.child, this.subtitle,
  });

  final String title;
  final String? subtitle;
  final Widget child;

  @override
  State<LearnDisclosure> createState() => _LearnDisclosureState();
}

class _LearnDisclosureState extends State<LearnDisclosure> {
  bool _expanded = false;
  bool _opened = false;

  @override
  Widget build(BuildContext context) {
    final c = LearnColors.of(context);
    final duration = MediaQuery.disableAnimationsOf(context)
        ? Duration.zero : const Duration(milliseconds: 210);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Semantics(
          expanded: _expanded,
          child: LearnRow(
            title: widget.title,
            subtitle: widget.subtitle,
            trailing: AnimatedRotation(
              duration: duration,
              turns: _expanded ? .5 : 0,
              child: Icon(Icons.expand_more, color: c.forest),
            ),
            onTap: () => setState(() {
              _opened = true;
              _expanded = !_expanded;
            }),
          ),
        ),
        if (_opened)
          ExcludeSemantics(
            excluding: !_expanded,
            child: ExcludeFocus(
              excluding: !_expanded,
              child: IgnorePointer(
                ignoring: !_expanded,
                child: ClipRect(
                  child: AnimatedAlign(
                    alignment: Alignment.topCenter,
                    heightFactor: _expanded ? 1 : 0,
                    curve: Curves.easeOutCubic,
                    duration: duration,
                    child: TickerMode(
                      enabled: _expanded,
                      child: Padding(
                        padding: const EdgeInsets.only(top: 12),
                        child: SizedBox(width: double.infinity, child: widget.child),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }
}

class LearnCanvas extends StatelessWidget {
  const LearnCanvas({super.key, required this.child, this.caption});

  final Widget child;
  final String? caption;

  @override
  Widget build(BuildContext context) {
    final c = LearnColors.of(context);
    return DecoratedBox(
      decoration: BoxDecoration(
        color: c.surface,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            RepaintBoundary(child: child),
            if (caption != null) ...[
              const SizedBox(height: 12),
              Text(caption!, style: c.meta),
            ],
          ],
        ),
      ),
    );
  }
}

typedef LearnBar = ({String label, double value, String display, Color color});

class LearnBars extends StatelessWidget {
  const LearnBars({super.key, required this.items, this.scale});

  final List<LearnBar> items;
  final double? scale;

  @override
  Widget build(BuildContext context) {
    final c = LearnColors.of(context);
    final maximum = items.fold<double>(
      scale ?? 0, (high, item) => math.max(high, item.value.abs()),
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final (index, item) in items.indexed) ...[
          if (index > 0) const SizedBox(height: 14),
          Wrap(
            alignment: WrapAlignment.spaceBetween,
            spacing: 8,
            children: [
              Text(item.label, style: c.meta),
              Text(item.display, style: c.label),
            ],
          ),
          const SizedBox(height: 5),
          ClipRRect(
            borderRadius: BorderRadius.circular(3),
            child: ColoredBox(
              color: c.line.withValues(alpha: 0.45),
              child: TweenAnimationBuilder<double>(
                tween: Tween<double>(begin: 0, end: maximum > 0 ? item.value.abs() / maximum : 0),
                duration: MediaQuery.disableAnimationsOf(context)
                    ? Duration.zero : const Duration(milliseconds: 320),
                curve: Curves.easeOutCubic,
                builder: (_, fraction, bar) => FractionallySizedBox(
                  alignment: AlignmentDirectional.centerStart,
                  widthFactor: fraction,
                  child: bar,
                ),
                child: ColoredBox(color: item.color, child: const SizedBox(height: 12)),
              ),
            ),
          ),
        ],
      ],
    );
  }
}

/// Automatically draw a new example when requested. Reduced motion always
/// starts with the completed diagram and leaves manual scrubbing available.
class LearnPlayback extends StatefulWidget {
  const LearnPlayback({
    super.key,
    required this.builder,
    this.duration = const Duration(seconds: 4),
    this.autoPlay = false,
    this.onComplete,
  });

  final Widget Function(BuildContext, double) builder;
  final Duration duration;
  final bool autoPlay;
  final VoidCallback? onComplete;

  @override
  State<LearnPlayback> createState() => _LearnPlaybackState();
}

class _LearnPlaybackState extends State<LearnPlayback>
    with SingleTickerProviderStateMixin {
  late final _clock = AnimationController(
    vsync: this, value: 1, duration: widget.duration,
  )..addStatusListener((status) {
    if (status == AnimationStatus.completed &&
        TickerMode.valuesOf(context).enabled &&
        ModalRoute.isCurrentOf(context) != false &&
        !MediaQuery.disableAnimationsOf(context)) {
      widget.onComplete?.call();
    }
  });
  bool _started = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.disableAnimationsOf(context)) {
      if (_clock.isAnimating) _clock.value = 1;
      _started = true;
    } else if (!TickerMode.valuesOf(context).enabled ||
        ModalRoute.isCurrentOf(context) == false) {
      _clock.stop();
    } else if (!_started && widget.autoPlay) {
      _started = true;
      _clock.forward(from: 0);
    }
  }

  @override
  void didUpdateWidget(LearnPlayback oldWidget) {
    super.didUpdateWidget(oldWidget);
    _clock.duration = widget.duration;
  }

  @override
  void dispose() {
    _clock.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final reduceMotion = MediaQuery.disableAnimationsOf(context);
    return AnimatedBuilder(
      animation: _clock,
      builder: (context, _) {
        final playing = _clock.isAnimating;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            widget.builder(context, _clock.value),
            const SizedBox(height: 8),
            Row(
              children: [
                if (!reduceMotion)
                  IconButton(
                    tooltip: playing ? 'Pause' : _clock.isCompleted ? 'Replay' : 'Play',
                    onPressed: () => setState(() {
                      if (playing) {
                        _clock.stop();
                      } else {
                        _clock.forward(from: _clock.isCompleted ? 0 : _clock.value);
                      }
                    }),
                    icon: Icon(playing ? Icons.pause : _clock.isCompleted
                        ? Icons.replay : Icons.play_arrow),
                  ),
                Expanded(
                  child: AyreSlider(
                    title: 'Illustration playback',
                    compact: true,
                    min: 0,
                    max: 1,
                    step: .01,
                    value: _clock.value,
                    format: (v) => '${(v * 100).round()}%',
                    onChanged: (value) => _clock.value = value,
                  ),
                ),
              ],
            ),
          ],
        );
      },
    );
  }
}
