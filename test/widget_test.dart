import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:civil_lab/main.dart';

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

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
    expect(find.text('Interactive Beam Solver'), findsOneWidget);
    expect(find.text('Load sample'), findsOneWidget);
    expect(find.text('Problem inputs'), findsOneWidget);
    expect(find.text('Load type'), findsOneWidget);
    expect(find.text('Beam diagram'), findsOneWidget);
    expect(find.text('Solution steps'), findsOneWidget);
    expect(find.text('مخطط العتبة'), findsNothing);
    expect(find.text('تحميل مثال جامعي'), findsNothing);
    await tester.ensureVisible(find.text('Distributed'));
    await tester.tap(find.text('Distributed'));
    await tester.pumpAndSettle();
    expect(find.text('Uniformly distributed load'), findsOneWidget);
    expect(
      find.text(
        'The uniform load acts over the full span, with a resultant of wL at midspan.',
      ),
      findsOneWidget,
    );
    expect(tester.takeException(), isNull);
    final preferences = await SharedPreferences.getInstance();
    expect(preferences.getString('beam_iq_language'), 'en');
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
    await tester.enterText(
      find.byKey(const ValueKey('mobile-lab-search')),
      '2D CAD',
    );
    await tester.pumpAndSettle();
    await tester.tap(find.textContaining('2D CAD').last);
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

  testWidgets('renders the Arabic beam solver and calculates reactions', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const CivilLabApp());
    await tester.pumpAndSettle();

    expect(find.text('بِيم'), findsWidgets);
    expect(find.text('BEAM'), findsWidgets);
    expect(find.text('مخطط العتبة'), findsOneWidget);
    expect(find.text('14.40 kN'), findsOneWidget);
    expect(find.text('9.60 kN'), findsOneWidget);

    await tester.enterText(find.byKey(const ValueKey('point-load')), '30');
    await tester.pumpAndSettle();

    expect(find.text('18.00 kN'), findsOneWidget);
    expect(find.text('12.00 kN'), findsOneWidget);
    expect(find.text('مخططات القوى الحية'), findsOneWidget);
    expect(find.textContaining('Shear Force Diagram'), findsOneWidget);
    expect(find.textContaining('Bending Moment Diagram'), findsOneWidget);
    expect(find.textContaining('M_max'), findsOneWidget);
    expect(find.textContaining('Deflection'), findsOneWidget);
  });

  testWidgets('shows validation guidance when the load is outside the beam', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const CivilLabApp());
    await tester.enterText(find.byKey(const ValueKey('load-position')), '8');
    await tester.pumpAndSettle();

    expect(
      find.text(
        'تحقق من القيم: يجب أن يكون طول العتبة موجباً، والأحمال غير سالبة، وموقع الحمل المركز ضمن البحر.',
      ),
      findsOneWidget,
    );
    expect(find.text('— kN'), findsNWidgets(2));
  });

  testWidgets('distributed load calculates equal support reactions', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(1000, 1000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(const CivilLabApp());
    await tester.tap(find.text('موزع'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const ValueKey('distributed-load')), '4');
    await tester.pumpAndSettle();

    expect(find.text('12.00 kN'), findsNWidgets(2));
    expect(find.textContaining('wL ÷ 2'), findsOneWidget);
  });

  testWidgets('navigation opens all engineering laboratories and about', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(1200, 1000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(const CivilLabApp());

    await tester.tap(find.text('خواص المقاطع').last);
    await tester.pumpAndSettle();
    expect(find.text('الرسم الهندسي ومركز الثقل'), findsOneWidget);
    expect(find.text('عزم Ix'), findsOneWidget);

    await tester.tap(find.text('استوديو الرسم').last);
    await tester.pumpAndSettle();
    expect(find.text('مختبر الرسم الهندسي الشامل'), findsOneWidget);
    expect(find.text('مرجع أوامر AutoCAD'), findsOneWidget);
    expect(find.text('LINE'), findsOneWidget);

    await tester.tap(find.text('محول الوحدات').last);
    await tester.pumpAndSettle();
    expect(find.text('1 kN = 224.809 lb'), findsWidgets);

    await tester.ensureVisible(find.text('عن المختبر'));
    await tester.tap(find.text('عن المختبر').last);
    await tester.pumpAndSettle();
    expect(find.text('علي محمد ثامر'), findsOneWidget);
    expect(find.text('Ali Mohammed Thamer'), findsOneWidget);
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
        'استوديو الرسم',
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text('استوديو الرسم').last);
      await tester.pumpAndSettle();
      expect(find.text('مختبر الرسم الهندسي الشامل'), findsOneWidget);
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
    await tester.enterText(
      find.byKey(const ValueKey('mobile-lab-search')),
      '2D CAD',
    );
    await tester.pumpAndSettle();
    expect(find.textContaining('2D CAD'), findsWidgets);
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
    expect(find.text('مخطط العتبة'), findsOneWidget);

    for (final section in [
      'استوديو الرسم',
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
      final item = find.text(section).last;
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
    await tester.tap(find.text('خواص المقاطع').last);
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

      await tester.ensureVisible(find.text('مختبر المساحة والتربة').last);
      await tester.tap(find.text('مختبر المساحة والتربة').last);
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
        .text('مصمم المقاطع الخرسانية المسلحة ACI 318')
        .last;
    await tester.ensureVisible(concreteDesign);
    await tester.tap(concreteDesign);
    await tester.pumpAndSettle();
    expect(find.text('العزم المسلط Mu'), findsOneWidget);
    expect(find.textContaining('As,prov'), findsOneWidget);
    expect(find.text('ρmin'), findsOneWidget);
    expect(find.text('ρmax'), findsOneWidget);

    final soilLab = find.text('مصنف التربة ومنحنى الرص').last;
    await tester.ensureVisible(soilLab);
    await tester.tap(soilLab);
    await tester.pumpAndSettle();
    expect(find.text('مصنف التربة USCS'), findsOneWidget);
    expect(find.textContaining('SC —'), findsOneWidget);
    expect(find.text('مؤشر اللدونة PI = LL − PL'), findsOneWidget);
    expect(find.textContaining('منحنى الرص بروكتر'), findsOneWidget);
    expect(find.textContaining('الكثافة الجافة العظمى MDD'), findsOneWidget);
    await tester.tap(find.text('إضافة نقطة فحص'));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('w-5')), findsOneWidget);

    await tester.tap(find.text('المرحلة الثالثة').first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('المرحلة الرابعة').last);
    await tester.pumpAndSettle();
    await tester.tap(find.text('المرحلة الرابعة').last);
    await tester.pumpAndSettle();
    expect(find.text('مصمم المقاطع الخرسانية المسلحة ACI 318'), findsNothing);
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
