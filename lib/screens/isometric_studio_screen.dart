import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../beam_language.dart';
import '../lab_theme.dart';
import '../models/mesh_model.dart';
import '../painters/mesh_projection_painter.dart';
import '../utils/navigation_history_controller.dart';
import '../widgets/interactive_3d_viewer.dart';
import 'cad_helper_screen.dart';

String _drawingText(BuildContext context, String arabic, String english) =>
    context.beamText(arabic, english);

class IsometricStudioScreen extends StatefulWidget {
  const IsometricStudioScreen({
    super.key,
    this.initialTabIndex = 0,
    this.onNavigation,
  });

  final int initialTabIndex;
  final NavigationStepCallback? onNavigation;

  @override
  State<IsometricStudioScreen> createState() => _IsometricStudioScreenState();
}

class _IsometricStudioScreenState extends State<IsometricStudioScreen> {
  int _shape = 0;
  int _resetToken = 0;
  int _tabIndex = 0;
  int _construction = 0;
  int _constructionStep = 1;
  int _polygonSides = 6;
  bool _polygonOutside = false;
  int _sectionShape = 0;
  bool _cuttingPlane = false;
  int? _trainerAnswer;
  bool _trainerRevealed = false;
  int _trainerStep = 0;
  double _yaw = -.65;
  double _pitch = -.42;

  @override
  void initState() {
    super.initState();
    _tabIndex = widget.initialTabIndex.clamp(0, 4).toInt();
  }

  static const _shapeNames = [
    ('كتلة مصمتة', 'Solid block'),
    ('سطح مائل', 'Sloped surface'),
    ('كتلة مشطوفة', 'Chamfered block'),
    ('صندوق مجوف', 'Hollow box'),
  ];
  static const _constructionNames = [
    ('قوس مماس لدائرتين', 'Arc tangent to two circles'),
    ('قطع ناقص بأربعة مراكز', 'Four-center ellipse'),
    ('مضلع منتظم', 'Regular polygon'),
    ('تنصيف وتقسيم', 'Bisect and divide'),
  ];
  static const _constructionSteps = [5, 5, 4, 5];

  String _text(BuildContext context, (String, String) pair) =>
      _drawingText(context, pair.$1, pair.$2);

