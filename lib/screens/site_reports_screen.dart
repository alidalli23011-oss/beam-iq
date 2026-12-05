import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';

import '../beam_language.dart';
import '../lab_theme.dart';
import '../utils/download_bytes.dart';
import '../utils/local_projects.dart';

enum _ReportTemplate { ir, concrete, rfi, university }

class SiteReportsScreen extends StatefulWidget {
  const SiteReportsScreen({super.key, this.initialWorkspace});

  final Map<String, dynamic>? initialWorkspace;

  @override
  State<SiteReportsScreen> createState() => _SiteReportsScreenState();
}

class _SiteReportsScreenState extends State<SiteReportsScreen> {
  static const _toolKey = 'site_reports';
  static const _fieldKeys = [
    'project',
    'owner',
    'engineer',
    'date',
    'documentNumber',
    'location',
    'details',
    'observations',
    'purpose',
    'results',
    'discussion',
  ];
  final _controllers = {
    for (final key in _fieldKeys) key: TextEditingController(),
  };
  final _signatureKey = GlobalKey<_SignaturePadState>();
  _ReportTemplate _template = _ReportTemplate.ir;
  String _approval = 'accepted';
  String? _signature;

  bool get _isArabic => context.isBeamArabic;
  String _text(String ar, String en) => _isArabic ? ar : en;

  static const _samples = <_ReportTemplate, Map<String, String>>{
    _ReportTemplate.ir: {
      'project': 'مشروع مبنى سكني - المرحلة الأولى',
      'owner': 'شركة الإعمار / الاستشاري المشرف',
      'engineer': 'م. أحمد علي',
      'date': '2026-12-05',
      'documentNumber': 'IR-STR-024',
      'location': 'محور B-C / القاعدة F1',
      'details':
          'طلب استلام حديد تسليح القاعدة F1 قبل الصب. تم فحص الأقطار والتباعد وأطوال التراكب والغطاء الخرساني ومطابقة المخططات المعتمدة.',
      'observations': 'تم توفير بسكوت الغطاء وتنظيف القالب قبل موعد الصب.',
      'purpose': '',
      'results': '',
      'discussion': '',
    },
    _ReportTemplate.concrete: {
      'project': 'مشروع مبنى سكني - المرحلة الأولى',
      'owner': 'شركة الإعمار / الاستشاري المشرف',
      'engineer': 'م. أحمد علي',
      'date': '2026-12-05',
      'documentNumber': 'CT-REP-018',
      'location': 'السقف الأول / المحاور A-D',
      'details':
          'فحص خرسانة طازجة: هطول 100 mm، درجة حرارة 24 °C، ومكعبات مقاومة ضغط بعمر 7 و28 يوماً. تسجل النتائج وتقارن بمتطلبات IQS وACI والمواصفة المعتمدة للمشروع.',
      'observations': 'أخذت العينات ورقمت وعولجت وفق إجراء المختبر المعتمد.',
      'purpose': '',
      'results': '',
      'discussion': '',
    },
    _ReportTemplate.rfi: {
      'project': 'مشروع مبنى سكني - المرحلة الأولى',
      'owner': 'شركة الإعمار / الاستشاري المشرف',
      'engineer': 'م. أحمد علي',
      'date': '2026-12-05',
      'documentNumber': 'RFI-STR-011',
      'location': 'محور C / تقاطع الجسر مع العمود C2',
      'details':
          'تعارض تفصيل التسليح في المخطط الإنشائي S-204 مع مسار الخدمات الظاهر في المخطط المعماري M-108.',
      'observations':
          'يرجى توضيح التفصيل المعتمد وموقع التسليح الإضافي قبل إغلاق القالب.',
      'purpose': '',
      'results': '',
      'discussion': '',
    },
    _ReportTemplate.university: {
      'project': 'مختبر مقاومة المواد / جامعة الهندسة',
      'owner': 'قسم الهندسة المدنية',
      'engineer': 'الطالب: زيد حسن / المجموعة 2',
      'date': '2026-12-05',
      'documentNumber': 'LAB-CE-042',
      'location': 'مختبر المواد - جهاز الضغط الهيدروليكي',
      'details':
          'فحص مقاومة الانضغاط لمكعبات خرسانية قياس 150 × 150 × 150 mm بعمر 28 يوماً.',
      'observations': 'سطحا التحميل مستويان والعينة متمركزة في جهاز الفحص.',
      'purpose': 'تحديد مقاومة الانضغاط ومقارنة النتائج بالمقاومة التصميمية.',
      'results': 'العينة 1: 27.8 MPa؛ العينة 2: 28.4 MPa؛ المتوسط: 28.1 MPa.',
      'discussion':
          'المتوسط أعلى من المقاومة التصميمية 25 MPa. الفروقات بين العينات محدودة وقد تنتج عن تفاوت الدمك والمعالجة.',
    },
  };

