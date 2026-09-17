import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:app_snackbar/app_snackbar.dart';

void main() {
  group('AppSnackbarController Unit Tests', () {
    late AppSnackbarController controller;

    setUp(() {
      controller = AppSnackbarController();
    });

    tearDown(() {
      controller.dispose();
    });

    test('add items and verify types', () {
      final id1 = controller.success('Title 1', 'Desc 1');
      final id2 = controller.failed('Title 2', 'Desc 2');
      final id3 = controller.warning('Title 3', 'Desc 3');
      final id4 = controller.info('Title 4', 'Desc 4');

      expect(id3.isNotEmpty, isTrue);
      expect(controller.items.length, 4);
      expect(controller.items.first.id, id4);
      expect(controller.items.last.id, id1);

      controller.remove(id2);
      expect(controller.items.any((item) => item.id == id2), isFalse);
      expect(controller.items.length, 3);

      controller.clearAll();
      expect(controller.items.isEmpty, isTrue);
    });

    test('mobile mode single-item backlog cleanup', () {
      controller.setIsMobile = false;
      controller.success('Desktop 1');
      controller.success('Desktop 2');
      controller.success('Desktop 3');
      expect(controller.items.length, 3);

      // Switch to mobile -> should only keep the latest item
      controller.setIsMobile = true;
      expect(controller.items.length, 1);
      expect(controller.items.first.title, 'Desktop 3');

      // Adding while mobile should replace existing
      controller.info('Mobile 2');
      expect(controller.items.length, 1);
      expect(controller.items.first.title, 'Mobile 2');
    });

    test('pause and resume timer', () async {
      final id = controller.show(
        title: 'Timer Test',
        description: 'Testing pause/resume',
        type: AppSnackbarType.info,
        duration: const Duration(seconds: 2),
      );

      final item = controller.items.firstWhere((e) => e.id == id);
      expect(item.isPaused, isFalse);

      controller.pauseTimer(id);
      expect(item.isPaused, isTrue);

      controller.resumeTimer(id);
      expect(item.isPaused, isFalse);
    });
  });

  group('AppSnackbar Widget & Scope Tests', () {
    testWidgets('Renders snackbar overlay and dismisses on close button', (tester) async {
      final controller = AppSnackbarController();

      await tester.pumpWidget(
        MaterialApp(
          builder: AppSnackbar.init(controller: controller),
          home: const Scaffold(
            body: Center(child: Text('App Content')),
          ),
        ),
      );

      expect(find.text('App Content'), findsOneWidget);
      expect(find.text('Success Notification'), findsNothing);

      // Trigger snackbar
      controller.success('Success Notification', 'Details here');
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 200));

      expect(find.text('Success Notification'), findsOneWidget);
      expect(find.text('Details here'), findsOneWidget);

      // Tap close button
      final closeButton = find.byIcon(Icons.close_rounded);
      expect(closeButton, findsOneWidget);
      await tester.tap(closeButton);
      await tester.pumpAndSettle();

      expect(find.text('Success Notification'), findsNothing);

      controller.dispose();
    });

    testWidgets('AppSnackbarAction triggers callback', (tester) async {
      final controller = AppSnackbarController();
      bool actionClicked = false;

      await tester.pumpWidget(
        MaterialApp(
          builder: AppSnackbar.init(controller: controller),
          home: const Scaffold(body: Text('Action Test')),
        ),
      );

      controller.show(
        title: 'With Action',
        description: 'Click undo',
        type: AppSnackbarType.warning,
        action: AppSnackbarAction(
          label: 'UNDO',
          onPressed: () {
            actionClicked = true;
          },
        ),
      );

      await tester.pump();
      await tester.pump(const Duration(milliseconds: 200));

      final undoButton = find.text('UNDO');
      expect(undoButton, findsOneWidget);

      await tester.tap(undoButton);
      await tester.pumpAndSettle();

      expect(actionClicked, isTrue);
      expect(find.text('With Action'), findsNothing);

      controller.dispose();
    });
  });
}
