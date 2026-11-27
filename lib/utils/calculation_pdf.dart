import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';

Future<void> exportCalculationPdf({
  required String title,
  required List<String> inputs,
  required List<String> steps,
  required List<String> results,
}) async {
  final document = pw.Document();
  document.addPage(
    pw.MultiPage(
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
                    'BEAM',
                    style: pw.TextStyle(
                      color: const PdfColor(0.20, 0.85, 0.95),
                      fontSize: 18,
                      fontWeight: pw.FontWeight.bold,
                    ),
                  ),
                  pw.Text('Engineering Calculation Sheet'),
                ],
              ),
            ],
          ),
        ),
        pw.SizedBox(height: 12),
        pw.Text('Inputs', style: pw.TextStyle(fontWeight: pw.FontWeight.bold)),
        ...inputs.map((line) => pw.Text(_ascii(line))),
        pw.SizedBox(height: 12),
        pw.Text(
          'Calculation steps',
          style: pw.TextStyle(fontWeight: pw.FontWeight.bold),
        ),
        ...steps.map((line) => pw.Text(_ascii(line))),
        pw.SizedBox(height: 12),
        pw.Text('Results', style: pw.TextStyle(fontWeight: pw.FontWeight.bold)),
        ...results.map((line) => pw.Text(_ascii(line))),
        pw.SizedBox(height: 18),
        pw.Text('BEAM | Civil Engineering Platform'),
      ],
    ),
  );
  await Printing.layoutPdf(onLayout: (_) async => document.save());
}

String _ascii(String value) => value.replaceAll(RegExp(r'[^\x00-\x7F]'), ' ');
