import 'package:civil_lab/screens/instant_code_iqs_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('lookup contains 25 categorized references', () {
    expect(instantCodeReferences, hasLength(25));
    expect(
      instantCodeReferences.map((item) => item.category).toSet(),
      CodeCategory.values.toSet(),
    );
    expect(
      instantCodeReferences.any(
        (item) => item.reference.contains('20.5.1.3.1'),
      ),
      isTrue,
    );
  });

  test('calculates preliminary tension lap and hook dimensions', () {
    final result = calculateLapSplice(
      barDiameterMm: 16,
      concreteStrengthMpa: 30,
      steelYieldMpa: 420,
      inTension: true,
      topBar: false,
    );

    expect(result.developmentLengthMm, closeTo(1784, 1));
    expect(result.classALapMm, result.developmentLengthMm);
    expect(result.classBLapMm, closeTo(2319, 1));
    expect(result.compressionLapMm, closeTo(477.12, 0.1));
    expect(result.hookDevelopmentMm, closeTo(294.46, 0.1));
    expect(result.insideBendDiameterMm, 96);
    expect(result.hook90TailMm, 192);
    expect(result.hook180TailMm, 65);
  });

  test(
    'applies the top-bar factor and suppresses tension laps in compression',
    () {
      final topBar = calculateLapSplice(
        barDiameterMm: 16,
        concreteStrengthMpa: 30,
        steelYieldMpa: 420,
        inTension: true,
        topBar: true,
      );
      final compression = calculateLapSplice(
        barDiameterMm: 16,
        concreteStrengthMpa: 30,
        steelYieldMpa: 420,
        inTension: false,
        topBar: false,
      );

      expect(topBar.developmentLengthMm, closeTo(1784 * 1.3, 1));
      expect(compression.developmentLengthMm, 0);
      expect(compression.classALapMm, 0);
      expect(compression.classBLapMm, 0);
      expect(compression.compressionLapMm, greaterThan(0));
    },
  );

  test(
    'uses the high-grade factor and low-strength compression adjustment',
    () {
      final grade420 = calculateLapSplice(
        barDiameterMm: 20,
        concreteStrengthMpa: 20,
        steelYieldMpa: 420,
        inTension: true,
        topBar: false,
      );
      final grade690 = calculateLapSplice(
        barDiameterMm: 20,
        concreteStrengthMpa: 20,
        steelYieldMpa: 690,
        inTension: true,
        topBar: false,
      );

      expect(
        grade690.developmentLengthMm / grade420.developmentLengthMm,
        closeTo((690 * 1.3) / 420, 0.001),
      );
      expect(
        grade420.compressionLapMm,
        closeTo(0.071 * 420 * 20 * 4 / 3, 0.01),
      );
    },
  );

  test('rejects unsupported diameters and out-of-range strengths', () {
    expect(
      () => calculateLapSplice(
        barDiameterMm: 14,
        concreteStrengthMpa: 30,
        steelYieldMpa: 420,
        inTension: true,
        topBar: false,
      ),
      throwsArgumentError,
    );
    expect(
      () => calculateLapSplice(
        barDiameterMm: 16,
        concreteStrengthMpa: 10,
        steelYieldMpa: 420,
        inTension: true,
        topBar: false,
      ),
      throwsArgumentError,
    );
  });

  testWidgets(
    'calculator screen renders without overflow on a 320px viewport',
    (tester) async {
      tester.view.physicalSize = const Size(320, 800);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(body: InstantCodeIqsScreen(isArabic: false)),
        ),
      );
      await tester.pumpAndSettle();
      await tester.tap(
        find.byKey(const ValueKey('instant-code-tab-calculator')),
      );
      await tester.pumpAndSettle();
      expect(
        find.text('Top bar with more than 300 mm fresh concrete below'),
        findsOneWidget,
      );
      await tester.drag(find.byType(ListView).last, const Offset(0, -700));
      await tester.pumpAndSettle();

      expect(find.text('Results · mm'), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );
}
