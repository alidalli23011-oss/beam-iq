import 'dart:convert';
import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'beam_language.dart';
import 'lab_theme.dart';
import 'screens/about_screen.dart';
import 'screens/structural_lab_screen.dart';
import 'screens/section_properties_screen.dart';
import 'screens/unit_converter_screen.dart';
import 'screens/mechanics_of_materials_screen.dart';
import 'screens/aci_design_screen.dart';
import 'screens/survey_soil_screen.dart';
import 'screens/curriculum_screen.dart';
import 'screens/exams_screen.dart';
import 'screens/lab_reports_screen.dart';
import 'screens/site_estimator_screen.dart';
import 'screens/boq_estimator_screen.dart';
import 'screens/steel_design_screen.dart';
import 'screens/fluids_hydraulics_screen.dart';
import 'screens/transportation_screen.dart';
import 'screens/cpm_screen.dart';
import 'screens/foundation_design_screen.dart';
import 'screens/footing_design_screen.dart';
import 'screens/frame_truss_analyzer_screen.dart';
import 'screens/statics_lab_screen.dart';
import 'screens/soil_mechanics_screen.dart';
import 'screens/site_engineer_toolkit_screen.dart';
import 'screens/cad_2d_studio_screen.dart';
import 'screens/structural_details_screen.dart';
import 'screens/construction_materials_lab_screen.dart';
import 'screens/direct_stiffness_beam_solver_screen.dart';
import 'screens/survey_workspace_screen.dart';
import 'screens/engineering_dashboard.dart';
import 'screens/drawing_workspace_screen.dart';
import 'screens/site_reports_screen.dart';
import 'screens/instant_code_iqs_screen.dart';
import 'screens/beam_ai_screen.dart';
import 'screens/iraqi_heritage_screen.dart';
import 'widgets/beam_logo.dart';
import 'utils/local_projects.dart';
import 'utils/navigation_history_controller.dart';
import 'utils/workspace_data.dart';

String _sectionLabel(String arabic, bool isArabic) {
  if (isArabic) {
    return arabic.replaceAllMapped(
      RegExp(r'\([A-Za-z0-9][A-Za-z0-9 &.,/-]*\)'),
      (match) => '\u200E${match[0]}\u200E',
    );
  }
  return const {
        'محلل العتبات': 'Beam Solver',
        'استوديو الرسم': 'Comprehensive Engineering Drawing Lab',
        'مختبر الرسم الهندسي الشامل (5 تبويبات + AutoCAD DXF)':
            'Comprehensive Engineering Drawing Lab · AutoCAD DXF',
        'خواص المقاطع': 'Section Properties',
        'مختبر مقاومة المواد ودائرة مور': 'Mechanics of Materials',
        'مختبر المساحة والتربة': 'Surveying and Soil Lab',
        'مختبر المساحة الهندسية (Surveying & Geomatics Lab)':
            'Surveying & Geomatics Lab',
        'مصمم الخرسانة المسلحة (RC Design — ACI 318M)': 'RC Design · ACI 318M',
        'مختبر الخرسانة 3D': '3D Concrete Lab',
        'محول الوحدات': 'Unit Converter',
        'خارطة المناهج': 'Curriculum Map',
        'بنك الاختبارات': 'Exam Bank',
        'عن المختبر': 'About BEAM',
        'مختبر الفحوصات والمواصفة العراقية': 'Materials Testing · IQS',
        'مختبر مواد البناء العملي (Construction Materials Lab)':
            'Construction Materials Lab',
        'حاسبة الكميات الميدانية': 'Site Quantity Estimator',
        'مُخمّن الكميات والتكاليف': 'BOQ & Cost Estimator',
        'مُولّد المذكرات وطلبات الاستلام (Site Reports & IR Generator)':
            'Site Reports & IR Generator',
        'مختبر المنشآت الفولاذية AISC': 'Steel Design · AISC',
        'مختبر الموائع والهيدروليك': 'Fluids and Hydraulics',
        'مختبر الطرق والمواصلات': 'Transportation Lab',
        'مختبر الإدارة الهندسية CPM': 'Engineering Management · CPM',
        'مصنف التربة ومنحنى الرص': 'Soil Classification and Compaction',
        'مختبر الميكانيك الهندسي (Statics)': 'Engineering Statics',
        'هندسة الأسس وقابلية التحمل': 'Foundation Engineering',
        'تصميم الأسس المنفصلة والمشتركة': 'Footing Design · ACI 318M / SBC 304',
        'محلل الإطارات والجمالونات 2D': '2D Frame & Truss Analyzer (DSM)',
        'حقيبة مهندس الموقع (Site Engineer Toolkit)': 'Site Engineer Toolkit',
        'استوديو الأوتوكاد المصغر (2D CAD & DXF Studio)':
            '2D CAD and DXF Studio',
        'تفاصيل التسليح القياسية': 'Standard Structural Details',
        'المساعد الفوري للأكواد والمواصفات (Instant Code & IQS Checker)':
            'Instant Code & IQS Checker',
        'مساعد بِيم الهندسي الذكي (BEAM AI)': 'BEAM AI Engineering Assistant',
        'الهندسة الإنشائية التراثية العراقية':
            'Iraqi Heritage Structural Engineering',
      }[arabic] ??
      arabic;
}

String _stageLabel(int stage, bool isArabic) {
  if (isArabic) {
    return switch (stage) {
      1 => 'المرحلة الأولى',
      2 => 'المرحلة الثانية',
      3 => 'المرحلة الثالثة',
      4 => 'المرحلة الرابعة',
      23 => 'المرحلتان الثانية والثالثة',
      34 => 'المرحلتان الثالثة والرابعة',
      45 => 'المهندس الميداني · المرحلة الرابعة',
      5 => 'المهندس الميداني',
      _ => 'متاح دائماً',
    };
  }
  return switch (stage) {
    1 => 'Stage 1',
    2 => 'Stage 2',
    3 => 'Stage 3',
    4 => 'Stage 4',
    23 => 'Stages 2 and 3',
    34 => 'Stages 3 and 4',
    45 => 'Field engineer · Stage 4',
    5 => 'Field engineer',
    _ => 'Always available',
  };
}

bool _isAvailableAtStage(int toolStage, int selectedStage) {
  if (selectedStage == 0 || toolStage == 0) return true;
  if (toolStage == 45) return selectedStage == 4 || selectedStage == 5;
  if (selectedStage == 5) return false;
  if (toolStage == 23) return selectedStage == 2 || selectedStage == 3;
  if (toolStage == 34) return selectedStage == 3 || selectedStage == 4;
  return toolStage == selectedStage;
}

void main() => runApp(const CivilLabApp());

class CivilLabApp extends StatefulWidget {
  const CivilLabApp({super.key});

  @override
  State<CivilLabApp> createState() => _CivilLabAppState();
}

class _CivilLabAppState extends State<CivilLabApp> {
  static const _themeKey = 'beam_iq_official_light_mode';
  static const _languageKey = 'beam_iq_language';
  bool _lightMode = false;
  bool _isArabic = true;

  @override
  void initState() {
    super.initState();
    _restoreTheme();
  }

  Future<void> _restoreTheme() async {
    final preferences = await SharedPreferences.getInstance();
    if (!mounted) return;
    setState(() {
      _lightMode = preferences.getBool(_themeKey) ?? false;
      _isArabic = preferences.getString(_languageKey) != 'en';
      LabColors.lightMode = _lightMode;
    });
  }

  Future<void> _toggleTheme() async {
    final nextMode = !_lightMode;
    setState(() {
      _lightMode = nextMode;
      LabColors.lightMode = nextMode;
    });
    await (await SharedPreferences.getInstance()).setBool(_themeKey, nextMode);
  }

  Future<void> _toggleLanguage() async {
    final nextLanguage = !_isArabic;
    setState(() => _isArabic = nextLanguage);
    await (await SharedPreferences.getInstance()).setString(
      _languageKey,
      nextLanguage ? 'ar' : 'en',
    );
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: _isArabic
          ? 'بِيم | Beam - مختبر الهندسة المدنية'
          : 'BEAM | Civil Engineering Lab',
      debugShowCheckedModeBanner: false,
      theme: labThemeFor(light: _lightMode),
      locale: Locale(_isArabic ? 'ar' : 'en'),
      supportedLocales: const [Locale('ar'), Locale('en')],
      localizationsDelegates: GlobalMaterialLocalizations.delegates,
      themeAnimationDuration: Duration.zero,
      scrollBehavior: const _SmoothScrollBehavior(),
      home: CivilLabHome(
        lightMode: _lightMode,
        isArabic: _isArabic,
        onToggleTheme: _toggleTheme,
        onToggleLanguage: _toggleLanguage,
      ),
    );
  }
}

class _SmoothScrollBehavior extends MaterialScrollBehavior {
  const _SmoothScrollBehavior();

  @override
  ScrollPhysics getScrollPhysics(BuildContext context) =>
      const ClampingScrollPhysics(parent: AlwaysScrollableScrollPhysics());

  @override
  Widget buildOverscrollIndicator(
    BuildContext context,
    Widget child,
    ScrollableDetails details,
  ) {
    return child;
  }
}

