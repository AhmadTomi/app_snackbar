import 'package:flutter/material.dart';
import 'app_snackbar_controller.dart';
import 'app_snackbar_item.dart';
import 'app_snackbar_theme.dart';
import 'models.dart';

/// An InheritedWidget that provides the [AppSnackbarController] down the widget tree.
class AppSnackbarItemProvider extends InheritedWidget {
  final AppSnackbarController controller;

  const AppSnackbarItemProvider({
    super.key,
    required this.controller,
    required super.child,
  });

  static AppSnackbarController? of(BuildContext context) {
    return context
        .dependOnInheritedWidgetOfExactType<AppSnackbarItemProvider>()
        ?.controller;
  }

  @override
  bool updateShouldNotify(AppSnackbarItemProvider oldWidget) {
    return oldWidget.controller != controller;
  }
}

/// The root scope widget that overlays custom snackbar notifications above [child].
///
/// Can be placed at the root of your application or inside custom builders (such as
/// responsive zoom/scaling layouts using FittedBox or LayoutBuilder).
class AppSnackbarScope extends StatefulWidget {
  final Widget child;
  final AppSnackbarController? controller;
  final AppSnackbarTheme? theme;

  const AppSnackbarScope({
    super.key,
    required this.child,
    this.controller,
    this.theme,
  });

  /// Access the active [AppSnackbarController] from the nearest [AppSnackbarScope].
  static AppSnackbarController of(BuildContext context) {
    final controller = AppSnackbarItemProvider.of(context);
    return controller ?? AppSnackbarController.instance;
  }

  @override
  State<AppSnackbarScope> createState() => _AppSnackbarScopeState();
}

class _AppSnackbarScopeState extends State<AppSnackbarScope> {
  late AppSnackbarController _controller;

  @override
  void initState() {
    super.initState();
    _controller = widget.controller ?? AppSnackbarController.instance;
    _updateThemeAndBuilder();
  }

  @override
  void didUpdateWidget(covariant AppSnackbarScope oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.controller != oldWidget.controller) {
      _controller = widget.controller ?? AppSnackbarController.instance;
    }
    _updateThemeAndBuilder();
  }

  void _updateThemeAndBuilder() {
    final effectiveTheme = widget.theme ?? const AppSnackbarTheme();
    _controller.theme = effectiveTheme;
    _controller.itemBuilder = (item, animation, isMobile) {
      return buildSnackbarItem(item, animation, isMobile, effectiveTheme, _controller);
    };
  }

  static Widget buildSnackbarItem(
    AppSnackbarItemData item,
    Animation<double> animation,
    bool isMobile,
    AppSnackbarTheme theme,
    AppSnackbarController controller,
  ) {
    return SizeTransition(
      sizeFactor: animation,
      alignment: Alignment.bottomCenter,
      child: FadeTransition(
        opacity: animation,
        child: AppSnackbarItem(
          item: item,
          theme: theme,
          onClose: () => controller.remove(item.id),
          onHoverEnter: () => controller.pauseTimer(item.id),
          onHoverExit: () => controller.resumeTimer(item.id),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final effectiveTheme = widget.theme ?? _controller.theme;

    return AppSnackbarItemProvider(
      controller: _controller,
      child: Stack(
        children: [
          // Layer 1: The Main App (100% interactive)
          Positioned.fill(child: widget.child),

          // Layer 2: The Snackbar Overlay (clicks pass through outside bounds)
          LayoutBuilder(
            builder: (context, constraints) {
              final isMobile = effectiveTheme.isMobileOverride ??
                  (constraints.maxWidth <= effectiveTheme.mobileBreakpoint);
              _controller.setIsMobile = isMobile;

              final mobileWidth = constraints.maxWidth > effectiveTheme.mobileBreakpoint
                  ? effectiveTheme.mobileBreakpoint
                  : constraints.maxWidth;

              return Align(
                alignment: isMobile
                    ? effectiveTheme.mobileAlignment
                    : effectiveTheme.desktopAlignment,
                child: Padding(
                  padding: effectiveTheme.padding,
                  child: ConstrainedBox(
                    constraints: BoxConstraints(
                      maxWidth: isMobile
                          ? mobileWidth
                          : effectiveTheme.desktopWidth,
                      minWidth: isMobile
                          ? mobileWidth
                          : effectiveTheme.desktopWidth,
                      maxHeight: constraints.maxHeight,
                    ),
                    child: Scrollbar(
                      thumbVisibility: false,
                      trackVisibility: false,
                      child: AnimatedList(
                        key: _controller.listKey,
                        initialItemCount: _controller.items.length,
                        shrinkWrap: true,
                        reverse: !isMobile,
                        padding: EdgeInsets.zero,
                        itemBuilder: (context, index, animation) {
                          if (index >= _controller.items.length) {
                            return const SizedBox.shrink();
                          }
                          return buildSnackbarItem(
                            _controller.items[index],
                            animation,
                            isMobile,
                            effectiveTheme,
                            _controller,
                          );
                        },
                      ),
                    ),
                  ),
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}
