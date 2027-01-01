import 'package:flutter/material.dart';

import 'package:ayre_scanner/shared/theme/app_theme.dart';

import 'ayre_tab_host.dart';

/// Opens an [AyreSheet] as a modal bottom sheet (D-11). Every bottom sheet in
/// the app goes through this so drag handle, radius, insets and dismissal
/// behave identically.
Future<T?> showAyreSheet<T>({
  required BuildContext context,
  required WidgetBuilder builder,
  bool isDismissible = true,
  // Confirmations and editors must also cover the tab dock and rail.
  bool useRootNavigator = false,
}) {
  return showModalBottomSheet<T>(
    context: context,
    useRootNavigator: useRootNavigator,
    requestFocus: true,
    isScrollControlled: true,
    useSafeArea: true,
    isDismissible: isDismissible,
    enableDrag: isDismissible,
    showDragHandle: false,
    barrierColor: context.tokens.scrim,
    sheetAnimationStyle: MediaQuery.disableAnimationsOf(context)
        ? AnimationStyle.noAnimation
        : const AnimationStyle(
            curve: AppMotion.ease,
            duration: AppMotion.overlaySlide,
            reverseCurve: AppMotion.easeInOut,
            reverseDuration: AppMotion.expand,
          ),
    builder: builder,
  );
}

/// The one bottom-sheet scaffold: drag handle, `AppRadius.sheet` top corners
/// (from the theme's `bottomSheetTheme`), keyboard and safe-area insets, and
/// scrolling when large text makes the content taller than the sheet allows.
class AyreSheet extends StatelessWidget {
  static const _defaultPadding = EdgeInsets.fromLTRB(
    AppSpace.s21,
    AppSpace.xs,
    AppSpace.s21,
    AppSpace.s21,
  );

  const AyreSheet({
    super.key,
    required this.child,
    this.title,
    this.padding = _defaultPadding,
  });

  /// Optional heading, set in the card-title role.
  final String? title;
  final Widget child;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final gutter = AppSpace.gutterOf(context);
    final dock = AyreTabHost.clearanceOf(context);
    // Full-width picker rows already have an inset for their text.
    final insetTitle = padding.horizontal == 0;
    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: SafeArea(
        top: false,
        bottom: dock == 0,
        child: SingleChildScrollView(
          padding: EdgeInsets.only(bottom: dock),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              ExcludeSemantics(
                child: Center(
                  child: Container(
                    margin: const EdgeInsets.only(
                      top: AppSpace.sm,
                      bottom: AppSpace.sm,
                    ),
                    width: 34,
                    height: 4,
                    decoration: BoxDecoration(
                      color: t.fieldBorder,
                      borderRadius: BorderRadius.circular(AppRadius.pill),
                    ),
                  ),
                ),
              ),
              Padding(
                padding: padding == _defaultPadding
                    ? _defaultPadding.copyWith(left: gutter, right: gutter)
                    : padding,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    if (title != null) ...[
                      Semantics(
                        header: true,
                        child: Padding(
                          padding: insetTitle
                              ? EdgeInsets.fromLTRB(gutter, AppSpace.xs, gutter, 0)
                              : EdgeInsets.zero,
                          child: Text(title!, style: AppTypo.sectionTitle(t)),
                        ),
                      ),
                      const SizedBox(height: AppSpace.s13),
                    ],
                    child,
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
