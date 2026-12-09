import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:onion/features/expense/controller/onion_expense_controller.dart';
import 'package:onion/features/expense/view/onion_expense_screen.dart';
import 'package:onion/features/home/widget/onion_expense_card_widget.dart';
import 'package:onion/utils/services/app_state_service.dart';

void main() {
  setUp(() {
    Get.reset();
    AppStateService.isStorageInitialized = false;
  });

  tearDown(() {
    Get.reset();
  });

  group('Onion Crop Expense & Input Tracker Tests', () {
    test('OnionExpenseController correctly calculates totals and breakdowns', () {
      final controller = OnionExpenseController();
      controller.onInit();

      // Sample data has 8 default items
      expect(controller.expenses.isNotEmpty, isTrue);
      expect(controller.totalExpense, greaterThan(0));
      expect(controller.fertilizerTotal, greaterThan(0));
      expect(controller.medicineTotal, greaterThan(0));
      expect(controller.fertilizerCount, greaterThan(0));
      expect(controller.medicineCount, greaterThan(0));
      expect(controller.costPerAcre, greaterThan(0));

      // Test adding a new medicine/spray entry
      final initialTotal = controller.totalExpense;
      final initialMedCount = controller.medicineCount;

      controller.addExpense(
        category: 'medicine',
        title: 'अमिस्टार टॉप बुरशीनाशक',
        quantity: '250 ml (5 पंप)',
        amount: 1100.0,
        date: '20/11/2026',
        notes: 'करपा व कांदा पीळ पडणे नियंत्रण',
        imagePath: 'assets/images/sample_bottle.png',
      );

      expect(controller.totalExpense, equals(initialTotal + 1100.0));
      expect(controller.medicineCount, equals(initialMedCount + 1));
      expect(controller.expenses.first.imagePath, 'assets/images/sample_bottle.png');

      // Test filter
      controller.setFilter('medicine');
      expect(controller.filteredExpenses.every((e) => e.category == 'medicine'), isTrue);

      controller.setFilter('fertilizer');
      expect(controller.filteredExpenses.every((e) => e.category == 'fertilizer'), isTrue);

      controller.setFilter('all');
      expect(controller.filteredExpenses.length, equals(controller.expenses.length));
    });

    testWidgets('OnionExpenseScreen renders cleanly on 320x640 without overflow', (tester) async {
      tester.view.physicalSize = const Size(320, 640);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);

      Get.put(AppStateService());
      final controller = Get.put(OnionExpenseController());
      controller.addExpense(
        category: 'fertilizer',
        title: '१०:२६:२६ खत',
        quantity: '२ गोण्या',
        amount: 3200.0,
        date: '10/11/2026',
        imagePath: 'assets/images/farmer_profile.png',
      );

      await tester.pumpWidget(
        const MaterialApp(
          home: OnionExpenseScreen(),
        ),
      );
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      expect(find.byType(OnionExpenseScreen), findsOneWidget);
    });

    testWidgets('OnionExpenseCardWidget renders on Home without overflow on 320x640', (tester) async {
      tester.view.physicalSize = const Size(320, 640);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);

      Get.put(AppStateService());
      final controller = Get.put(OnionExpenseController());
      controller.addExpense(
        category: 'fertilizer',
        title: '१०:२६:२६ खत',
        quantity: '२ गोण्या',
        amount: 3200.0,
        date: '10/11/2026',
        imagePath: 'assets/images/farmer_profile.png',
      );

      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: SingleChildScrollView(
              child: OnionExpenseCardWidget(),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      final err = tester.takeException();
      if (err != null) {
        // ignore: avoid_print
        print("DEBUG EXCEPTION FULL: ${err is FlutterError ? err.toStringDeep() : err}");
      }
      expect(err, isNull);
      expect(find.byType(OnionExpenseCardWidget), findsOneWidget);
    });
  });
}
