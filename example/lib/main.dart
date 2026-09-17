import 'package:flutter/material.dart';
import 'package:app_snackbar/app_snackbar.dart';

void main() {
  runApp(const ShowcaseApp());
}

class ShowcaseApp extends StatefulWidget {
  const ShowcaseApp({super.key});

  @override
  State<ShowcaseApp> createState() => _ShowcaseAppState();
}

class _ShowcaseAppState extends State<ShowcaseApp> {
  // 1. Virtual Canvas Zoom state
  final ValueNotifier<double> zoomLevel = ValueNotifier<double>(1.0);

  // 2. Custom Theming Playground state
  Alignment _desktopAlignment = Alignment.bottomRight;
  Alignment _mobileAlignment = Alignment.topCenter;
  double _desktopWidth = 320.0;
  double _borderRadius = 8.0;
  bool _pauseOnHover = true;
  Duration _defaultDuration = const Duration(seconds: 4);

  // 3. Zoom placement toggle:
  // true = Toast outside FittedBox (1:1 sharp physical pixels at monitor corner)
  // false = Toast inside FittedBox (scales along with the virtual canvas)
  bool _placeToastsOutsideZoom = true;

  // 4. Mobile layout simulation toggle
  bool _simulateMobilePreview = false;

  AppSnackbarTheme get _currentTheme => AppSnackbarTheme(
        desktopAlignment: _desktopAlignment,
        mobileAlignment: _mobileAlignment,
        desktopWidth: _desktopWidth,
        borderRadius: BorderRadius.all(Radius.circular(_borderRadius)),
        pauseOnHover: _pauseOnHover,
        defaultDuration: _defaultDuration,
        isMobileOverride: _simulateMobilePreview ? true : null,
      );

  @override
  void dispose() {
    zoomLevel.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // If toasts are placed outside the zoom layout, wrap the entire zoom layout with AppSnackbarScope.
    // If placed inside, AppSnackbarScope wraps the inner scaled child inside the FittedBox.
    return MaterialApp(
      title: 'AppSnackbar Showcase & Playground',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF6366F1),
          brightness: Brightness.light,
        ),
        useMaterial3: true,
      ),
      builder: (context, child) {
        final content = LayoutBuilder(
          builder: (context, constraints) {
            return ValueListenableBuilder<double>(
              valueListenable: zoomLevel,
              builder: (context, value, _) {
                final safeZoom = (value > 0) ? value : 1.0;
                final biggest = constraints.biggest;
                if (!biggest.isFinite || biggest.width <= 0 || biggest.height <= 0) {
                  return child ?? const SizedBox.shrink();
                }
                final virtualSize = biggest / safeZoom;

                final innerContent = _placeToastsOutsideZoom
                    ? child
                    : AppSnackbarScope(
                        theme: _currentTheme,
                        child: child ?? const SizedBox.shrink(),
                      );

                return MediaQuery(
                  data: MediaQuery.of(context).copyWith(
                    size: virtualSize,
                    textScaler: const TextScaler.linear(1.0),
                    devicePixelRatio:
                        MediaQuery.of(context).devicePixelRatio * safeZoom,
                  ),
                  child: FittedBox(
                    fit: BoxFit.contain,
                    child: SizedBox(
                      width: virtualSize.width,
                      height: virtualSize.height,
                      child: innerContent,
                    ),
                  ),
                );
              },
            );
          },
        );

        if (_placeToastsOutsideZoom) {
          return AppSnackbarScope(
            theme: _currentTheme,
            child: content,
          );
        } else {
          return content;
        }
      },
      home: ShowcaseHomePage(
        zoomLevel: zoomLevel,
        currentAlignment: _desktopAlignment,
        currentWidth: _desktopWidth,
        currentBorderRadius: _borderRadius,
        pauseOnHover: _pauseOnHover,
        placeToastsOutsideZoom: _placeToastsOutsideZoom,
        simulateMobilePreview: _simulateMobilePreview,
        onAlignmentChanged: (val) => setState(() => _desktopAlignment = val),
        onWidthChanged: (val) => setState(() => _desktopWidth = val),
        onBorderRadiusChanged: (val) => setState(() => _borderRadius = val),
        onPauseOnHoverChanged: (val) => setState(() => _pauseOnHover = val),
        onPlaceToastsOutsideZoomChanged: (val) =>
            setState(() => _placeToastsOutsideZoom = val),
        onSimulateMobilePreviewChanged: (val) =>
            setState(() => _simulateMobilePreview = val),
      ),
    );
  }
}