  String get _templateName => switch (_template) {
    _ReportTemplate.ir => _text(
      'طلب استلام أعمال موقعية (IR)',
      'Site Inspection Request (IR)',
    ),
    _ReportTemplate.concrete => _text(
      'تقرير فحص خرسانة ومواد موقعي',
      'Site Concrete & Material Test Report',
    ),
    _ReportTemplate.rfi => _text(
      'مذكرة استفسار فني للاستشاري (RFI)',
      'Request for Information (RFI)',
    ),
    _ReportTemplate.university => _text(
      'تقرير مختبر هندسي جامعي',
      'University Engineering Lab Report',
    ),
  };

  @override
  void initState() {
    super.initState();
    _fill(_samples[_template]!);
    final workspace = widget.initialWorkspace;
    if (workspace != null) _restore(workspace);
  }

  void _fill(Map<String, String> values) {
    for (final key in _fieldKeys) {
      _controllers[key]!.text = values[key] ?? '';
    }
  }

  void _restore(Map<String, dynamic> data) {
    final rawTemplate = data['template'];
    if (rawTemplate is! String ||
        !_ReportTemplate.values.any((item) => item.name == rawTemplate)) {
      throw const FormatException('Invalid site report template.');
    }
    final rawFields = data['fields'];
    if (rawFields is! Map<String, dynamic>) {
      throw const FormatException('Invalid site report fields.');
    }
    final approval = data['approval'];
    if (approval is! String ||
        !['accepted', 'conditional', 'rejected'].contains(approval)) {
      throw const FormatException('Invalid site report approval status.');
    }
    final signature = data['signature'];
    if (signature != null && signature is! String) {
      throw const FormatException('Invalid site report signature.');
    }
    _template = _ReportTemplate.values.byName(rawTemplate);
    _approval = approval;
    _signature = signature as String?;
    for (final key in _fieldKeys) {
      final value = rawFields[key];
      if (value is! String) {
        throw FormatException('Missing site report field: $key.');
      }
      _controllers[key]!.text = value;
    }
  }

  Map<String, Object?> get _workspace => {
    'template': _template.name,
    'approval': _approval,
    'signature': _signature,
    'fields': {for (final key in _fieldKeys) key: _controllers[key]!.text},
  };

  Future<String?> _captureSignature() async {
    return _signatureKey.currentState?.encodedSignature ?? _signature;
  }

  Future<void> _saveProject() async {
    final signature = await _captureSignature();
    if (!mounted) return;
    final defaultName = _controllers['documentNumber']!.text.trim();
    final name = await showDialog<String>(
      context: context,
      builder: (context) => _ProjectNameDialog(
        isArabic: _isArabic,
        initialName: defaultName.isEmpty ? _templateName : defaultName,
      ),
    );
    if (!mounted || name == null) return;
    if (name.trim().isEmpty) {
      _showMessage(_text('أدخل اسم التقرير للحفظ.', 'Enter a report name.'));
      return;
    }
    try {
      _signature = signature;
      await saveLocalProject(
        name: name.trim(),
        tool: _toolKey,
        data: _workspace,
      );
      if (mounted) {
        setState(() {});
        _showMessage(
          _text('حُفظ التقرير في مشاريعي.', 'Report saved locally.'),
        );
      }
    } catch (error) {
      if (mounted) {
        _showMessage(
          _text('تعذر حفظ التقرير: $error', 'Could not save report: $error'),
        );
      }
    }
  }