  @override
  Widget build(BuildContext context) {
    final mesh = makeStudioMesh(_shape);
    final tabs = [
      _text(context, ('المساقط والأيزومتريك', 'Views & isometric')),
      _text(context, ('العمليات الهندسية', 'Geometric constructions')),
      _text(context, ('القطاعات والتهشير', 'Sections & hatching')),
      _text(context, ('تحدي المسقط المفقود', 'Missing-view challenge')),
      _text(context, ('الخطوط والرموز', 'Lines & civil symbols')),
    ];
    return DefaultTabController(
      length: tabs.length,
      initialIndex: _tabIndex,
      child: Builder(
        builder: (context) => LabPage(
          eyebrow: _drawingText(
            context,
            'مختبر الرسم والإسقاط',
            'Engineering drawing and projection',
          ),
          title: _drawingText(
            context,
            'مختبر الرسم الهندسي الشامل',
            'Comprehensive Engineering Drawing Lab',
          ),
          description: _drawingText(
            context,
            'استكشف الإسقاط المتعامد والمنظور والإنشاءات الهندسية والقطاعات والرموز المدنية من خلال تمارين ورسومات تفاعلية.',
            'Explore orthographic projection, isometric views, geometric constructions, sections, and civil symbols through interactive exercises.',
          ),
          icon: Icons.draw_rounded,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              TabBar(
                key: const ValueKey('drawing-lab-tabs'),
                isScrollable: true,
                tabAlignment: TabAlignment.start,
                labelColor: LabColors.teal,
                unselectedLabelColor: LabColors.muted,
                indicatorColor: LabColors.teal,
                onTap: (index) {
                  if (_tabIndex == index) return;
                  final label = switch (index) {
                    0 => ('المساقط والأيزومتريك', 'Views & Isometric'),
                    1 => ('العمليات الهندسية', 'Geometric Constructions'),
                    2 => ('القطاعات والتهشير', 'Sections & Hatching'),
                    3 => ('تحدي المسقط المفقود', 'Missing-View Challenge'),
                    _ => ('الخطوط والرموز', 'Lines & Civil Symbols'),
                  };
                  widget.onNavigation?.call(label.$1, label.$2, index + 2, () {
                    setState(() => _tabIndex = index);
                    DefaultTabController.of(context).animateTo(index);
                  });
                  setState(() => _tabIndex = index);
                },
                tabs: [for (final label in tabs) Tab(text: label)],
              ),
              const SizedBox(height: 14),
              switch (_tabIndex) {
                0 => _orthographicTab(context, mesh),
                1 => _constructionTab(context),
                2 => _sectionTab(context),
                3 => _missingViewTab(context),
                _ => _standardsTab(context),
              },
            ],
          ),
        ),
      ),
    );
  }

  Widget _orthographicTab(BuildContext context, MeshModel mesh) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      LabCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Wrap(
              spacing: 8,
              runSpacing: 8,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                for (var index = 0; index < _shapeNames.length; index++)
                  ChoiceChip(
                    label: Text(_text(context, _shapeNames[index])),
                    selected: _shape == index,
                    onSelected: (_) => setState(() {
                      _shape = index;
                      _yaw = -.65;
                      _pitch = -.42;
                      _resetToken++;
                    }),
                  ),
                ActionChip(
                  avatar: Icon(
                    Icons.view_in_ar_rounded,
                    size: 15,
                    color: LabColors.teal,
                  ),
                  label: Text(
                    _drawingText(context, 'منظور أيزومتريك', 'Isometric view'),
                  ),
                  onPressed: () => setState(() {
                    _yaw = -.65;
                    _pitch = -.42;
                    _resetToken++;
                  }),
                ),
              ],
            ),
            const SizedBox(height: 12),
            LayoutBuilder(
              builder: (context, constraints) {
                if (constraints.maxWidth < 850) {
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      _meshViewer(context, [mesh], _shapeNames[_shape].$2),
                      const SizedBox(height: 12),
                      _orthographicPanel(context, mesh),
                    ],
                  );
                }
                return Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      flex: 6,
                      child: _meshViewer(context, [
                        mesh,
                      ], _shapeNames[_shape].$2),
                    ),
                    const SizedBox(width: 12),
                    Expanded(child: _orthographicPanel(context, mesh)),
                  ],
                );
              },
            ),
            const SizedBox(height: 10),
            Text(
              _drawingText(
                context,
                'الخطوط المتصلة تمثل الحواف المرئية، والخطوط المتقطعة تمثل الحواف المخفية في المسقط.',
                'Continuous lines show visible edges; dashed lines indicate hidden edges in a view.',
              ),
              style: TextStyle(
                color: LabColors.muted,
                fontSize: 10,
                height: 1.5,
              ),
            ),
          ],
        ),
      ),
      const SizedBox(height: 14),
      const CadCommandSearchPanel(),
    ],
  );

  Widget _meshViewer(
    BuildContext context,
    List<MeshModel> meshes,
    String shapeName,
  ) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Row(
        children: [
          Expanded(
            child: Text(
              _drawingText(context, 'المجسم ثلاثي الأبعاد', '3D model'),
              style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w700),
            ),
          ),
          LtrText(
            shapeName.toUpperCase(),
            style: TextStyle(
              color: LabColors.teal,
              fontSize: 8,
              letterSpacing: 1,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
      const SizedBox(height: 8),
      Interactive3DViewer(
        key: ValueKey('studio-$_shape-$_tabIndex'),
        meshes: meshes,
        resetToken: _resetToken,
        height: 300,
        onTransform: (value) {
          setState(() {
            _yaw = value.$1;
            _pitch = value.$2;
          });
        },
      ),
    ],
  );

  Widget _orthographicPanel(BuildContext context, MeshModel mesh) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Row(
        children: [
          Expanded(
            child: Text(
              _drawingText(
                context,
                'لوحة المساقط المتعامدة',
                'Orthographic views',
              ),
              style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w700),
            ),
          ),
          LtrText(
            'ORTHOGRAPHIC',
            style: TextStyle(
              color: LabColors.muted,
              fontSize: 8,
              letterSpacing: .8,
            ),
          ),
        ],
      ),
      const SizedBox(height: 8),
      Container(
        height: 300,
        decoration: BoxDecoration(
          color: LabColors.background,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: LabColors.border),
        ),
        child: CustomPaint(
          painter: OrthographicMeshPainter(
            mesh: mesh,
            yaw: _yaw,
            pitch: _pitch,
          ),
          child: const SizedBox.expand(),
        ),
      ),
      const SizedBox(height: 7),
      Wrap(
        spacing: 10,
        runSpacing: 6,
        children: [
          _LegendItem(
            color: LabColors.teal,
            label: _drawingText(context, 'مرئي', 'Visible'),
          ),
          _LegendItem(
            color: LabColors.muted,
            label: _drawingText(context, 'مخفي', 'Hidden'),
          ),
        ],
      ),
    ],
  );

  Widget _constructionTab(BuildContext context) {
    final maxSteps = _constructionSteps[_construction];
    final stepDescriptions = switch (_construction) {
      0 => [
        (
          'تحديد مركزي الدائرتين ونصفي قطريهما.',
          'Mark both circle centers and radii.',
        ),
        (
          'إنشاء دائرة مساعدة من مركز القوس المقترح.',
          'Construct an auxiliary circle from the proposed arc center.',
        ),
        (
          'تعيين نقاط التماس على الدائرتين.',
          'Locate the tangent points on each circle.',
        ),
        (
          'رسم القوس المماس بين نقطتي التماس.',
          'Draw the tangent arc between the contact points.',
        ),
        (
          'مقارنة الحل الخارجي والداخلي واختيار جهة التماس.',
          'Compare external and internal solutions and select the tangency side.',
        ),
      ],
      1 => [
        (
          'رسم المحورين وتحديد نصفي المحور الأكبر والأصغر.',
          'Draw the axes and mark the major and minor semi-axes.',
        ),
        (
          'تقسيم المحورين إلى أجزاء متساوية بخطوط مساعدة.',
          'Divide both axes into equal parts with construction lines.',
        ),
        (
          'استخدام مراكز الأقواس الأربعة لتكوين المنحنى التقريبي.',
          'Use four arc centers to form the approximate curve.',
        ),
        (
          'وصل الأقواس بسلاسة والتحقق من المماس عند نقاط الاتصال.',
          'Join arcs smoothly and check tangency at their connections.',
        ),
        (
          'إبراز القطع الناقص النهائي مع إبقاء خطوط الإنشاء خفيفة.',
          'Emphasize the final ellipse and keep construction lines light.',
        ),
      ],
      2 => [
        (
          'رسم الدائرة المحيطة وتحديد مركزها.',
          'Draw the circumcircle and locate its center.',
        ),
        (
          'تقسيم الدائرة إلى ستة أو ثمانية أجزاء متساوية.',
          'Divide the circle into six or eight equal parts.',
        ),
        (
          'وصل النقاط المتتابعة لتكوين المضلع المنتظم.',
          'Connect consecutive points to form the regular polygon.',
        ),
        (
          'مقارنة المضلع الداخلي بنظيره الخارجي.',
          'Compare the inscribed polygon with its circumscribed counterpart.',
        ),
      ],
      _ => [
        (
          'رسم الزاوية أو القطعة المستقيمة المراد تقسيمها.',
          'Draw the angle or line segment to be divided.',
        ),
        (
          'إنشاء قوسين متساويين لتحديد منصف الزاوية.',
          'Draw equal arcs to locate the angle bisector.',
        ),
        (
          'رسم شعاع مساعد وتقسيمه إلى مسافات متساوية.',
          'Draw an auxiliary ray and mark equal intervals.',
        ),
        (
          'إسقاط خطوط التوازي لنقل التقسيم إلى القطعة الأصلية.',
          'Project parallel lines to transfer divisions to the original segment.',
        ),
        (
          'تأكيد الأجزاء المتساوية وإظهار خطوط الإنشاء.',
          'Verify equal divisions and show construction lines.',
        ),
      ],
    };
    return LabCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          LabSectionTitle(
            title: _drawingText(
              context,
              'الإنشاء الهندسي خطوة بخطوة',
              'Geometric construction, step by step',
            ),
            subtitle: _drawingText(
              context,
              'اختر تمريناً ثم حرّك المؤشر لمتابعة خطوط الإنشاء.',
              'Choose an exercise and move the slider to reveal construction lines.',
            ),
            icon: Icons.architecture_rounded,
          ),
          const SizedBox(height: 12),
          DropdownButtonFormField<int>(
            key: const ValueKey('construction-select'),
            initialValue: _construction,
            isExpanded: true,
            decoration: InputDecoration(
              labelText: _drawingText(
                context,
                'العملية الهندسية',
                'Construction',
              ),
              isDense: true,
            ),
            items: [
              for (var index = 0; index < _constructionNames.length; index++)
                DropdownMenuItem(
                  value: index,
                  child: Text(_text(context, _constructionNames[index])),
                ),
            ],
            onChanged: (value) => setState(() {
              _construction = value ?? 0;
              _constructionStep = 1;
            }),
          ),
          if (_construction == 2) ...[
            const SizedBox(height: 10),
            Wrap(
              spacing: 8,
              children: [
                for (final sides in [6, 8])
                  ChoiceChip(
                    label: Text(
                      '$sides ${_drawingText(context, 'أضلاع', 'sides')}',
                    ),
                    selected: _polygonSides == sides,
                    onSelected: (_) => setState(() => _polygonSides = sides),
                  ),
                ChoiceChip(
                  label: Text(
                    _drawingText(context, 'داخل الدائرة', 'Inscribed'),
                  ),
                  selected: !_polygonOutside,
                  onSelected: (_) => setState(() => _polygonOutside = false),
                ),
                ChoiceChip(
                  label: Text(
                    _drawingText(context, 'خارج الدائرة', 'Circumscribed'),
                  ),
                  selected: _polygonOutside,
                  onSelected: (_) => setState(() => _polygonOutside = true),
                ),
              ],
            ),
          ],
          const SizedBox(height: 12),
          Container(
            height: 255,
            key: const ValueKey('construction-canvas'),
            decoration: BoxDecoration(
              color: LabColors.background,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: LabColors.border),
            ),
            child: CustomPaint(
              painter: _ConstructionPainter(
                kind: _construction,
                step: _constructionStep,
                sides: _polygonSides,
                outside: _polygonOutside,
              ),
              child: const SizedBox.expand(),
            ),
          ),
          Slider(
            key: const ValueKey('construction-step-slider'),
            value: _constructionStep.toDouble(),
            min: 1,
            max: maxSteps.toDouble(),
            divisions: maxSteps - 1,
            label:
                '${_drawingText(context, 'الخطوة', 'Step')} $_constructionStep',
            onChanged: (value) =>
                setState(() => _constructionStep = value.round()),
          ),
          Text(
            _drawingText(
              context,
              'الخطوة $_constructionStep: ${stepDescriptions[_constructionStep - 1].$1}',
              'Step $_constructionStep: ${stepDescriptions[_constructionStep - 1].$2}',
            ),
            key: const ValueKey('construction-step-description'),
            style: TextStyle(color: LabColors.text, fontSize: 12, height: 1.5),
          ),
        ],
      ),
    );
  }

  Widget _sectionTab(BuildContext context) => LabCard(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        LabSectionTitle(
          title: _drawingText(
            context,
            'القطاعات والتهشير',
            'Sectional views and hatching',
          ),
          subtitle: _drawingText(
            context,
            'فعّل مستوى القطع لمشاهدة السطح المقطوع والتهشير الاصطلاحي.',
            'Toggle the cutting plane to reveal the cut face and conventional hatch pattern.',
          ),
          icon: Icons.cut_rounded,
        ),
        const SizedBox(height: 12),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            for (var index = 0; index < 2; index++)
              ChoiceChip(
                label: Text(
                  index == 0
                      ? _drawingText(context, 'كتلة مصمتة', 'Solid block')
                      : _drawingText(context, 'أنبوب مجوف', 'Hollow pipe'),
                ),
                selected: _sectionShape == index,
                onSelected: (_) => setState(() => _sectionShape = index),
              ),
            FilterChip(
              key: const ValueKey('cutting-plane-toggle'),
              label: Text(
                _drawingText(context, 'تفعيل مستوى القطع', 'Cutting plane'),
              ),
              selected: _cuttingPlane,
              onSelected: (value) => setState(() => _cuttingPlane = value),
            ),
          ],
        ),
        const SizedBox(height: 10),
        Container(
          height: 280,
          key: const ValueKey('section-canvas'),
          decoration: BoxDecoration(
            color: LabColors.background,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: LabColors.border),
          ),
          child: CustomPaint(
            painter: _SectionCutPainter(
              cut: _cuttingPlane,
              hollow: _sectionShape == 1,
            ),
            child: const SizedBox.expand(),
          ),
        ),
        const SizedBox(height: 10),
        Text(
          _cuttingPlane
              ? _drawingText(
                  context,
                  'التهشير بزاوية 45° يحدد المادة التي قطعها المستوى. تُحذف الحواف المخفية خلف سطح القطع لأنها محجوبة ولا تُرسم في القطاع.',
                  '45° hatching identifies material intersected by the cutting plane. Hidden edges behind the cut are omitted because they are obscured in the section.',
                )
              : _drawingText(
                  context,
                  'عند تفعيل القطع يظهر سطح المقطع؛ تُهشّر المادة المصمتة فقط وتُترك الفراغات بلا تهشير.',
                  'When sectioned, only solid material is hatched; voids remain unhatched.',
                ),
          style: TextStyle(color: LabColors.muted, fontSize: 11, height: 1.55),
        ),
      ],
    ),
  );

  Widget _missingViewTab(BuildContext context) => LabCard(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        LabSectionTitle(
          title: _drawingText(
            context,
            'تحدي استنتاج المسقط المفقود',
            'Missing-view trainer',
          ),
          subtitle: _drawingText(
            context,
            'استنتج المسقط الجانبي من المسقطين الأمامي والأفقي.',
            'Infer the side view from the front and top views.',
          ),
          icon: Icons.quiz_outlined,
        ),
        const SizedBox(height: 12),
        Container(
          height: 205,
          key: const ValueKey('missing-view-canvas'),
          decoration: BoxDecoration(
            color: LabColors.background,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: LabColors.border),
          ),
          child: CustomPaint(
            painter: _MissingViewPainter(
              selected: _trainerAnswer,
              revealed: _trainerRevealed,
            ),
            child: const SizedBox.expand(),
          ),
        ),
        const SizedBox(height: 10),
        Text(
          _drawingText(
            context,
            'اختر المسقط الجانبي الصحيح:',
            'Choose the correct side view:',
          ),
          style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700),
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          children: [
            for (var index = 0; index < 4; index++)
              ChoiceChip(
                key: ValueKey('missing-view-choice-$index'),
                label: Text(
                  '${_drawingText(context, 'الخيار', 'Option')} ${String.fromCharCode(65 + index)}',
                ),
                selected: _trainerAnswer == index,
                onSelected: (_) => setState(() {
                  _trainerAnswer = index;
                  _trainerRevealed = false;
                  _trainerStep = 0;
                }),
              ),
          ],
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          children: [
            FilledButton.tonal(
              key: const ValueKey('reveal-missing-view'),
              onPressed: () => setState(() {
                _trainerRevealed = true;
                _trainerStep = 1;
              }),
              child: Text(
                _drawingText(context, 'كشف الحل خطوة بخطوة', 'Reveal solution'),
              ),
            ),
            if (_trainerRevealed)
              OutlinedButton(
                onPressed: () => setState(
                  () => _trainerStep = (_trainerStep + 1).clamp(1, 3),
                ),
                child: Text(
                  _drawingText(context, 'الخطوة التالية', 'Next step'),
                ),
              ),
          ],
        ),
        if (_trainerRevealed) ...[
          const SizedBox(height: 10),
          Text(
            _drawingText(
              context,
              'الإجابة الصحيحة: الخيار A. طابق عرض المسقط الجانبي مع العمق الظاهر في المسقط الأفقي وارتفاعات الدرجات في المسقط الأمامي. الخطوة $_trainerStep من 3.',
              'Correct answer: option A. Match the side-view depth to the top view and the step heights to the front view. Step $_trainerStep of 3.',
            ),
            key: const ValueKey('missing-view-explanation'),
            style: TextStyle(color: LabColors.text, fontSize: 11, height: 1.5),
          ),
          if (_trainerStep >= 3) ...[
            const SizedBox(height: 10),
            _meshViewer(context, [makeStudioMesh(1)], 'SLOPED BLOCK'),
          ],
        ],
      ],
    ),
  );

  Widget _standardsTab(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      LabCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            LabSectionTitle(
              title: _drawingText(
                context,
                'دليل أنواع الخطوط',
                'Line conventions',
              ),
              subtitle: _drawingText(
                context,
                'اختيار نوع الخط وسمكه يتبع وظيفته في اللوحة.',
                'Line style and weight communicate drawing function.',
              ),
              icon: Icons.edit_road_rounded,
            ),
            const SizedBox(height: 12),
            for (final item in [
              (
                'مرئي — متصل سميك',
                'Visible — thick continuous',
                LabColors.text,
                3.0,
                false,
              ),
              (
                'إنشاء — متصل رفيع',
                'Construction — thin continuous',
                LabColors.teal,
                1.0,
                false,
              ),
              ('مخفي — متقطع', 'Hidden — dashed', LabColors.muted, 1.4, true),
              (
                'محور — طويل/قصير',
                'Center — long/short dash',
                LabColors.amber,
                1.4,
                true,
              ),
            ])
              _LineConventionCard(
                title: _drawingText(context, item.$1, item.$2),
                color: item.$3,
                width: item.$4,
                dashed: item.$5,
              ),
          ],
        ),
      ),
      const SizedBox(height: 12),
      LabCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            LabSectionTitle(
              title: _drawingText(
                context,
                'تخطيط اللوحة وجدول العنوان',
                'Sheet layout and title block',
              ),
              subtitle: _drawingText(
                context,
                'نموذج توضيحي لعناصر لوحة الرسم؛ تُراجع أبعاد الورق حسب المواصفة المعتمدة.',
                'Illustrative drawing-sheet layout; verify sheet sizes against the applicable standard.',
              ),
              icon: Icons.dashboard_customize_outlined,
            ),
            const SizedBox(height: 12),
            Container(
              height: 220,
              key: const ValueKey('title-block-canvas'),
              decoration: BoxDecoration(
                color: LabColors.background,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: LabColors.border),
              ),
              child: CustomPaint(
                painter: const _TitleBlockPainter(),
                child: const SizedBox.expand(),
              ),
            ),
          ],
        ),
      ),
      const SizedBox(height: 12),
      LabCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            LabSectionTitle(
              title: _drawingText(
                context,
                'الرموز المدنية الأساسية',
                'Basic civil symbols',
              ),
              subtitle: _drawingText(
                context,
                'مخططات مبسطة للأبواب والشبابيك والمحاور والمناسيب.',
                'Simplified plan symbols for doors, windows, grids, and levels.',
              ),
              icon: Icons.foundation_outlined,
            ),
            const SizedBox(height: 12),
            Container(
              height: 240,
              key: const ValueKey('civil-symbols-canvas'),
              decoration: BoxDecoration(
                color: LabColors.background,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: LabColors.border),
              ),
              child: CustomPaint(
                painter: const _CivilSymbolsPainter(),
                child: const SizedBox.expand(),
              ),
            ),
          ],
        ),
      ),
    ],
  );
}

