part of 'app_theme.dart';

/// A short slide and fade for routes using the app's page transition.
class TerminalPageTransitions extends PageTransitionsBuilder {
  const TerminalPageTransitions();

  @override
  Duration get transitionDuration => AppMotion.pageTransition;

  @override
  Duration get reverseTransitionDuration => AppMotion.pageDismiss;

  @override
  Widget buildTransitions<T>(
    PageRoute<T>? route,
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) {
    if (MediaQuery.disableAnimationsOf(context)) return child;

    // Keep the previous page still. A dialog rises, while drilling into a
    // detail follows the reading direction. Pop retraces the same path.
    final incoming = animation.drive(CurveTween(curve: AppMotion.easeInOut));
    return FadeTransition(
      opacity: incoming,
      child: SlideTransition(
        textDirection: Directionality.of(context),
        position: Tween<Offset>(
          begin: route?.fullscreenDialog == true
              ? const Offset(0, 0.035)
              : const Offset(0.05, 0),
          end: Offset.zero,
        ).animate(incoming),
        child: child,
      ),
    );
  }
}

/// Use Cupertino's interactive back gesture on Apple platforms and the
/// app's directional transitions elsewhere.
Route<T> terminalRoute<T>({
  required WidgetBuilder builder,
  RouteSettings? settings,
  bool fullscreenDialog = false,
  Duration? transitionDuration,
}) {
  // Inside a tab navigator (A3) the page ends above the floating dock;
  // anywhere else `AyreDockClearance` does nothing.
  Widget wrapped(BuildContext context) =>
      AyreDockClearance(child: builder(context));
  return switch (defaultTargetPlatform) {
    TargetPlatform.iOS || TargetPlatform.macOS => _AyreCupertinoRoute<T>(
      builder: wrapped,
      settings: settings,
      fullscreenDialog: fullscreenDialog,
      duration: transitionDuration,
    ),
    _ => _AyreMaterialRoute<T>(
      builder: wrapped,
      settings: settings,
      fullscreenDialog: fullscreenDialog,
      duration: transitionDuration,
    ),
  };
}

Duration _routeDuration(NavigatorState? navigator, Duration duration) {
  final context = navigator?.context;
  final reduce = context
      ?.getInheritedWidgetOfExactType<MediaQuery>()
      ?.data
      .disableAnimations;
  return reduce == true ? Duration.zero : duration;
}

class _AyreMaterialRoute<T> extends MaterialPageRoute<T> {
  _AyreMaterialRoute({
    required super.builder,
    super.settings,
    super.fullscreenDialog,
    this.duration,
  });

  final Duration? duration;

  @override
  Duration get transitionDuration =>
      _routeDuration(navigator, duration ?? AppMotion.pageTransition);

  @override
  Duration get reverseTransitionDuration =>
      _routeDuration(navigator, duration ?? AppMotion.pageDismiss);
}

class _AyreCupertinoRoute<T> extends CupertinoPageRoute<T> {
  _AyreCupertinoRoute({
    required super.builder,
    super.settings,
    super.fullscreenDialog,
    this.duration,
  });

  final Duration? duration;

  @override
  Duration get transitionDuration =>
      _routeDuration(navigator, duration ?? AppMotion.pageTransition);

  @override
  Duration get reverseTransitionDuration =>
      _routeDuration(navigator, duration ?? AppMotion.pageDismiss);

  @override
  bool didPop(T? result) {
    // Reduce Motion can change while this page is open. Match the Material
    // route's refresh of the controller without replacing the back gesture.
    controller?.reverseDuration = reverseTransitionDuration;
    return super.didPop(result);
  }
}
