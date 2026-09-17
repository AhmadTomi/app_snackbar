import 'package:flutter/material.dart';
import 'app_snackbar_theme.dart';
import 'models.dart';

/// The visual card widget for a single snackbar notification.
class AppSnackbarItem extends StatelessWidget {
  final AppSnackbarItemData item;
  final AppSnackbarTheme theme;
  final VoidCallback onClose;
  final VoidCallback? onHoverEnter;
  final VoidCallback? onHoverExit;

  const AppSnackbarItem({
    super.key,
    required this.item,
    required this.theme,
    required this.onClose,
    this.onHoverEnter,
    this.onHoverExit,
  });

  @override
  Widget build(BuildContext context) {
    final effectiveColor = item.customColor ?? theme.colorForType(item.type);
    final effectiveIcon = item.icon ?? theme.iconForType(item.type);

    return MouseRegion(
      onEnter: (_) => onHoverEnter?.call(),
      onExit: (_) => onHoverExit?.call(),
      child: Material(
        color: Colors.transparent,
        child: Container(
          margin: theme.cardMargin,
          decoration: BoxDecoration(
            color: effectiveColor.withValues(alpha: 0.9),
            borderRadius: theme.borderRadius,
            boxShadow: theme.boxShadow,
          ),
          clipBehavior: Clip.antiAlias,
          child: Stack(
            children: [
              // Visual depth: subtle dark diagonal gradient
              Positioned.fill(
                child: Container(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      transform: const GradientRotation(1),
                      colors: [
                        Colors.black.withValues(alpha: 0.05),
                        Colors.black.withValues(alpha: 0.1),
                        Colors.black.withValues(alpha: 0.25),
                      ],
                    ),
                  ),
                ),
              ),

              // Content row
              Padding(
                padding: theme.cardPadding,
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    // Concentric circle icon avatar
                    CircleAvatar(
                      backgroundColor: Colors.white.withValues(alpha: 0.06),
                      radius: 26,
                      child: CircleAvatar(
                        radius: 18,
                        backgroundColor: Colors.white.withValues(alpha: 0.09),
                        child: Icon(
                          effectiveIcon,
                          size: 26,
                          color: Colors.white.withValues(alpha: 0.9),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),

                    // Title, description, and optional action
                    Expanded(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            item.title,
                            style: theme.titleTextStyle ??
                                const TextStyle(
                                  fontWeight: FontWeight.w600,
                                  color: Colors.white,
                                  fontSize: 14,
                                ),
                          ),
                          if (item.description.isNotEmpty) ...[
                            const SizedBox(height: 2),
                            Text(
                              item.description,
                              style: theme.descriptionTextStyle ??
                                  const TextStyle(
                                    color: Colors.white,
                                    fontWeight: FontWeight.w400,
                                    fontSize: 12,
                                  ),
                              maxLines: 3,
                              softWrap: true,
                            ),
                          ],
                          if (item.action != null) ...[
                            const SizedBox(height: 6),
                            Align(
                              alignment: Alignment.centerLeft,
                              child: TextButton(
                                onPressed: () {
                                  item.action!.onPressed();
                                  onClose();
                                },
                                style: TextButton.styleFrom(
                                  backgroundColor: item.action!.backgroundColor ??
                                      Colors.white.withValues(alpha: 0.15),
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 10,
                                    vertical: 4,
                                  ),
                                  minimumSize: Size.zero,
                                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(4),
                                  ),
                                ),
                                child: Text(
                                  item.action!.label,
                                  style: item.action!.textStyle ??
                                      const TextStyle(
                                        color: Colors.white,
                                        fontWeight: FontWeight.w600,
                                        fontSize: 12,
                                      ),
                                ),
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),

                    // Space for close button if needed
                    const SizedBox(width: 24),
                  ],
                ),
              ),

              // Close button at the top-right corner
              Positioned(
                top: 0,
                right: 0,
                child: IconButton(
                  onPressed: onClose,
                  icon: const Icon(
                    Icons.close_rounded,
                    size: 16,
                  ),
                  color: Colors.white70,
                  style: IconButton.styleFrom(
                    backgroundColor: Colors.black12,
                    hoverColor: Colors.red,
                    shape: const RoundedRectangleBorder(
                      borderRadius: BorderRadiusDirectional.only(
                        topEnd: Radius.circular(4),
                        bottomStart: Radius.circular(8),
                      ),
                    ),
                  ),
                  visualDensity: const VisualDensity(
                    horizontal: -4,
                    vertical: -4,
                  ),
                  padding: EdgeInsets.zero,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
