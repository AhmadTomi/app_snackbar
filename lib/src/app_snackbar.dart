import 'package:flutter/material.dart';
import 'app_snackbar_controller.dart';
import 'app_snackbar_scope.dart';
import 'app_snackbar_theme.dart';
import 'models.dart';

/// Primary public facade for displaying and configuring snackbars.
class AppSnackbar {
  AppSnackbar._();

  /// Creates a [TransitionBuilder] for `MaterialApp.builder` to automatically initialize
  /// the snackbar scope, optionally chaining your existing custom builder.
  ///
  /// Example with custom builder:
  /// ```dart
  /// MaterialApp(
  ///   builder: AppSnackbar.init(
  ///     builder: (context, child) {
  ///       return MyZoomLayout(child: child);
  ///     },
  ///   ),
  ///   home: const MyHomePage(),
  /// )
  /// ```
  static TransitionBuilder init({
    TransitionBuilder? builder,
    AppSnackbarTheme? theme,
    AppSnackbarController? controller,
  }) {
    return (BuildContext context, Widget? child) {
      Widget content = child ?? const SizedBox.shrink();
      if (builder != null) {
        content = builder(context, content);
      }
      return AppSnackbarScope(
        controller: controller,
        theme: theme,
        child: content,
      );
    };
  }

  /// Obtains the nearest [AppSnackbarController] from the widget tree, or falls back
  /// to [AppSnackbarController.instance].
  static AppSnackbarController of(BuildContext context) {
    return AppSnackbarScope.of(context);
  }

  /// Displays a new snackbar via the default global controller.
  static String show({
    required String title,
    required String description,
    required AppSnackbarType type,
    Duration? duration,
    AppSnackbarAction? action,
    IconData? icon,
    Color? customColor,
    bool? pauseOnHover,
  }) {
    return AppSnackbarController.instance.show(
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

  /// Displays a success snackbar.
  static String success(
    String title, [
    String description = '',
    Duration? duration,
    AppSnackbarAction? action,
  ]) {
    return AppSnackbarController.instance.success(
      title,
      description,
      duration,
      action,
    );
  }

  /// Displays a failed / error snackbar.
  static String failed(
    String title, [
    String description = '',
    Duration? duration,
    AppSnackbarAction? action,
  ]) {
    return AppSnackbarController.instance.failed(
      title,
      description,
      duration,
      action,
    );
  }

  /// Alias for [failed].
  static String error(
    String title, [
    String description = '',
    Duration? duration,
    AppSnackbarAction? action,
  ]) {
    return AppSnackbarController.instance.error(
      title,
      description,
      duration,
      action,
    );
  }

  /// Displays a warning snackbar.
  static String warning(
    String title, [
    String description = '',
    Duration? duration,
    AppSnackbarAction? action,
  ]) {
    return AppSnackbarController.instance.warning(
      title,
      description,
      duration,
      action,
    );
  }

  /// Displays an info snackbar.
  static String info(
    String title, [
    String description = '',
    Duration? duration,
    AppSnackbarAction? action,
  ]) {
    return AppSnackbarController.instance.info(
      title,
      description,
      duration,
      action,
    );
  }

  /// Removes a snackbar by [id].
  static void remove(String id) {
    AppSnackbarController.instance.remove(id);
  }

  /// Removes all active snackbars.
  static void clearAll() {
    AppSnackbarController.instance.clearAll();
  }
}
