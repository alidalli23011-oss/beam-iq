import 'dart:convert';

import 'package:civil_lab/beam_language.dart';
import 'package:civil_lab/screens/site_reports_screen.dart';
import 'package:civil_lab/utils/local_projects.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  testWidgets('loads a report sample, signs it, saves it, and restores it', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1100, 1000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(_reportApp());
    await tester.pumpAndSettle();

    expect(find.byKey(const ValueKey('site-report-template')), findsOneWidget);
    expect(find.byKey(const ValueKey('site-report-project')), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('site-report-load-sample')));
    await tester.pumpAndSettle();
    expect(
      tester
          .widget<TextField>(
            find.byKey(const ValueKey('site-report-documentNumber')),
          )
          .controller!
          .text,
      'IR-STR-024',
    );

    final signature = find.byKey(
      const ValueKey('site-report-signature-canvas'),
    );
    final rect = tester.getRect(signature);
    await tester.dragFrom(
      Offset(rect.left + 30, rect.top + 40),
      Offset(rect.width * 2, rect.height * 2),
    );
    await tester.pumpAndSettle();

    final saveButton = find.byKey(const ValueKey('site-report-save-project'));
    await tester.ensureVisible(saveButton);
    await tester.pumpAndSettle();
    await tester.tap(saveButton);
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    expect(find.byType(AlertDialog), findsOneWidget);
    await tester.enterText(
      find.descendant(
        of: find.byType(AlertDialog),
        matching: find.byType(TextField),
      ),
      'IR sample report',
    );
    await tester.tap(
      find.descendant(of: find.byType(AlertDialog), matching: find.text('حفظ')),
    );
    await tester.pumpAndSettle();

    final savedProjects = await loadLocalProjects();
    expect(savedProjects, hasLength(1));
    expect(savedProjects.single.name, 'IR sample report');
    expect(savedProjects.single.tool, 'site_reports');
    expect(savedProjects.single.data['signature'], isA<String>());
    final strokes =
        jsonDecode(
              utf8.decode(
                base64Decode(savedProjects.single.data['signature']! as String),
              ),
            )
            as List<dynamic>;
    for (final stroke in strokes) {
      for (final point in stroke as List<dynamic>) {
        expect((point as List<dynamic>)[0] as num, inInclusiveRange(0, 500));
        expect(point[1] as num, inInclusiveRange(0, 150));
      }
    }

    await tester.pumpWidget(
      _reportApp(initialWorkspace: savedProjects.single.data),
    );
    await tester.pumpAndSettle();
    expect(
      tester
          .widget<TextField>(
            find.byKey(const ValueKey('site-report-documentNumber')),
          )
          .controller!
          .text,
      'IR-STR-024',
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets(
    'invalid saved signatures are reported without export exceptions',
    (tester) async {
      final fields = {
        for (final key in [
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
        ])
          key: '',
      };
      await tester.pumpWidget(
        _reportApp(
          initialWorkspace: {
            'template': 'ir',
            'approval': 'accepted',
            'signature': '%%%',
            'fields': fields,
          },
        ),
      );
      await tester.pumpAndSettle();

      final exportButton = find.byKey(const ValueKey('site-report-export-pdf'));
      await tester.ensureVisible(exportButton);
      await tester.pumpAndSettle();
      await tester.tap(exportButton);
      await tester.pumpAndSettle();

      expect(find.textContaining('التوقيع المحفوظ غير صالح'), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );
}

Widget _reportApp({Map<String, dynamic>? initialWorkspace}) => MaterialApp(
  home: BeamLanguageScope(
    isArabic: true,
    child: Scaffold(
      body: SiteReportsScreen(initialWorkspace: initialWorkspace),
    ),
  ),
);