class CivilLabHome extends StatefulWidget {
  const CivilLabHome({
    super.key,
    required this.lightMode,
    required this.isArabic,
    required this.onToggleTheme,
    required this.onToggleLanguage,
  });

  final bool lightMode;
  final bool isArabic;
  final VoidCallback onToggleTheme;
  final VoidCallback onToggleLanguage;

  @override
  State<CivilLabHome> createState() => _CivilLabHomeState();
}

class _CivilLabHomeState extends State<CivilLabHome> {
  int _section = -1;
  int _stage = 0;
  int _routeRevision = 0;
  SavedProject? _pendingProject;
  final Map<int, int> _subpageSelections = {};
  Map<String, Object?>? _aciRestoreWorkspace;
  int _aciRestoreTab = 0;
  double? _designPositiveMoment;
  double? _designNegativeMoment;
  double? _designShear;
  late final NavigationHistoryController _navigationHistory =
      NavigationHistoryController(
        arabicHomeLabel: 'الرئيسية',
        englishHomeLabel: 'Home',
        restoreHome: _restoreDashboard,
      );
  static const _savedKey = 'civil_lab_saved_calculations';

  @override
  void initState() {
    super.initState();
    try {
      final project = workspaceFromCurrentUrl();
      final projectTool = project?['tool'];
      if (projectTool is String) {
        _section = _sectionForProject(projectTool);
        if (_section >= 0) {
          final section = _section;
          _navigationHistory.push(
            arabicLabel: _sections[section].$1,
            englishLabel: _sectionLabel(_sections[section].$1, false),
            restore: () => _restoreSection(section),
          );
        }
      }
    } on FormatException catch (error) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Invalid project link: ${error.message}')),
        );
      });
    }
  }

  void _restoreDashboard() {
    setState(() {
      _section = -1;
      _pendingProject = null;
      _subpageSelections.clear();
      _routeRevision++;
    });
  }

  void _restoreSection(
    int section, {
    SavedProject? project,
    int? subpageSelection,
  }) {
    setState(() {
      _section = section;
      _pendingProject = project;
      if (subpageSelection == null) {
        _subpageSelections.remove(section);
        if (section == 6) _aciRestoreTab = 0;
      } else {
        _subpageSelections[section] = subpageSelection;
        if (section == 6) _aciRestoreTab = subpageSelection;
      }
      _routeRevision++;
    });
  }

  void _navigateToSection(int section, {SavedProject? project}) {
    if (section < 0 || section >= _sections.length) return;
    if (_section == section && _pendingProject?.id == project?.id) return;
    if (section == 6 && _section != 6) {
      _aciRestoreWorkspace = null;
      _aciRestoreTab = 0;
    }
    _subpageSelections.remove(section);
    final title = _sections[section].$1;
    _navigationHistory.push(
      arabicLabel: title,
      englishLabel: _sectionLabel(title, false),
      restore: () => _restoreSection(section, project: project),
      replaceFrom: 1,
    );
    setState(() {
      _section = section;
      _pendingProject = project;
      _routeRevision++;
    });
  }

  void _openAci3d(Map<String, Object?> workspace, int tabIndex) {
    _aciRestoreWorkspace = workspace;
    _aciRestoreTab = tabIndex;
    _navigateToSection(7);
  }

  void _recordSubpage(
    String arabicLabel,
    String englishLabel,
    int selection,
    NavigationRestoreCallback restore,
  ) {
    final section = _section;
    final project = _pendingProject;
    final current = _navigationHistory.entries.last;
    if (current.arabicLabel == arabicLabel &&
        current.englishLabel == englishLabel &&
        _subpageSelections[section] == selection) {
      return;
    }
    final routeRevision = _routeRevision;
    _subpageSelections[section] = selection;
    _navigationHistory.push(
      arabicLabel: arabicLabel,
      englishLabel: englishLabel,
      replaceFrom: 2,
      restore: () {
        if (_routeRevision != routeRevision || _section != section) {
          _restoreSection(
            section,
            project: project,
            subpageSelection: selection,
          );
        } else {
          _subpageSelections[section] = selection;
          restore();
        }
      },
    );
    setState(() {});
  }

  void _stepBack() {
    if (_navigationHistory.canGoBack) _navigationHistory.stepBack();
  }

  void _goHome() => _navigationHistory.goTo(0);

  static const _sections = <(String, IconData, int, String)>[
    ('محلل العتبات', Icons.show_chart_rounded, 1, 'المرحلة الأولى'),
    (
      'مختبر الرسم الهندسي الشامل (5 تبويبات + AutoCAD DXF)',
      Icons.draw_rounded,
      1,
      'المرحلة الأولى',
    ),
    ('خواص المقاطع', Icons.category_rounded, 1, 'المرحلة الأولى'),
    (
      'مختبر مواد البناء العملي (Construction Materials Lab)',
      Icons.science_rounded,
      1,
      'المرحلة الأولى',
    ),
    (
      'مختبر مقاومة المواد ودائرة مور',
      Icons.scatter_plot_rounded,
      2,
      'المرحلة الثانية',
    ),
    ('مختبر المساحة والتربة', Icons.terrain_rounded, 2, 'المرحلة الثانية'),
    (
      'مصمم الخرسانة المسلحة (RC Design — ACI 318M)',
      Icons.foundation_rounded,
      34,
      'المرحلتان الثالثة والرابعة',
    ),
    ('مختبر الخرسانة 3D', Icons.view_in_ar_rounded, 4, 'المرحلة الرابعة'),
    ('محول الوحدات', Icons.swap_horiz_rounded, 0, 'متاح دائماً'),
    ('خارطة المناهج', Icons.map_rounded, 0, 'متاح دائماً'),
    ('بنك الاختبارات', Icons.quiz_rounded, 0, 'متاح دائماً'),
    ('عن المختبر', Icons.info_outline_rounded, 0, 'متاح دائماً'),
    (
      'مختبر الفحوصات والمواصفة العراقية',
      Icons.science_rounded,
      23,
      'المرحلة الثانية والثالثة',
    ),
    (
      'حاسبة الكميات الميدانية',
      Icons.construction_rounded,
      4,
      'المرحلة الرابعة',
    ),
    (
      'مختبر المنشآت الفولاذية AISC',
      Icons.apartment_rounded,
      4,
      'المرحلة الرابعة',
    ),
    (
      'مختبر الموائع والهيدروليك',
      Icons.water_drop_rounded,
      23,
      'المرحلة الثانية والثالثة',
    ),
    ('مختبر الطرق والمواصلات', Icons.add_road_rounded, 4, 'المرحلة الرابعة'),
    ('مختبر الإدارة الهندسية CPM', Icons.schema_rounded, 3, 'المرحلة الثالثة'),
    ('مصنف التربة ومنحنى الرص', Icons.terrain_rounded, 3, 'المرحلة الثالثة'),
    (
      'مختبر الميكانيك الهندسي (Statics)',
      Icons.architecture_rounded,
      1,
      'المرحلة الأولى',
    ),
    (
      'هندسة الأسس وقابلية التحمل',
      Icons.foundation_rounded,
      4,
      'المرحلة الرابعة',
    ),
    (
      'حقيبة مهندس الموقع (Site Engineer Toolkit)',
      Icons.construction_rounded,
      0,
      'متاح دائماً',
    ),
    (
      'استوديو الأوتوكاد المصغر (2D CAD & DXF Studio)',
      Icons.draw_rounded,
      0,
      'متاح دائماً',
    ),
    ('تفاصيل التسليح القياسية', Icons.architecture_rounded, 0, 'متاح دائماً'),
    (
      'مختبر المساحة الهندسية (Surveying & Geomatics Lab)',
      Icons.map_rounded,
      2,
      'المرحلة الثانية',
    ),
    (
      'مُخمّن الكميات والتكاليف',
      Icons.request_quote_rounded,
      4,
      'المهندس الميداني · المرحلة الرابعة',
    ),
    (
      'مُولّد المذكرات وطلبات الاستلام (Site Reports & IR Generator)',
      Icons.assignment_turned_in_rounded,
      45,
      'المهندس الميداني · المرحلة الرابعة',
    ),
    (
      'المساعد الفوري للأكواد والمواصفات (Instant Code & IQS Checker)',
      Icons.rule_folder_rounded,
      45,
      'المهندس الميداني · المرحلة الرابعة',
    ),
    (
      'تصميم الأسس المنفصلة والمشتركة',
      Icons.foundation_rounded,
      4,
      'المرحلة الرابعة',
    ),
    (
      'محلل الإطارات والجمالونات 2D',
      Icons.account_tree_rounded,
      23,
      'المرحلتان الثانية والثالثة',
    ),
    (
      'مساعد بِيم الهندسي الذكي (BEAM AI)',
      Icons.auto_awesome_rounded,
      0,
      'متاح دائماً',
    ),
    (
      'الهندسة الإنشائية التراثية العراقية',
      Icons.account_balance_rounded,
      0,
      'متاح دائماً',
    ),
  ];

  List<(String, IconData, int, String)> get _visibleSections {
    return _sections.where((section) {
      final index = _sections.indexOf(section);
      if (index == 5 || index == 22) return false;
      if (_stage == 5) {
        return const {12, 13, 15, 16, 18, 21, 24, 25, 26, 27}.contains(index);
      }
      return _isAvailableAtStage(section.$3, _stage);
    }).toList();
  }

  Widget get _body => switch (_section) {
    -1 => EngineeringDashboard(
      key: const ValueKey('engineering-dashboard'),
      isArabic: widget.isArabic,
      selectedStage: _stage,
      onStageChanged: (stage) => setState(() {
        _stage = stage;
        _section = -1;
      }),
      onSelectTool: _navigateToSection,
      onOpenProject: _openSavedProject,
      onShowStandards: _showStandards,
    ),
    0 => DirectStiffnessBeamSolverPage(
      key: ValueKey('beam-workspace-${_pendingProject?.id ?? 'new'}'),
      initialWorkspace: _pendingProject?.tool == 'beam_solver'
          ? _pendingProject!.data
          : null,
      onDesign: (positive, negative, shear) {
        setState(() {
          _designPositiveMoment = positive;
          _designNegativeMoment = negative;
          _designShear = shear;
        });
        _navigateToSection(6);
      },
    ),
    1 => DrawingWorkspaceScreen(
      initialSelection: _subpageSelections[1] ?? 0,
      onNavigation: _recordSubpage,
    ),
    2 => SectionPropertiesPage(),
    3 => ConstructionMaterialsLabScreen(
      key: ValueKey('materials-workspace-${_pendingProject?.id ?? 'new'}'),
      initialWorkspace: _pendingProject?.tool == 'construction_materials'
          ? _pendingProject!.data
          : null,
      initialTabIndex: _subpageSelections[3],
      onNavigation: _recordSubpage,
      onOpenHeritage: () => _navigateToSection(31),
    ),
    4 => MechanicsOfMaterialsScreen(),
    5 => SurveySoilScreen(
      key: ValueKey('survey-workspace-${_pendingProject?.id ?? 'new'}'),
      initialWorkspace: _pendingProject?.tool == 'survey_soil'
          ? _pendingProject!.data
          : null,
    ),
    24 => SurveyWorkspaceScreen(
      key: ValueKey('survey-geomatics-${_pendingProject?.id ?? 'new'}'),
      initialLevelingWorkspace: _pendingProject?.tool == 'survey_soil'
          ? _pendingProject!.data
          : null,
      initialTabIndex: _subpageSelections[24],
      onNavigation: _recordSubpage,
    ),
    25 => BoqEstimatorScreen(
      key: ValueKey('boq-workspace-${_pendingProject?.id ?? 'new'}'),
      initialWorkspace: _pendingProject?.tool == 'boq_estimator'
          ? _pendingProject!.data
          : null,
    ),
    26 => SiteReportsScreen(
      key: ValueKey('site-reports-${_pendingProject?.id ?? 'new'}'),
      initialWorkspace: _pendingProject?.tool == 'site_reports'
          ? _pendingProject!.data
          : null,
    ),
    6 => AciDesignScreen(
      key: ValueKey('aci-workspace-${_pendingProject?.id ?? 'new'}'),
      initialWorkspace:
          _aciRestoreWorkspace ??
          (_pendingProject?.tool == 'aci_design'
              ? _pendingProject!.data
              : null),
      initialTabIndex: _subpageSelections[6] ?? _aciRestoreTab,
      initialPositiveMoment: _designPositiveMoment,
      initialNegativeMoment: _designNegativeMoment,
      initialShear: _designShear,
      onOpen3d: _openAci3d,
      onOpenFooting: () => _navigateToSection(28),
      onNavigation: _recordSubpage,
    ),
    7 => StructuralLabScreen(),
    8 => UnitConverterPage(),
    9 => CurriculumScreen(),
    10 => ExamsScreen(),
    12 => LabReportsScreen(
      initialTabIndex: _subpageSelections[12] ?? 1,
      onNavigation: _recordSubpage,
    ),
    13 => SiteEstimatorScreen(),
    14 => SteelDesignScreen(),
    15 => FluidsHydraulicsScreen(),
    16 => TransportationScreen(),
    17 => CpmScreen(),
    18 => SoilMechanicsScreen(),
    19 => StaticsLabScreen(),
    20 => FoundationDesignScreen(),
    21 => SiteEngineerToolkitScreen(
      initialTabIndex: _subpageSelections[21] ?? 0,
      onNavigation: _recordSubpage,
    ),
    22 => Cad2DStudioScreen(),
    23 => StructuralDetailsScreen(),
    27 => InstantCodeIqsScreen(
      key: ValueKey('instant-code-iqs-${_pendingProject?.id ?? 'new'}'),
      isArabic: widget.isArabic,
      initialWorkspace: _pendingProject?.tool == 'instant_code_iqs'
          ? _pendingProject!.data
          : null,
    ),
    28 => const FootingDesignScreen(),
    29 => const FrameTrussAnalyzerScreen(),
    30 => const BeamAiScreen(),
    31 => const IraqiHeritageScreen(),
    _ => AboutPage(),
  };

  int get _mobileDestination => switch (_section) {
    21 => 1,
    8 => 2,
    9 => 3,
    10 => 4,
    _ => 0,
  };

  static int _sectionForProject(String tool) => switch (tool) {
    'beam_solver' => 0,
    'aci_design' => 6,
    'survey_soil' => 24,
    'construction_materials' => 3,
    'site_toolkit' => 21,
    'site_estimator' => 13,
    'boq_estimator' => 25,
    'site_reports' => 26,
    'instant_code_iqs' => 27,
    _ => -1,
  };

  void _openSavedProject(SavedProject project) {
    final section = _sectionForProject(project.tool);
    if (section < 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            widget.isArabic
                ? 'هذا المشروع مرتبط بأداة غير مدعومة حالياً.'
                : 'This project belongs to an unsupported tool.',
          ),
        ),
      );
      return;
    }
    _navigateToSection(section, project: project);
  }

  void _selectStage(int stage) {
    _navigationHistory.goTo(0);
    setState(() {
      _stage = stage;
      _section = -1;
      _pendingProject = null;
    });
  }

  Future<void> _showStandards() {
    final size = MediaQuery.sizeOf(context);
    final isMobile = size.width < 600;
    return showDialog<void>(
      context: context,
      builder: (dialogContext) => Dialog(
        insetPadding: EdgeInsets.symmetric(
          horizontal: isMobile ? 12 : 32,
          vertical: isMobile ? 16 : 32,
        ),
        backgroundColor: LabColors.surface,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: BorderSide(color: LabColors.border),
        ),
        child: SizedBox(
          width: math.min(size.width - (isMobile ? 24 : 64), 760),
          height: math.min(size.height - (isMobile ? 32 : 64), 780),
          child: Column(
            children: [
              Padding(
                padding: EdgeInsets.fromLTRB(isMobile ? 16 : 22, 16, 12, 8),
                child: Row(
                  children: [
                    Icon(Icons.verified_rounded, color: LabColors.teal),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        widget.isArabic
                            ? 'المراجع والمواصفات المعتمدة'
                            : 'Standards & References',
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                    IconButton(
                      tooltip: widget.isArabic ? 'إغلاق' : 'Close',
                      onPressed: () => Navigator.pop(dialogContext),
                      icon: const Icon(Icons.close_rounded),
                    ),
                  ],
                ),
              ),
              Divider(height: 1, color: LabColors.border),
              Expanded(
                child: SingleChildScrollView(
                  padding: EdgeInsets.symmetric(
                    horizontal: isMobile ? 14 : 22,
                    vertical: 14,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      _StandardGroup(
                        title: widget.isArabic
                            ? 'المواصفات القياسية العراقية (IQS)'
                            : 'Iraqi Quality Standards (IQS)',
                        icon: Icons.flag_rounded,
                        references: [
                          _StandardReference(
                            code: 'IQS No. 5',
                            title: widget.isArabic
                                ? 'الإسمنت البورتلاندي'
                                : 'Portland cement',
                            scope: widget.isArabic
                                ? 'فحوصات النعومة وزمن الشك ومقاومة الإسمنت.'
                                : 'Fineness, setting-time, and cement-strength tests.',
                            tools: widget.isArabic
                                ? 'مختبر مواد البناء العملي؛ مختبر الفحوصات والمواصفة العراقية.'
                                : 'Construction Materials Lab; Materials Testing · IQS.',
                          ),
                          _StandardReference(
                            code: 'IQS No. 25',
                            title: widget.isArabic
                                ? 'الطابوق البنائي المصنوع من الطين'
                                : 'Clay Building Bricks',
                            scope: widget.isArabic
                                ? 'تصنيف الفئات أ، ب، ج وفحوصات مقاومة الانضغاط والتزهر.'
                                : 'Classes A, B, and C; compressive-strength and efflorescence tests.',
                            tools: widget.isArabic
                                ? 'مختبر الفحوصات والمواصفة العراقية؛ المساعد الفوري للأكواد والمواصفات.'
                                : 'Materials Testing · IQS; Instant Code & IQS Checker.',
                          ),
                          _StandardReference(
                            code: 'IQS No. 45',
                            title: widget.isArabic
                                ? 'الركام من المصادر الطبيعية للخرسانة والبناء'
                                : 'Natural-source aggregates for concrete and building',
                            scope: widget.isArabic
                                ? 'التدرج المنخلي وحدود الكبريتات SO₃ للركام.'
                                : 'Sieve grading and sulfate (SO₃) limits for aggregates.',
                            tools: widget.isArabic
                                ? 'مختبر مواد البناء العملي؛ المساعد الفوري للأكواد والمواصفات.'
                                : 'Construction Materials Lab; Instant Code & IQS Checker.',
                          ),
                          _StandardReference(
                            code: 'IQS No. 1703',
                            title: widget.isArabic
                                ? 'الماء المستخدم في خلط ومعالجة الخرسانة'
                                : 'Water for Making Concrete',
                            scope: widget.isArabic
                                ? 'متطلبات الماء المستخدم في خلط الخرسانة ومعالجتها.'
                                : 'Requirements for water used in concrete mixing and curing.',
                            tools: widget.isArabic
                                ? 'مختبر مواد البناء العملي؛ مختبر الفحوصات والمواصفة العراقية.'
                                : 'Construction Materials Lab; Materials Testing · IQS.',
                          ),
                          _StandardReference(
                            code: 'SCRB',
                            title: widget.isArabic
                                ? 'مواصفات الهيئة العامة للطرق والجسور العراقية'
                                : 'State Commission of Roads and Bridges, Iraq',
                            scope: widget.isArabic
                                ? 'تصميم الخلطات الإسفلتية ومتطلبات طبقات التبليط.'
                                : 'Asphalt-mixture design and pavement-layer requirements.',
                            tools: widget.isArabic
                                ? 'مختبر الطرق والمواصلات.'
                                : 'Transportation Engineering.',
                          ),
                        ],
                      ),
                      const SizedBox(height: 14),
                      _StandardGroup(
                        title: widget.isArabic
                            ? 'كودات الخرسانة الأمريكية (ACI)'
                            : 'American Concrete Institute Codes (ACI)',
                        icon: Icons.foundation_rounded,
                        references: [
                          _StandardReference(
                            code: 'ACI 318M',
                            title: widget.isArabic
                                ? 'متطلبات كود البناء للخرسانة الإنشائية'
                                : 'Building Code Requirements for Structural Concrete',
                            scope: widget.isArabic
                                ? 'تصميم المقاطع، الغطاء الخرساني، وتطوير ووصلات التسليح.'
                                : 'Section design, concrete cover, and reinforcement development and splices.',
                            tools: widget.isArabic
                                ? 'مصمم الخرسانة المسلحة؛ المساعد الفوري للأكواد والمواصفات.'
                                : 'Reinforced Concrete Design; Instant Code & IQS Checker.',
                          ),
                          _StandardReference(
                            code: 'ACI 305R',
                            title: widget.isArabic
                                ? 'دليل صب ومعالجة الخرسانة في الأجواء الحارة'
                                : 'Guide to Hot Weather Concreting',
                            scope: widget.isArabic
                                ? 'التخطيط والنقل والصب والمعالجة في ظروف الطقس الحار.'
                                : 'Planning, transporting, placing, and curing concrete in hot weather.',
                            tools: widget.isArabic
                                ? 'مختبر مواد البناء العملي؛ المساعد الفوري للأكواد والمواصفات.'
                                : 'Construction Materials Lab; Instant Code & IQS Checker.',
                          ),
                          _StandardReference(
                            code: 'ACI 211.1',
                            title: widget.isArabic
                                ? 'اختيار نسب خلطات الخرسانة الاعتيادية'
                                : 'Selecting Proportions for Normal, Heavyweight, and Mass Concrete',
                            scope: widget.isArabic
                                ? 'منهجية اختيار نسب الخلطات الخرسانية الاعتيادية.'
                                : 'Proportioning methodology for conventional concrete mixtures.',
                            tools: widget.isArabic
                                ? 'مختبر مواد البناء العملي.'
                                : 'Construction Materials Lab.',
                          ),
                        ],
                      ),
                      const SizedBox(height: 14),
                      _StandardGroup(
                        title: widget.isArabic
                            ? 'المواصفات الدولية والفحوصات (ASTM & AASHTO)'
                            : 'International Standards & Tests (ASTM & AASHTO)',
                        icon: Icons.public_rounded,
                        references: [
                          _StandardReference(
                            code: 'ASTM C33 · C39 · C143 · D1557',
                            title: widget.isArabic
                                ? 'المواصفات القياسية الأمريكية لفحوصات الخرسانة والركام والتربة (C33, C39, C143, D1557)'
                                : 'American standard specifications and test methods for concrete, aggregates, and soil',
                            scope: widget.isArabic
                                ? 'تدرج الركام (C33)، مقاومة انضغاط الخرسانة (C39)، هطول الخرسانة (C143)، وحدل التربة بروكتور المعدل (D1557).'
                                : 'Aggregate grading (C33), concrete compressive strength (C39), concrete slump (C143), and modified Proctor soil compaction (D1557).',
                            tools: widget.isArabic
                                ? 'مختبر الفحوصات والمواصفة العراقية؛ مصنف التربة ومنحنى الرص؛ المساعد الفوري للأكواد والمواصفات.'
                                : 'Materials Testing · IQS; Soil Classification & Compaction; Instant Code & IQS Checker.',
                          ),
                          _StandardReference(
                            code: 'AASHTO',
                            title: widget.isArabic
                                ? 'الجمعية الأمريكية لموظفي الطرق والنقل'
                                : 'American Association of State Highway and Transportation Officials',
                            scope: widget.isArabic
                                ? 'تصنيف التربة وتصميم الطرق ومنشآت النقل وفق المواصفة المعتمدة للمشروع.'
                                : 'Soil classification, highway design, and transportation infrastructure under the project-adopted standard.',
                            tools: widget.isArabic
                                ? 'مختبر الطرق والمواصلات؛ مصنف التربة ومنحنى الرص.'
                                : 'Transportation Engineering; Soil Classification & Compaction.',
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
              Container(
                width: double.infinity,
                margin: EdgeInsets.fromLTRB(
                  isMobile ? 14 : 22,
                  8,
                  isMobile ? 14 : 22,
                  4,
                ),
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: LabColors.amber.withValues(alpha: .10),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: LabColors.amber.withValues(alpha: .45),
                  ),
                ),
                child: Text(
                  widget.isArabic
                      ? 'تُستخدم هذه المراجع لأغراض التعليم والحسابات الهندسية الأولية، ويُرجى الرجوع دائماً إلى النسخ الرسمية المعتمدة في المشاريع التنفيذية.'
                      : 'These references are for education and preliminary engineering calculations. Always consult the official editions adopted for construction projects.',
                  style: TextStyle(
                    color: LabColors.text,
                    fontSize: 12,
                    height: 1.45,
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(12, 0, 12, 10),
                child: TextButton(
                  onPressed: () => Navigator.pop(dialogContext),
                  child: Text(widget.isArabic ? 'إغلاق' : 'Close'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _openMobileLabPicker() async {
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: LabColors.surface,
      barrierColor: Colors.black.withValues(alpha: .64),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        side: BorderSide(color: LabColors.border),
      ),
      builder: (context) => _MobileLabPicker(
        sections: _sections,
        selectedSection: _section,
        selectedStage: _stage,
        isArabic: widget.isArabic,
        onSelected: (section, stage) {
          _selectStage(stage);
          _navigateToSection(_sections.indexOf(section));
          Navigator.pop(context);
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return BeamLanguageScope(
      isArabic: widget.isArabic,
      child: Directionality(
        textDirection: widget.isArabic ? TextDirection.rtl : TextDirection.ltr,
        child: Scaffold(
          bottomNavigationBar: MediaQuery.sizeOf(context).width < 650
              ? NavigationBar(
                  key: const ValueKey('mobile-bottom-navigation'),
                  selectedIndex: _mobileDestination,
                  backgroundColor: LabColors.surface,
                  indicatorColor: LabColors.teal.withValues(alpha: .14),
                  labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
                  height: 68,
                  destinations: [
                    NavigationDestination(
                      key: ValueKey('mobile-destination-labs'),
                      icon: Icon(Icons.science_outlined),
                      selectedIcon: Icon(Icons.science_rounded),
                      label: widget.isArabic ? 'المختبرات' : 'Labs',
                    ),
                    NavigationDestination(
                      key: ValueKey('mobile-destination-toolkit'),
                      icon: Icon(Icons.construction_outlined),
                      selectedIcon: Icon(Icons.construction_rounded),
                      label: widget.isArabic ? 'حقيبة الموقع' : 'Site toolkit',
                    ),
                    NavigationDestination(
                      key: ValueKey('mobile-destination-units'),
                      icon: Icon(Icons.swap_horiz_rounded),
                      label: widget.isArabic ? 'الوحدات' : 'Units',
                    ),
                    NavigationDestination(
                      key: ValueKey('mobile-destination-curriculum'),
                      icon: Icon(Icons.map_outlined),
                      label: widget.isArabic ? 'المناهج' : 'Curriculum',
                    ),
                    NavigationDestination(
                      key: ValueKey('mobile-destination-exams'),
                      icon: Icon(Icons.quiz_outlined),
                      label: widget.isArabic ? 'الاختبارات' : 'Exams',
                    ),
                  ],
                  onDestinationSelected: (destination) {
                    if (destination == 0) {
                      _openMobileLabPicker();
                    } else {
                      _navigateToSection(switch (destination) {
                        1 => 21,
                        2 => 8,
                        3 => 9,
                        _ => 10,
                      });
                    }
                  },
                )
              : null,
          floatingActionButton: _section == 30
              ? null
              : FloatingActionButton(
                  tooltip: 'ورقة القوانين ودفتر الحسابات',
                  onPressed: _showStudentTools,
                  child: const Icon(Icons.menu_book_rounded),
                ),
          body: SafeArea(
            child: LayoutBuilder(
              builder: (context, constraints) {
                final showSidebar = constraints.maxWidth >= 1180;
                final isMobile = constraints.maxWidth < 650;
                return Row(
                  children: [
                    if (showSidebar)
                      _SideNavigation(
                        selectedIndex: _section < 0
                            ? -1
                            : _visibleSections.indexOf(_sections[_section]),
                        sections: _visibleSections,
                        onSelected: (item) =>
                            _navigateToSection(_sections.indexOf(item)),
                        stage: _stage,
                        onStageChanged: _selectStage,
                        isArabic: widget.isArabic,
                      ),
                    Expanded(
                      child: Column(
                        children: [
                          if (isMobile)
                            _MobileHeader(
                              stage: _stage,
                              onOpenLabs: _openMobileLabPicker,
                              onStageChanged: _selectStage,
                              lightMode: widget.lightMode,
                              onToggleTheme: widget.onToggleTheme,
                              isArabic: widget.isArabic,
                              onToggleLanguage: widget.onToggleLanguage,
                              onHome: _goHome,
                              onBack: _stepBack,
                              canGoBack: _navigationHistory.canGoBack,
                              onStandards: _showStandards,
                            )
                          else if (!showSidebar)
                            Padding(
                              padding: const EdgeInsetsDirectional.fromSTEB(
                                12,
                                6,
                                12,
                                0,
                              ),
                              child: DropdownButtonFormField<int>(
                                initialValue: _stage,
                                isExpanded: true,
                                decoration: InputDecoration(
                                  labelText: widget.isArabic
                                      ? 'فلتر المرحلة'
                                      : 'Filter by stage',
                                  isDense: true,
                                ),
                                items: [
                                  DropdownMenuItem(
                                    value: 0,
                                    child: Text(
                                      widget.isArabic ? 'الكل' : 'All',
                                    ),
                                  ),
                                  DropdownMenuItem(
                                    value: 1,
                                    child: Text(
                                      widget.isArabic
                                          ? 'المرحلة الأولى'
                                          : 'Stage 1',
                                    ),
                                  ),
                                  DropdownMenuItem(
                                    value: 2,
                                    child: Text(
                                      widget.isArabic
                                          ? 'المرحلة الثانية'
                                          : 'Stage 2',
                                    ),
                                  ),
                                  DropdownMenuItem(
                                    value: 3,
                                    child: Text(
                                      widget.isArabic
                                          ? 'المرحلة الثالثة'
                                          : 'Stage 3',
                                    ),
                                  ),
                                  DropdownMenuItem(
                                    value: 4,
                                    child: Text(
                                      widget.isArabic
                                          ? 'المرحلة الرابعة'
                                          : 'Stage 4',
                                    ),
                                  ),
                                  DropdownMenuItem(
                                    value: 5,
                                    child: Text(
                                      widget.isArabic
                                          ? 'المهندس الميداني'
                                          : 'Field engineer',
                                    ),
                                  ),
                                ],
                                onChanged: (value) {
                                  if (value != null) _selectStage(value);
                                },
                              ),
                            ),
                          if (!isMobile)
                            _NavigationBar(
                              selectedIndex: _section < 0
                                  ? -1
                                  : _visibleSections.indexOf(
                                      _sections[_section],
                                    ),
                              sections: _visibleSections,
                              showTabs: !showSidebar,
                              lightMode: widget.lightMode,
                              onToggleTheme: widget.onToggleTheme,
                              isArabic: widget.isArabic,
                              onToggleLanguage: widget.onToggleLanguage,
                              onHome: _goHome,
                              onBack: _stepBack,
                              canGoBack: _navigationHistory.canGoBack,
                              onStandards: _showStandards,
                              onSelected: (item) =>
                                  _navigateToSection(_sections.indexOf(item)),
                            ),
                          if (_navigationHistory.canGoBack)
                            _BreadcrumbBar(
                              entries: _navigationHistory.entries,
                              isArabic: widget.isArabic,
                              onSelected: _navigationHistory.goTo,
                            ),
                          Expanded(
                            child: PopScope<Object?>(
                              canPop: false,
                              onPopInvokedWithResult: (didPop, result) {
                                if (!didPop) _stepBack();
                              },
                              child: AnimatedSwitcher(
                                duration: const Duration(milliseconds: 260),
                                switchInCurve: Curves.easeOutCubic,
                                switchOutCurve: Curves.easeInCubic,
                                transitionBuilder: (child, animation) =>
                                    FadeTransition(
                                      opacity: animation,
                                      child: SlideTransition(
                                        position: Tween<Offset>(
                                          begin: const Offset(0, .018),
                                          end: Offset.zero,
                                        ).animate(animation),
                                        child: child,
                                      ),
                                    ),
                                child: KeyedSubtree(
                                  key: ValueKey((_section, _routeRevision)),
                                  child: _body,
                                ),
                              ),
                            ),
                          ),
                          Padding(
                            padding: const EdgeInsetsDirectional.fromSTEB(
                              12,
                              4,
                              12,
                              8,
                            ),
                            child: SelectableText(
                              widget.isArabic
                                  ? 'تطوير وبرمجة: علي محمد ثامر'
                                  : 'Developed & Programmed by Ali Mohammed Thamer',
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                color: LabColors.muted,
                                fontSize: 11,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                );
              },
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _showStudentTools() async {
    final nameController = TextEditingController();
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: LabColors.surface,
      builder: (context) => StatefulBuilder(
        builder: (context, setModalState) => SafeArea(
          child: Padding(
            padding: EdgeInsets.fromLTRB(
              20,
              20,
              20,
              20 + MediaQuery.viewInsetsOf(context).bottom,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Text(
                  'ورقة القوانين السريعة',
                  style: TextStyle(fontWeight: FontWeight.w800, fontSize: 18),
                ),
                const SizedBox(height: 10),
                Directionality(
                  textDirection: TextDirection.ltr,
                  child: Text(
                    'ΣF = 0  ·  ΣM = 0\n'
                    'σ = P/A  ·  σ = My/I  ·  τ = VQ/Ib\n'
                    'Mu = 1.2MD + 1.6ML  ·  qall = qu/FS\n'
                    'γconcrete = 24 kN/m³  ·  γsteel = 78 kN/m³',
                    style: TextStyle(
                      color: LabColors.teal,
                      fontFamily: 'JetBrainsMono',
                      height: 1.8,
                    ),
                  ),
                ),
                const SizedBox(height: 14),
                TextField(
                  controller: nameController,
                  decoration: const InputDecoration(
                    labelText: 'اسم المسألة للحفظ محلياً',
                  ),
                ),
                const SizedBox(height: 8),
                FilledButton.icon(
                  onPressed: () async {
                    if (nameController.text.trim().isEmpty) return;
                    final prefs = await SharedPreferences.getInstance();
                    final items = prefs.getStringList(_savedKey) ?? <String>[];
                    final toolName = _section < 0
                        ? (widget.isArabic ? 'لوحة القيادة' : 'Dashboard')
                        : _sections[_section].$1;
                    items.add(
                      jsonEncode({
                        'name': nameController.text.trim(),
                        'tool': toolName,
                        'savedAt': DateTime.now().toIso8601String(),
                      }),
                    );
                    await prefs.setStringList(_savedKey, items);
                    if (mounted) {
                      ScaffoldMessenger.of(this.context).showSnackBar(
                        const SnackBar(content: Text('تم حفظ المسألة محلياً')),
                      );
                    }
                    setModalState(() {});
                  },
                  icon: const Icon(Icons.save_rounded),
                  label: const Text('حفظ الحساب'),
                ),
                TextButton.icon(
                  onPressed: () async {
                    final prefs = await SharedPreferences.getInstance();
                    final items = prefs.getStringList(_savedKey) ?? <String>[];
                    if (!context.mounted) return;
                    await showDialog<void>(
                      context: context,
                      builder: (dialogContext) => AlertDialog(
                        title: const Text('دفتر حساباتي'),
                        content: items.isEmpty
                            ? const Text('لا توجد حسابات محفوظة بعد.')
                            : SizedBox(
                                width: 420,
                                child: ListView(
                                  shrinkWrap: true,
                                  children: [
                                    for (var i = 0; i < items.length; i++)
                                      ListTile(
                                        title: Text(
                                          (jsonDecode(items[i])
                                                  as Map<
                                                    String,
                                                    dynamic
                                                  >)['name']
                                              as String,
                                        ),
                                        subtitle: Text(
                                          (jsonDecode(items[i])
                                                  as Map<
                                                    String,
                                                    dynamic
                                                  >)['tool']
                                              as String,
                                        ),
                                        trailing: IconButton(
                                          icon: const Icon(
                                            Icons.delete_outline,
                                          ),
                                          onPressed: () async {
                                            items.removeAt(i);
                                            await prefs.setStringList(
                                              _savedKey,
                                              items,
                                            );
                                            if (dialogContext.mounted) {
                                              Navigator.pop(dialogContext);
                                            }
                                            setModalState(() {});
                                          },
                                        ),
                                      ),
                                  ],
                                ),
                              ),
                        actions: [
                          TextButton(
                            onPressed: () => Navigator.pop(dialogContext),
                            child: const Text('إغلاق'),
                          ),
                        ],
                      ),
                    );
                  },
                  icon: const Icon(Icons.bookmarks_outlined),
                  label: const Text('دفتر حساباتي المحفوظة'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
    nameController.dispose();
  }
}

class _BreadcrumbBar extends StatelessWidget {
  const _BreadcrumbBar({
    required this.entries,
    required this.isArabic,
    required this.onSelected,
  });

  final List<NavigationHistoryEntry> entries;
  final bool isArabic;
  final ValueChanged<int> onSelected;

  @override
  Widget build(BuildContext context) => Container(
    width: double.infinity,
    decoration: BoxDecoration(
      color: LabColors.surface,
      border: Border(bottom: BorderSide(color: LabColors.border)),
    ),
    child: SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsetsDirectional.fromSTEB(16, 5, 16, 5),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (var index = 0; index < entries.length; index++) ...[
            if (index > 0)
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 4),
                child: Icon(
                  isArabic
                      ? Icons.chevron_left_rounded
                      : Icons.chevron_right_rounded,
                  size: 18,
                  color: LabColors.muted,
                ),
              ),
            TextButton(
              key: ValueKey('breadcrumb-$index'),
              onPressed: () => onSelected(index),
              style: TextButton.styleFrom(
                minimumSize: const Size(0, 30),
                padding: const EdgeInsets.symmetric(horizontal: 4),
                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                foregroundColor: index == entries.length - 1
                    ? LabColors.teal
                    : LabColors.muted,
              ),
              child: Text(
                entries[index].labelFor(isArabic),
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: index == entries.length - 1
                      ? FontWeight.w800
                      : FontWeight.normal,
                ),
              ),
            ),
          ],
        ],
      ),
    ),
  );
}

class _MobileHeader extends StatelessWidget {
  const _MobileHeader({
    required this.stage,
    required this.onOpenLabs,
    required this.onStageChanged,
    required this.lightMode,
    required this.onToggleTheme,
    required this.isArabic,
    required this.onToggleLanguage,
    required this.onBack,
    required this.canGoBack,
    required this.onHome,
    required this.onStandards,
  });

  final int stage;
  final VoidCallback onOpenLabs;
  final ValueChanged<int> onStageChanged;
  final bool lightMode;
  final VoidCallback onToggleTheme;
  final bool isArabic;
  final VoidCallback onToggleLanguage;
  final VoidCallback onBack;
  final bool canGoBack;
  final VoidCallback onHome;
  final VoidCallback onStandards;

  @override
  Widget build(BuildContext context) {
    final compact = MediaQuery.sizeOf(context).width < 360;
    return Container(
      padding: const EdgeInsetsDirectional.fromSTEB(12, 8, 12, 10),
      decoration: BoxDecoration(
        color: LabColors.surface,
        border: Border(bottom: BorderSide(color: LabColors.border)),
      ),
      child: Column(
        children: [
          Row(
            children: [
              Icon(Icons.architecture_rounded, color: LabColors.teal),
              const SizedBox(width: 7),
              Expanded(
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: AlignmentDirectional.centerStart,
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        compact ? 'بِيم' : 'بِيم | BEAM',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontWeight: FontWeight.w800,
                          fontSize: 14,
                        ),
                      ),
                      const SizedBox(width: 6),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                        decoration: BoxDecoration(
                          color: LabColors.teal.withValues(alpha: .12),
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(color: LabColors.teal.withValues(alpha: .3)),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(Icons.wifi_off_rounded, size: 10, color: LabColors.teal),
                            const SizedBox(width: 3),
                            Text(
                              isArabic ? 'أوفلاين • PWA' : 'Offline • PWA',
                              style: TextStyle(
                                color: LabColors.teal,
                                fontSize: 9,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              IconButton(
                key: const ValueKey('theme-toggle'),
                constraints: const BoxConstraints.tightFor(
                  width: 40,
                  height: 44,
                ),
                padding: EdgeInsets.zero,
                tooltip: lightMode
                    ? 'التبديل إلى الوضع الليلي'
                    : 'التبديل إلى الوضع النهاري',
                onPressed: onToggleTheme,
                icon: AnimatedSwitcher(
                  duration: const Duration(milliseconds: 220),
                  child: Icon(
                    lightMode
                        ? Icons.dark_mode_rounded
                        : Icons.light_mode_rounded,
                    key: ValueKey(lightMode),
                  ),
                ),
              ),
              IconButton(
                key: const ValueKey('step-back'),
                tooltip: isArabic ? 'رجوع خطوة' : 'Back',
                onPressed: canGoBack ? onBack : null,
                icon: Icon(
                  isArabic
                      ? Icons.arrow_forward_rounded
                      : Icons.arrow_back_rounded,
                ),
              ),
              IconButton(
                key: const ValueKey('home-dashboard'),
                tooltip: isArabic ? 'الرئيسية' : 'Dashboard',
                onPressed: onHome,
                icon: const Icon(Icons.home_rounded),
              ),
              TextButton(
                key: const ValueKey('language-toggle'),
                onPressed: onToggleLanguage,
                style: TextButton.styleFrom(
                  minimumSize: const Size(68, 40),
                  padding: const EdgeInsets.symmetric(horizontal: 6),
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  foregroundColor: LabColors.teal,
                  backgroundColor: LabColors.teal.withValues(alpha: .1),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
                child: Directionality(
                  textDirection: TextDirection.ltr,
                  child: Text(isArabic ? 'AR | EN' : 'EN | AR'),
                ),
              ),
            ],
          ),
          const SizedBox(height: 7),
          Row(
            children: [
              FilledButton.tonalIcon(
                key: const ValueKey('open-mobile-labs'),
                onPressed: onOpenLabs,
                icon: const Icon(Icons.grid_view_rounded, size: 17),
                label: compact
                    ? const SizedBox.shrink()
                    : Text(isArabic ? 'المختبرات' : 'Labs'),
                style: FilledButton.styleFrom(
                  minimumSize: const Size(48, 44),
                  padding: const EdgeInsets.symmetric(horizontal: 5),
                  foregroundColor: LabColors.teal,
                  backgroundColor: LabColors.teal.withValues(alpha: .1),
                  textStyle: const TextStyle(fontSize: 11),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: DropdownButtonFormField<int>(
                  key: const ValueKey('mobile-stage-filter'),
                  initialValue: stage,
                  isExpanded: true,
                  decoration: InputDecoration(
                    labelText: isArabic
                        ? 'تصفية حسب المرحلة'
                        : 'Filter by stage',
                    prefixIcon: const Icon(Icons.filter_list_rounded),
                    isDense: true,
                  ),
                  items: [
                    DropdownMenuItem(
                      value: 0,
                      child: Text(isArabic ? 'الكل' : 'All'),
                    ),
                    for (var index = 1; index <= 4; index++)
                      DropdownMenuItem(
                        value: index,
                        child: Text(_stageLabel(index, isArabic)),
                      ),
                    DropdownMenuItem(
                      value: 5,
                      child: Text(_stageLabel(5, isArabic)),
                    ),
                  ],
                  onChanged: (value) {
                    if (value != null) onStageChanged(value);
                  },
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _MobileLabPicker extends StatefulWidget {
  const _MobileLabPicker({
    required this.sections,
    required this.selectedSection,
    required this.selectedStage,
    required this.isArabic,
    required this.onSelected,
  });

  final List<(String, IconData, int, String)> sections;
  final int selectedSection;
  final int selectedStage;
  final bool isArabic;
  final void Function((String, IconData, int, String), int) onSelected;

  @override
  State<_MobileLabPicker> createState() => _MobileLabPickerState();
}

class _MobileLabPickerState extends State<_MobileLabPicker> {
  final _search = TextEditingController();
  int _stage = 0;

  @override
  void initState() {
    super.initState();
    _stage = widget.selectedStage;
    _search.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  String _groupName((String, IconData, int, String) section) => section.$3 == 0
      ? (widget.isArabic ? 'أدوات متاحة دائماً' : 'Always available')
      : _stageLabel(section.$3, widget.isArabic);

  @override
  Widget build(BuildContext context) => DraggableScrollableSheet(
    initialChildSize: .86,
    minChildSize: .55,
    maxChildSize: .96,
    expand: false,
    builder: (context, scrollController) {
      final query = _search.text.trim().toLowerCase();
      final sections = widget.sections.where((section) {
        final toolIndex = widget.sections.indexOf(section);
        if (toolIndex == 5 || toolIndex == 22) return false;
        final stageMatches = _stage == 5
            ? const {0, 12, 13, 15, 16, 18, 21, 24, 25, 26}.contains(toolIndex)
            : _isAvailableAtStage(section.$3, _stage);
        return stageMatches &&
            (query.isEmpty ||
                _sectionLabel(
                  section.$1,
                  widget.isArabic,
                ).toLowerCase().contains(query) ||
                _stageLabel(
                  section.$3,
                  widget.isArabic,
                ).toLowerCase().contains(query));
      }).toList();
      final children = <Widget>[];
      String? previousGroup;
      for (final section in sections) {
        final group = _groupName(section);
        if (group != previousGroup) {
          children.add(
            Padding(
              padding: const EdgeInsetsDirectional.fromSTEB(14, 14, 14, 5),
              child: Text(
                group,
                style: TextStyle(
                  color: LabColors.amber,
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          );
          previousGroup = group;
        }
        children.add(
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8),
            child: Material(
              color: widget.selectedSection == widget.sections.indexOf(section)
                  ? LabColors.teal.withValues(alpha: .09)
                  : Colors.transparent,
              borderRadius: BorderRadius.circular(12),
              child: ListTile(
                minVerticalPadding: 8,
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 3,
                ),
                leading: Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: LabColors.teal.withValues(alpha: .1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(section.$2, color: LabColors.teal, size: 19),
                ),
                title: Text(
                  _sectionLabel(section.$1, widget.isArabic),
                  softWrap: true,
                  style: TextStyle(
                    fontSize: 13,
                    height: 1.35,
                    fontWeight:
                        widget.selectedSection ==
                            widget.sections.indexOf(section)
                        ? FontWeight.w700
                        : FontWeight.w500,
                  ),
                ),
                subtitle: Text(
                  _stageLabel(section.$3, widget.isArabic),
                  style: TextStyle(color: LabColors.muted, fontSize: 10),
                ),
                trailing:
                    widget.selectedSection == widget.sections.indexOf(section)
                    ? Icon(Icons.check_circle, color: LabColors.teal)
                    : Icon(Icons.chevron_left_rounded, color: LabColors.muted),
                onTap: () => widget.onSelected(section, _stage),
              ),
            ),
          ),
        );
      }

      return Column(
        children: [
          const SizedBox(height: 10),
          Container(
            width: 38,
            height: 4,
            decoration: BoxDecoration(
              color: LabColors.muted.withValues(alpha: .55),
              borderRadius: BorderRadius.circular(4),
            ),
          ),
          Padding(
            padding: const EdgeInsetsDirectional.fromSTEB(18, 12, 18, 6),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    widget.isArabic ? 'المختبرات والأدوات' : 'Labs and tools',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
                  ),
                ),
                IconButton(
                  tooltip: widget.isArabic ? 'إغلاق' : 'Close',
                  onPressed: () => Navigator.pop(context),
                  icon: const Icon(Icons.close_rounded),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsetsDirectional.fromSTEB(16, 0, 16, 8),
            child: TextField(
              key: const ValueKey('mobile-lab-search'),
              controller: _search,
              textInputAction: TextInputAction.search,
              decoration: InputDecoration(
                hintText: widget.isArabic
                    ? 'ابحث عن مختبر أو أداة...'
                    : 'Search labs and tools...',
                prefixIcon: const Icon(Icons.search_rounded),
                suffixIcon: _search.text.isEmpty
                    ? null
                    : IconButton(
                        tooltip: widget.isArabic ? 'مسح البحث' : 'Clear search',
                        onPressed: _search.clear,
                        icon: const Icon(Icons.close_rounded),
                      ),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsetsDirectional.fromSTEB(16, 0, 16, 6),
            child: DropdownButtonFormField<int>(
              key: const ValueKey('picker-stage-filter'),
              initialValue: _stage,
              isExpanded: true,
              decoration: InputDecoration(
                labelText: widget.isArabic ? 'المرحلة الدراسية' : 'Study stage',
                prefixIcon: Icon(Icons.filter_list_rounded),
              ),
              items: [
                DropdownMenuItem(
                  value: 0,
                  child: Text(widget.isArabic ? 'كل المراحل' : 'All stages'),
                ),
                DropdownMenuItem(
                  value: 1,
                  child: Text(_stageLabel(1, widget.isArabic)),
                ),
                DropdownMenuItem(
                  value: 2,
                  child: Text(_stageLabel(2, widget.isArabic)),
                ),
                DropdownMenuItem(
                  value: 3,
                  child: Text(_stageLabel(3, widget.isArabic)),
                ),
                DropdownMenuItem(
                  value: 4,
                  child: Text(_stageLabel(4, widget.isArabic)),
                ),
              ],
              onChanged: (value) {
                if (value != null) setState(() => _stage = value);
              },
            ),
          ),
          Expanded(
            child: sections.isEmpty
                ? Center(
                    child: Text(
                      widget.isArabic
                          ? 'لا توجد نتائج مطابقة.'
                          : 'No matching results.',
                      style: TextStyle(color: LabColors.muted),
                    ),
                  )
                : Scrollbar(
                    controller: scrollController,
                    thumbVisibility: true,
                    child: ListView(
                      controller: scrollController,
                      physics: const ClampingScrollPhysics(
                        parent: AlwaysScrollableScrollPhysics(),
                      ),
                      padding: const EdgeInsets.only(bottom: 20),
                      children: children,
                    ),
                  ),
          ),
        ],
      );
    },
  );
}

class _SideNavigation extends StatelessWidget {
  const _SideNavigation({
    required this.selectedIndex,
    required this.sections,
    required this.onSelected,
    required this.stage,
    required this.onStageChanged,
    required this.isArabic,
  });

  final int selectedIndex;
  final List<(String, IconData, int, String)> sections;
  final ValueChanged<(String, IconData, int, String)> onSelected;
  final int stage;
  final ValueChanged<int> onStageChanged;
  final bool isArabic;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 205,
      decoration: BoxDecoration(
        color: LabColors.surface,
        border: Border(left: BorderSide(color: LabColors.border)),
      ),
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Padding(
            padding: EdgeInsets.fromLTRB(5, 6, 5, 10),
            child: BeamLogoWidget(compact: true),
          ),
          DropdownButtonFormField<int>(
            initialValue: stage,
            isExpanded: true,
            decoration: InputDecoration(
              labelText: isArabic ? 'فلتر المرحلة' : 'Filter by stage',
              isDense: true,
            ),
            items: [
              DropdownMenuItem(
                value: 0,
                child: Text(isArabic ? 'الكل' : 'All'),
              ),
              for (var stage = 1; stage <= 4; stage++)
                DropdownMenuItem(
                  value: stage,
                  child: Text(_stageLabel(stage, isArabic)),
                ),
              DropdownMenuItem(value: 5, child: Text(_stageLabel(5, isArabic))),
            ],
            onChanged: (v) {
              if (v != null) onStageChanged(v);
            },
          ),
          const SizedBox(height: 8),
          Expanded(
            child: SingleChildScrollView(
              child: Column(
                children: [
                  for (var index = 0; index < sections.length; index++)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 6),
                      child: InkWell(
                        borderRadius: BorderRadius.circular(10),
                        onTap: () => onSelected(sections[index]),
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 160),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 9,
                            vertical: 5,
                          ),
                          decoration: BoxDecoration(
                            color: selectedIndex == index
                                ? LabColors.teal.withValues(alpha: .1)
                                : Colors.transparent,
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(
                              color: selectedIndex == index
                                  ? LabColors.teal.withValues(alpha: .3)
                                  : Colors.transparent,
                            ),
                          ),
                          child: Row(
                            children: [
                              Icon(
                                sections[index].$2,
                                size: 17,
                                color: selectedIndex == index
                                    ? LabColors.teal
                                    : LabColors.muted,
                              ),
                              const SizedBox(width: 9),
                              Expanded(
                                child: Column(
                                  mainAxisSize: MainAxisSize.min,
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      _sectionLabel(
                                        sections[index].$1,
                                        isArabic,
                                      ),
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: TextStyle(
                                        fontSize: 9,
                                        fontWeight: selectedIndex == index
                                            ? FontWeight.w700
                                            : FontWeight.w500,
                                        color: selectedIndex == index
                                            ? LabColors.text
                                            : LabColors.muted,
                                      ),
                                    ),
                                    const SizedBox(height: 1),
                                    Text(
                                      _stageLabel(sections[index].$3, isArabic),
                                      style: TextStyle(
                                        color: LabColors.teal,
                                        fontSize: 7,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
          const Spacer(),
          Divider(color: LabColors.border),
          Text(
            'BEAM · 2026',
            textDirection: TextDirection.ltr,
            style: TextStyle(
              color: LabColors.muted,
              fontSize: 9,
              letterSpacing: 1.2,
            ),
          ),
        ],
      ),
    );
  }
}

class _NavigationBar extends StatelessWidget {
  const _NavigationBar({
    required this.selectedIndex,
    required this.sections,
    required this.showTabs,
    required this.lightMode,
    required this.onToggleTheme,
    required this.isArabic,
    required this.onToggleLanguage,
    required this.onBack,
    required this.canGoBack,
    required this.onSelected,
    required this.onHome,
    required this.onStandards,
  });

  final int selectedIndex;
  final List<(String, IconData, int, String)> sections;
  final bool showTabs;
  final bool lightMode;
  final VoidCallback onToggleTheme;
  final bool isArabic;
  final VoidCallback onToggleLanguage;
  final VoidCallback onBack;
  final bool canGoBack;
  final ValueChanged<(String, IconData, int, String)> onSelected;
  final VoidCallback onHome;
  final VoidCallback onStandards;

  @override
  Widget build(BuildContext context) {
    return Container(
      constraints: const BoxConstraints(minHeight: 72),
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
      decoration: BoxDecoration(
        color: LabColors.surface,
        border: Border(bottom: BorderSide(color: LabColors.border)),
      ),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1320),
          child: Row(
            children: [
              BeamLogoWidget(
                compact: true,
                horizontal: true,
                showTagline: false,
              ),
              const SizedBox(width: 20),
              IconButton(
                key: const ValueKey('step-back'),
                tooltip: isArabic ? 'رجوع خطوة' : 'Back',
                onPressed: canGoBack ? onBack : null,
                icon: Icon(
                  isArabic
                      ? Icons.arrow_forward_rounded
                      : Icons.arrow_back_rounded,
                ),
              ),
              IconButton(
                key: const ValueKey('home-dashboard'),
                tooltip: isArabic ? 'الرئيسية' : 'Dashboard',
                onPressed: onHome,
                icon: const Icon(Icons.home_rounded),
              ),
              IconButton(
                tooltip: isArabic
                    ? 'المراجع والمواصفات'
                    : 'Standards & references',
                onPressed: onStandards,
                icon: const Icon(Icons.verified_outlined),
              ),
              IconButton(
                key: const ValueKey('theme-toggle'),
                tooltip: lightMode
                    ? 'التبديل إلى الوضع الليلي'
                    : 'التبديل إلى الوضع النهاري',
                onPressed: onToggleTheme,
                icon: AnimatedSwitcher(
                  duration: const Duration(milliseconds: 220),
                  child: Icon(
                    lightMode
                        ? Icons.dark_mode_rounded
                        : Icons.light_mode_rounded,
                    key: ValueKey(lightMode),
                  ),
                ),
              ),
              TextButton(
                key: const ValueKey('language-toggle'),
                onPressed: onToggleLanguage,
                child: Text(isArabic ? 'AR | EN' : 'EN | AR'),
              ),
              if (MediaQuery.sizeOf(context).width < 620)
                Expanded(
                  child: Align(
                    alignment: AlignmentDirectional.centerStart,
                    child: DropdownButton<int>(
                      key: const ValueKey('mobile-nav'),
                      isExpanded: true,
                      menuWidth: MediaQuery.sizeOf(context).width - 24,
                      value: selectedIndex,
                      dropdownColor: LabColors.surfaceRaised,
                      underline: const SizedBox.shrink(),
                      borderRadius: BorderRadius.circular(12),
                      items: [
                        for (var index = 0; index < sections.length; index++)
                          DropdownMenuItem(
                            value: index,
                            child: Row(
                              children: [
                                Icon(
                                  sections[index].$2,
                                  size: 15,
                                  color: LabColors.teal,
                                ),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: Text(
                                    _sectionLabel(sections[index].$1, isArabic),
                                    softWrap: true,
                                    maxLines: 2,
                                    overflow: TextOverflow.clip,
                                    style: const TextStyle(fontSize: 11),
                                  ),
                                ),
                              ],
                            ),
                          ),
                      ],
                      onChanged: (index) {
                        if (index != null) onSelected(sections[index]);
                      },
                    ),
                  ),
                )
              else if (showTabs)
                Expanded(
                  child: SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: [
                        for (var index = 0; index < sections.length; index++)
                          Padding(
                            padding: const EdgeInsetsDirectional.only(end: 5),
                            child: _NavButton(
                              label: sections[index].$1,
                              icon: sections[index].$2,
                              selected: selectedIndex == index,
                              onTap: () => onSelected(sections[index]),
                            ),
                          ),
                      ],
                    ),
                  ),
                )
              else
                Expanded(
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: Alignment.centerLeft,
                    child: LtrText(
                      'BEAM CIVIL LAB',
                      maxLines: 1,
                      style: TextStyle(
                        color: LabColors.teal,
                        fontSize: 9,
                        letterSpacing: 1.1,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ),
              const SizedBox(width: 12),
              if (MediaQuery.sizeOf(context).width > 800) ...[
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 7,
                  ),
                  decoration: BoxDecoration(
                    color: LabColors.teal.withValues(alpha: .08),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(
                      color: LabColors.teal.withValues(alpha: .2),
                    ),
                  ),
                  child: Row(
                    children: [
                      Icon(Icons.wifi_off_rounded, size: 12, color: LabColors.teal),
                      const SizedBox(width: 5),
                      Text(
                        isArabic ? 'يعمل أوفلاين • PWA' : 'Offline-Ready • PWA',
                        style: TextStyle(
                          color: LabColors.teal,
                          fontSize: 10,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 6),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 7,
                  ),
                  decoration: BoxDecoration(
                    color: LabColors.teal.withValues(alpha: .08),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(
                      color: LabColors.teal.withValues(alpha: .2),
                    ),
                  ),
                  child: Row(
                    children: [
                      Icon(Icons.circle, size: 7, color: LabColors.teal),
                      SizedBox(width: 7),
                      Text(
                        isArabic ? 'مجاني وتعليمي' : 'Free & Educational',
                        style: TextStyle(color: LabColors.teal, fontSize: 10),
                      ),
                    ],
                  ),
                ),
              ],
              if (MediaQuery.sizeOf(context).width > 1100)
                Container(
                  margin: const EdgeInsetsDirectional.only(start: 8),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 9,
                    vertical: 7,
                  ),
                  decoration: BoxDecoration(
                    color: LabColors.surfaceRaised,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: LabColors.border),
                  ),
                  child: const LtrText(
                    'SI · kN · m · MPa',
                    style: TextStyle(fontSize: 9, fontWeight: FontWeight.w700),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _NavButton extends StatelessWidget {
  const _NavButton({
    required this.label,
    required this.icon,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final IconData icon;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return TextButton.icon(
      onPressed: onTap,
      icon: Icon(icon, size: 16),
      label: Text(label, maxLines: 1),
      style: TextButton.styleFrom(
        foregroundColor: selected ? LabColors.teal : LabColors.muted,
        backgroundColor: selected
            ? LabColors.teal.withValues(alpha: .09)
            : Colors.transparent,
        padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 10),
        textStyle: TextStyle(
          fontSize: 11,
          fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
        ),
      ),
    );
  }
}

class _StandardReference extends StatelessWidget {
  const _StandardReference({
    required this.code,
    required this.title,
    required this.scope,
    required this.tools,
  });

  final String code;
  final String title;
  final String scope;
  final String tools;

  @override
  Widget build(BuildContext context) => Container(
    margin: const EdgeInsets.only(top: 8),
    padding: const EdgeInsets.all(12),
    decoration: BoxDecoration(
      color: LabColors.surfaceRaised,
      borderRadius: BorderRadius.circular(12),
      border: Border.all(color: LabColors.border),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        LtrText(
          code,
          style: TextStyle(
            color: LabColors.teal,
            fontSize: 13,
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: 5),
        Text(title, style: const TextStyle(fontWeight: FontWeight.w700)),
        const SizedBox(height: 5),
        _StandardDetail(labelAr: 'المجال', labelEn: 'Scope', value: scope),
        const SizedBox(height: 3),
        _StandardDetail(
          labelAr: 'الأداة في المنصة',
          labelEn: 'BEAM tool',
          value: tools,
        ),
      ],
    ),
  );
}

class _StandardDetail extends StatelessWidget {
  const _StandardDetail({
    required this.labelAr,
    required this.labelEn,
    required this.value,
  });

  final String labelAr;
  final String labelEn;
  final String value;

  @override
  Widget build(BuildContext context) {
    final isArabic = Directionality.of(context) == TextDirection.rtl;
    return Text.rich(
      TextSpan(
        children: [
          TextSpan(
            text: '${isArabic ? labelAr : labelEn}: ',
            style: TextStyle(
              color: LabColors.muted,
              fontWeight: FontWeight.w700,
            ),
          ),
          TextSpan(text: value),
        ],
      ),
      style: const TextStyle(fontSize: 12, height: 1.45),
    );
  }
}

class _StandardGroup extends StatelessWidget {
  const _StandardGroup({
    required this.title,
    required this.icon,
    required this.references,
  });

  final String title;
  final IconData icon;
  final List<_StandardReference> references;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Row(
        children: [
          Icon(icon, size: 19, color: LabColors.teal),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              title,
              style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w800),
            ),
          ),
        ],
      ),
      const SizedBox(height: 2),
      ...references,
    ],
  );
}
