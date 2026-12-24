import 'package:material_ui/material_ui.dart';

import '../../app/theme/app_colors.dart';

/// Shows non-overlapping floating feedback messages consistently across Talenta.
abstract final class AppFeedback {
  static void show(
    BuildContext context,
    String message, {
    bool isSuccess = false,
    String? actionLabel,
    VoidCallback? onAction,
  }) {
    final messenger = ScaffoldMessenger.maybeOf(context);
    if (messenger == null) return;

    messenger
      ..clearSnackBars()
      ..showSnackBar(
        SnackBar(
          duration: const Duration(milliseconds: 2600),
          backgroundColor: isSuccess ? AppColors.successDark : null,
          content: Text(message),
          action: actionLabel != null && onAction != null
              ? SnackBarAction(
                  label: actionLabel,
                  textColor: Colors.white,
                  onPressed: onAction,
                )
              : null,
        ),
      );
  }
}
