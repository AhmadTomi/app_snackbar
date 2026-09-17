import 'package:flutter/material.dart';
import 'models.dart';

/// Configuration theme for styling and layout behaviors of [AppSnackbar].
class AppSnackbarTheme {
  /// Alignment of the snackbar list on desktop screens.
  final Alignment desktopAlignment;

  /// Alignment of the snackbar list on mobile screens.
  final Alignment mobileAlignment;

  /// Max width breakpoint below which the layout adapts to mobile.
  final double mobileBreakpoint;

  /// Fixed width of each snackbar card on desktop.
  final double desktopWidth;

  /// Outer padding for the entire snackbar container relative to the window edge.
  final EdgeInsetsGeometry padding;

  /// Margin around each individual snackbar card.
  final EdgeInsets cardMargin;

  /// Inner padding inside each individual snackbar card.
  final EdgeInsets cardPadding;

  /// Border radius of the snackbar card.
  final BorderRadius borderRadius;

  /// Box shadows applied to the snackbar card.
  final List<BoxShadow> boxShadow;

  /// Default auto-dismiss duration if not explicitly provided per snackbar.
  final Duration defaultDuration;

  /// Duration for the insert animation.
  final Duration insertAnimationDuration;

  /// Duration for the remove animation.
  final Duration removeAnimationDuration;

  /// Whether to pause the auto-dismiss timer when the mouse cursor hovers over the card.
  final bool pauseOnHover;

  /// Color palette for each snackbar type.
  final Color successColor;
  final Color failedColor;
  final Color warningColor;
  final Color infoColor;

  /// Icons displayed for each snackbar type.
  final IconData successIcon;
  final IconData failedIcon;
  final IconData warningIcon;
  final IconData infoIcon;

  /// Custom typography for title and description.
  final TextStyle? titleTextStyle;
  final TextStyle? descriptionTextStyle;

  /// Explicitly forces mobile (`true`) or desktop (`false`) layout behavior.
  /// If null (default), layout dynamically adapts based on [mobileBreakpoint].
  final bool? isMobileOverride;

  const AppSnackbarTheme({
    this.desktopAlignment = Alignment.bottomRight,
    this.mobileAlignment = Alignment.topCenter,
    this.mobileBreakpoint = 500.0,
    this.isMobileOverride,
    this.desktopWidth = 300.0,
    this.padding = const EdgeInsets.symmetric(horizontal: 16, vertical: 26),
    this.cardMargin = const EdgeInsets.symmetric(horizontal: 6, vertical: 6),
    this.cardPadding = const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
    this.borderRadius = const BorderRadius.all(Radius.circular(8)),
    this.boxShadow = const [
      BoxShadow(color: Colors.black26, blurRadius: 6, offset: Offset(0, 1)),
      BoxShadow(color: Colors.black12, blurRadius: 2, offset: Offset(0, 1)),
    ],
    this.defaultDuration = const Duration(seconds: 3),
    this.insertAnimationDuration = const Duration(milliseconds: 150),
    this.removeAnimationDuration = const Duration(milliseconds: 300),
    this.pauseOnHover = true,
    this.successColor = Colors.green,
    this.failedColor = Colors.red,
    this.warningColor = Colors.orange,
    this.infoColor = Colors.blue,
    this.successIcon = Icons.check_circle_outline_rounded,
    this.failedIcon = Icons.error_outline_rounded,
    this.warningIcon = Icons.warning_amber_rounded,
    this.infoIcon = Icons.info_outline_rounded,
    this.titleTextStyle,
    this.descriptionTextStyle,
  });

  /// Resolves the background color for a given [AppSnackbarType].
  Color colorForType(AppSnackbarType type) {
    switch (type) {
      case AppSnackbarType.success:
        return successColor;
      case AppSnackbarType.failed:
        return failedColor;
      case AppSnackbarType.warning:
        return warningColor;
      case AppSnackbarType.info:
        return infoColor;
    }
  }

  /// Resolves the icon for a given [AppSnackbarType].
  IconData iconForType(AppSnackbarType type) {
    switch (type) {
      case AppSnackbarType.success:
        return successIcon;
      case AppSnackbarType.failed:
        return failedIcon;
      case AppSnackbarType.warning:
        return warningIcon;
      case AppSnackbarType.info:
        return infoIcon;
    }
  }

  AppSnackbarTheme copyWith({
    Alignment? desktopAlignment,
    Alignment? mobileAlignment,
    double? mobileBreakpoint,
    double? desktopWidth,
    EdgeInsetsGeometry? padding,
    EdgeInsets? cardMargin,
    EdgeInsets? cardPadding,
    BorderRadius? borderRadius,
    List<BoxShadow>? boxShadow,
    Duration? defaultDuration,
    Duration? insertAnimationDuration,
    Duration? removeAnimationDuration,
    bool? pauseOnHover,
    Color? successColor,
    Color? failedColor,
    Color? warningColor,
    Color? infoColor,
    IconData? successIcon,
    IconData? failedIcon,
    IconData? warningIcon,
    IconData? infoIcon,
    TextStyle? titleTextStyle,
    TextStyle? descriptionTextStyle,
    bool? isMobileOverride,
  }) {
    return AppSnackbarTheme(
      desktopAlignment: desktopAlignment ?? this.desktopAlignment,
      mobileAlignment: mobileAlignment ?? this.mobileAlignment,
      mobileBreakpoint: mobileBreakpoint ?? this.mobileBreakpoint,
      isMobileOverride: isMobileOverride ?? this.isMobileOverride,
      desktopWidth: desktopWidth ?? this.desktopWidth,
      padding: padding ?? this.padding,
      cardMargin: cardMargin ?? this.cardMargin,
      cardPadding: cardPadding ?? this.cardPadding,
      borderRadius: borderRadius ?? this.borderRadius,
      boxShadow: boxShadow ?? this.boxShadow,
      defaultDuration: defaultDuration ?? this.defaultDuration,
      insertAnimationDuration: insertAnimationDuration ?? this.insertAnimationDuration,
      removeAnimationDuration: removeAnimationDuration ?? this.removeAnimationDuration,
      pauseOnHover: pauseOnHover ?? this.pauseOnHover,
      successColor: successColor ?? this.successColor,
      failedColor: failedColor ?? this.failedColor,
      warningColor: warningColor ?? this.warningColor,
      infoColor: infoColor ?? this.infoColor,
      successIcon: successIcon ?? this.successIcon,
      failedIcon: failedIcon ?? this.failedIcon,
      warningIcon: warningIcon ?? this.warningIcon,
      infoIcon: infoIcon ?? this.infoIcon,
      titleTextStyle: titleTextStyle ?? this.titleTextStyle,
      descriptionTextStyle: descriptionTextStyle ?? this.descriptionTextStyle,
    );
  }
}
