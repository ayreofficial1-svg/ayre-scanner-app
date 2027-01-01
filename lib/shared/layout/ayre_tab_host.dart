import 'package:flutter/widgets.dart';

/// The dock's height, including the system inset, above each tab navigator.
/// Reserve this space at the end of scroll content or below fixed controls.
/// Padding the whole route would clip the page beside the curved dock.
///
/// `clearance` is `0` when the rail is shown, when the keyboard is open (the
/// dock is hidden then) and anywhere outside the shell.
class AyreTabHost extends InheritedWidget {
  const AyreTabHost({super.key, required this.clearance, required super.child});

  final double clearance;

  static double? maybeClearanceOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<AyreTabHost>()?.clearance;

  static double clearanceOf(BuildContext context) =>
      maybeClearanceOf(context) ?? 0;

  @override
  bool updateShouldNotify(AyreTabHost oldWidget) =>
      oldWidget.clearance != clearance;
}

/// The shell's extended body reports the entire dock as bottom safe padding.
/// Keep the viewport full height and let the scroll content consume it once.
class AyreTabPage extends StatelessWidget {
  const AyreTabPage({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return MediaQuery.removePadding(
      context: context,
      removeBottom: AyreTabHost.clearanceOf(context) > 0,
      child: child,
    );
  }
}
