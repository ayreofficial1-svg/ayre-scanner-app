import 'dart:async';

import 'package:flutter/material.dart';

import 'package:ayre_scanner/features/learning/repositories/learning_repository.dart';
import 'package:ayre_scanner/shared/theme/app_theme.dart' show AppMotion;

/// Separate controls with the same name when a published page contains more
/// than one interactive block. Keep the draft alive across reader layouts.
class LabFields extends InheritedWidget {
  const LabFields({
    super.key,
    required this.prefix,
    required super.child,
    this.active = true,
  });

  final String prefix;
  final bool active;

  static bool isActive(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<LabFields>()?.active ?? true;

  @override
  bool updateShouldNotify(LabFields oldWidget) =>
      oldWidget.active != active || oldWidget.prefix != prefix;
}

/// A draft shared by both reading modes. A drag may update many times per frame.
/// Non-listening lookup lets controls restore their values during initState.
class LabMemory extends StatefulWidget {
  static const playback = 'playbackFraction';
  const LabMemory({
    super.key,
    required this.lessonId,
    required this.library,
    required this.child,
    this.initialFields = const {},
  });

  final String lessonId;
  final LearningRepository library;
  final Widget child;
  // Used once on entry, so switching readers does not reset an interaction.
  final Map<String, Object> initialFields;

  static T read<T>(BuildContext context, String field, T fallback) {
    field =
        (context.findAncestorWidgetOfExactType<LabFields>()?.prefix ?? '') +
        field;
    final value = context
        .findAncestorStateOfType<_LabMemoryState>()
        ?._values[field];
    if (value is T) return value;
    if (value is num && T == double) return value.toDouble() as T;
    return fallback;
  }

  static void save(BuildContext context, String field, Object value) {
    final prefix =
        context.findAncestorWidgetOfExactType<LabFields>()?.prefix ?? '';
    final draft = context.findAncestorStateOfType<_LabMemoryState>();
    if (draft == null || draft._values[prefix + field] == value) return;
    // A different price, path or sample starts a fresh animation. Pausing
    // and returning to the same example should keep the exact frame.
    if (field != playback) draft._values.remove(prefix + playback);
    draft._values[prefix + field] = value;
    draft._timer?.cancel();
    draft._timer = Timer(const Duration(milliseconds: 180), draft._flush);
  }

  static void reset(BuildContext context, String page) =>
      context.findAncestorStateOfType<_LabMemoryState>()?._reset(page);

  @override
  State<LabMemory> createState() => _LabMemoryState();
}

class _LabMemoryState extends State<LabMemory> with WidgetsBindingObserver {
  late final Map<String, Object> _values;
  Timer? _timer;
  late final String? _reader;
  late final LearningRepository _library;
  late final String _id;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _reader = widget.library.reader;
    _library = widget.library;
    _id = widget.lessonId;
    _values = {...?_library.progress.labValues[_id], ...widget.initialFields};
  }

  void _reset(String page) {
    final section = '${Uri.encodeComponent(page)}/';
    _values.removeWhere((key, _) => key.startsWith(section));
    _flush();
  }

  void _flush() {
    _timer?.cancel();
    _timer = null;
    if (_reader == null || _reader != _library.reader) return;
    unawaited(
      _library.saveLab(_id, Map.of(_values)).catchError((Object _) {
        if (mounted) {
          ScaffoldMessenger.maybeOf(context)?.showSnackBar(
            const SnackBar(
              content: Text('Couldn’t save the exercise on this device.'),
            ),
            snackBarAnimationStyle: AppMotion.snackBarStyleOf(context),
          );
        }
      }),
    );
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state != AppLifecycleState.resumed && _timer != null) _flush();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    if (_timer != null) _flush();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
