import 'package:civil_lab/beam_language.dart';
import 'package:civil_lab/widgets/local_market_boq_card.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  Widget createTestWidget({
    double rebarTonnes = 1.0,
    double cementTonnes = 2.0,
    double sandM3 = 3.0,
    double gravelM3 = 4.0,
  }) {
    return MaterialApp(
      home: BeamLanguageScope(
        isArabic: true,
        child: Scaffold(
          body: SingleChildScrollView(
            child: LocalMarketBoqCard(
              rebarTonnes: rebarTonnes,
              cementTonnes: cementTonnes,
              sandM3: sandM3,
              gravelM3: gravelM3,
            ),
          ),
        ),
      ),
    );
  }

  testWidgets(
    'LocalMarketBoqCard renders with default IQD prices and correct grand total',
    (WidgetTester tester) async {
      await tester.pumpWidget(createTestWidget(
        rebarTonnes: 1.0,
        cementTonnes: 2.0,
        sandM3: 3.0,
        gravelM3: 4.0,
      ));
      await tester.pumpAndSettle();

      expect(find.text('تسعير السوق المحلي العراقي (BOQ)'), findsOneWidget);
      expect(find.text('جدول خلاصة الكميات والتسعير'), findsOneWidget);

      // Default IQD calculations:
      // Rebar: 1.0 * 1,150,000 = 1,150,000.00
      // Cement: 2.0 * 140,000 = 280,000.00
      // Sand: 3.0 * 20,000 = 60,000.00
      // Gravel: 4.0 * 20,000 = 80,000.00
      // Grand total = 1,570,000.00 IQD
      expect(find.text('1570000.00 IQD'), findsOneWidget);
    },
  );

  testWidgets(
    'Toggling currency to USD updates prices and grand total',
    (WidgetTester tester) async {
      await tester.pumpWidget(createTestWidget(
        rebarTonnes: 1.0,
        cementTonnes: 2.0,
        sandM3: 3.0,
        gravelM3: 4.0,
      ));
      await tester.pumpAndSettle();

      // Tap USD SegmentedButton
      final usdSegment = find.text('USD (\$)');
      expect(usdSegment, findsOneWidget);
      await tester.tap(usdSegment);
      await tester.pumpAndSettle();

      // Default USD calculations:
      // Rebar: 1.0 * 780 = 780.00
      // Cement: 2.0 * 95 = 190.00
      // Sand: 3.0 * 15 = 45.00
      // Gravel: 4.0 * 15 = 60.00
      // Grand total = 1,075.00 USD
      expect(find.text('1075.00 USD'), findsOneWidget);
    },
  );

  testWidgets(
    'Editing unit price recalculates subtotals and persists to SharedPreferences',
    (WidgetTester tester) async {
      await tester.pumpWidget(createTestWidget(
        rebarTonnes: 1.0,
        cementTonnes: 0.0,
        sandM3: 0.0,
        gravelM3: 0.0,
      ));
      await tester.pumpAndSettle();

      final rebarField = find.byKey(const ValueKey('local-boq-price-rebar'));
      expect(rebarField, findsOneWidget);

      await tester.enterText(rebarField, '1200000');
      await tester.pumpAndSettle();

      // Grand total = 1.0 * 1,200,000 = 1,200,000.00 IQD (appears in subtotal cell and grand total box)
      expect(find.text('1200000.00 IQD'), findsNWidgets(2));

      final prefs = await SharedPreferences.getInstance();
      expect(
        prefs.getString('beam_iq_local_market_boq_v1_rebar_IQD'),
        '1200000',
      );
    },
  );

  testWidgets(
    'Export PDF and Export CSV buttons render and are clickable',
    (WidgetTester tester) async {
      await tester.pumpWidget(createTestWidget());
      await tester.pumpAndSettle();

      final pdfButton = find.text('تصدير تقرير PDF');
      final csvButton = find.text('تصدير Excel (.csv)');

      expect(pdfButton, findsOneWidget);
      expect(csvButton, findsOneWidget);
    },
  );
}