class _LegendItem extends StatelessWidget {
  const _LegendItem({required this.color, required this.label});

  final Color color;
  final String label;

  @override
  Widget build(BuildContext context) => Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      Container(width: 12, height: 2, color: color),
      const SizedBox(width: 5),
      Text(label, style: TextStyle(color: LabColors.muted, fontSize: 9)),
    ],
  );
}

class _ConstructionPainter extends CustomPainter {
  const _ConstructionPainter({
    required this.kind,
    required this.step,
    required this.sides,
    required this.outside,
  });

  final int kind;
  final int step;
  final int sides;
  final bool outside;

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;
    final center = size.center(Offset.zero);
    final scale = math.min(size.width, size.height) * .34;
    final ink = Paint()
      ..color = LabColors.text
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2
      ..strokeCap = StrokeCap.round;
    final helper = Paint()
      ..color = LabColors.muted.withValues(alpha: .7)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1
      ..strokeCap = StrokeCap.round;
    final accent = Paint()
      ..color = LabColors.teal
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.4
      ..strokeCap = StrokeCap.round;
    canvas.drawCircle(center, scale, helper);
    if (kind == 0) {
      final left = center.translate(-scale * .48, 0);
      final right = center.translate(scale * .48, 0);
      canvas.drawCircle(left, scale * .29, ink);
      canvas.drawCircle(right, scale * .29, ink);
      if (step > 1) {
        canvas.drawCircle(left, scale * .49, helper);
        canvas.drawCircle(right, scale * .49, helper);
      }
      if (step > 2) {
        canvas.drawLine(left, right, helper);
        canvas.drawCircle(left, 3, accent..style = PaintingStyle.fill);
        canvas.drawCircle(right, 3, accent);
        accent.style = PaintingStyle.stroke;
      }
      if (step > 3) {
        final arc = Path()
          ..moveTo(left.dx, left.dy - scale * .29)
          ..cubicTo(
            left.dx - scale * .15,
            center.dy - scale * .92,
            right.dx + scale * .15,
            center.dy - scale * .92,
            right.dx,
            right.dy - scale * .29,
          );
        canvas.drawPath(arc, accent);
      }
      if (step > 4) {
        final inner = Path()
          ..moveTo(left.dx, left.dy + scale * .29)
          ..quadraticBezierTo(
            center.dx,
            center.dy + scale * .52,
            right.dx,
            right.dy + scale * .29,
          );
        canvas.drawPath(inner, accent);
      }
    } else if (kind == 1) {
      final rx = scale;
      final ry = scale * .59;
      canvas.drawLine(
        Offset(center.dx - rx * 1.15, center.dy),
        Offset(center.dx + rx * 1.15, center.dy),
        helper,
      );
      canvas.drawLine(
        Offset(center.dx, center.dy - ry * 1.3),
        Offset(center.dx, center.dy + ry * 1.3),
        helper,
      );
      if (step > 1) {
        for (var index = -2; index <= 2; index++) {
          final x = center.dx + index * rx * .36;
          final y = center.dy + index * ry * .36;
          canvas.drawLine(
            Offset(x, center.dy - ry),
            Offset(x, center.dy + ry),
            helper,
          );
          canvas.drawLine(
            Offset(center.dx - rx, y),
            Offset(center.dx + rx, y),
            helper,
          );
        }
      }
      if (step > 2) {
        for (var index = 0; index < 4; index++) {
          final angle = index * math.pi / 2;
          canvas.drawCircle(
            Offset(
              center.dx + rx * .48 * math.cos(angle),
              center.dy + ry * .48 * math.sin(angle),
            ),
            3,
            accent..style = PaintingStyle.fill,
          );
        }
        accent.style = PaintingStyle.stroke;
      }
      if (step > 3) {
        final ellipse = Path()
          ..moveTo(center.dx + rx, center.dy)
          ..cubicTo(
            center.dx + rx,
            center.dy - ry,
            center.dx - rx,
            center.dy - ry,
            center.dx - rx,
            center.dy,
          )
          ..cubicTo(
            center.dx - rx,
            center.dy + ry,
            center.dx + rx,
            center.dy + ry,
            center.dx + rx,
            center.dy,
          );
        canvas.drawPath(ellipse, accent);
      }
      if (step > 4) {
        canvas.drawOval(
          Rect.fromCenter(center: center, width: rx * 2, height: ry * 2),
          ink,
        );
      }
    } else if (kind == 2) {
      final radius = scale * (outside ? 1.08 : .82);
      final points = List.generate(
        sides,
        (index) => Offset(
          center.dx +
              radius * math.cos(-math.pi / 2 + index * math.pi * 2 / sides),
          center.dy +
              radius * math.sin(-math.pi / 2 + index * math.pi * 2 / sides),
        ),
      );
      if (step > 1) {
        canvas.drawCircle(center, scale * .83, helper);
      }
      if (step > 2) {
        for (var index = 0; index < sides; index++) {
          canvas.drawLine(center, points[index], helper);
        }
      }
      if (step > 2) {
        final polygon = Path()..moveTo(points.first.dx, points.first.dy);
        for (final point in points.skip(1)) {
          polygon.lineTo(point.dx, point.dy);
        }
        polygon.close();
        canvas.drawPath(polygon, step == 3 ? accent : ink);
      }
      if (step > 3) {
        canvas.drawCircle(center, scale * .83, accent);
      }
    } else {
      final start = Offset(center.dx - scale, center.dy + scale * .42);
      final end = Offset(center.dx + scale, center.dy + scale * .42);
      canvas.drawLine(start, end, ink);
      if (step > 1) {
        final a = Offset(center.dx - scale * .65, center.dy + scale * .42);
        final b = Offset(center.dx - scale * .2, center.dy + scale * .42);
        final c = Offset(center.dx + scale * .28, center.dy + scale * .42);
        final d = Offset(center.dx + scale * .7, center.dy + scale * .42);
        canvas.drawLine(a, Offset(a.dx, a.dy - scale), helper);
        canvas.drawLine(b, Offset(b.dx, b.dy - scale), helper);
        canvas.drawLine(c, Offset(c.dx, c.dy - scale), helper);
        canvas.drawLine(d, Offset(d.dx, d.dy - scale), helper);
      }
      if (step > 2) {
        final vertex = Offset(center.dx - scale * .35, center.dy - scale * .42);
        final armA = Offset(center.dx - scale, center.dy + scale * .42);
        final armB = Offset(center.dx + scale, center.dy + scale * .42);
        canvas.drawLine(vertex, armA, ink);
        canvas.drawLine(vertex, armB, ink);
        canvas.drawArc(
          Rect.fromCircle(center: vertex, radius: scale * .34),
          math.pi * .25,
          math.pi * .5,
          false,
          helper,
        );
        if (step > 3) {
          canvas.drawLine(
            vertex,
            Offset(vertex.dx + scale * .12, vertex.dy + scale * .76),
            accent,
          );
        }
        if (step > 4) {
          for (var index = 1; index < 5; index++) {
            final point = Offset(
              start.dx + (end.dx - start.dx) * index / 5,
              start.dy,
            );
            canvas.drawCircle(point, 3, accent..style = PaintingStyle.fill);
          }
          accent.style = PaintingStyle.stroke;
        }
      }
    }
    _drawLabel(
      canvas,
      kind == 2 ? (outside ? 'OUTSIDE' : 'INSIDE') : 'STEP $step',
      Offset(12, 12),
      LabColors.muted,
      10,
    );
  }

  @override
  bool shouldRepaint(covariant _ConstructionPainter oldDelegate) =>
      kind != oldDelegate.kind ||
      step != oldDelegate.step ||
      sides != oldDelegate.sides ||
      outside != oldDelegate.outside;
}

