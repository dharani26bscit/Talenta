import 'package:material_ui/material_ui.dart';

/// Smooth, consistent fade + subtle slide page route used across Talenta.
///
/// Clears any lingering snackbar before transitioning so popups never float
/// awkwardly across pushed screens.
Route<T> buildAppRoute<T>(BuildContext context, Widget page) {
  ScaffoldMessenger.maybeOf(context)?.clearSnackBars();
  return PageRouteBuilder<T>(
    transitionDuration: const Duration(milliseconds: 220),
    reverseTransitionDuration: const Duration(milliseconds: 180),
    pageBuilder: (_, _, _) => page,
    transitionsBuilder: (_, animation, _, child) {
      final curved = CurvedAnimation(
        parent: animation,
        curve: Curves.easeOutCubic,
        reverseCurve: Curves.easeInCubic,
      );
      return FadeTransition(
        opacity: curved,
        child: SlideTransition(
          position: Tween<Offset>(
            begin: const Offset(0, 0.03),
            end: Offset.zero,
          ).animate(curved),
          child: child,
        ),
      );
    },
  );
}
