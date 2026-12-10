import 'dart:async';
import 'package:flutter/material.dart';

/// Defines the visual type of the snackbar item.
enum AppSnackbarType {
  success,
  failed,
  warning,
  info,
}

/// An optional actionable button displayed within the snackbar card.
class AppSnackbarAction {
  /// The label displayed on the action button.
  final String label;

  /// Callback executed when the action button is pressed.
  final VoidCallback onPressed;

  /// Custom text style for the action button label.
  final TextStyle? textStyle;

  /// Custom background color for the action button.
  final Color? backgroundColor;

  const AppSnackbarAction({
    required this.label,
    required this.onPressed,
    this.textStyle,
    this.backgroundColor,
  });
}

/// Data model representing a single active snackbar notification.
class AppSnackbarItemData {
  final String id;
  final String title;
  final String description;
  final AppSnackbarType type;
  final Duration duration;
  final VoidCallback onDurationEnd;
  final AppSnackbarAction? action;
  final IconData? icon;
  final Color? customColor;
  final bool pauseOnHover;

  Timer? _timer;
  Duration _remainingDuration;
  DateTime? _lastResumedAt;
  bool _isPaused = false;
  bool _isCancelled = false;

  AppSnackbarItemData({
    required this.id,
    required this.title,
    required this.description,
    required this.type,
    required this.duration,
    required this.onDurationEnd,
    this.action,
    this.icon,
    this.customColor,
    this.pauseOnHover = true,
  }) : _remainingDuration = duration {
    // A non-positive duration means the snackbar never auto-dismisses.
    if (_autoDismiss) _startTimer(_remainingDuration);
  }

  bool get _autoDismiss => duration > Duration.zero;

  bool get isPaused => _isPaused;

  /// Starts the dismiss timer. A zero [dur] still fires asynchronously, so a
  /// resume never removes the item synchronously (e.g. while the widget tree
  /// is being unmounted).
  void _startTimer(Duration dur) {
    if (dur < Duration.zero || _isCancelled) return;
    _lastResumedAt = DateTime.now();
    _timer = Timer(dur, () {
      if (_isCancelled) return;
      cancelTimer();
      onDurationEnd();
    });
  }

  /// Pauses the auto-dismiss timer (e.g. when cursor hovers over the snackbar).
  void pauseTimer() {
    if (!pauseOnHover || !_autoDismiss || _isPaused || _isCancelled) return;
    _isPaused = true;
    if (_timer != null && _timer!.isActive) {
      _timer!.cancel();
      if (_lastResumedAt != null) {
        final elapsed = DateTime.now().difference(_lastResumedAt!);
        _remainingDuration = _remainingDuration - elapsed;
        if (_remainingDuration < Duration.zero) {
          _remainingDuration = Duration.zero;
        }
      }
    }
  }

  /// Resumes the auto-dismiss timer with the remaining duration.
  void resumeTimer() {
    if (!pauseOnHover || !_autoDismiss || !_isPaused || _isCancelled) return;
    _isPaused = false;
    _startTimer(
      _remainingDuration > Duration.zero ? _remainingDuration : Duration.zero,
    );
  }

  /// Cancels the timer completely and prevents further invocation.
  void cancelTimer() {
    _isCancelled = true;
    _timer?.cancel();
    _timer = null;
  }
}