class _SectionCutPainter extends CustomPainter {
  const _SectionCutPainter({required this.cut, required this.hollow});

  final bool cut;
  final bool hollow;

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;
    final cx = size.width * .5;
    final top = size.height * .18;
    final w = size.width * .42;
    final h = size.height * .48;
    final dx = w * .42;
    final dy = h * .27;
    final a = Offset(cx - w / 2, top + dy);
    final b = Offset(cx, top);
    final c = Offset(cx + w / 2, top + dy);
    final d = Offset(cx, top + dy * 2);
    final lower = size.height * .73;
    final aa = Offset(a.dx, lower);
    final cc = Offset(c.dx, lower);
    final dd = Offset(d.dx, lower);
    final ink = Paint()
      ..color = LabColors.text
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2;
    final face = Path()
      ..moveTo(a.dx, a.dy)
      ..lineTo(b.dx, b.dy)
      ..lineTo(c.dx, c.dy)
      ..lineTo(d.dx, d.dy)
      ..close();
    final left = Path()
      ..moveTo(a.dx, a.dy)
      ..lineTo(d.dx, d.dy)
      ..lineTo(dd.dx, dd.dy)
      ..lineTo(aa.dx, aa.dy)
      ..close();
    final right = Path()
      ..moveTo(d.dx, d.dy)
      ..lineTo(c.dx, c.dy)
      ..lineTo(cc.dx, cc.dy)
      ..lineTo(dd.dx, dd.dy)
      ..close();
    canvas.drawPath(
      face,
      Paint()..color = LabColors.teal.withValues(alpha: .08),
    );
    canvas.drawPath(
      left,
      Paint()..color = LabColors.teal.withValues(alpha: .15),
    );
    canvas.drawPath(
      right,
      Paint()..color = LabColors.amber.withValues(alpha: .12),
    );
    canvas.drawPath(face, ink);
    canvas.drawPath(left, ink);
    canvas.drawPath(right, ink);
    if (!cut) {
      final hidden = Paint()
        ..color = LabColors.muted
        ..strokeWidth = 1.2;
      for (var y = a.dy + 20; y < lower - 4; y += 14) {
        canvas.drawLine(Offset(a.dx + 12, y), Offset(d.dx - 8, y), hidden);
      }
      canvas.drawLine(Offset(a.dx + 10, a.dy), Offset(a.dx + 10, lower), ink);
      canvas.drawLine(Offset(c.dx - 8, c.dy), Offset(c.dx - 8, lower), ink);
    } else {
      final cutFace = Path()
        ..moveTo(cx - dx, top + dy * .58)
        ..lineTo(cx + dx, top + dy * .58)
        ..lineTo(cx + dx, lower - dy * .48)
        ..lineTo(cx - dx, lower - dy * .48)
        ..close();
      canvas.save();
      canvas.clipPath(cutFace);
      final hatch = Paint()
        ..color = LabColors.amber
        ..strokeWidth = 1.1;
      for (var x = cx - w; x < cx + w; x += 10) {
        canvas.drawLine(Offset(x, lower), Offset(x + h, lower - h), hatch);
      }
      canvas.restore();
      canvas.drawPath(
        cutFace,
        Paint()
          ..color = LabColors.amber
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2.5,
      );
      if (hollow) {
        final voidPath = Path()
          ..moveTo(cx - dx * .38, top + dy)
          ..lineTo(cx + dx * .38, top + dy)
          ..lineTo(cx + dx * .38, lower - dy * .35)
          ..lineTo(cx - dx * .38, lower - dy * .35)
          ..close();
        canvas.drawPath(voidPath, Paint()..color = LabColors.background);
        canvas.drawPath(voidPath, ink);
      }
      canvas.drawLine(Offset(a.dx, a.dy), Offset(a.dx, lower), ink);
      canvas.drawLine(Offset(c.dx, c.dy), Offset(c.dx, lower), ink);
    }
    _drawLabel(
      canvas,
      cut ? 'SECTION A-A · 45° HATCH' : 'SOLID · HIDDEN EDGES',
      Offset(12, size.height - 24),
      cut ? LabColors.amber : LabColors.muted,
      10,
    );
  }

  @override
  bool shouldRepaint(covariant _SectionCutPainter oldDelegate) =>
      cut != oldDelegate.cut || hollow != oldDelegate.hollow;
}