  Future<void> _exportPdf() async {
    try {
      final signature = await _captureSignature();
      final fontData = await rootBundle.load('assets/fonts/Amiri-Regular.ttf');
      final font = pw.Font.ttf(fontData);
      final document = pw.Document();
      final direction = _isArabic ? pw.TextDirection.rtl : pw.TextDirection.ltr;
      final labels = _isArabic
          ? {
              'project': 'اسم المشروع / المختبر',
              'owner': 'المالك / الاستشاري',
              'engineer': 'المهندس / الطالب',
              'date': 'التاريخ',
              'documentNumber': 'رقم الوثيقة',
              'location': 'موقع العنصر الإنشائي',
              'details': 'تفاصيل الفحص / الأعمال',
              'observations': 'الملاحظات الهندسية',
              'purpose': 'الغرض',
              'results': 'النتائج',
              'discussion': 'المناقشة',
            }
          : {
              'project': 'Project / Laboratory',
              'owner': 'Owner / Consultant',
              'engineer': 'Engineer / Student',
              'date': 'Date',
              'documentNumber': 'Document Number',
              'location': 'Structural Element Location',
              'details': 'Inspection / Work Details',
              'observations': 'Engineering Observations',
              'purpose': 'Purpose',
              'results': 'Results',
              'discussion': 'Discussion',
            };
      final values = <String, String>{
        for (final key in _fieldKeys) key: _controllers[key]!.text.trim(),
      };
      final status = switch (_approval) {
        'accepted' => _text('مقبول', 'Accepted'),
        'conditional' => _text('مقبول بملاحظات', 'Accepted with comments'),
        _ => _text('مرفوض', 'Rejected'),
      };
      final bodyStyle = pw.TextStyle(font: font, fontSize: 10);
      final signatureSvg = signature == null || signature.isEmpty
          ? null
          : _SignaturePadState.svgFromEncodedSignature(signature);
      if (signature != null && signature.isNotEmpty && signatureSvg == null) {
        _showMessage(
          _text(
            'التوقيع المحفوظ غير صالح. امسحه وأعد التوقيع قبل التصدير.',
            'The saved signature is invalid. Clear it and sign again before exporting.',
          ),
        );
        return;
      }

      document.addPage(
        pw.MultiPage(
          pageTheme: pw.PageTheme(
            pageFormat: PdfPageFormat.a4,
            margin: const pw.EdgeInsets.all(36),
            textDirection: direction,
            theme: pw.ThemeData.withFont(base: font, bold: font),
          ),
          build: (context) => [
            pw.Container(
              padding: const pw.EdgeInsets.only(bottom: 12),
              decoration: const pw.BoxDecoration(
                border: pw.Border(
                  bottom: pw.BorderSide(
                    color: PdfColor(.06, .39, .47),
                    width: 2,
                  ),
                ),
              ),
              child: pw.Row(
                children: [
                  pw.Container(
                    width: 38,
                    height: 38,
                    alignment: pw.Alignment.center,
                    decoration: pw.BoxDecoration(
                      color: const PdfColor(.06, .39, .47),
                      borderRadius: pw.BorderRadius.circular(8),
                    ),
                    child: pw.Text(
                      'B',
                      style: pw.TextStyle(
                        color: PdfColors.white,
                        fontSize: 22,
                        fontWeight: pw.FontWeight.bold,
                      ),
                    ),
                  ),
                  pw.SizedBox(width: 12),
                  pw.Column(
                    crossAxisAlignment: pw.CrossAxisAlignment.start,
                    children: [
                      pw.Text(
                        'بِيم | BEAM',
                        style: pw.TextStyle(
                          font: font,
                          fontSize: 18,
                          fontWeight: pw.FontWeight.bold,
                          color: const PdfColor(.06, .39, .47),
                        ),
                      ),
                      pw.Text(
                        _text(
                          'منصة الهندسة المدنية',
                          'Civil Engineering Platform',
                        ),
                        style: bodyStyle,
                      ),
                    ],
                  ),
                ],
              ),
            ),
            pw.SizedBox(height: 18),
            pw.Text(
              _templateName,
              style: pw.TextStyle(
                font: font,
                fontSize: 16,
                fontWeight: pw.FontWeight.bold,
              ),
            ),
            pw.SizedBox(height: 12),
            pw.TableHelper.fromTextArray(
              headers: [_text('البند', 'Item'), _text('التفاصيل', 'Details')],
              data: [
                for (final key in _fieldKeys.where(
                  (key) => values[key]!.isNotEmpty,
                ))
                  [labels[key]!, values[key]!],
                [_text('حالة الاعتماد', 'Approval Status'), status],
              ],
              headerStyle: pw.TextStyle(
                font: font,
                fontSize: 10,
                fontWeight: pw.FontWeight.bold,
                color: PdfColors.white,
              ),
              cellStyle: bodyStyle,
              headerDecoration: const pw.BoxDecoration(
                color: PdfColor(.06, .39, .47),
              ),
              cellAlignment: pw.Alignment.centerRight,
              headerAlignment: pw.Alignment.centerRight,
              headerDirection: direction,
              tableDirection: direction,
              cellPadding: const pw.EdgeInsets.symmetric(
                horizontal: 8,
                vertical: 6,
              ),
              border: pw.TableBorder.all(color: PdfColors.grey300, width: .5),
            ),
            pw.SizedBox(height: 20),
            pw.Text(
              _text('التوقيع الرقمي', 'Digital Signature'),
              style: pw.TextStyle(
                font: font,
                fontSize: 12,
                fontWeight: pw.FontWeight.bold,
              ),
            ),
            pw.SizedBox(height: 8),
            if (signatureSvg != null)
              pw.Container(
                width: 210,
                height: 90,
                padding: const pw.EdgeInsets.all(5),
                decoration: pw.BoxDecoration(
                  border: pw.Border.all(color: PdfColors.grey400),
                ),
                child: pw.SvgImage(svg: signatureSvg),
              )
            else
              pw.Container(
                width: 210,
                height: 60,
                decoration: pw.BoxDecoration(
                  border: pw.Border(
                    bottom: pw.BorderSide(color: PdfColors.grey600),
                  ),
                ),
              ),
            pw.SizedBox(height: 18),
            pw.Text(
              _text(
                'أُعدّ هذا التقرير باستخدام منصة بِيم | BEAM.',
                'Prepared using the BEAM Civil Engineering Platform.',
              ),
              style: bodyStyle,
            ),
          ],
        ),
      );
      final bytes = await document.save();
      if (kIsWeb) {
        await downloadBytesFile(
          'beam_site_report_${DateTime.now().millisecondsSinceEpoch}.pdf',
          bytes,
          'application/pdf',
        );
      } else {
        await Printing.layoutPdf(onLayout: (_) async => bytes);
      }
      if (mounted) {
        _signature = signature;
        setState(() {});
      }
    } catch (error) {
      if (mounted) {
        _showMessage(
          _text('تعذر تصدير PDF: $error', 'Could not export PDF: $error'),
        );
      }
    }
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message), behavior: SnackBarBehavior.floating),
    );
  }

  @override
  void dispose() {
    for (final controller in _controllers.values) {
      controller.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => SingleChildScrollView(
    padding: const EdgeInsets.all(16),
    child: Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 1050),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              _text(
                'مُولّد المذكرات وطلبات الاستلام',
                'Site Reports & IR Generator',
              ),
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.w800,
                color: LabColors.teal,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              _text(
                'أنشئ تقارير الموقع وطلبات الاستلام والاستفسارات الفنية بتوقيعك الرقمي.',
                'Create site reports, inspection requests, and RFIs with your digital signature.',
              ),
              style: TextStyle(color: LabColors.muted),
            ),
            const SizedBox(height: 18),
            _sectionCard(
              title: _text('القالب الهندسي', 'Engineering Template'),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  DropdownButtonFormField<_ReportTemplate>(
                    key: const ValueKey('site-report-template'),
                    initialValue: _template,
                    isExpanded: true,
                    decoration: InputDecoration(
                      labelText: _text('اختر القالب', 'Choose a template'),
                    ),
                    items: [
                      for (final template in _ReportTemplate.values)
                        DropdownMenuItem(
                          value: template,
                          child: Text(_templateLabel(template)),
                        ),
                    ],
                    onChanged: (value) {
                      if (value == null) return;
                      setState(() {
                        _template = value;
                        _fill(_samples[value]!);
                      });
                    },
                  ),
                  const SizedBox(height: 10),
                  Align(
                    alignment: AlignmentDirectional.centerStart,
                    child: OutlinedButton.icon(
                      key: const ValueKey('site-report-load-sample'),
                      onPressed: () => setState(() {
                        _fill(_samples[_template]!);
                        _approval = 'accepted';
                      }),
                      icon: const Icon(Icons.auto_awesome_rounded),
                      label: Text(
                        _text('تحميل مثال جاهز (Load Sample)', 'Load Sample'),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            _sectionCard(
              title: _text('بيانات التقرير', 'Report Information'),
              child: LayoutBuilder(
                builder: (context, constraints) {
                  final columns = constraints.maxWidth > 680 ? 2 : 1;
                  return Wrap(
                    spacing: 12,
                    runSpacing: 12,
                    children: [
                      for (final key in _fieldKeys.take(6))
                        SizedBox(
                          width:
                              (constraints.maxWidth - 12 * (columns - 1)) /
                              columns,
                          child: _input(key),
                        ),
                      for (final key in [
                        'details',
                        'observations',
                        if (_template == _ReportTemplate.university) 'purpose',
                        if (_template == _ReportTemplate.university) 'results',
                        if (_template == _ReportTemplate.university)
                          'discussion',
                      ])
                        SizedBox(
                          width: constraints.maxWidth,
                          child: _input(key, maxLines: 3),
                        ),
                      SizedBox(
                        width:
                            (constraints.maxWidth - 12 * (columns - 1)) /
                            columns,
                        child: DropdownButtonFormField<String>(
                          key: const ValueKey('site-report-approval'),
                          initialValue: _approval,
                          decoration: InputDecoration(
                            labelText: _text(
                              'حالة الاعتماد',
                              'Approval Status',
                            ),
                          ),
                          items: [
                            DropdownMenuItem(
                              value: 'accepted',
                              child: Text(_text('مقبول', 'Accepted')),
                            ),
                            DropdownMenuItem(
                              value: 'conditional',
                              child: Text(
                                _text(
                                  'مقبول بملاحظات',
                                  'Accepted with comments',
                                ),
                              ),
                            ),
                            DropdownMenuItem(
                              value: 'rejected',
                              child: Text(_text('مرفوض', 'Rejected')),
                            ),
                          ],
                          onChanged: (value) {
                            if (value != null) {
                              setState(() => _approval = value);
                            }
                          },
                        ),
                      ),
                    ],
                  );
                },
              ),
            ),
            const SizedBox(height: 12),
            _sectionCard(
              title: _text('التوقيع الرقمي الحي', 'Live Digital Signature'),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    _text(
                      'وقّع داخل المساحة باللمس أو باستخدام الماوس.',
                      'Sign in the area using touch or a mouse.',
                    ),
                    style: TextStyle(color: LabColors.muted, fontSize: 12),
                  ),
                  const SizedBox(height: 8),
                  _SignaturePad(
                    key: _signatureKey,
                    initialSignature: _signature,
                    onChanged: () => _signature = null,
                  ),
                  Align(
                    alignment: AlignmentDirectional.centerStart,
                    child: TextButton.icon(
                      key: const ValueKey('site-report-clear-signature'),
                      onPressed: () {
                        _signatureKey.currentState?.clear();
                        setState(() => _signature = null);
                      },
                      icon: const Icon(Icons.delete_sweep_outlined),
                      label: Text(_text('مسح التوقيع', 'Clear Signature')),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),
            Wrap(
              spacing: 10,
              runSpacing: 10,
              children: [
                FilledButton.icon(
                  key: const ValueKey('site-report-export-pdf'),
                  onPressed: _exportPdf,
                  icon: const Icon(Icons.picture_as_pdf_rounded),
                  label: Text(_text('تصدير تقرير PDF', 'Export Report PDF')),
                ),
                OutlinedButton.icon(
                  key: const ValueKey('site-report-save-project'),
                  onPressed: _saveProject,
                  icon: const Icon(Icons.folder_special_outlined),
                  label: Text(_text('حفظ في مشاريعي', 'Save to My Projects')),
                ),
              ],
            ),
          ],
        ),
      ),
    ),
  );

  String _templateLabel(_ReportTemplate template) => switch (template) {
    _ReportTemplate.ir => _text(
      'طلب استلام أعمال موقعية (حدادة / قوالب / صب)',
      'Inspection Request (Rebar / Formwork / Concrete Pour)',
    ),
    _ReportTemplate.concrete => _text(
      'تقرير فحص خرسانة ومواد موقعي (IQS وACI)',
      'Site Concrete & Material Test Report (IQS / ACI)',
    ),
    _ReportTemplate.rfi => _text(
      'مذكرة استفسار فني للاستشاري (RFI)',
      'Request for Information (RFI)',
    ),
    _ReportTemplate.university => _text(
      'تقرير مختبر هندسي جامعي',
      'University Engineering Lab Report',
    ),
  };

  Widget _input(String key, {int maxLines = 1}) {
    final label = switch (key) {
      'project' => _text('اسم المشروع / المختبر', 'Project / Laboratory Name'),
      'owner' => _text('الجهة المالكة أو الاستشاري', 'Owner / Consultant'),
      'engineer' => _text('اسم المهندس / الطالب', 'Engineer / Student Name'),
      'date' => _text('التاريخ', 'Date'),
      'documentNumber' => _text('رقم الوثيقة', 'Document Number'),
      'location' => _text(
        'موقع العنصر الإنشائي',
        'Structural Element Location',
      ),
      'details' => _text(
        'تفاصيل الفحص أو الأعمال',
        'Inspection / Work Details',
      ),
      'observations' => _text('الملاحظات الهندسية', 'Engineering Observations'),
      'purpose' => _text('الغرض', 'Purpose'),
      'results' => _text('النتائج', 'Results'),
      _ => _text('المناقشة', 'Discussion'),
    };
    return TextField(
      key: ValueKey('site-report-$key'),
      controller: _controllers[key],
      maxLines: maxLines,
      keyboardType: key == 'date' ? TextInputType.datetime : TextInputType.text,
      decoration: InputDecoration(
        labelText: label,
        alignLabelWithHint: maxLines > 1,
      ),
    );
  }

  Widget _sectionCard({required String title, required Widget child}) => Card(
    child: Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(title, style: const TextStyle(fontWeight: FontWeight.w800)),
          const SizedBox(height: 12),
          child,
        ],
      ),
    ),
  );
}

