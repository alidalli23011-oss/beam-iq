import 'dart:convert';

import 'package:civil_lab/utils/calculation_pdf.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('builds a PDF with the Arabic font and calculation sections', () async {
    final bytes = await buildCalculationPdfBytes(
      title: 'تقرير فحص الخرسانة · IQS',
      inputs: ['طول ضلع المكعب: 150 mm'],
      steps: ['fcu = P / A · IQS'],
      results: ['المقاومة النهائية: 28.5 MPa'],
    );

    expect(latin1.decode(bytes.take(5).toList()), '%PDF-');
    expect(bytes.length, greaterThan(5000));
  });

  test('builds English PDFs in left-to-right orientation', () async {
    final bytes = await buildCalculationPdfBytes(
      title: 'Beam analysis · ACI 318',
      inputs: ['Span: 6 m'],
      steps: ['RA = P(L-a)/L'],
      results: ['Reaction A: 12 kN'],
      isArabic: false,
    );

    expect(latin1.decode(bytes.take(5).toList()), '%PDF-');
    expect(bytes.length, greaterThan(5000));
  });
}