class _MissingViewPainter extends CustomPainter {
  const _MissingViewPainter({required this.selected, required this.revealed});

  final int? selected;
  final bool revealed;

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;
    final ink = Paint()
      ..color = LabColors.text
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2;
    final accent = Paint()
      ..color = LabColors.teal
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2;
    final width = math.min(size.width * .24, 115.0);
    final height = size.height * .46;
    final front = Rect.fromLTWH(
      size.width * .12,
      size.height * .32,
      width,
      height,
    );
    final top = Rect.fromLTWH(
      size.width * .62,
      size.height * .12,
      width,
      height * .48,
    );
    canvas.drawRect(front, ink);
    canvas.drawLine(
      Offset(front.left + width * .58, front.top),
      Offset(front.left + width * .58, front.bottom),
      ink,
    );
    canvas.drawLine(
      Offset(front.left + width * .58, front.top + height * .48),
      Offset(front.right, front.top + height * .48),
      ink,
    );
    canvas.drawRect(top, ink);
    canvas.drawLine(
      Offset(top.left, top.top + top.height * .52),
      Offset(top.right, top.top + top.height * .52),
      ink,
    );
    canvas.drawLine(
      Offset(top.left + top.width * .58, top.top),
      Offset(top.left + top.width * .58, top.bottom),
      ink,
    );
    _drawLabel(
      canvas,
      'FRONT VIEW',
      Offset(front.left, front.top - 18),
      LabColors.muted,
      9,
    );
    _drawLabel(
      canvas,
      'TOP VIEW',
      Offset(top.left, top.top - 18),
      LabColors.muted,
      9,
    );
    if (revealed) {
      final side = Rect.fromLTWH(top.left, top.bottom + 22, width, height);
      final correct = Path()
        ..moveTo(side.left, side.bottom)
        ..lineTo(side.left, side.top + height * .52)
        ..lineTo(side.left + width * .58, side.top + height * .52)
        ..lineTo(side.left + width * .58, side.top)
        ..lineTo(side.right, side.top)
        ..lineTo(side.right, side.bottom)
        ..close();
      canvas.drawPath(correct, accent);
      _drawLabel(
        canvas,
        'A · CORRECT SIDE VIEW',
        Offset(side.left, side.bottom + 5),
        LabColors.teal,
        9,
      );
    } else {
      final optionWidth = size.width * .17;
      final optionHeight = size.height * .14;
      final gap = size.width * .04;
      final startX = (size.width - optionWidth * 4 - gap * 3) / 2;
      final y = size.height * .82;
      for (var index = 0; index < 4; index++) {
        final rect = Rect.fromLTWH(
          startX + index * (optionWidth + gap),
          y,
          optionWidth,
          optionHeight,
        );
        final optionPaint = selected == index ? accent : ink;
        canvas.drawRect(
          rect,
          Paint()
            ..color = selected == index
                ? LabColors.teal.withValues(alpha: .08)
                : LabColors.surface
            ..style = PaintingStyle.fill,
        );
        canvas.drawRect(rect, optionPaint);
        final silhouette = Path();
        switch (index) {
          case 0:
            silhouette
              ..moveTo(rect.left + 4, rect.bottom - 4)
              ..lineTo(rect.left + 4, rect.top + rect.height * .48)
              ..lineTo(
                rect.left + rect.width * .58,
                rect.top + rect.height * .48,
              )
              ..lineTo(rect.left + rect.width * .58, rect.top + 4)
              ..lineTo(rect.right - 4, rect.top + 4)
              ..lineTo(rect.right - 4, rect.bottom - 4)
              ..close();
          case 1:
            silhouette
              ..moveTo(rect.left + 4, rect.bottom - 4)
              ..lineTo(rect.left + 4, rect.top + 4)
              ..lineTo(rect.right - 4, rect.bottom - 4)
              ..close();
          case 2:
            silhouette
              ..moveTo(rect.left + 4, rect.top + 4)
              ..lineTo(rect.right - 4, rect.top + 4)
              ..lineTo(rect.right - 4, rect.bottom - 4)
              ..lineTo(rect.left + 4, rect.bottom - 4)
              ..close();
          default:
            silhouette
              ..moveTo(rect.left + 4, rect.bottom - 4)
              ..lineTo(rect.left + 4, rect.top + 4)
              ..lineTo(rect.left + rect.width * .42, rect.top + 4)
              ..lineTo(
                rect.left + rect.width * .42,
                rect.top + rect.height * .52,
              )
              ..lineTo(rect.right - 4, rect.top + rect.height * .52)
              ..lineTo(rect.right - 4, rect.bottom - 4)
              ..close();
        }
        canvas.drawPath(silhouette, optionPaint);
        _drawLabel(
          canvas,
          String.fromCharCode(65 + index),
          Offset(rect.center.dx - 3, rect.bottom + 2),
          selected == index ? LabColors.teal : LabColors.muted,
          8,
        );
      }
    }
  }

  @override
  bool shouldRepaint(covariant _MissingViewPainter oldDelegate) =>
      selected != oldDelegate.selected || revealed != oldDelegate.revealed;
}

