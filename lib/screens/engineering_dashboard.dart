import 'package:flutter/material.dart';

import '../lab_theme.dart';
import '../utils/local_projects.dart';

class EngineeringTool {
  const EngineeringTool({
    required this.id,
    required this.ar,
    required this.en,
    required this.icon,
    required this.stages,
    this.tags = '',
  });

  final int id;
  final String ar;
  final String en;
  final IconData icon;
  final Set<int> stages;
  final String tags;

  bool availableAt(int stage) =>
      stage == 0 || stages.isEmpty || stages.contains(stage);
}

const engineeringTools = <EngineeringTool>[
  EngineeringTool(
    id: 0,
    ar: 'محلل العتبات',
    en: 'Beam Solver',
    icon: Icons.show_chart_rounded,
    stages: {1, 5},
    tags: 'beam reactions shear moment ΣF ΣM',
  ),
  EngineeringTool(
    id: 2,
    ar: 'خواص المقاطع',
    en: 'Section Properties',
    icon: Icons.view_quilt_rounded,
    stages: {1},
    tags: 'centroid inertia Ix Iy',
  ),
  EngineeringTool(
    id: 6,
    ar: 'مصمم الخرسانة المسلحة ACI 318M',
    en: 'Reinforced Concrete Design · ACI 318M',
    icon: Icons.foundation_rounded,
    stages: {3, 4, 5},
    tags: 'concrete beam column slab flexure shear As ACI 318M',
  ),
  EngineeringTool(
    id: 7,
    ar: 'عارض الخرسانة والتسليح 3D',
    en: '3D Concrete & Reinforcement Viewer',
    icon: Icons.view_in_ar_rounded,
    stages: {4},
    tags: '3d rebar concrete visualization',
  ),
  EngineeringTool(
    id: 14,
    ar: 'تصميم المنشآت الفولاذية AISC',
    en: 'Steel Design · AISC',
    icon: Icons.apartment_rounded,
    stages: {4},
    tags: 'steel structural AISC',
  ),
  EngineeringTool(
    id: 19,
    ar: 'الميكانيك الهندسي والاستاتيكا',
    en: 'Engineering Statics',
    icon: Icons.architecture_rounded,
    stages: {1},
    tags: 'statics truss force moment',
  ),
  EngineeringTool(
    id: 20,
    ar: 'هندسة الأساسات',
    en: 'Foundation Engineering',
    icon: Icons.foundation_rounded,
    stages: {4},
    tags: 'soil bearing capacity punching shear',
  ),
  EngineeringTool(
    id: 1,
    ar: 'مختبر الرسم الهندسي الشامل (5 تبويبات + AutoCAD DXF)',
    en: 'Comprehensive Engineering Drawing Lab · AutoCAD DXF',
    icon: Icons.draw_rounded,
    stages: {1},
    tags: 'drawing CAD DXF isometric 2d 3d',
  ),
  EngineeringTool(
    id: 23,
    ar: 'تفاصيل التسليح القياسية',
    en: 'Standard Reinforcement Details',
    icon: Icons.architecture_rounded,
    stages: {},
    tags: 'reinforcement DXF detailing',
  ),
  EngineeringTool(
    id: 3,
    ar: 'مختبر مواد البناء العملي',
    en: 'Construction Materials Lab',
    icon: Icons.science_rounded,
    stages: {1},
    tags: 'IQS concrete slump cement brick sieve ASTM',
  ),
  EngineeringTool(
    id: 12,
    ar: 'مختبر الفحوصات والمواصفة العراقية IQS',
    en: 'Materials Testing · IQS',
    icon: Icons.fact_check_rounded,
    stages: {2, 3, 5},
    tags: 'IQS No. 5 IQS No. 25 IQS No. 45 ASTM tests field',
  ),
  EngineeringTool(
    id: 18,
    ar: 'تصنيف التربة ومنحنى الرص',
    en: 'Soil Classification & Compaction',
    icon: Icons.terrain_rounded,
    stages: {3, 5},
    tags: 'soil proctor compaction sieve field',
  ),
  EngineeringTool(
    id: 24,
    ar: 'المساحة والجيوماتكس وحساب الكميات',
    en: 'Surveying, Geomatics & Earthwork',
    icon: Icons.map_rounded,
    stages: {2, 5},
    tags: 'survey leveling traverse cut fill polygon earthwork',
  ),
  EngineeringTool(
    id: 13,
    ar: 'حاسبة الكميات الميدانية',
    en: 'Site Quantity Estimator',
    icon: Icons.construction_rounded,
    stages: {4, 5},
    tags: 'quantity concrete masonry steel field',
  ),
  EngineeringTool(
    id: 25,
    ar: 'مُخمّن الكميات والتكاليف',
    en: 'BOQ & Cost Estimator',
    icon: Icons.request_quote_rounded,
    stages: {4, 5},
    tags:
        'BOQ quantity estimate concrete rebar masonry Iraqi brick plaster cost IQD USD',
  ),
  EngineeringTool(
    id: 26,
    ar: 'مُولّد المذكرات وطلبات الاستلام',
    en: 'Site Reports & IR Generator',
    icon: Icons.assignment_turned_in_rounded,
    stages: {4, 5},
    tags:
        'IR RFI inspection request site report concrete material test IQS ACI digital signature',
  ),
  EngineeringTool(
    id: 27,
    ar: 'المساعد الفوري للأكواد والمواصفات',
    en: 'Instant Code & IQS Checker',
    icon: Icons.rule_folder_rounded,
    stages: {4, 5},
    tags:
        'ACI 318M IQS No. 5 IQS No. 25 IQS No. 45 cover lap splice hook development formwork field',
  ),
  EngineeringTool(
    id: 21,
    ar: 'حقيبة مهندس الموقع',
    en: 'Site Engineer Toolkit',
    icon: Icons.handyman_rounded,
    stages: {5},
    tags: 'field site concrete BBS checklist',
  ),
  EngineeringTool(
    id: 4,
    ar: 'مقاومة المواد ودائرة مور',
    en: 'Mechanics of Materials & Mohr Circle',
    icon: Icons.scatter_plot_rounded,
    stages: {2},
    tags: 'stress strain σx σy τxy θp principal Mohr',
  ),
  EngineeringTool(
    id: 10,
    ar: 'بنك الاختبارات التفاعلي',
    en: 'Interactive Exam Bank',
    icon: Icons.quiz_rounded,
    stages: {},
    tags: 'exam equations quizzes curriculum',
  ),
  EngineeringTool(
    id: 9,
    ar: 'خارطة مناهج الهندسة المدنية',
    en: 'Civil Engineering Curriculum Map',
    icon: Icons.menu_book_rounded,
    stages: {},
    tags: 'curriculum stage IQS ACI',
  ),
  EngineeringTool(
    id: 8,
    ar: 'محول الوحدات الهندسي',
    en: 'Engineering Unit Converter',
    icon: Icons.swap_horiz_rounded,
    stages: {},
    tags: 'units kN MPa m SI metric',
  ),
  EngineeringTool(
    id: 15,
    ar: 'مختبر الموائع والهيدروليك',
    en: 'Fluids & Hydraulics',
    icon: Icons.water_drop_rounded,
    stages: {2, 3, 5},
    tags: 'fluid Reynolds Darcy Manning flow field',
  ),
  EngineeringTool(
    id: 16,
    ar: 'مختبر الطرق والمواصلات',
    en: 'Transportation Engineering',
    icon: Icons.add_road_rounded,
    stages: {4, 5},
    tags: 'roads transportation field',
  ),
  EngineeringTool(
    id: 17,
    ar: 'إدارة المشاريع CPM',
    en: 'Project Management · CPM',
    icon: Icons.schema_rounded,
    stages: {3},
    tags: 'project critical path float',
  ),
  EngineeringTool(
    id: 11,
    ar: 'عن المنصة والمراجع المعتمدة',
    en: 'About BEAM & Standards',
    icon: Icons.info_outline_rounded,
    stages: {},
    tags: 'IQS ACI 318M ACI 305R ASTM standards references',
  ),
];