class _SignaturePad extends StatefulWidget {
  const _SignaturePad({
    super.key,
    this.initialSignature,
    required this.onChanged,
  });

  final String? initialSignature;
  final VoidCallback onChanged;

  @override
  State<_SignaturePad> createState() => _SignaturePadState();
}

class _SignaturePadState extends State<_SignaturePad> {
  static const _canvasWidth = 500.0;
  static const _canvasHeight = 150.0;
  final List<List<Offset>> _strokes = [];
  List<Offset>? _activeStroke;
  String? get encodedSignature => _strokes.isEmpty
      ? null
      : base64Encode(
          utf8.encode(
            jsonEncode([
              for (final stroke in _strokes)
                [
                  for (final point in stroke) [point.dx, point.dy],
                ],
            ]),
          ),
        );

  @override
  void initState() {
    super.initState();
    final initial = widget.initialSignature;
    if (initial != null && initial.isNotEmpty) {
      final strokes = _tryDecodeSignature(initial);
      if (strokes != null) _strokes.addAll(strokes);
    }
  }

  static List<List<Offset>>? _tryDecodeSignature(String encoded) {
    try {
      return _decodeSignature(encoded);
    } on FormatException {
      return null;
    }
  }

  static List<List<Offset>> _decodeSignature(String encoded) {
    final decoded = jsonDecode(utf8.decode(base64Decode(encoded)));
    if (decoded is! List) {
      throw const FormatException('Invalid saved signature.');
    }
    return decoded
        .map((stroke) {
          if (stroke is! List || stroke.isEmpty) {
            throw const FormatException('Invalid saved signature stroke.');
          }
          return stroke
              .map((point) {
                if (point is! List ||
                    point.length != 2 ||
                    point[0] is! num ||
                    point[1] is! num) {
                  throw const FormatException('Invalid saved signature point.');
                }
                final x = (point[0] as num).toDouble();
                final y = (point[1] as num).toDouble();
                if (!x.isFinite ||
                    !y.isFinite ||
                    x < 0 ||
                    x > _canvasWidth ||
                    y < 0 ||
                    y > _canvasHeight) {
                  throw const FormatException(
                    'Saved signature point is out of range.',
                  );
                }
                return Offset(x, y);
              })
              .toList(growable: false);
        })
        .toList(growable: false);
  }