class ShowcaseHomePage extends StatefulWidget {
  final ValueNotifier<double> zoomLevel;
  final Alignment currentAlignment;
  final double currentWidth;
  final double currentBorderRadius;
  final bool pauseOnHover;
  final bool placeToastsOutsideZoom;
  final bool simulateMobilePreview;
  final ValueChanged<Alignment> onAlignmentChanged;
  final ValueChanged<double> onWidthChanged;
  final ValueChanged<double> onBorderRadiusChanged;
  final ValueChanged<bool> onPauseOnHoverChanged;
  final ValueChanged<bool> onPlaceToastsOutsideZoomChanged;
  final ValueChanged<bool> onSimulateMobilePreviewChanged;

  const ShowcaseHomePage({
    super.key,
    required this.zoomLevel,
    required this.currentAlignment,
    required this.currentWidth,
    required this.currentBorderRadius,
    required this.pauseOnHover,
    required this.placeToastsOutsideZoom,
    required this.simulateMobilePreview,
    required this.onAlignmentChanged,
    required this.onWidthChanged,
    required this.onBorderRadiusChanged,
    required this.onPauseOnHoverChanged,
    required this.onPlaceToastsOutsideZoomChanged,
    required this.onSimulateMobilePreviewChanged,
  });

  @override
  State<ShowcaseHomePage> createState() => _ShowcaseHomePageState();
}

class _ShowcaseHomePageState extends State<ShowcaseHomePage> {
  // Custom toast form fields
  final TextEditingController _titleController =
      TextEditingController(text: 'Custom Title');
  final TextEditingController _descController = TextEditingController(
      text: 'This is a custom snackbar created live from the playground.');
  double _customDurationSeconds = 4.0;
  AppSnackbarType _selectedType = AppSnackbarType.success;

