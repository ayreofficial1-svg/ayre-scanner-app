import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:url_launcher/url_launcher.dart';

import 'package:ayre_scanner/shared/theme/app_theme.dart';

/// Keep the original control available for retry and leave a selectable
/// fallback when the device cannot open a link or write to the clipboard.
class DeviceAction extends StatefulWidget {
  const DeviceAction.link(
    this.url, {
    super.key,
    this.app,
    required this.builder,
  }) : text = null,
       selectable = false;

  const DeviceAction.copy(
    this.text, {
    super.key,
    this.selectable = false,
    required this.builder,
  }) : url = null,
       app = null;

  final Uri? url;
  final Uri? app;
  final String? text;

  /// Whether the original value is already selectable above this action.
  final bool selectable;
  final Widget Function(VoidCallback invoke, bool busy) builder;

  @override
  State<DeviceAction> createState() => _DeviceActionState();
}

class _DeviceActionState extends State<DeviceAction> {
  bool _busy = false;
  String? _error;

  @override
  void didUpdateWidget(DeviceAction oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.url != widget.url || oldWidget.text != widget.text) {
      _error = null;
    }
  }

  Future<void> _invoke() async {
    if (_busy) return;
    final url = widget.url;
    final text = widget.text;
    setState(() => _busy = true);
    String? error;
    if (url != null) {
      error = 'Couldn’t open this link. Tap it to retry or copy the address.';
      for (final uri in [?widget.app, url]) {
        try {
          if (await launchUrl(uri, mode: LaunchMode.externalApplication)) {
            error = null;
            break;
          }
        } catch (_) {
          // A missing app handler can still fall back to the browser.
        }
      }
    } else if (text != null) {
      try {
        await Clipboard.setData(ClipboardData(text: text));
      } catch (_) {
        error = 'Couldn’t copy. Try again or select the text manually.';
      }
    }
    if (!mounted) return;
    setState(() {
      _busy = false;
      if (url == widget.url && text == widget.text) _error = error;
    });
    if (text != null && error == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Copied')),
        snackBarAnimationStyle: AppMotion.snackBarStyleOf(context),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        widget.builder(_invoke, _busy),
        if (_error case final message?)
          Padding(
            padding: const EdgeInsets.all(AppSpace.s8),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: AppSpace.xxs,
              children: [
                Semantics(
                  liveRegion: true,
                  child: Text(
                    message,
                    style: AppTypo.hint(t, color: t.negativeText),
                  ),
                ),
                if (!widget.selectable)
                  SelectableText(
                    widget.text ?? widget.url.toString(),
                    style: AppTypo.body(t),
                  ),
                if (widget.url case final url?)
                  DeviceAction.copy(
                    url.toString(),
                    selectable: true,
                    builder: (invoke, busy) => TextButton(
                      onPressed: busy ? null : invoke,
                      child: const Text('Copy link'),
                    ),
                  ),
              ],
            ),
          ),
      ],
    );
  }
}
