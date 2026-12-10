import 'dart:math';

import 'package:app_snackbar/app_snackbar.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

/// Regression tests for toasts that never dismiss after a burst of
/// notifications while the mouse moves over the toast stack.
void main() {
  Future<AppSnackbarController> pumpScope(WidgetTester tester) async {
    tester.view.physicalSize = const Size(1200, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final controller = AppSnackbarController();
    addTearDown(controller.dispose);
    await tester.pumpWidget(
      MaterialApp(
        home: AppSnackbarScope(
          controller: controller,
          child: const Scaffold(body: SizedBox.expand()),
        ),
      ),
    );
    return controller;
  }

  for (var seed = 0; seed < 12; seed++) {
    testWidgets(
        'hovering during a burst never leaves a toast paused forever '
        '(seed $seed)', (tester) async {
      final controller = await pumpScope(tester);
      final rnd = Random(seed);
      final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
      addTearDown(mouse.removePointer);
      await mouse.addPointer(location: const Offset(10, 10));

      for (var step = 0; step < 300; step++) {
        if (rnd.nextInt(3) == 0) {
          controller.info('Order $step', 'Matched');
        }
        if (rnd.nextInt(4) == 0) {
          final overStack = rnd.nextInt(5) != 0;
          await mouse.moveTo(overStack
              ? Offset(900 + rnd.nextDouble() * 280, rnd.nextDouble() * 800)
              : Offset(rnd.nextDouble() * 800, rnd.nextDouble() * 800));
        }
        await tester.pump(Duration(milliseconds: rnd.nextInt(80)));
      }

      await mouse.moveTo(const Offset(10, 10));
      await tester.pump();
      await tester.pump(const Duration(seconds: 10));
      await tester.pumpAndSettle();

      expect(
        controller.items.map((e) => '${e.title} paused=${e.isPaused}'),
        isEmpty,
      );
      expect(find.textContaining('Order '), findsNothing);
    });
  }

  testWidgets('hovered toast stays while hovered and dismisses after leaving',
      (tester) async {
    final controller = await pumpScope(tester);
    final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
    addTearDown(mouse.removePointer);
    await mouse.addPointer(location: const Offset(10, 10));

    controller.info('Hovered', 'Matched');
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 200));
    await mouse.moveTo(tester.getCenter(find.text('Hovered')));
    await tester.pump(const Duration(seconds: 5));
    expect(find.text('Hovered'), findsOneWidget);

    await mouse.moveTo(const Offset(10, 10));
    await tester.pump();
    await tester.pump(const Duration(seconds: 4));
    await tester.pumpAndSettle();
    expect(controller.items, isEmpty);
  });

  testWidgets('expired toast removed while hovered does not lock the tree',
      (tester) async {
    final controller = await pumpScope(tester);
    final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
    addTearDown(mouse.removePointer);
    await mouse.addPointer(location: const Offset(10, 10));

    final id = controller.info('Closing', 'Matched');
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 200));
    await mouse.moveTo(tester.getCenter(find.text('Closing')));
    await tester.pump(const Duration(seconds: 4));
    controller.remove(id);
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    expect(controller.items, isEmpty);
  });
}
