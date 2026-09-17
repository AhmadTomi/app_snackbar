import 'package:flutter/material.dart';
import 'app_snackbar_controller.dart';
import 'app_snackbar_scope.dart';
import 'models.dart';

/// Extension methods on [BuildContext] for ergonomic access to [AppSnackbarController].
extension AppSnackbarContextExtension on BuildContext {
  /// Access the nearest or global [AppSnackbarController].
  AppSnackbarController get appSnackbar => AppSnackbarScope.of(this);

  /// Shows a snackbar in the current context scope.
  String showAppSnackbar({
    required String title,
    required String description,
    required AppSnackbarType type,
    Duration? duration,
    AppSnackbarAction? action,
    IconData? icon,
    Color? customColor,
    bool? pauseOnHover,
  }) {
    return appSnackbar.show(
      title: title,
      description: description,
      type: type,
      duration: duration,
      action: action,
      icon: icon,
      customColor: customColor,
      pauseOnHover: pauseOnHover,
    );
  }
}