  @override
  void dispose() {
    _titleController.dispose();
    _descController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        elevation: 0,
        backgroundColor: Colors.white,
        title: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(6),
              decoration: BoxDecoration(
                color: theme.colorScheme.primaryContainer,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Icon(Icons.notifications_active_rounded,
                  color: theme.colorScheme.primary, size: 20),
            ),
            const SizedBox(width: 12),
            const Text(
              'AppSnackbar Feature Showcase',
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
            ),
          ],
        ),
        actions: [
          // Clear All Button
          IconButton(
            tooltip: 'Clear All Active Toasts',
            icon: const Icon(Icons.clear_all_rounded),
            onPressed: () {
              AppSnackbar.clearAll();
            },
          ),
          const VerticalDivider(indent: 12, endIndent: 12),

          // Zoom In / Out / Reset
          IconButton(
            tooltip: 'Zoom Out',
            icon: const Icon(Icons.zoom_out_rounded),
            onPressed: () {
              widget.zoomLevel.value =
                  (widget.zoomLevel.value - 0.1).clamp(0.5, 2.0);
            },
          ),
          ValueListenableBuilder<double>(
            valueListenable: widget.zoomLevel,
            builder: (context, val, _) {
              return Center(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 4),
                  child: Text(
                    '${(val * 100).toStringAsFixed(0)}%',
                    style: const TextStyle(fontWeight: FontWeight.w600),
                  ),
                ),
              );
            },
          ),
          IconButton(
            tooltip: 'Zoom In',
            icon: const Icon(Icons.zoom_in_rounded),
            onPressed: () {
              widget.zoomLevel.value =
                  (widget.zoomLevel.value + 0.1).clamp(0.5, 2.0);
            },
          ),
          IconButton(
            tooltip: 'Reset Zoom (100%)',
            icon: const Icon(Icons.restore_rounded),
            onPressed: () => widget.zoomLevel.value = 1.0,
          ),
          const SizedBox(width: 12),
        ],
      ),
      body: Center(
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeInOut,
          width: widget.simulateMobilePreview ? 420 : double.infinity,
          decoration: widget.simulateMobilePreview
              ? BoxDecoration(
                  border: Border.symmetric(
                    vertical: BorderSide(color: Colors.grey.shade400, width: 2),
                  ),
                  boxShadow: const [
                    BoxShadow(color: Colors.black12, blurRadius: 16),
                  ],
                )
              : null,
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _buildInfoBanner(theme),
                const SizedBox(height: 20),

                // SECTION 1: Notification Types
                _buildSectionCard(
                  title: '1. Standard Types (One-line Helpers)',
                  subtitle:
                      'Quick helpers with elegant concentric icon avatars & gradients',
                  child: _buildTypesSection(),
                ),
                const SizedBox(height: 20),

                // SECTION 2: Custom Toast Generator
                _buildSectionCard(
                  title: '2. Live Custom Toast Generator',
                  subtitle:
                      'Type custom title, description, choose type, and set duration',
                  child: _buildCustomGeneratorSection(),
                ),
                const SizedBox(height: 20),

                // SECTION 3: Action Buttons & Pause-on-Hover
                _buildSectionCard(
                  title: '3. Interactive Actions & Pause-on-Hover',
                  subtitle:
                      'Supports actionable buttons and auto-pauses timer when mouse hovers',
                  child: _buildInteractiveSection(),
                ),
                const SizedBox(height: 20),

                // SECTION 3: Custom Styling & Colors
                _buildSectionCard(
                  title: '3. Custom Colors & Custom Icons',
                  subtitle:
                      'Override colors and icons on demand for special branding or events',
                  child: _buildCustomStylingSection(),
                ),
                const SizedBox(height: 20),

                // SECTION 4: Live Theme & Layout Customizer
                _buildSectionCard(
                  title: '4. Live Theme & Alignment Playground',
                  subtitle:
                      'Customize position, width, border radius, and scaling behavior',
                  child: _buildThemingSection(),
                ),
                const SizedBox(height: 20),

                // SECTION 5: Invocation Patterns & Background Simulation
                _buildSectionCard(
                  title: '5. Context vs Context-Less / Background Invocations',
                  subtitle:
                      'Trigger from services, state managers, or via BuildContext',
                  child: _buildInvocationPatternsSection(context),
                ),
                const SizedBox(height: 30),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildInfoBanner(ThemeData theme) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Row(
        children: [
          Icon(Icons.info_outline_rounded,
              color: theme.colorScheme.primary, size: 28),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Desktop Multi-Stacking & Mobile Responsive Showcase',
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                ),
                const SizedBox(height: 2),
                Text(
                  'On Desktop, toasts stack seamlessly at your chosen corner. '
                  'Hover cursor over any card to pause auto-dismiss! '
                  'Toggle Mobile simulation below to see top-center single-toast behavior.',
                  style: TextStyle(color: Colors.grey.shade700, fontSize: 12),
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          FilterChip(
            selected: widget.simulateMobilePreview,
            avatar: Icon(
              widget.simulateMobilePreview
                  ? Icons.phone_android_rounded
                  : Icons.desktop_windows_rounded,
              size: 16,
            ),
            label: Text(widget.simulateMobilePreview
                ? 'Mobile Mode (420px)'
                : 'Desktop Mode'),
            onSelected: widget.onSimulateMobilePreviewChanged,
          ),
        ],
      ),
    );
  }

  Widget _buildSectionCard({
    required String title,
    required String subtitle,
    required Widget child,
  }) {
    return Card(
      color: Colors.white,
      elevation: 0,
      margin: EdgeInsets.zero,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(color: Colors.grey.shade200),
      ),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title,
                style:
                    const TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
            const SizedBox(height: 2),
            Text(subtitle,
                style: TextStyle(color: Colors.grey.shade600, fontSize: 12)),
            const Divider(height: 24),
            child,
          ],
        ),
      ),
    );
  }

  Widget _buildTypesSection() {
    return Wrap(
      spacing: 12,
      runSpacing: 12,
      children: [
        ElevatedButton.icon(
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.green,
            foregroundColor: Colors.white,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          ),
          onPressed: () {
            AppSnackbar.success(
              'Profile Saved',
              'Your preferences have been updated across all devices.',
            );
          },
          icon: const Icon(Icons.check_circle_outline_rounded, size: 20),
          label: const Text('Success Toast'),
        ),
        ElevatedButton.icon(
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.red,
            foregroundColor: Colors.white,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          ),
          onPressed: () {
            AppSnackbar.error(
              'Payment Failed',
              'Card declined: insufficient funds. Please check your bank.',
            );
          },
          icon: const Icon(Icons.error_outline_rounded, size: 20),
          label: const Text('Error / Failed Toast'),
        ),
        ElevatedButton.icon(
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.orange,
            foregroundColor: Colors.white,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          ),
          onPressed: () {
            AppSnackbar.warning(
              'Unsaved Changes',
              'You have edits that will be discarded if you close this tab.',
            );
          },
          icon: const Icon(Icons.warning_amber_rounded, size: 20),
          label: const Text('Warning Toast'),
        ),
        ElevatedButton.icon(
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.blue,
            foregroundColor: Colors.white,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          ),
          onPressed: () {
            AppSnackbar.info(
              'New Release 2.5',
              'Added custom canvas zoom and responsive multi-stacking.',
            );
          },
          icon: const Icon(Icons.info_outline_rounded, size: 20),
          label: const Text('Info Toast'),
        ),
      ],
    );
  }

  Widget _buildCustomGeneratorSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: TextField(
                controller: _titleController,
                decoration: const InputDecoration(
                  labelText: 'Toast Title',
                  border: OutlineInputBorder(),
                  isDense: true,
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              flex: 2,
              child: TextField(
                controller: _descController,
                decoration: const InputDecoration(
                  labelText: 'Toast Description',
                  border: OutlineInputBorder(),
                  isDense: true,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        Row(
          children: [
            const Text(
              'Type:',
              style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13),
            ),
            const SizedBox(width: 12),
            Wrap(
              spacing: 8,
              children: AppSnackbarType.values.map((type) {
                final isSelected = _selectedType == type;
                return ChoiceChip(
                  label: Text(type.name.toUpperCase()),
                  selected: isSelected,
                  onSelected: (val) {
                    if (val) setState(() => _selectedType = type);
                  },
                );
              }).toList(),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            SizedBox(
              width: 160,
              child: Text(
                'Duration: ${_customDurationSeconds.toInt()}s',
                style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13),
              ),
            ),
            Expanded(
              child: Slider(
                value: _customDurationSeconds,
                min: 1,
                max: 15,
                divisions: 14,
                label: '${_customDurationSeconds.toInt()}s',
                onChanged: (val) => setState(() => _customDurationSeconds = val),
              ),
            ),
            const SizedBox(width: 12),
            FilledButton.icon(
              onPressed: () {
                AppSnackbar.show(
                  title: _titleController.text.trim().isEmpty
                      ? 'Notification'
                      : _titleController.text.trim(),
                  description: _descController.text.trim(),
                  type: _selectedType,
                  duration: Duration(seconds: _customDurationSeconds.toInt()),
                );
              },
              icon: const Icon(Icons.send_rounded, size: 18),
              label: const Text('Show Custom Toast'),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildInteractiveSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Wrap(
          spacing: 12,
          runSpacing: 12,
          children: [
            // Undo Action Toast
            ElevatedButton.icon(
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF4F46E5),
                foregroundColor: Colors.white,
                padding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              ),
              onPressed: () {
                AppSnackbar.show(
                  title: 'File Deleted',
                  description: 'Document "quarterly_budget.xlsx" was deleted.',
                  type: AppSnackbarType.warning,
                  duration: const Duration(seconds: 6),
                  action: AppSnackbarAction(
                    label: 'UNDO',
                    onPressed: () {
                      AppSnackbar.success(
                        'Restored',
                        'quarterly_budget.xlsx restored successfully!',
                      );
                    },
                  ),
                );
              },
              icon: const Icon(Icons.undo_rounded, size: 20),
              label: const Text('Toast With "UNDO" Action'),
            ),

            // Retry Action Toast
            ElevatedButton.icon(
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFFDC2626),
                foregroundColor: Colors.white,
                padding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              ),
              onPressed: () {
                AppSnackbar.show(
                  title: 'Upload Interrupted',
                  description: 'Network timeout during chunk upload.',
                  type: AppSnackbarType.failed,
                  duration: const Duration(seconds: 6),
                  action: AppSnackbarAction(
                    label: 'RETRY',
                    onPressed: () {
                      AppSnackbar.info(
                        'Retrying...',
                        'Resuming file upload from chunk 4.',
                      );
                    },
                  ),
                );
              },
              icon: const Icon(Icons.refresh_rounded, size: 20),
              label: const Text('Toast With "RETRY" Action'),
            ),

            // Pause-on-Hover Tester (10 seconds)
            OutlinedButton.icon(
              style: OutlinedButton.styleFrom(
                padding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              ),
              onPressed: () {
                AppSnackbar.info(
                  'Pause on Hover Test (8s)',
                  'Hover mouse over this card to freeze countdown. Move out to resume!',
                  const Duration(seconds: 8),
                );
              },
              icon: const Icon(Icons.mouse_rounded, size: 20),
              label: const Text('Test Pause on Hover (8s)'),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildCustomStylingSection() {
    return Wrap(
      spacing: 12,
      runSpacing: 12,
      children: [
        // Custom Purple Color
        ElevatedButton.icon(
          style: ElevatedButton.styleFrom(
            backgroundColor: const Color(0xFF9333EA),
            foregroundColor: Colors.white,
          ),
          onPressed: () {
            AppSnackbar.show(
              title: 'Pro Feature Unlocked',
              description: 'Thank you for subscribing to AppSnackbar Pro!',
              type: AppSnackbarType.info,
              customColor: const Color(0xFF9333EA),
              icon: Icons.star_rounded,
            );
          },
          icon: const Icon(Icons.star_rounded, size: 18),
          label: const Text('Custom Color: Purple + Star Icon'),
        ),

        // Custom Teal Color
        ElevatedButton.icon(
          style: ElevatedButton.styleFrom(
            backgroundColor: const Color(0xFF0D9488),
            foregroundColor: Colors.white,
          ),
          onPressed: () {
            AppSnackbar.show(
              title: 'Rocket Deployed',
              description: 'Server cluster deployed to 12 edge locations.',
              type: AppSnackbarType.success,
              customColor: const Color(0xFF0D9488),
              icon: Icons.rocket_launch_rounded,
            );
          },
          icon: const Icon(Icons.rocket_launch_rounded, size: 18),
          label: const Text('Custom Color: Teal + Rocket Icon'),
        ),

        // Custom Security / Shield
        ElevatedButton.icon(
          style: ElevatedButton.styleFrom(
            backgroundColor: const Color(0xFF0F172A),
            foregroundColor: Colors.white,
          ),
          onPressed: () {
            AppSnackbar.show(
              title: '2FA Verification Enabled',
              description: 'Authenticator app successfully registered.',
              type: AppSnackbarType.info,
              customColor: const Color(0xFF1E293B),
              icon: Icons.security_rounded,
            );
          },
          icon: const Icon(Icons.shield_rounded, size: 18),
          label: const Text('Custom Color: Dark Slate + Shield Icon'),
        ),
      ],
    );
  }

  Widget _buildThemingSection() {
    final alignments = <String, Alignment>{
      'Bottom Right (Default)': Alignment.bottomRight,
      'Top Right': Alignment.topRight,
      'Bottom Left': Alignment.bottomLeft,
      'Top Left': Alignment.topLeft,
      'Bottom Center': Alignment.bottomCenter,
      'Top Center': Alignment.topCenter,
    };

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Alignment Selector
        Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            const Text('Desktop Alignment:',
                style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
            const SizedBox(width: 16),
            Expanded(
              child: DropdownButton<Alignment>(
                value: widget.currentAlignment,
                isExpanded: true,
                items: alignments.entries.map((entry) {
                  return DropdownMenuItem(
                    value: entry.value,
                    child: Text(entry.key),
                  );
                }).toList(),
                onChanged: (val) {
                  if (val != null) widget.onAlignmentChanged(val);
                },
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),

        // Card Width Slider
        Row(
          children: [
            SizedBox(
              width: 140,
              child: Text(
                'Card Width: ${widget.currentWidth.toInt()}px',
                style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13),
              ),
            ),
            Expanded(
              child: Slider(
                value: widget.currentWidth,
                min: 240,
                max: 420,
                divisions: 18,
                label: '${widget.currentWidth.toInt()}px',
                onChanged: widget.onWidthChanged,
              ),
            ),
          ],
        ),

        // Border Radius Slider
        Row(
          children: [
            SizedBox(
              width: 140,
              child: Text(
                'Border Radius: ${widget.currentBorderRadius.toInt()}px',
                style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13),
              ),
            ),
            Expanded(
              child: Slider(
                value: widget.currentBorderRadius,
                min: 0,
                max: 24,
                divisions: 12,
                label: '${widget.currentBorderRadius.toInt()}px',
                onChanged: widget.onBorderRadiusChanged,
              ),
            ),
          ],
        ),

        // Switch: Pause on hover
        Material(
          color: Colors.transparent,
          child: SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: const Text('Pause on Hover',
                style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
            subtitle: const Text(
                'Freeze auto-dismiss countdown while cursor is hovering on toast'),
            value: widget.pauseOnHover,
            onChanged: widget.onPauseOnHoverChanged,
          ),
        ),

        // Switch: Toasts outside vs inside zoom
        Material(
          color: Colors.transparent,
          child: SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: const Text('Place Toasts Outside Virtual Zoom Layout',
                style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
            subtitle: const Text(
                'When ON: Toasts stay sharp 1:1 at true window coordinates.\n'
                'When OFF: Toasts scale alongside the virtual canvas inside FittedBox.'),
            value: widget.placeToastsOutsideZoom,
            onChanged: widget.onPlaceToastsOutsideZoomChanged,
          ),
        ),
      ],
    );
  }

  Widget _buildInvocationPatternsSection(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Wrap(
          spacing: 12,
          runSpacing: 12,
          children: [
            // Static Call
            OutlinedButton.icon(
              onPressed: () {
                AppSnackbar.success('Static Call', 'AppSnackbar.success(...)');
              },
              icon: const Icon(Icons.code_rounded, size: 18),
              label: const Text('AppSnackbar.success(...)'),
            ),

            // Context Extension
            OutlinedButton.icon(
              onPressed: () {
                context.showAppSnackbar(
                  title: 'Context Call',
                  description: 'context.showAppSnackbar(...)',
                  type: AppSnackbarType.info,
                );
              },
              icon: const Icon(Icons.widgets_rounded, size: 18),
              label: const Text('context.showAppSnackbar(...)'),
            ),

            // Simulated Async Service (No BuildContext)
            ElevatedButton.icon(
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF334155),
                foregroundColor: Colors.white,
              ),
              onPressed: () {
                AppSnackbar.info(
                  'Sync Task Started',
                  'Simulating background API call (2s delay)...',
                  const Duration(seconds: 2),
                );

                // Simulated async repository without context
                Future.delayed(const Duration(seconds: 2), () {
                  AppSnackbar.success(
                    'Background Sync Finished',
                    '24 records successfully synchronized via repository.',
                  );
                });
              },
              icon: const Icon(Icons.sync_rounded, size: 18),
              label: const Text('Simulate Background API Call (Context-less)'),
            ),
          ],
        ),
      ],
    );
  }
}