  static String? svgFromEncodedSignature(String encoded) {
    final strokes = _tryDecodeSignature(encoded);
    if (strokes == null) return null;
    final paths = strokes.map((stroke) {
      final commands = [
        'M ${stroke.first.dx.toStringAsFixed(2)} ${stroke.first.dy.toStringAsFixed(2)}',
        for (final point in stroke.skip(1))
          'L ${point.dx.toStringAsFixed(2)} ${point.dy.toStringAsFixed(2)}',
      ].join(' ');
      return '<path d="$commands" fill="none" stroke="#102f58" '
          'stroke-width="2.4" stroke-linecap="round" stroke-linejoin="round"/>';
    }).join();
    return '<svg xmlns="http://www.w3.org/2000/svg" width="500" height="150" '
        'viewBox="0 0 500 150">$paths</svg>';
  }

  Offset _canvasPoint(Offset point) {
    final size = (context.findRenderObject() as RenderBox).size;
    if (size.width <= 0 || size.height <= 0) return Offset.zero;
    return Offset(
      point.dx.clamp(0.0, size.width).toDouble() * _canvasWidth / size.width,
      point.dy.clamp(0.0, size.height).toDouble() * _canvasHeight / size.height,
    );
  }

  void clear() {
    setState(() {
      _strokes.clear();
      _activeStroke = null;
    });
    widget.onChanged();
  }

