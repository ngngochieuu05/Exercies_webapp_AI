import 'dart:async';

import 'package:material_ui/material_ui.dart';

/// Floating app notice above the current route; it does not block navigation.
class AppPopup {
  static VoidCallback? _dismissCurrent;

  static void show(BuildContext context, String message) {
    if (!context.mounted) return;
    final overlay = Overlay.maybeOf(context, rootOverlay: true);
    if (overlay == null) return;
    _dismissCurrent?.call();

    late final OverlayEntry entry;
    var active = true;
    void dismiss() {
      if (!active) return;
      active = false;
      entry.remove();
      entry.dispose();
      if (identical(_dismissCurrent, dismiss)) _dismissCurrent = null;
    }

    entry = OverlayEntry(
      builder: (context) => Positioned(
        top: MediaQuery.paddingOf(context).top + 20,
        left: 20,
        right: 20,
        child: Material(
          elevation: 10,
          borderRadius: BorderRadius.circular(16),
          color: Theme.of(context).colorScheme.surface,
          child: InkWell(
            borderRadius: BorderRadius.circular(16),
            onTap: dismiss,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
              child: Row(
                children: [
                  Icon(Icons.info_outline, color: Theme.of(context).colorScheme.primary),
                  const SizedBox(width: 12),
                  Expanded(child: Text(message, style: TextStyle(color: Theme.of(context).colorScheme.onSurface))),
                  const SizedBox(width: 8),
                  const Icon(Icons.close, size: 18),
                ],
              ),
            ),
          ),
        ),
      ),
    );
    _dismissCurrent = dismiss;
    overlay.insert(entry);
    Timer(const Duration(seconds: 4), dismiss);
  }
}
