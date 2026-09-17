# AppSnackbar

A modern, responsive multi-stack custom snackbar and toast notification package for Flutter (Desktop, Web, and Mobile).

Designed specifically for desktop and web applications that require **multi-item stacking** at screen corners, while automatically adapting to a single-item layout on mobile screens.

---

## ✨ Features

- 🖥️ **Desktop Multi-Stacking:** Stack multiple toasts simultaneously at any corner (default: `bottomRight`).
- 📱 **Mobile Responsive:** Automatically adapts to `topCenter` single-toast mode on small screens (`<= 500px`).
- ⏸️ **Pause on Hover:** Automatically pauses the auto-dismiss timer when the mouse cursor hovers over the card on desktop.
- 🔍 **Custom Zoom & Canvas Scaling Friendly:** Fully compatible with virtual resolution layouts (`LayoutBuilder`, `FittedBox`, `ValueListenableBuilder<double>`).
- 🚀 **Context-Less & Ergonomic:** Trigger notifications from anywhere (`AppSnackbar.success(...)`, `AppSnackbar.error(...)`) or via `context.appSnackbar`.
- 🎨 **Fully Customizable Theming:** Customize colors, icons, border radii, shadows, margins, and typography via `AppSnackbarTheme`.
- ⚡ **Lightweight & High Performance:** Isolated overlay sub-tree with zero unnecessary rebuilds of your main application.

---

## 📦 Installation

Add `app_snackbar` to your `pubspec.yaml`:

```yaml
dependencies:
  app_snackbar:
    git:
      url: https://github.com/AhmadTomi/app_snackbar.git
```

Then run:
```bash
flutter pub get
```

---

## 🚀 Quick Start

### 1. Initialize in `MaterialApp`

Wrap your application using `AppSnackbar.init()`:

```dart
import 'package:flutter/material.dart';
import 'package:app_snackbar/app_snackbar.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'My App',
      builder: AppSnackbar.init(), // 👈 1-line setup!
      home: const HomeScreen(),
    );
  }
}
```

### 2. Trigger Notifications Anywhere

```dart
// Success
AppSnackbar.success('Success!', 'Data saved successfully.');

// Error / Failed
AppSnackbar.error('Error!', 'Unable to reach the server.');

// Warning
AppSnackbar.warning('Warning', 'Your session expires in 5 minutes.');

// Info
AppSnackbar.info('Notice', 'A new update is available.');

// With Action Button (e.g. Undo)
AppSnackbar.show(
  title: 'Item Deleted',
  description: 'Document has been moved to trash.',
  type: AppSnackbarType.warning,
  action: AppSnackbarAction(
    label: 'UNDO',
    onPressed: () {
      print('Undo clicked!');
    },
  ),
);
```

You can also use the `BuildContext` extension:
```dart
context.appSnackbar.success('Saved', 'Changes saved.');
```

---

## 📐 Integrating with Custom Zoom / Scaling Layouts

If you use a custom `builder` for virtual canvas zoom or letterboxing (using `FittedBox` / `LayoutBuilder`):

### Option A: Via `AppSnackbar.init(builder: ...)` (Recommended)
This places the snackbars at the **true physical window coordinates** so they remain crisp 1:1 pixel size and always sit at the corner of the monitor:

```dart
MaterialApp(
  builder: AppSnackbar.init(
    builder: (context, child) {
      return LayoutBuilder(
        builder: (context, constraints) {
          return ValueListenableBuilder<double>(
            valueListenable: zoomLevel,
            builder: (context, value, _) {
              final safeZoom = (value > 0) ? value : 1.0;
              final virtualSize = constraints.biggest / safeZoom;
              return MediaQuery(
                data: MediaQuery.of(context).copyWith(
                  size: virtualSize,
                  textScaler: TextScaler.linear(calculateCurveScale(context)),
                  devicePixelRatio: MediaQuery.of(context).devicePixelRatio * safeZoom,
                ),
                child: FittedBox(
                  fit: BoxFit.contain,
                  child: SizedBox(
                    width: virtualSize.width,
                    height: virtualSize.height,
                    child: child,
                  ),
                ),
              );
            },
          );
        },
      );
    },
  ),
  home: const HomeScreen(),
)
```

### Option B: Using `AppSnackbarScope` Manually
If you want the toasts to scale **inside** your virtual canvas:

```dart
FittedBox(
  fit: BoxFit.contain,
  child: SizedBox(
    width: virtualSize.width,
    height: virtualSize.height,
    child: AppSnackbarScope(child: child), // 👈 Scales with the canvas
  ),
)
```

---

## 🎨 Theming & Customization

You can define a custom `AppSnackbarTheme` globally or pass it to `AppSnackbarScope`:

```dart
MaterialApp(
  builder: AppSnackbar.init(
    theme: const AppSnackbarTheme(
      desktopAlignment: Alignment.bottomRight,
      mobileAlignment: Alignment.topCenter,
      desktopWidth: 320,
      mobileBreakpoint: 600,
      defaultDuration: Duration(seconds: 4),
      pauseOnHover: true,
      successColor: Colors.teal,
      failedColor: Colors.deepOrange,
      borderRadius: BorderRadius.all(Radius.circular(12)),
    ),
  ),
  home: const HomeScreen(),
)
```

---

## 📄 License

MIT License.