class _LineConventionCard extends StatelessWidget {
  const _LineConventionCard({
    required this.title,
    required this.color,
    required this.width,
    required this.dashed,
  });

  final String title;
  final Color color;
  final double width;
  final bool dashed;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 7),
    child: Row(
      children: [
        Expanded(child: Text(title, style: const TextStyle(fontSize: 11))),
        const SizedBox(width: 10),
        SizedBox(
          width: 120,
          height: 18,
          child: CustomPaint(
            painter: _LineSamplePainter(
              color: color,
              width: width,
              dashed: dashed,
            ),
          ),
        ),
      ],
    ),
  );
}

class _LineSamplePainter extends CustomPainter {
  const _LineSamplePainter({
    required this.color,
    required this.width,
    required this.dashed,
  });

  final Color color;
  final double width;
  final bool dashed;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = width;
    final y = size.height / 2;
    if (dashed) {
      for (var x = 0.0; x < size.width; x += 14) {
        canvas.drawLine(
          Offset(x, y),
          Offset(math.min(x + 8, size.width), y),
          paint,
        );
      }
    } else {
      canvas.drawLine(
        Offset.zero.translate(0, y),
        Offset(size.width, y),
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _LineSamplePainter oldDelegate) =>
      color != oldDelegate.color ||
      width != oldDelegate.width ||
      dashed != oldDelegate.dashed;
}

class _TitleBlockPainter extends CustomPainter {
  const _TitleBlockPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final ink = Paint()
      ..color = LabColors.text
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5;
    final margin = size.width * .06;
    final frame = Rect.fromLTWH(
      margin,
      size.height * .12,
      size.width - margin * 2,
      size.height * .74,
    );
    canvas.drawRect(frame, ink);
    final titleBlock = Rect.fromLTWH(
      frame.right - frame.width * .43,
      frame.bottom - size.height * .22,
      frame.width * .43,
      size.height * .22,
    );
    canvas.drawRect(titleBlock, ink);
    canvas.drawLine(
      Offset(titleBlock.left, titleBlock.top + titleBlock.height * .48),
      Offset(titleBlock.right, titleBlock.top + titleBlock.height * .48),
      ink,
    );
    canvas.drawLine(
      Offset(titleBlock.left + titleBlock.width * .62, titleBlock.top),
      Offset(titleBlock.left + titleBlock.width * .62, titleBlock.bottom),
      ink,
    );
    canvas.drawLine(
      Offset(frame.left, frame.top + 10),
      Offset(frame.right, frame.top + 10),
      Paint()..color = LabColors.grid,
    );
    _drawLabel(
      canvas,
      'DRAWING AREA',
      Offset(frame.left + 12, frame.top + 20),
      LabColors.muted,
      9,
    );
    _drawLabel(
      canvas,
      'PROJECT / TITLE',
      Offset(titleBlock.left + 5, titleBlock.top + 5),
      LabColors.teal,
      8,
    );
    _drawLabel(
      canvas,
      'SCALE · DATE · SHEET',
      Offset(titleBlock.left + 5, titleBlock.top + titleBlock.height * .56),
      LabColors.muted,
      7,
    );
    _drawLabel(
      canvas,
      'BORDER · MARGINS · TITLE BLOCK',
      Offset(frame.left, frame.bottom + 5),
      LabColors.muted,
      8,
    );
  }