const _categories = <_DashboardCategory>[
  _DashboardCategory(
    'التحليل الإنشائي وتصميم الخرسانة',
    'Structural Analysis & Concrete Design',
    Icons.account_tree_rounded,
    {0, 2, 6, 7, 14, 19, 20},
  ),
  _DashboardCategory(
    'الرسم الهندسي واستوديو AutoCAD',
    'Engineering Drawing & AutoCAD Studio',
    Icons.draw_rounded,
    {1, 2, 7, 23},
  ),
  _DashboardCategory(
    'مواد البناء وفحوصات IQS الموقعية',
    'Construction Materials & IQS Field Tests',
    Icons.science_rounded,
    {3, 12, 18, 21, 26, 27},
  ),
  _DashboardCategory(
    'المساحة والجيوماتكس وحساب الكميات',
    'Surveying, Geomatics & Quantity Estimation',
    Icons.map_rounded,
    {12, 13, 16, 21, 24, 25},
  ),
  _DashboardCategory(
    'الميكانيك ومقاومة المواد والاختبارات',
    'Mechanics, Materials & Examinations',
    Icons.functions_rounded,
    {4, 8, 9, 10, 15, 17, 19},
  ),
];

class _DashboardCategory {
  const _DashboardCategory(this.ar, this.en, this.icon, this.toolIds);
  final String ar;
  final String en;
  final IconData icon;
  final Set<int> toolIds;
}