  @override
  Widget build(BuildContext context) => RepaintBoundary(
    child: GestureDetector(
      key: const ValueKey('site-report-signature-canvas'),
      behavior: HitTestBehavior.opaque,
      onPanStart: (details) {
        setState(() {
          _activeStroke = [_canvasPoint(details.localPosition)];
          _strokes.add(_activeStroke!);
        });
        widget.onChanged();
      },
      onPanUpdate: (details) {
        setState(() => _activeStroke?.add(_canvasPoint(details.localPosition)));
        widget.onChanged();
      },
      onPanEnd: (_) => setState(() => _activeStroke = null),
      child: Container(
        height: 150,
        decoration: BoxDecoration(
          color: Colors.white,
          border: Border.all(color: LabColors.border),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Stack(
          fit: StackFit.expand,
          children: [
            CustomPaint(painter: _SignaturePainter(_strokes)),
            Positioned(
              left: 16,
              right: 16,
              bottom: 30,
              child: Container(height: 1, color: Colors.black26),
            ),
          ],
        ),
      ),
    ),
  );
}

class _SignaturePainter extends CustomPainter {
  const _SignaturePainter(this.strokes);

  final List<List<Offset>> strokes;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    canvas.scale(
      size.width / _SignaturePadState._canvasWidth,
      size.height / _SignaturePadState._canvasHeight,
    );
    final paint = Paint()
      ..color = const Color(0xff102f58)
      ..strokeWidth = 2.4
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..style = PaintingStyle.stroke;
    for (final stroke in strokes) {
      if (stroke.isEmpty) continue;
      if (stroke.length == 1) {
        canvas.drawCircle(
          stroke.single,
          1.2,
          paint..style = PaintingStyle.fill,
        );
        paint.style = PaintingStyle.stroke;
        continue;
      }
      final path = Path()..moveTo(stroke.first.dx, stroke.first.dy);
      for (final point in stroke.skip(1)) {
        path.lineTo(point.dx, point.dy);
      }
      canvas.drawPath(path, paint);
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(_SignaturePainter oldDelegate) => true;
}

class _ProjectNameDialog extends StatefulWidget {
  const _ProjectNameDialog({required this.isArabic, required this.initialName});

  final bool isArabic;
  final String initialName;

  @override
  State<_ProjectNameDialog> createState() => _ProjectNameDialogState();
}

class _ProjectNameDialogState extends State<_ProjectNameDialog> {
  late final _controller = TextEditingController(text: widget.initialName);

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
    title: Text(widget.isArabic ? 'حفظ في مشاريعي' : 'Save to My Projects'),
    content: TextField(
      controller: _controller,
      autofocus: true,
      decoration: InputDecoration(
        labelText: widget.isArabic ? 'اسم التقرير' : 'Report name',
      ),
      onSubmitted: (value) => Navigator.pop(context, value),
    ),
    actions: [
      TextButton(
        onPressed: () => Navigator.pop(context),
        child: Text(widget.isArabic ? 'إلغاء' : 'Cancel'),
      ),
      FilledButton(
        onPressed: () => Navigator.pop(context, _controller.text),
        child: Text(widget.isArabic ? 'حفظ' : 'Save'),
      ),
    ],
  );
}