  @override
  bool shouldRepaint(covariant _TitleBlockPainter oldDelegate) => false;
}

class _CivilSymbolsPainter extends CustomPainter {
  const _CivilSymbolsPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final ink = Paint()
      ..color = LabColors.text
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2;
    final accent = Paint()
      ..color = LabColors.teal
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5;
    final w = size.width;
    final h = size.height;
    final door = Rect.fromLTWH(w * .08, h * .18, w * .18, h * .56);
    canvas.drawLine(
      Offset(door.left, door.top),
      Offset(door.left, door.bottom),
      ink,
    );
    canvas.drawArc(
      Rect.fromLTWH(door.left, door.top, door.width, door.height),
      0,
      math.pi / 2,
      false,
      accent,
    );
    canvas.drawLine(
      Offset(door.left, door.bottom),
      Offset(door.left + door.width, door.bottom),
      ink,
    );
    final window = Rect.fromLTWH(w * .39, h * .35, w * .22, h * .3);
    canvas.drawLine(
      Offset(window.left, window.center.dy),
      Offset(window.right, window.center.dy),
      ink..strokeWidth = 4,
    );
    canvas.drawLine(
      Offset(window.left, window.top),
      Offset(window.left, window.bottom),
      accent,
    );
    canvas.drawLine(
      Offset(window.right, window.top),
      Offset(window.right, window.bottom),
      accent,
    );
    ink.strokeWidth = 2;
    final axisX = w * .79;
    final axisY = h * .38;
    canvas.drawLine(Offset(axisX, h * .12), Offset(axisX, h * .68), accent);
    canvas.drawLine(Offset(w * .66, axisY), Offset(w * .94, axisY), accent);
    canvas.drawCircle(Offset(axisX, h * .12), 10, ink);
    canvas.drawCircle(Offset(w * .94, axisY), 10, ink);
    _drawLabel(canvas, 'D', Offset(axisX - 3, h * .12 - 5), LabColors.text, 9);
    _drawLabel(canvas, '1', Offset(w * .94 - 3, axisY - 5), LabColors.text, 9);
    final levelY = h * .84;
    canvas.drawLine(Offset(w * .12, levelY), Offset(w * .88, levelY), ink);
    final triangle = Path()
      ..moveTo(w * .5, levelY - 7)
      ..lineTo(w * .5 - 7, levelY + 5)
      ..lineTo(w * .5 + 7, levelY + 5)
      ..close();
    canvas.drawPath(
      triangle,
      Paint()
        ..color = LabColors.amber
        ..style = PaintingStyle.fill,
    );
    _drawLabel(canvas, 'DOOR', Offset(w * .08, h * .78), LabColors.muted, 8);
    _drawLabel(canvas, 'WINDOW', Offset(w * .39, h * .72), LabColors.muted, 8);
    _drawLabel(
      canvas,
      'GRID AXES',
      Offset(w * .69, h * .75),
      LabColors.muted,
      8,
    );
    _drawLabel(
      canvas,
      'LEVEL ±0.000',
      Offset(w * .12, levelY + 8),
      LabColors.teal,
      8,
    );
  }

  @override
  bool shouldRepaint(covariant _CivilSymbolsPainter oldDelegate) => false;
}

void _drawLabel(
  Canvas canvas,
  String text,
  Offset offset,
  Color color,
  double size,
) {
  final painter = TextPainter(
    text: TextSpan(
      text: text,
      style: TextStyle(
        color: color,
        fontSize: size,
        fontWeight: FontWeight.w600,
      ),
    ),
    textDirection: TextDirection.ltr,
    maxLines: 1,
  )..layout();
  painter.paint(canvas, offset);
}