class EngineeringDashboard extends StatefulWidget {
  const EngineeringDashboard({
    super.key,
    required this.isArabic,
    required this.selectedStage,
    required this.onStageChanged,
    required this.onSelectTool,
    required this.onOpenProject,
    required this.onShowStandards,
  });

  final bool isArabic;
  final int selectedStage;
  final ValueChanged<int> onStageChanged;
  final ValueChanged<int> onSelectTool;
  final ValueChanged<SavedProject> onOpenProject;
  final VoidCallback onShowStandards;

  @override
  State<EngineeringDashboard> createState() => _EngineeringDashboardState();
}

class _EngineeringDashboardState extends State<EngineeringDashboard> {
  final _searchController = TextEditingController();
  late Future<List<SavedProject>> _projects;

  @override
  void initState() {
    super.initState();
    _projects = loadLocalProjects();
    _searchController.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  String _text(String ar, String en) => widget.isArabic ? ar : en;

  @override
  Widget build(BuildContext context) {
    final query = _searchController.text.trim().toLowerCase();
    final tools = engineeringTools
        .where((tool) {
          final matchesStage = tool.availableAt(widget.selectedStage);
          final searchable = '${tool.ar} ${tool.en} ${tool.tags}'.toLowerCase();
          return matchesStage && (query.isEmpty || searchable.contains(query));
        })
        .toList(growable: false);
    final width = MediaQuery.sizeOf(context).width;
    final columns = width >= 1150
        ? 3
        : width >= 750
        ? 2
        : 1;
    final pagePadding = width < 650 ? 14.0 : 26.0;

    return Stack(
      children: [
        Positioned.fill(child: CustomPaint(painter: BlueprintGridPainter())),
        SingleChildScrollView(
          padding: EdgeInsets.fromLTRB(pagePadding, 22, pagePadding, 34),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 1320),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _hero(),
                  const SizedBox(height: 22),
                  _searchField(),
                  if (query.isNotEmpty) ...[
                    const SizedBox(height: 16),
                    _searchResults(tools),
                  ] else ...[
                    const SizedBox(height: 22),
                    _stageFilters(),
                    const SizedBox(height: 26),
                    Text(
                      _text('مساحات العمل الهندسية', 'Engineering Workspaces'),
                      style: const TextStyle(
                        fontSize: 19,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 12),
                    LayoutBuilder(
                      builder: (context, constraints) {
                        final gap = 12.0;
                        final cardWidth =
                            (constraints.maxWidth - gap * (columns - 1)) /
                            columns;
                        return Wrap(
                          spacing: gap,
                          runSpacing: gap,
                          children: [
                            for (final category in _categories)
                              SizedBox(
                                width: cardWidth,
                                child: _categoryCard(category),
                              ),
                          ],
                        );
                      },
                    ),
                    const SizedBox(height: 26),
                    _toolDirectory(tools),
                    const SizedBox(height: 26),
                    _savedProjects(),
                    const SizedBox(height: 26),
                    _standardsPanel(),
                    const SizedBox(height: 24),
                    _footer(),
                  ],
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _hero() => Container(
    padding: EdgeInsets.all(MediaQuery.sizeOf(context).width < 650 ? 20 : 30),
    decoration: BoxDecoration(
      borderRadius: BorderRadius.circular(22),
      border: Border.all(color: LabColors.teal.withValues(alpha: .28)),
      gradient: LinearGradient(
        begin: AlignmentDirectional.topStart,
        end: AlignmentDirectional.bottomEnd,
        colors: [
          LabColors.teal.withValues(alpha: .12),
          LabColors.surface,
          LabColors.amber.withValues(alpha: .05),
        ],
      ),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                color: LabColors.teal.withValues(alpha: .13),
                borderRadius: BorderRadius.circular(15),
              ),
              child: Icon(
                Icons.architecture_rounded,
                color: LabColors.teal,
                size: 26,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    _text('بِيم | BEAM', 'BEAM | بِيم'),
                    style: TextStyle(
                      color: LabColors.teal,
                      fontSize: 13,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  Text(
                    _text(
                      'مساحة العمل الهندسية المتكاملة',
                      'All-in-One Engineering Workspace',
                    ),
                    style: TextStyle(color: LabColors.muted, fontSize: 11),
                  ),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 24),
        Text(
          _text(
            'كل أدوات الهندسة المدنية في مساحة عمل واحدة',
            'Your complete civil engineering workspace',
          ),
          style: TextStyle(
            fontSize: MediaQuery.sizeOf(context).width < 650 ? 24 : 32,
            height: 1.18,
            fontWeight: FontWeight.w900,
          ),
        ),
        const SizedBox(height: 10),
        Text(
          _text(
            'أول بيئة عمل رقمية متكاملة لطلاب الهندسة المدنية والمهندسين في العراق، مع أدوات تعليمية ومراجع وفق المواصفات العراقية IQS والكود الأمريكي ACI 318M.',
            'An integrated digital workspace for civil engineering students and professionals in Iraq, with educational tools and references aligned with Iraqi IQS standards and ACI 318M.',
          ),
          style: TextStyle(color: LabColors.muted, height: 1.65, fontSize: 13),
        ),
        const SizedBox(height: 18),
        Wrap(
          spacing: 9,
          runSpacing: 8,
          children: [
            FilledButton.icon(
              onPressed: () => widget.onSelectTool(0),
              icon: const Icon(Icons.play_arrow_rounded),
              label: Text(_text('ابدأ التحليل الإنشائي', 'Start analyzing')),
            ),
            OutlinedButton.icon(
              onPressed: widget.onShowStandards,
              icon: const Icon(Icons.verified_outlined),
              label: Text(
                _text('المواصفات والمراجع', 'Standards & references'),
              ),
            ),
            _badge('SI · kN · m · MPa'),
          ],
        ),
      ],
    ),
  );

  Widget _searchField() => TextField(
    key: const ValueKey('dashboard-global-search'),
    controller: _searchController,
    decoration: InputDecoration(
      prefixIcon: const Icon(Icons.search_rounded),
      hintText: _text(
        'ابحث عن أداة أو مواصفة أو معادلة…',
        'Search tools, standards, or equations…',
      ),
      suffixIcon: _searchController.text.isEmpty
          ? null
          : IconButton(
              tooltip: _text('مسح البحث', 'Clear search'),
              onPressed: _searchController.clear,
              icon: const Icon(Icons.close_rounded),
            ),
    ),
  );

  Widget _stageFilters() {
    const stages = [0, 1, 2, 3, 4, 5];
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        for (final stage in stages)
          ChoiceChip(
            key: ValueKey('dashboard-stage-$stage'),
            selected: widget.selectedStage == stage,
            onSelected: (_) => widget.onStageChanged(stage),
            avatar: stage == 5
                ? const Icon(Icons.engineering_rounded, size: 16)
                : null,
            label: Text(switch (stage) {
              0 => _text('كل الأدوات', 'All tools'),
              1 => _text('المرحلة الأولى', 'Stage 1'),
              2 => _text('المرحلة الثانية', 'Stage 2'),
              3 => _text('المرحلة الثالثة', 'Stage 3'),
              4 => _text('المرحلة الرابعة', 'Stage 4'),
              _ => _text('المهندس الميداني', 'Field engineer'),
            }),
          ),
      ],
    );
  }

  Widget _categoryCard(_DashboardCategory category) {
    final items = engineeringTools
        .where(
          (tool) =>
              category.toolIds.contains(tool.id) &&
              tool.availableAt(widget.selectedStage),
        )
        .toList(growable: false);
    return Material(
      color: LabColors.surface,
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: items.isEmpty ? null : () => widget.onSelectTool(items.first.id),
        child: Container(
          constraints: const BoxConstraints(minHeight: 128),
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: LabColors.border),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(category.icon, color: LabColors.teal, size: 22),
                  const Spacer(),
                  _badge('${items.length} ${_text('أدوات', 'tools')}'),
                ],
              ),
              const SizedBox(height: 12),
              Text(
                widget.isArabic ? category.ar : category.en,
                style: const TextStyle(fontWeight: FontWeight.w800),
              ),
              const SizedBox(height: 5),
              Text(
                items
                    .map((item) => widget.isArabic ? item.ar : item.en)
                    .take(2)
                    .join(' · '),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(color: LabColors.muted, fontSize: 10),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _toolDirectory(List<EngineeringTool> tools) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Row(
        children: [
          Expanded(
            child: Text(
              _text('الأدوات الهندسية', 'Engineering Tools'),
              style: const TextStyle(fontSize: 19, fontWeight: FontWeight.w800),
            ),
          ),
          _badge('${tools.length} ${_text('أداة', 'tools')}'),
        ],
      ),
      const SizedBox(height: 10),
      Wrap(
        spacing: 9,
        runSpacing: 9,
        children: [
          for (final tool in tools)
            SizedBox(
              width: MediaQuery.sizeOf(context).width < 650
                  ? double.infinity
                  : 270,
              child: _toolTile(tool),
            ),
        ],
      ),
    ],
  );

  Widget _searchResults(List<EngineeringTool> results) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Text(
        _text(
          'نتائج البحث (${results.length})',
          'Search results (${results.length})',
        ),
        style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w800),
      ),
      const SizedBox(height: 10),
      if (results.isEmpty)
        Text(
          _text('لا توجد نتائج مطابقة.', 'No matching results.'),
          style: TextStyle(color: LabColors.muted),
        )
      else
        Wrap(
          spacing: 9,
          runSpacing: 9,
          children: [
            for (final tool in results)
              SizedBox(
                width: MediaQuery.sizeOf(context).width < 650
                    ? double.infinity
                    : 300,
                child: _toolTile(tool),
              ),
          ],
        ),
      const SizedBox(height: 12),
      OutlinedButton.icon(
        onPressed: widget.onShowStandards,
        icon: const Icon(Icons.menu_book_rounded),
        label: Text(_text('عرض المراجع المعتمدة', 'Browse standards')),
      ),
    ],
  );

  Widget _toolTile(EngineeringTool tool) => Material(
    color: LabColors.surface,
    borderRadius: BorderRadius.circular(13),
    child: InkWell(
      onTap: () => widget.onSelectTool(tool.id),
      borderRadius: BorderRadius.circular(13),
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(13),
          border: Border.all(color: LabColors.border),
        ),
        child: Row(
          children: [
            Icon(tool.icon, color: LabColors.teal),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    widget.isArabic ? tool.ar : tool.en,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 5),
                  _badge(_toolBadge(tool.id)),
                ],
              ),
            ),
            const SizedBox(width: 6),
            Icon(Icons.arrow_forward_rounded, size: 16, color: LabColors.muted),
          ],
        ),
      ),
    ),
  );

  String _toolBadge(int id) => switch (id) {
    6 || 27 => 'ACI 318M · IQS · SI',
    25 => 'IQD · CSV · PDF',
    0 || 2 || 4 || 7 || 14 || 19 || 20 => 'SI · kN · m · MPa',
    1 || 23 => 'DXF · PDF',
    3 || 12 || 18 => 'IQS · ASTM',
    10 => 'PDF · Practice',
    _ => 'SI · PDF',
  };

  Widget _savedProjects() => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Text(
        _text('مشاريعي والحسابات الأخيرة', 'My Projects & Recent Calculations'),
        style: const TextStyle(fontSize: 19, fontWeight: FontWeight.w800),
      ),
      const SizedBox(height: 4),
      Text(
        _text(
          'تُحفظ المشاريع على هذا الجهاز فقط، دون الحاجة إلى حساب.',
          'Projects are stored on this device; no account is required.',
        ),
        style: TextStyle(color: LabColors.muted, fontSize: 11),
      ),
      const SizedBox(height: 10),
      FutureBuilder<List<SavedProject>>(
        future: _projects,
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return Text(
              _text(
                'تعذر تحميل المشاريع المحفوظة: ${snapshot.error}',
                'Could not load saved projects: ${snapshot.error}',
              ),
              style: TextStyle(color: LabColors.red),
            );
          }
          if (!snapshot.hasData) {
            return const LinearProgressIndicator();
          }
          final projects = snapshot.data!;
          if (projects.isEmpty) {
            return LabCard(
              child: Row(
                children: [
                  Icon(Icons.folder_open_rounded, color: LabColors.muted),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      _text(
                        'ستظهر مشاريعك هنا بعد اختيار «حفظ في مشاريعي» من أي أداة.',
                        'Saved work will appear here after choosing “Save to My Projects” in a tool.',
                      ),
                      style: TextStyle(color: LabColors.muted),
                    ),
                  ),
                ],
              ),
            );
          }
          return Column(
            children: [
              for (final project in projects.take(8))
                Card(
                  margin: const EdgeInsets.only(bottom: 7),
                  child: ListTile(
                    leading: Icon(
                      _toolForSavedProject(project.tool)?.icon ??
                          Icons.folder_rounded,
                      color: LabColors.teal,
                    ),
                    title: Text(project.name),
                    subtitle: Text(
                      '${_toolName(project.tool)} · ${project.savedAt.toLocal().toString().substring(0, 16)}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    onTap: () => widget.onOpenProject(project),
                    trailing: IconButton(
                      tooltip: _text('حذف المشروع', 'Delete project'),
                      onPressed: () async {
                        await deleteLocalProject(project.id);
                        if (mounted) {
                          setState(() => _projects = loadLocalProjects());
                        }
                      },
                      icon: Icon(Icons.delete_outline, color: LabColors.muted),
                    ),
                  ),
                ),
            ],
          );
        },
      ),
    ],
  );

  EngineeringTool? _toolForSavedProject(String tool) {
    final id = switch (tool) {
      'beam_solver' => 0,
      'aci_design' => 6,
      'survey_soil' => 24,
      'construction_materials' => 3,
      'site_reports' => 26,
      _ => -1,
    };
    for (final item in engineeringTools) {
      if (item.id == id) return item;
    }
    return null;
  }

  String _toolName(String key) {
    final tool = _toolForSavedProject(key);
    return tool == null ? key : (widget.isArabic ? tool.ar : tool.en);
  }

  Widget _standardsPanel() => LabCard(
    child: Row(
      children: [
        Icon(Icons.verified_rounded, color: LabColors.amber, size: 25),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                _text(
                  'مراجع ومعايير هندسية',
                  'Engineering Standards & References',
                ),
                style: const TextStyle(fontWeight: FontWeight.w800),
              ),
              const SizedBox(height: 5),
              Text(
                'IQS No. 5 · IQS No. 25 · IQS No. 45 · ACI 318M · ACI 305R · ASTM',
                style: TextStyle(color: LabColors.muted, fontSize: 11),
              ),
            ],
          ),
        ),
        IconButton(
          tooltip: _text('عرض التفاصيل', 'View details'),
          onPressed: widget.onShowStandards,
          icon: const Icon(Icons.open_in_new_rounded),
        ),
      ],
    ),
  );

  Widget _footer() => Padding(
    padding: const EdgeInsets.symmetric(vertical: 12),
    child: Wrap(
      alignment: WrapAlignment.spaceBetween,
      crossAxisAlignment: WrapCrossAlignment.center,
      runSpacing: 8,
      children: [
        Text(
          'BEAM CIVIL LAB · SI Metric · Free for everyone',
          style: TextStyle(color: LabColors.muted, fontSize: 10),
        ),
        Wrap(
          spacing: 2,
          children: [
            TextButton(
              onPressed: () => widget.onStageChanged(0),
              child: Text(_text('مساحات العمل', 'Workspaces')),
            ),
            TextButton(
              onPressed: () => widget.onSelectTool(0),
              child: Text(_text('الأدوات', 'Tools')),
            ),
            TextButton(
              onPressed: widget.onShowStandards,
              child: Text(_text('المراجع', 'References')),
            ),
          ],
        ),
      ],
    ),
  );

  Widget _badge(String label) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
    decoration: BoxDecoration(
      color: LabColors.teal.withValues(alpha: .09),
      border: Border.all(color: LabColors.teal.withValues(alpha: .2)),
      borderRadius: BorderRadius.circular(20),
    ),
    child: Text(
      label,
      style: TextStyle(
        color: LabColors.teal,
        fontSize: 9,
        fontWeight: FontWeight.w700,
      ),
    ),
  );
}
