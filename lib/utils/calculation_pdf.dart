import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';

import 'download_bytes.dart';

Future<void> exportCalculationPdf({
  required String title,
  required List<String> inputs,
  required List<String> steps,
  required List<String> results,
  String? codeReference,
  String? fileName,
  bool isArabic = true,
}) async {
  final bytes = await buildCalculationPdfBytes(
    title: title,
    inputs: inputs,
    steps: steps,
    results: results,
    codeReference: codeReference,
    isArabic: isArabic,
  );
  if (kIsWeb) {
    await downloadBytesFile(
      fileName ?? 'beam_calculation_report.pdf',
      bytes,
      'application/pdf',
    );
  } else {
    await Printing.layoutPdf(onLayout: (_) async => bytes);
  }
}

Future<Uint8List> buildCalculationPdfBytes({
  required String title,
  required List<String> inputs,
  required List<String> steps,
  required List<String> results,
  String? codeReference,
  bool isArabic = true,
}) async {
  final fontData = await rootBundle.load('assets/fonts/Amiri-Regular.ttf');
  final arabicFont = pw.Font.ttf(fontData);
  final document = pw.Document();
  final direction = isArabic ? pw.TextDirection.rtl : pw.TextDirection.ltr;
  final bodyStyle = pw.TextStyle(font: arabicFont, fontSize: 10);
  final headingStyle = pw.TextStyle(
    font: arabicFont,
    fontSize: 13,
    fontWeight: pw.FontWeight.bold,
  );
  List<List<String>> rowsFor(List<String> values) => values.map((value) {
    final delimiter = value.contains(': ')
        ? ': '
        : value.contains(' = ')
        ? ' = '
        : null;
    if (delimiter == null) return ['', value];
    final splitAt = value.indexOf(delimiter);
    return [
      value.substring(0, splitAt),
      value.substring(splitAt + delimiter.length),
    ];
  }).toList();

  List<pw.Widget> section(String title, List<String> values) => [
    pw.SizedBox(height: 12),
    pw.Text(title, style: headingStyle),
    pw.SizedBox(height: 5),
    pw.TableHelper.fromTextArray(
      headers: [isArabic ? 'البند' : 'Item', isArabic ? 'القيمة' : 'Value'],
      data: rowsFor(values),
      headerStyle: pw.TextStyle(
        font: arabicFont,
        fontSize: 10,
        fontWeight: pw.FontWeight.bold,
        color: PdfColors.white,
      ),
      cellStyle: bodyStyle,
      headerDecoration: const pw.BoxDecoration(
        color: PdfColor(0.06, 0.39, 0.47),
      ),
      rowDecoration: const pw.BoxDecoration(
        border: pw.Border(bottom: pw.BorderSide(color: PdfColors.grey300)),
      ),
      cellAlignment: pw.Alignment.centerRight,
      headerAlignment: pw.Alignment.centerRight,
      cellPadding: const pw.EdgeInsets.symmetric(horizontal: 8, vertical: 6),
      headerDirection: direction,
      tableDirection: direction,
    ),
  ];

  document.addPage(
    pw.MultiPage(
      pageTheme: pw.PageTheme(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.all(36),
        textDirection: direction,
        theme: pw.ThemeData.withFont(base: arabicFont, bold: arabicFont),
      ),
      build: (context) => [
        pw.Header(
          level: 0,
          child: pw.Row(
            crossAxisAlignment: pw.CrossAxisAlignment.center,
            children: [
              pw.Container(
                width: 36,
                height: 36,
                alignment: pw.Alignment.center,
                decoration: pw.BoxDecoration(
                  border: pw.Border.all(
                    color: const PdfColor(0.20, 0.85, 0.95),
                  ),
                  borderRadius: pw.BorderRadius.circular(6),
                ),
                child: pw.Text(
                  'I',
                  style: pw.TextStyle(
                    color: const PdfColor(0.20, 0.85, 0.95),
                    fontSize: 22,
                    fontWeight: pw.FontWeight.bold,
                  ),
                ),
              ),
              pw.SizedBox(width: 10),
              pw.Column(
                crossAxisAlignment: pw.CrossAxisAlignment.start,
                children: [
                  pw.Text(
                    'بِيم | BEAM',
                    style: pw.TextStyle(
                      font: arabicFont,
                      color: const PdfColor(0.06, 0.39, 0.47),
                      fontSize: 18,
                      fontWeight: pw.FontWeight.bold,
                    ),
                  ),
                  pw.Text(
                    isArabic
                        ? 'منصة الهندسة المدنية'
                        : 'Civil Engineering Platform',
                    style: bodyStyle,
                  ),
                ],
              ),
            ],
          ),
        ),
        pw.Text(
          title,
          style: pw.TextStyle(
            font: arabicFont,
            fontSize: 16,
            fontWeight: pw.FontWeight.bold,
          ),
        ),
        pw.SizedBox(height: 5),
        pw.Text(
          '${isArabic ? 'التاريخ' : 'Date'}: ${DateTime.now().toIso8601String().substring(0, 10)}',
          style: bodyStyle,
        ),
        if (codeReference != null && codeReference.trim().isNotEmpty) ...[
          pw.SizedBox(height: 4),
          pw.Text(
            '${isArabic ? 'مرجع التصميم' : 'Design reference'}: ${codeReference.trim()}',
            style: bodyStyle,
          ),
        ],
        pw.Divider(color: PdfColors.grey400),
        ...section(isArabic ? 'المدخلات' : 'Inputs', inputs),
        ...section(
          isArabic ? 'خطوات الحل والمعادلات' : 'Solution steps and equations',
          steps,
        ),
        ...section(isArabic ? 'النتيجة النهائية' : 'Final results', results),
        pw.SizedBox(height: 12),
        pw.Text(
          isArabic
              ? 'تم إعداد التقرير بواسطة منصة بِيم | BEAM'
              : 'Generated by BEAM Civil Engineering Platform',
          style: bodyStyle,
        ),
      ],
    ),
  );

  return document.save();
}
