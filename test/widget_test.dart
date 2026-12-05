import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:civil_lab/main.dart';

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  testWidgets('dashboard is the home screen and searches engineering tools', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(1200, 1000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(const CivilLabApp());
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('engineering-dashboard')), findsOneWidget);
    expect(find.text('مساحة العمل الهندسية المتكاملة'), findsOneWidget);
    expect(find.text('مشاريعي والحسابات الأخيرة'), findsOneWidget);
    for (final caption in [
      'أدوات هندسية ومراجع معتمدة لعملك اليومي.',
      'رسم العزوم والقص وتصميم المقاطع الخرسانية',
      'حساب الصب والطابوق والتسعير بالعرف العراقي',
    ]) {
      final text = tester.widget<Text>(find.text(caption));
      expect(text.maxLines, 1);
      expect(text.overflow, TextOverflow.ellipsis);
    }

    await tester.enterText(
      find.byKey(const ValueKey('dashboard-global-search')),
      'ACI 318M',
    );
    await tester.pumpAndSettle();
    expect(
      find.textContaining('مصمم الخرسانة المسلحة ACI 318M'),
      findsOneWidget,
    );
    expect(find.textContaining('نتائج البحث'), findsOneWidget);

    await tester.enterText(
      find.byKey(const ValueKey('dashboard-global-search')),
      '',
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('dashboard-stage-2')));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('engineering-dashboard')), findsOneWidget);
    expect(find.textContaining('المساحة والجيوماتكس'), findsWidgets);
    expect(tester.takeException(), isNull);
  });

  testWidgets(
    'Instant Code & IQS Checker is listed in Stage 4 and Field Engineer',
    (WidgetTester tester) async {
      tester.view.physicalSize = const Size(1200, 1000);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(const CivilLabApp());
      await tester.pumpAndSettle();
      expect(find.text('المساعد الفوري للأكواد والمواصفات'), findsOneWidget);
      for (final stage in [4, 5]) {
        await tester.tap(find.byKey(ValueKey('dashboard-stage-$stage')));
        await tester.pumpAndSettle();
        expect(find.text('المساعد الفوري للأكواد والمواصفات'), findsOneWidget);
      }

      final tool = find.text('المساعد الفوري للأكواد والمواصفات');
      await tester.ensureVisible(tool);
      await tester.tap(tool);
      await tester.pumpAndSettle();
      expect(find.text('البحث في الأكواد'), findsOneWidget);
      expect(find.text('التراكب والخطافات'), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'BOQ estimator is searchable and exposes its three working tabs',
    (WidgetTester tester) async {
      tester.view.physicalSize = const Size(1200, 1000);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(const CivilLabApp());
      await tester.pumpAndSettle();
      await tester.enterText(
        find.byKey(const ValueKey('dashboard-global-search')),
        'BOQ Cost Estimator',
      );
      await tester.pumpAndSettle();
      final toolResult = find.text('مُخمّن الكميات والتكاليف').first;
      await tester.ensureVisible(toolResult);
      await tester.tap(toolResult);
      await tester.pumpAndSettle();

      expect(find.text('مُخمّن الكميات والتكاليف').last, findsOneWidget);
      expect(find.text('الخرسانة والتسليح'), findsOneWidget);
      await tester.tap(find.text('الطابوق واللبخ'));
      await tester.pumpAndSettle();
      expect(find.text('تخمين البناء بالطابوق واللبخ'), findsOneWidget);
      await tester.tap(find.text('جدول الكميات والتسعير'));
      await tester.pumpAndSettle();
      expect(find.text('الكلفة الإجمالية للمشروع'), findsOneWidget);
      await tester.enterText(
        find.byKey(const ValueKey('boq-price-concrete')),
        '25000',
      );
      await tester.pumpAndSettle();
      expect(find.text('262500.00 IQD'), findsOneWidget);

      await tester.ensureVisible(find.text('حفظ في مشاريعي').first);
      await tester.tap(find.text('حفظ في مشاريعي').first);
      await tester.pumpAndSettle();
      final nameField = find.descendant(
        of: find.byType(AlertDialog),
        matching: find.byType(TextField),
      );
      await tester.enterText(nameField, 'BOQ test project');
      await tester.tap(
        find.descendant(
          of: find.byType(AlertDialog),
          matching: find.text('حفظ'),
        ),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('home-dashboard')));
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.text('BOQ test project'));
      await tester.tap(find.text('BOQ test project'));
      await tester.pumpAndSettle();
      expect(
        tester
            .widget<TextField>(find.byKey(const ValueKey('boq-price-concrete')))
            .controller!
            .text,
        '25000',
      );
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('standards dialog lists the supported engineering references', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(1200, 1000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(const CivilLabApp());
    await tester.pumpAndSettle();
    await tester.tap(find.text('المواصفات والمراجع').last);
    await tester.pumpAndSettle();
    for (final reference in [
      'IQS No. 5',
      'IQS No. 25',
      'IQS No. 45',
      'IQS No. 1703',
      'SCRB',
      'ACI 318M',
      'ACI 305R',
      'ACI 211.1',
      'ASTM C33 · C39 · C143 · D1557',
      'AASHTO',
    ]) {
      expect(find.text(reference), findsWidgets);
    }
    expect(find.text('الطابوق البنائي المصنوع من الطين'), findsOneWidget);
    expect(find.text('الماء المستخدم في خلط ومعالجة الخرسانة'), findsOneWidget);
    expect(
      find.text(
        'المواصفات القياسية الأمريكية لفحوصات الخرسانة والركام والتربة (C33, C39, C143, D1557)',
      ),
      findsOneWidget,
    );
    expect(
      find.textContaining(
        'تُستخدم هذه المراجع لأغراض التعليم والحسابات الهندسية الأولية',
      ),
      findsOneWidget,
    );
    await tester.tap(find.text('إغلاق').last);
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('language-toggle')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Standards & references').last);
    await tester.pumpAndSettle();
    expect(find.text('Iraqi Quality Standards (IQS)'), findsOneWidget);
    expect(find.text('Clay Building Bricks'), findsOneWidget);
    expect(find.text('Water for Making Concrete'), findsOneWidget);
    expect(
      find.textContaining('Always consult the official editions'),
      findsOneWidget,
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('standards guide remains scrollable and usable on mobile', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(360, 780);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(const CivilLabApp());
    await tester.pumpAndSettle();
    await tester.tap(find.text('المواصفات والمراجع').last);
    await tester.pumpAndSettle();

    expect(find.text('المراجع والمواصفات المعتمدة'), findsOneWidget);
    await tester.drag(
      find.descendant(
        of: find.byType(Dialog),
        matching: find.byType(SingleChildScrollView),
      ),
      const Offset(0, -900),
    );
    await tester.pumpAndSettle();
    expect(find.text('AASHTO'), findsOneWidget);
    expect(
      find.textContaining('تُستخدم هذه المراجع لأغراض التعليم'),
      findsOneWidget,
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('engineering text and math typography use local font families', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const CivilLabApp());
    await tester.pumpAndSettle();
    expect(
      tester
          .widget<MaterialApp>(find.byType(MaterialApp))
          .theme!
          .textTheme
          .bodyMedium!
          .fontFamily,
      'Cairo',
    );
    await tester.tap(find.byTooltip('ورقة القوانين ودفتر الحسابات'));
    await tester.pumpAndSettle();
    expect(
      find.byWidgetPredicate(
        (widget) =>
            widget is Text &&
            widget.data?.startsWith('ΣF = 0') == true &&
            widget.style?.fontFamily == 'JetBrainsMono',
      ),
      findsOneWidget,
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('beam projects save locally and reopen with their input values', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(1200, 1000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await _pumpBeamSolver(tester);
    await tester.enterText(find.byKey(const ValueKey('beam-length')), '9.5');
    await tester.tap(find.text('حفظ / مشاركة'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('حفظ في مشاريعي'));
    await tester.pumpAndSettle();
    final nameField = find.descendant(
      of: find.byType(AlertDialog),
      matching: find.byType(TextField),
    );
    await tester.enterText(nameField, 'First-floor roof');
    await tester.tap(find.text('حفظ').last);
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const ValueKey('home-dashboard')));
    await tester.pumpAndSettle();
    expect(find.text('First-floor roof'), findsOneWidget);
    await tester.ensureVisible(find.text('First-floor roof'));
    await tester.tap(find.text('First-floor roof'));
    await tester.pumpAndSettle();
    expect(
      tester
          .widget<TextField>(find.byKey(const ValueKey('beam-length')))
          .controller!
          .text,
      '9.5',
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('theme toggle applies and persists the official light palette', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pumpAndSettle();
    await tester.pumpWidget(const CivilLabApp());
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const ValueKey('theme-toggle')));
    await tester.pumpAndSettle();

    expect(
      tester.widget<MaterialApp>(find.byType(MaterialApp)).theme!.brightness,
      Brightness.light,
    );
    expect(
      tester
          .widget<MaterialApp>(find.byType(MaterialApp))
          .theme!
          .scaffoldBackgroundColor,
      const Color(0xFFF4F7FA),
    );
    final preferences = await SharedPreferences.getInstance();
    expect(preferences.getBool('beam_iq_official_light_mode'), isTrue);

    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pumpAndSettle();
    await tester.pumpWidget(const CivilLabApp());
    await tester.pumpAndSettle();
    expect(
      tester.widget<MaterialApp>(find.byType(MaterialApp)).theme!.brightness,
      Brightness.light,
    );
  });

  testWidgets('language toggle switches direction and persists English', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(320, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(const CivilLabApp());
    await tester.pumpAndSettle();

    expect(find.byKey(const ValueKey('theme-toggle')), findsOneWidget);
    expect(find.text('AR | EN'), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('language-toggle')));
    await tester.pumpAndSettle();

    expect(
      tester.widget<MaterialApp>(find.byType(MaterialApp)).locale,
      const Locale('en'),
    );
    expect(find.text('EN | AR'), findsOneWidget);
    expect(
      find.text('Your complete civil engineering workspace'),
      findsOneWidget,
    );
    expect(find.text('Search tools, standards, or equations…'), findsOneWidget);
    expect(find.text('مخطط العتبة'), findsNothing);
    expect(find.text('تحميل مثال جامعي'), findsNothing);
    expect(tester.takeException(), isNull);
    final preferences = await SharedPreferences.getInstance();
    expect(preferences.getString('beam_iq_language'), 'en');
  });

  testWidgets('English stage filters keep always-available tools accessible', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(1200, 1000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(const CivilLabApp());
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('language-toggle')));
    await tester.pumpAndSettle();
    tester
        .widget<DropdownButtonFormField<int>>(
          find.byType(DropdownButtonFormField<int>).first,
        )
        .onChanged!
        .call(2);
    await tester.pumpAndSettle();

    expect(find.text('Unit Converter'), findsOneWidget);
    expect(find.text('Curriculum Map'), findsOneWidget);
    expect(find.text('BEAM CIVIL LAB'), findsOneWidget);

    await tester.ensureVisible(find.text('Unit Converter'));
    await tester.tap(find.text('Unit Converter'));
    await tester.pumpAndSettle();
    expect(find.text('محول الوحدات الهندسي'), findsOneWidget);
    await tester.ensureVisible(find.text('Curriculum Map'));
    await tester.tap(find.text('Curriculum Map'));
    await tester.pumpAndSettle();
    expect(find.text('خارطة مناهج الهندسة المدنية في العراق'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('3D concrete result cards match their values and LTR units', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(1200, 1000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(const CivilLabApp());
    await tester.pumpAndSettle();
    tester
        .widget<DropdownButtonFormField<int>>(
          find.byType(DropdownButtonFormField<int>).first,
        )
        .onChanged!
        .call(4);
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('مختبر الخرسانة 3D').last);
    await tester.tap(find.text('مختبر الخرسانة 3D').last);
    await tester.pumpAndSettle();

    expect(find.text('حجم الخرسانة'), findsOneWidget);
    expect(find.text('وزن الحديد التقريبي'), findsOneWidget);
    expect(find.text('0.480'), findsOneWidget);
    expect(find.text('m³'), findsOneWidget);
    expect(find.text('kg'), findsOneWidget);
    expect(
      tester
          .widget<Directionality>(
            find
                .ancestor(
                  of: find.text('0.480'),
                  matching: find.byType(Directionality),
                )
                .first,
          )
          .textDirection,
      TextDirection.ltr,
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('standard reinforcement details render all three DXF drawings', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(1200, 1000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(const CivilLabApp());
    await tester.pumpAndSettle();
    final detailLink = find.text('تفاصيل التسليح القياسية').last;
    await tester.ensureVisible(detailLink);
    await tester.tap(detailLink);
    await tester.pumpAndSettle();

    expect(
      find.byKey(const ValueKey('reinforcement-detail-joint')),
      findsOneWidget,
    );
    expect(
      find.byKey(const ValueKey('reinforcement-detail-footing')),
      findsOneWidget,
    );
    expect(
      find.byKey(const ValueKey('reinforcement-detail-openings')),
      findsOneWidget,
    );
    expect(find.byKey(const ValueKey('detail-dxf-joint')), findsOneWidget);
    expect(find.byKey(const ValueKey('detail-dxf-footing')), findsOneWidget);
    expect(find.byKey(const ValueKey('detail-dxf-openings')), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('2D CAD studio is searchable and usable at 320px width', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(320, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(const CivilLabApp());
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('open-mobile-labs')));
    await tester.pumpAndSettle();
    expect(
      find.textContaining('مختبر مواد البناء العملي').last,
      findsOneWidget,
    );
    await tester.tap(find.textContaining('مختبر مواد البناء العملي').last);
    await tester.pumpAndSettle();
    expect(find.text('مختبر مواد البناء العملي'), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('open-mobile-labs')));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const ValueKey('mobile-lab-search')), '');
    await tester.enterText(
      find.byKey(const ValueKey('mobile-lab-search')),
      'AutoCAD',
    );
    await tester.pumpAndSettle();
    await tester.tap(find.textContaining('AutoCAD').last);
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('AutoCAD 2D · DXF').last);
    await tester.tap(find.text('AutoCAD 2D · DXF').last);
    await tester.pumpAndSettle();

    expect(find.text('استوديو الأوتوكاد المصغر'), findsOneWidget);
    expect(find.byKey(const ValueKey('cad-canvas')), findsOneWidget);
    expect(find.byKey(const ValueKey('cad-osnap')), findsOneWidget);
    expect(find.byKey(const ValueKey('cad-ortho')), findsOneWidget);

    await tester.ensureVisible(
      find.byKey(const ValueKey('cad-template-T-Beam')),
    );
    await tester.tap(find.byKey(const ValueKey('cad-template-T-Beam')));
    await tester.pumpAndSettle();
    expect(find.textContaining('2 عنصر'), findsOneWidget);

    await tester.ensureVisible(find.byKey(const ValueKey('cad-tool-line')));
    await tester.tap(find.byKey(const ValueKey('cad-tool-line')));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.byKey(const ValueKey('cad-canvas')));
    final canvas = tester.getRect(find.byKey(const ValueKey('cad-canvas')));
    await tester.tapAt(canvas.center - const Offset(45, 0));
    await tester.tapAt(canvas.center + const Offset(45, 20));
    await tester.pumpAndSettle();
    expect(find.textContaining('3 عنصر'), findsOneWidget);

    await tester.ensureVisible(find.byKey(const ValueKey('cad-undo')));
    await tester.tap(find.byKey(const ValueKey('cad-undo')));
    await tester.pumpAndSettle();
    expect(find.textContaining('2 عنصر'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets(
    'renders the Arabic stiffness beam solver and solves a cantilever',
    (WidgetTester tester) async {
      await _pumpBeamSolver(tester);
      await tester.pumpAndSettle();

      expect(find.text('بِيم'), findsWidgets);
      expect(find.text('BEAM'), findsWidgets);
      expect(find.text('محلل العتبات التفاعلي'), findsOneWidget);
      expect(find.text('مخطط النظام الإنشائي'), findsOneWidget);
      expect(find.textContaining('A: R=26.40 kN'), findsOneWidget);

      await tester.ensureVisible(find.text('مثال كابولي'));
      await tester.tap(find.text('مثال كابولي'));
      await tester.pumpAndSettle();

      expect(find.textContaining('A: R=12.00 kN'), findsOneWidget);
      expect(find.textContaining('M=48.00 kN·m'), findsOneWidget);
      expect(find.textContaining('منحنى الترخيم المرن'), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('shows validation guidance when a load is outside the beam', (
    WidgetTester tester,
  ) async {
    await _pumpBeamSolver(tester);
    await tester.enterText(
      find.byKey(const ValueKey('beam-point-position-0')),
      '8',
    );
    await tester.pumpAndSettle();

    expect(find.textContaining('تعذر حل النظام'), findsOneWidget);
  });

  testWidgets('beam extrema populate the ACI design workflow', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(1200, 1000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await _pumpBeamSolver(tester);
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('beam-design-in-aci')));
    await tester.pumpAndSettle();

    expect(
      find.text('مصمم الخرسانة المسلحة (RC Design — ACI 318M)'),
      findsWidgets,
    );
    final positiveMoment = double.parse(
      tester
          .widget<TextField>(find.byKey(const ValueKey('aci-mu-positive')))
          .controller!
          .text,
    );
    final shear = double.parse(
      tester
          .widget<TextField>(find.byKey(const ValueKey('aci-vu')))
          .controller!
          .text,
    );
    expect(positiveMoment, greaterThan(0));
    expect(shear, greaterThan(0));
    expect(find.byKey(const ValueKey('rc-beam-cross-section')), findsOneWidget);
  });

  testWidgets('continuous beam sample returns intermediate support reaction', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(1000, 1000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await _pumpBeamSolver(tester);
    await tester.ensureVisible(find.text('مثال عتبة مستمرة'));
    await tester.tap(find.text('مثال عتبة مستمرة'));
    await tester.pumpAndSettle();

    expect(find.textContaining('A: R=15.00 kN'), findsOneWidget);
    expect(find.textContaining('B: R=50.00 kN'), findsOneWidget);
    expect(find.textContaining('C: R=15.00 kN'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('stiffness beam solver remains usable at 320px width', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(320, 740);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await _pumpBeamSolver(tester);
    await tester.pumpAndSettle();
    expect(find.text('محلل العتبات التفاعلي'), findsOneWidget);
    await tester.ensureVisible(find.text('مثال كابولي'));
    await tester.tap(find.text('مثال كابولي'));
    await tester.pumpAndSettle();
    expect(find.textContaining('A: R=12.00 kN'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('navigation opens all engineering laboratories and about', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(1200, 1000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(const CivilLabApp());

    await tester.tap(find.text('خواص المقاطع').first);
    await tester.pumpAndSettle();
    expect(find.text('الرسم الهندسي ومركز الثقل'), findsOneWidget);
    expect(find.text('عزم Ix'), findsOneWidget);

    await tester.tap(find.textContaining('مختبر الرسم الهندسي الشامل').last);
    await tester.pumpAndSettle();
    expect(find.text('مختبر الرسم الهندسي الشامل'), findsWidgets);
    await tester.ensureVisible(find.text('AutoCAD 2D · DXF').last);
    await tester.tap(find.text('AutoCAD 2D · DXF').last);
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('cad-canvas')), findsOneWidget);
    expect(find.byKey(const ValueKey('cad-osnap')), findsOneWidget);

    await tester.tap(find.text('محول الوحدات').last);
    await tester.pumpAndSettle();
    expect(find.text('1 kN = 224.809 lb'), findsWidgets);

    await tester.ensureVisible(find.text('عن المختبر'));
    await tester.tap(find.text('عن المختبر').last);
    await tester.pumpAndSettle();
    expect(find.text('علي محمد ثامر'), findsOneWidget);
    expect(find.text('Ali Mohammed Thamer'), findsOneWidget);
  });

  testWidgets('breadcrumbs and step-back restore the previous lab tab', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(1200, 1000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(const CivilLabApp());
    await tester.pumpAndSettle();
    final materialsLab = find.textContaining('مختبر مواد البناء العملي').first;
    await tester.ensureVisible(materialsLab);
    await tester.tap(materialsLab);
    await tester.pumpAndSettle();

    expect(find.text('الرئيسية'), findsOneWidget);
    expect(find.text('فحوصات الصبة بالموقع'), findsWidgets);
    await tester.tap(find.text('الخرسانة المتصلدة').first);
    await tester.pumpAndSettle();
    expect(find.text('الخرسانة المتصلدة').last, findsOneWidget);
    expect(
      find.text('مختبر مواد البناء العملي (Construction Materials Lab)'),
      findsOneWidget,
    );

    await tester.tap(find.byKey(const ValueKey('step-back')));
    await tester.pumpAndSettle();
    expect(find.text('فحوصات الصبة بالموقع').last, findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('step-back')));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('engineering-dashboard')), findsOneWidget);
    expect(
      tester
          .widget<IconButton>(find.byKey(const ValueKey('step-back')))
          .onPressed,
      isNull,
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('back restores a selected tab after visiting another tool', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(1200, 1000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(const CivilLabApp());
    await tester.pumpAndSettle();
    final materialsLab = find.textContaining('مختبر مواد البناء العملي').first;
    await tester.ensureVisible(materialsLab);
    await tester.tap(materialsLab);
    await tester.pumpAndSettle();
    await tester.tap(find.text('الخرسانة المتصلدة').first);
    await tester.pumpAndSettle();

    await tester.tap(find.text('محول الوحدات').last);
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('step-back')));
    await tester.pumpAndSettle();

    expect(
      find.text('مختبر مواد البناء العملي (Construction Materials Lab)'),
      findsOneWidget,
    );
    expect(find.text('الخرسانة المتصلدة').last, findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('system back follows the in-app navigation history', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(1200, 1000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(const CivilLabApp());
    await tester.pumpAndSettle();
    await tester.tap(find.text('خواص المقاطع').first);
    await tester.pumpAndSettle();
    expect(
      (tester.widget<IconButton>(find.byKey(const ValueKey('step-back'))).icon
              as Icon)
          .icon,
      Icons.arrow_forward_rounded,
    );
    await tester.tap(find.byKey(const ValueKey('language-toggle')));
    await tester.pumpAndSettle();
    expect(find.text('Home'), findsOneWidget);
    expect(find.text('Section Properties'), findsWidgets);
    expect(
      (tester.widget<IconButton>(find.byKey(const ValueKey('step-back'))).icon
              as Icon)
          .icon,
      Icons.arrow_back_rounded,
    );

    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();

    expect(find.byKey(const ValueKey('engineering-dashboard')), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('3D viewer back restores the previous ACI design tab', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(1200, 1000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(const CivilLabApp());
    await tester.pumpAndSettle();
    await tester.tap(find.textContaining('مصمم الخرسانة المسلحة').first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('الأعمدة القصيرة').first);
    await tester.pumpAndSettle();
    expect(find.text('مدخلات العمود القصير المقيد'), findsOneWidget);

    await tester.tap(find.text('عرض التسليح ثلاثي الأبعاد'));
    await tester.pumpAndSettle();
    expect(find.text('مختبر الخرسانة 3D'), findsWidgets);

    await tester.tap(find.byKey(const ValueKey('step-back')));
    await tester.pumpAndSettle();
    expect(find.text('مدخلات العمود القصير المقيد'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets(
    'engineering drawing lab tabs work on a narrow light-theme screen',
    (WidgetTester tester) async {
      SharedPreferences.setMockInitialValues({
        'beam_iq_official_light_mode': true,
      });
      tester.view.physicalSize = const Size(320, 800);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(const CivilLabApp());
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('open-mobile-labs')));
      await tester.pumpAndSettle();
      await tester.enterText(
        find.byKey(const ValueKey('mobile-lab-search')),
        'مختبر الرسم الهندسي الشامل',
      );

      await tester.pumpAndSettle();
      await tester.tap(find.textContaining('مختبر الرسم الهندسي الشامل').last);
      await tester.pumpAndSettle();
      expect(find.text('مختبر الرسم الهندسي الشامل'), findsWidgets);
      expect(find.byKey(const ValueKey('drawing-lab-tabs')), findsOneWidget);
      expect(find.byKey(const ValueKey('studio-0-0')), findsOneWidget);
      expect(tester.takeException(), isNull);

      final constructionTab = find.text('العمليات الهندسية').last;
      await tester.ensureVisible(constructionTab);
      await tester.tap(constructionTab);
      await tester.pumpAndSettle();
      final stepSlider = tester.widget<Slider>(
        find.byKey(const ValueKey('construction-step-slider')),
      );
      stepSlider.onChanged!(5);
      await tester.pumpAndSettle();
      expect(find.textContaining('الخطوة 5:'), findsOneWidget);
      expect(tester.takeException(), isNull);

      final tabCases = [
        ('العمليات الهندسية', 'construction-canvas'),
        ('القطاعات والتهشير', 'section-canvas'),
        ('تحدي المسقط المفقود', 'missing-view-canvas'),
        ('الخطوط والرموز', 'title-block-canvas'),
      ];
      for (final (tab, canvasKey) in tabCases) {
        final tabFinder = find.text(tab).last;
        await tester.ensureVisible(tabFinder);
        await tester.tap(tabFinder);
        await tester.pumpAndSettle();
        expect(find.byKey(ValueKey(canvasKey)), findsOneWidget);
        expect(tester.takeException(), isNull);
      }

      final sectionTab = find.text('القطاعات والتهشير').last;
      await tester.ensureVisible(sectionTab);
      await tester.tap(sectionTab);
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('cutting-plane-toggle')));
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('section-canvas')), findsOneWidget);
      expect(tester.takeException(), isNull);
      final trainerTab = find.text('تحدي المسقط المفقود').last;
      await tester.ensureVisible(trainerTab);
      await tester.tap(trainerTab);
      await tester.pumpAndSettle();
      final revealButton = find.byKey(const ValueKey('reveal-missing-view'));
      await tester.ensureVisible(revealButton);
      await tester.tap(revealButton);
      await tester.pumpAndSettle();
      expect(
        find.byKey(const ValueKey('missing-view-explanation')),
        findsOneWidget,
      );
      for (var index = 0; index < 2; index++) {
        final nextStep = find.text('الخطوة التالية');
        await tester.ensureVisible(nextStep);
        await tester.tap(nextStep);
        await tester.pumpAndSettle();
      }
      expect(find.byKey(const ValueKey('studio-0-3')), findsOneWidget);
      expect(tester.takeException(), isNull);
      expect(
        tester.widget<MaterialApp>(find.byType(MaterialApp)).theme!.brightness,
        Brightness.light,
      );
      await tester.tap(find.byKey(const ValueKey('theme-toggle')));
      await tester.pumpAndSettle();
      for (final (tab, canvasKey) in [
        ('العمليات الهندسية', 'construction-canvas'),
        ('القطاعات والتهشير', 'section-canvas'),
        ('الخطوط والرموز', 'civil-symbols-canvas'),
      ]) {
        final tabFinder = find.text(tab).last;
        await tester.ensureVisible(tabFinder);
        await tester.tap(tabFinder);
        await tester.pumpAndSettle();
        expect(find.byKey(ValueKey(canvasKey)), findsOneWidget);
        expect(tester.takeException(), isNull);
      }
    },
  );

  testWidgets('surveying geomatics lab tabs render and switch on stage two', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(1200, 1000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(const CivilLabApp());
    await tester.pumpAndSettle();
    await tester.tap(find.text('الكل'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('المرحلة الثانية').last);
    await tester.pumpAndSettle();

    final surveying = find.textContaining('مختبر المساحة الهندسية').last;
    await tester.ensureVisible(surveying);
    await tester.tap(surveying);
    await tester.pumpAndSettle();

    expect(find.byKey(const ValueKey('survey-level-profile')), findsOneWidget);
    expect(
      find.byKey(const ValueKey('leveling-arithmetic-check')),
      findsOneWidget,
    );
    await tester.tap(find.text('الحفر والردم').last);
    await tester.pumpAndSettle();
    expect(find.text('طريقة الشبكية · خلية مربعة/مستطيلة'), findsOneWidget);
    expect(find.text('سمبسون المنشوري'), findsOneWidget);
    await tester.tap(find.text('المضلعات والإحداثيات').last);
    await tester.pumpAndSettle();
    expect(
      find.byKey(const ValueKey('survey-traverse-polygon')),
      findsOneWidget,
    );
    expect(find.textContaining('المساحة المصححة'), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('language-toggle')));
    await tester.pumpAndSettle();
    expect(find.text('Surveying & Geomatics Lab'), findsWidgets);
    expect(tester.takeException(), isNull);
  });

  testWidgets('surveying geomatics lab is usable on a mobile viewport', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(320, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(const CivilLabApp());
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('mobile-stage-filter')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('المرحلة الثانية').last);
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('open-mobile-labs')));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byKey(const ValueKey('mobile-lab-search')),
      'Surveying & Geomatics',
    );
    await tester.pumpAndSettle();
    await tester.tap(find.textContaining('Surveying & Geomatics Lab').last);
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('survey-level-profile')), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('2D CAD remains available when filtering stage one', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(const CivilLabApp());
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('mobile-stage-filter')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('المرحلة الأولى').last);
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('open-mobile-labs')));
    await tester.pumpAndSettle();
    expect(
      find.textContaining('مختبر مواد البناء العملي').last,
      findsOneWidget,
    );
    await tester.tap(find.textContaining('مختبر مواد البناء العملي').last);
    await tester.pumpAndSettle();
    expect(find.text('مختبر مواد البناء العملي'), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('open-mobile-labs')));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byKey(const ValueKey('mobile-lab-search')),
      'AutoCAD',
    );
    await tester.pumpAndSettle();
    expect(find.textContaining('AutoCAD'), findsWidgets);
    expect(tester.takeException(), isNull);
  });

  testWidgets('all tools remain usable on a narrow mobile viewport', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(const CivilLabApp());
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('engineering-dashboard')), findsOneWidget);

    for (final section in [
      'مختبر الرسم الهندسي الشامل',
      'خواص المقاطع',
      'مختبر الخرسانة 3D',
      'محول الوحدات',
      'عن المختبر',
    ]) {
      await tester.tap(find.byKey(const ValueKey('open-mobile-labs')));
      await tester.pumpAndSettle();
      await tester.enterText(
        find.byKey(const ValueKey('mobile-lab-search')),
        section,
      );
      await tester.pumpAndSettle();
      final item = find.textContaining(section).last;
      await tester.ensureVisible(item);
      await tester.tap(item);
      await tester.pumpAndSettle();
    }

    expect(find.text('علي محمد ثامر'), findsOneWidget);
  });

  testWidgets('section dimensions convert when switching measurement units', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(1200, 1000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(const CivilLabApp());
    await tester.tap(find.text('خواص المقاطع').first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('cm'));
    await tester.pumpAndSettle();

    expect(find.text('600'), findsOneWidget);
    expect(find.text('10'), findsOneWidget);
    expect(find.text('15'), findsOneWidget);
  });

  testWidgets(
    'statics lab is available in stage one and solves truss presets',
    (WidgetTester tester) async {
      tester.view.physicalSize = const Size(1200, 1000);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(const CivilLabApp());
      await tester.tap(find.text('الكل'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('المرحلة الأولى').last);
      await tester.pumpAndSettle();
      final labNavigation = find
          .text('مختبر الميكانيك الهندسي \u200E(Statics)\u200E')
          .last;
      await tester.ensureVisible(labNavigation);
      await tester.tap(labNavigation);
      await tester.pumpAndSettle();

      expect(find.text('مركز الثقل وعزم القصور الذاتي'), findsOneWidget);
      expect(find.text('محلل الجملونات المستوية'), findsOneWidget);
      expect(find.text('ردود الأفعال'), findsOneWidget);

      await tester.tap(find.text('مقطع مركب مخصص'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('إضافة مستطيل'));
      await tester.pumpAndSettle();
      expect(find.text('الإحداثي x0 (mm)'), findsNWidgets(2));
      expect(find.text('R2'), findsWidgets);

      await tester.ensureVisible(find.text('Pratt'));
      await tester.tap(find.text('Pratt'));
      await tester.pumpAndSettle();
      expect(find.text('M13'), findsOneWidget);
      expect(find.text('تعذر حل الجملون؛ تحقق من استقراره.'), findsNothing);

      await tester.ensureVisible(find.text('Warren'));
      await tester.tap(find.text('Warren'));
      await tester.pumpAndSettle();
      expect(find.text('M15'), findsOneWidget);
    },
  );

  testWidgets(
    'stage two labs expose interactive Mohr, leveling, and pipe-flow tools',
    (WidgetTester tester) async {
      tester.view.physicalSize = const Size(1200, 1000);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(const CivilLabApp());
      await tester.tap(find.text('الكل'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('المرحلة الثانية').last);
      await tester.pumpAndSettle();

      await tester.ensureVisible(
        find.text('مختبر مقاومة المواد ودائرة مور').last,
      );
      await tester.tap(find.text('مختبر مقاومة المواد ودائرة مور').last);
      await tester.pumpAndSettle();
      expect(
        find.text('زاوية المستوى الرئيسي θp = ½ atan2(2τxy, σx−σy)'),
        findsOneWidget,
      );
      expect(
        tester
            .widget<Directionality>(
              find
                  .ancestor(
                    of: find.text('θp'),
                    matching: find.byType(Directionality),
                  )
                  .first,
            )
            .textDirection,
        TextDirection.ltr,
      );
      expect(find.textContaining('σ₁'), findsNWidgets(2));
      expect(find.byKey(const ValueKey('mohr-angle-slider')), findsOneWidget);
      final initialAngle = tester
          .widget<Slider>(find.byKey(const ValueKey('mohr-angle-slider')))
          .value;
      await tester.ensureVisible(
        find.byKey(const ValueKey('mohr-angle-slider')),
      );
      await tester.drag(
        find.byKey(const ValueKey('mohr-angle-slider')),
        const Offset(80, 0),
      );
      await tester.pumpAndSettle();
      expect(
        tester
            .widget<Slider>(find.byKey(const ValueKey('mohr-angle-slider')))
            .value,
        isNot(initialAngle),
      );

      final surveying = find.textContaining('مختبر المساحة الهندسية').last;
      await tester.ensureVisible(surveying);
      await tester.tap(surveying);
      await tester.pumpAndSettle();
      await tester.tap(find.text('التسوية والتربة').last);
      await tester.pumpAndSettle();
      expect(find.text('جدول التسوية الهندسية الآلي'), findsOneWidget);
      expect(find.text('متوازن ✓'), findsOneWidget);
      expect(find.text('36.950'), findsNWidgets(3));
      expect(find.text('34.800'), findsOneWidget);
      await tester.tap(find.text('إضافة نقطة رصد'));
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('BS-3')), findsOneWidget);
      expect(find.text('متوازن ✓'), findsOneWidget);

      await tester.ensureVisible(find.text('مختبر الموائع والهيدروليك').last);
      await tester.tap(find.text('مختبر الموائع والهيدروليك').last);
      await tester.pumpAndSettle();
      expect(find.text('حاسبة الجريان وخسائر الأنابيب'), findsOneWidget);
      expect(find.textContaining('Darcy–Weisbach'), findsOneWidget);
      expect(find.text('Laminar · جريان صفحي'), findsNothing);
      expect(find.textContaining('Turbulent · جريان مضطرب'), findsOneWidget);
      await tester.tap(find.text('إدخال السرعة V'));
      await tester.pumpAndSettle();
      expect(find.text('السرعة V'), findsWidgets);
      expect(find.text('التصريف Q'), findsOneWidget);
    },
  );

  testWidgets('stage three and four filters open their assigned design tools', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(1200, 1000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(const CivilLabApp());
    await tester.tap(find.text('الكل'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('المرحلة الثالثة').last);
    await tester.pumpAndSettle();

    final concreteDesign = find
        .text('مصمم الخرسانة المسلحة (RC Design — ACI 318M)')
        .last;
    await tester.ensureVisible(concreteDesign);
    await tester.tap(concreteDesign);
    await tester.pumpAndSettle();
    expect(find.text('العزم الموجب Mu+'), findsOneWidget);
    expect(find.textContaining('As,provided'), findsOneWidget);
    expect(find.textContaining('εt ≥ 0.005'), findsOneWidget);
    expect(find.byKey(const ValueKey('rc-beam-cross-section')), findsOneWidget);

    await tester.tap(find.text('الأعمدة القصيرة').last);
    await tester.pumpAndSettle();
    expect(find.textContaining('φPn,max'), findsWidgets);
    expect(find.textContaining('القضبان الطولية'), findsOneWidget);
    await tester.tap(find.text('البلاطات باتجاه واحد').last);
    await tester.pumpAndSettle();
    expect(find.textContaining('ACI Table 7.3.1.1'), findsOneWidget);
    expect(find.textContaining('wu = 1.2wD + 1.6wL'), findsOneWidget);

    final soilLab = find.text('مصنف التربة ومنحنى الرص').last;
    await tester.ensureVisible(soilLab);
    await tester.tap(soilLab);
    await tester.pumpAndSettle();
    expect(find.text('مصنف التربة USCS'), findsOneWidget);
    expect(find.textContaining('SC —'), findsOneWidget);
    expect(find.text('مؤشر اللدونة PI = LL − PL'), findsOneWidget);
    expect(find.textContaining('منحنى الرص بروكتر'), findsOneWidget);
    expect(find.textContaining('الكثافة الجافة العظمى MDD'), findsOneWidget);
    final addTestPoint = find.text('إضافة نقطة فحص');
    await tester.ensureVisible(addTestPoint);
    await tester.tap(addTestPoint);
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('w-5')), findsOneWidget);

    await tester.tap(find.text('المرحلة الثالثة').first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('المرحلة الرابعة').last);
    await tester.pumpAndSettle();
    await tester.tap(find.text('المرحلة الرابعة').last);
    await tester.pumpAndSettle();
    expect(
      find.text('مصمم الخرسانة المسلحة (RC Design — ACI 318M)'),
      findsWidgets,
    );
    final foundations = find.text('هندسة الأسس وقابلية التحمل').last;
    await tester.ensureVisible(foundations);
    await tester.tap(foundations);
    await tester.pumpAndSettle();
    expect(find.text('الأساس المنفصل · Terzaghi'), findsOneWidget);
    expect(find.textContaining('فحص تحمل التربة: آمن'), findsOneWidget);
    expect(find.textContaining('فحص القص الثاقب: آمن'), findsOneWidget);

    final steel = find.text('مختبر المنشآت الفولاذية AISC').last;
    await tester.ensureVisible(steel);
    await tester.tap(steel);
    await tester.pumpAndSettle();
    expect(find.text('نسبة النحافة KL/r'), findsOneWidget);
    expect(find.textContaining('مقاومة الانضغاط φcPn'), findsOneWidget);
  });

  testWidgets('structural lab updates the 3D concrete element and metrics', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(1200, 1000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(const CivilLabApp());
    await tester.tap(find.text('مختبر الخرسانة 3D'));
    await tester.pumpAndSettle();
    expect(find.text('عارض الخرسانة والتسليح ثلاثي الأبعاد'), findsOneWidget);
    expect(find.text('0.480'), findsOneWidget);

    await tester.tap(find.text('قاعدة'));
    await tester.pumpAndSettle();
    expect(find.text('2.000'), findsOneWidget);
    expect(find.text('عدد الأسياخ الطولية'), findsOneWidget);
  });

  testWidgets('IQS reports include brick, concrete, and cement tabs', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(1200, 1000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(const CivilLabApp());
    await tester.tap(find.text('الكل'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('المرحلة الثانية').last);
    await tester.pumpAndSettle();
    final reports = find.text('مختبر الفحوصات والمواصفة العراقية').last;
    await tester.ensureVisible(reports);
    await tester.tap(reports);
    await tester.pumpAndSettle();

    expect(find.text('فحص مكعبات الخرسانة · م.ق.ع 5'), findsOneWidget);
    await tester.tap(find.text('فحص الطابوق'));
    await tester.pumpAndSettle();
    expect(find.text('فحص أبعاد الطابوق الطيني'), findsOneWidget);
    expect(find.textContaining('التصنيف: صنف ج'), findsOneWidget);
    expect(find.text('24.00 cm'), findsOneWidget);
    await tester.enterText(
      find.byKey(const ValueKey('brick-sum-length')),
      '600',
    );
    await tester.pumpAndSettle();
    expect(find.text('الأبعاد خارج حدود التفاوت المسموح بها.'), findsOneWidget);

    await tester.tap(find.text('مختبر الخرسانة'));
    await tester.pumpAndSettle();
    expect(find.text('معدل مقاومة 7 أيام'), findsOneWidget);
    expect(find.text('معدل مقاومة 28 يوماً'), findsOneWidget);
    expect(find.textContaining('وزنياً (سمنت:رمل:حصى)'), findsOneWidget);
    expect(find.textContaining('حجمياً (سمنت:رمل:حصى)'), findsOneWidget);

    await tester.tap(find.text('فحص الإسمنت'));
    await tester.pumpAndSettle();
    expect(find.text('فاحص الإسمنت البورتلاندي · م.ق.ع 5'), findsOneWidget);
    expect(find.textContaining('مطابق للحدود التعليمية'), findsOneWidget);
  });

  testWidgets(
    'mobile navigation shows full laboratory names without ellipses',
    (WidgetTester tester) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(const CivilLabApp());
      expect(
        find.byKey(const ValueKey('mobile-bottom-navigation')),
        findsOneWidget,
      );
      expect(find.byKey(const ValueKey('open-mobile-labs')), findsOneWidget);
      expect(find.byKey(const ValueKey('mobile-stage-filter')), findsOneWidget);
      await tester.tap(find.byKey(const ValueKey('open-mobile-labs')));
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('mobile-lab-search')), findsOneWidget);
      final fullName = find.text('مختبر الفحوصات والمواصفة العراقية');
      await tester.enterText(
        find.byKey(const ValueKey('mobile-lab-search')),
        'مختبر الفحوصات',
      );
      await tester.pumpAndSettle();
      expect(fullName, findsOneWidget);
      expect(tester.widget<Text>(fullName).softWrap, isTrue);
      await tester.tap(fullName);
      await tester.pumpAndSettle();
      expect(find.text('فحص مكعبات الخرسانة · م.ق.ع 5'), findsOneWidget);

      await tester.tap(
        find.byKey(const ValueKey('mobile-destination-toolkit')),
      );
      await tester.pumpAndSettle();
      expect(find.text('جدول تفريد حديد التسليح'), findsOneWidget);
      await tester.tap(find.byKey(const ValueKey('mobile-destination-units')));
      await tester.pumpAndSettle();
      expect(find.text('1 kN = 224.809 lb'), findsWidgets);
    },
  );

  testWidgets('compact mobile layout has no overflow at 320 pixels', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(320, 740);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(const CivilLabApp());
    await tester.pumpAndSettle();
    final initialLayoutError = tester.takeException();
    expect(initialLayoutError, isNull, reason: '$initialLayoutError');
    await tester.tap(find.byKey(const ValueKey('open-mobile-labs')));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byKey(const ValueKey('mobile-lab-search')),
      'مختبر الإدارة الهندسية CPM',
    );
    await tester.pumpAndSettle();
    expect(find.text('مختبر الإدارة الهندسية CPM').last, findsOneWidget);
    await tester.tap(find.text('مختبر الإدارة الهندسية CPM').last);
    await tester.pumpAndSettle();
    expect(find.text('شبكة الأنشطة'), findsOneWidget);
    expect(tester.takeException(), isNull);
    await tester.tap(
      find.byKey(const ValueKey('mobile-destination-curriculum')),
    );
    await tester.pumpAndSettle();
    expect(find.text('خارطة مناهج الهندسة المدنية في العراق'), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('mobile-destination-exams')));
    await tester.pumpAndSettle();
    expect(find.text('بنك الاختبارات الجامعية الحقيقية'), findsOneWidget);
  });

  testWidgets(
    'site engineer toolkit estimates BBS and materials and resets checklists',
    (WidgetTester tester) async {
      tester.view.physicalSize = const Size(1200, 1000);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(const CivilLabApp());
      final toolkit = find.text(
        'حقيبة مهندس الموقع \u200E(Site Engineer Toolkit)\u200E',
      );
      await tester.ensureVisible(toolkit);
      await tester.tap(toolkit);
      await tester.pumpAndSettle();

      expect(find.text('جدول تفريد حديد التسليح'), findsOneWidget);
      expect(find.text('149.77 kg'), findsOneWidget);
      expect(find.text('10.00 سيخ'), findsOneWidget);
      final pageScroll = tester.widget<SingleChildScrollView>(
        find.byKey(const ValueKey('lab-page-scroll')),
      );
      expect(pageScroll.padding, const EdgeInsets.fromLTRB(20, 28, 20, 80));
      await tester.tap(find.byKey(const ValueKey('bbs-hook-factor')));
      await tester.pumpAndSettle();
      expect(find.text('قياسية (12d)'), findsNWidgets(2));
      expect(find.text('عكفة (16d)'), findsOneWidget);
      await tester.tap(find.text('قياسية (12d)').last);
      await tester.pumpAndSettle();

      await tester.tap(find.text('مواد الخرسانة'));
      await tester.pumpAndSettle();
      expect(find.text('66.53 كيس'), findsOneWidget);
      expect(find.text('4.62 m³'), findsOneWidget);

      await tester.tap(find.text('الطابوق والبلوك'));
      await tester.pumpAndSettle();
      expect(find.textContaining('عدد الوحدات مع هدر 5%'), findsOneWidget);
      expect(find.textContaining('السمنت للمونة'), findsOneWidget);

      await tester.tap(find.text('قوائم التدقيق'));
      await tester.pumpAndSettle();
      expect(find.text('0%'), findsOneWidget);
      final firstCheck = find.byKey(const ValueKey('check-foundations-0'));
      await tester.ensureVisible(firstCheck);
      await tester.tap(firstCheck);
      await tester.pumpAndSettle();
      expect(find.text('17%'), findsOneWidget);
      await tester.tap(find.byKey(const ValueKey('checklist-reset')));
      await tester.pumpAndSettle();
      expect(find.text('0%'), findsOneWidget);
    },
  );
}

Future<void> _pumpBeamSolver(WidgetTester tester) async {
  await tester.pumpWidget(const CivilLabApp());
  await tester.pumpAndSettle();
  final start = find.text('ابدأ التحليل الإنشائي');
  if (start.evaluate().isNotEmpty) {
    await tester.ensureVisible(start);
    await tester.tap(start);
    await tester.pumpAndSettle();
  }
}
