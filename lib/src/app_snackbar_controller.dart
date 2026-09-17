import 'package:flutter/material.dart';
import 'app_snackbar_theme.dart';
import 'models.dart';

/// Controller responsible for managing active snackbars, animated insertions/removals,
/// timer pauses, and responsive mode switching.
class AppSnackbarController with ChangeNotifier {
  /// Default singleton instance used for global, context-less invocations.
  static final AppSnackbarController instance = AppSnackbarController();

  final GlobalKey<AnimatedListState> listKey = GlobalKey<AnimatedListState>();
  final List<AppSnackbarItemData> _items = [];

  List<AppSnackbarItemData> get items => List.unmodifiable(_items);

  AppSnackbarTheme _theme = const AppSnackbarTheme();
  AppSnackbarTheme get theme => _theme;
  set theme(AppSnackbarTheme value) {
    _theme = value;
  }

  int _counter = 0;
  bool _isMobile = false;
  bool _isDisposed = false;

  bool get isMobile => _isMobile;
  bool get isDisposed => _isDisposed;

  /// Callback function provided by [AppSnackbarScope] to build the remove animation widget.
  Widget Function(AppSnackbarItemData item, Animation<double> animation, bool isMobile)?
      itemBuilder;

  /// Updates whether the layout is currently evaluated as mobile.
  set setIsMobile(bool value) {
    if (_isDisposed) return;
    if (_isMobile == value) return;

    _isMobile = value;

    // Mobile single-item behavior: clean up older items immediately.
    if (_isMobile && _items.length > 1) {
      final itemsToRemove = _items.sublist(1);
      for (final item in itemsToRemove) {
        _removeInternal(item.id, notify: false);
      }
    }

    _scheduleNotify();
  }

  /// Adds and displays a new snackbar.
  String show({
    required String title,
    required String description,
    required AppSnackbarType type,
    Duration? duration,
    AppSnackbarAction? action,
    IconData? icon,
    Color? customColor,
    bool? pauseOnHover,
  }) {
    if (_isDisposed) return '';

    _counter++;
    final id = _counter.toString();

    final item = AppSnackbarItemData(
      id: id,
      title: title,
      description: description,
      type: type,
      duration: duration ?? _theme.defaultDuration,
      action: action,
      icon: icon,
      customColor: customColor,
      pauseOnHover: pauseOnHover ?? _theme.pauseOnHover,
      onDurationEnd: () {
        remove(id);
      },
    );

    // If mobile, keep only the latest item.
    if (_isMobile && _items.isNotEmpty) {
      for (final existing in List.of(_items)) {
        _removeInternal(existing.id, notify: false);
      }
    }

    _items.insert(0, item);

    final animatedList = listKey.currentState;
    if (animatedList != null) {
      animatedList.insertItem(
        0,
        duration: _theme.insertAnimationDuration,
      );
    }

    notifyListeners();
    return id;
  }

  /// Shorthand to show a success snackbar.
  String success(
    String title, [
    String description = '',
    Duration? duration,
    AppSnackbarAction? action,
  ]) =>
      show(
        title: title,
        description: description,
        type: AppSnackbarType.success,
        duration: duration,
        action: action,
      );

  /// Shorthand to show a failed / error snackbar.
  String failed(
    String title, [
    String description = '',
    Duration? duration,
    AppSnackbarAction? action,
  ]) =>
      show(
        title: title,
        description: description,
        type: AppSnackbarType.failed,
        duration: duration,
        action: action,
      );

  /// Alias for [failed].
  String error(
    String title, [
    String description = '',
    Duration? duration,
    AppSnackbarAction? action,
  ]) =>
      failed(title, description, duration, action);

  /// Shorthand to show a warning snackbar.
  String warning(
    String title, [
    String description = '',
    Duration? duration,
    AppSnackbarAction? action,
  ]) =>
      show(
        title: title,
        description: description,
        type: AppSnackbarType.warning,
        duration: duration,
        action: action,
      );

  /// Shorthand to show an info snackbar.
  String info(
    String title, [
    String description = '',
    Duration? duration,
    AppSnackbarAction? action,
  ]) =>
      show(
        title: title,
        description: description,
        type: AppSnackbarType.info,
        duration: duration,
        action: action,
      );

  /// Pauses the auto-dismiss timer of an item by [id].
  void pauseTimer(String id) {
    if (_isDisposed) return;
    final index = _items.indexWhere((e) => e.id == id);
    if (index != -1) {
      _items[index].pauseTimer();
    }
  }

  /// Resumes the auto-dismiss timer of an item by [id].
  void resumeTimer(String id) {
    if (_isDisposed) return;
    final index = _items.indexWhere((e) => e.id == id);
    if (index != -1) {
      _items[index].resumeTimer();
    }
  }

  /// Removes a snackbar by its [id].
  void remove(String id) {
    _removeInternal(id, notify: true);
  }

  /// Removes all active snackbars immediately.
  void clearAll() {
    if (_isDisposed || _items.isEmpty) return;
    for (final item in List.of(_items)) {
      _removeInternal(item.id, notify: false);
    }
    notifyListeners();
  }

  void _removeInternal(String id, {required bool notify}) {
    if (_isDisposed || _items.isEmpty) return;

    final index = _items.indexWhere((element) => element.id == id);
    if (index == -1) return;

    final removedItem = _items[index];
    removedItem.cancelTimer();
    _items.removeAt(index);

    final wasMobile = _isMobile;
    final animatedList = listKey.currentState;
    if (animatedList != null && itemBuilder != null) {
      animatedList.removeItem(
        index,
        (context, animation) => itemBuilder!(removedItem, animation, wasMobile),
        duration: _theme.removeAnimationDuration,
      );
    }

    if (notify) {
      notifyListeners();
    }
  }

  void _scheduleNotify() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!_isDisposed) notifyListeners();
    });
  }

  @override
  void dispose() {
    _isDisposed = true;
    for (final item in _items) {
      item.cancelTimer();
    }
    _items.clear();
    super.dispose();
  }
}
