import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'lab_theme.dart';
import 'screens/about_screen.dart';
import 'screens/beam_solver_screen.dart';
import 'screens/structural_lab_screen.dart';
import 'screens/isometric_studio_screen.dart';
import 'screens/section_properties_screen.dart';
import 'screens/unit_converter_screen.dart';
import 'screens/mechanics_of_materials_screen.dart';
import 'screens/aci_design_screen.dart';
import 'screens/survey_soil_screen.dart';
import 'screens/curriculum_screen.dart';
import 'screens/exams_screen.dart';
import 'screens/lab_reports_screen.dart';
import 'screens/site_estimator_screen.dart';
import 'screens/steel_design_screen.dart';
import 'screens/fluids_hydraulics_screen.dart';
import 'screens/transportation_screen.dart';
import 'screens/cpm_screen.dart';
import 'screens/foundation_design_screen.dart';
import 'screens/statics_lab_screen.dart';
import 'screens/soil_mechanics_screen.dart';
import 'screens/site_engineer_toolkit_screen.dart';
import 'widgets/beam_logo.dart';

void main() => runApp(const CivilLabApp());

class CivilLabApp extends StatelessWidget {
  const CivilLabApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'بِيم | Beam - مختبر الهندسة المدنية',
      debugShowCheckedModeBanner: false,
      theme: labTheme,
      home: const CivilLabHome(),
    );
  }
}

class CivilLabHome extends StatefulWidget {
  const CivilLabHome({super.key});

  @override
  State<CivilLabHome> createState() => _CivilLabHomeState();
}

class _CivilLabHomeState extends State<CivilLabHome> {
  int _section = 0;
  int _stage = 0;
  static const _savedKey = 'civil_lab_saved_calculations';

  static const _sections = <(String, IconData, int, String)>[
    ('محلل العتبات', Icons.show_chart_rounded, 1, 'المرحلة الأولى'),
    ('استوديو الرسم', Icons.draw_rounded, 1, 'المرحلة الأولى'),
    ('خواص المقاطع', Icons.category_rounded, 1, 'المرحلة الأولى'),
    (
      'مختبر مقاومة المواد ودائرة مور',
      Icons.scatter_plot_rounded,
      2,
      'المرحلة الثانية',
    ),
    ('مختبر المساحة والتربة', Icons.terrain_rounded, 2, 'المرحلة الثانية'),
    (
      'مصمم المقاطع الخرسانية المسلحة ACI 318',
      Icons.foundation_rounded,
      3,
      'المرحلة الثالثة',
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
  ];

  List<(String, IconData, int, String)> get _visibleSections {
    if (_stage == 0) return _sections;
    return _sections.where((s) {
      if (s.$3 == 0) return true;
      if (s.$3 == 23) return _stage == 2 || _stage == 3;
      if (_stage == 3) return s.$3 == 3;
      if (_stage == 4) return s.$3 == 4;
      return s.$3 == _stage;
    }).toList();
  }

  Widget get _body => switch (_section) {
    0 => const BeamSolverPage(),
    1 => const IsometricStudioScreen(),
    2 => const SectionPropertiesPage(),
    3 => const MechanicsOfMaterialsScreen(),
    4 => const SurveySoilScreen(),
    5 => const AciDesignScreen(),
    6 => const StructuralLabScreen(),
    7 => const UnitConverterPage(),
    8 => const CurriculumScreen(),
    9 => const ExamsScreen(),
    11 => const LabReportsScreen(),
    12 => const SiteEstimatorScreen(),
    13 => const SteelDesignScreen(),
    14 => const FluidsHydraulicsScreen(),
    15 => const TransportationScreen(),
    16 => const CpmScreen(),
    17 => const SoilMechanicsScreen(),
    18 => const StaticsLabScreen(),
    19 => const FoundationDesignScreen(),
    20 => const SiteEngineerToolkitScreen(),
    _ => const AboutPage(),
  };

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        floatingActionButton: FloatingActionButton(
          tooltip: 'ورقة القوانين ودفتر الحسابات',
          onPressed: _showStudentTools,
          child: const Icon(Icons.menu_book_rounded),
        ),
        body: SafeArea(
          child: LayoutBuilder(
            builder: (context, constraints) {
              final showSidebar = constraints.maxWidth >= 1180;
              return Row(
                children: [
                  if (showSidebar)
                    _SideNavigation(
                      selectedIndex: _visibleSections.indexOf(
                        _sections[_section],
                      ),
                      sections: _visibleSections,
                      onSelected: (item) =>
                          setState(() => _section = _sections.indexOf(item)),
                      stage: _stage,
                      onStageChanged: (stage) => setState(() {
                        _stage = stage;
                        _section = stage == 0
                            ? 0
                            : _visibleSections
                                  .where((e) => e.$3 == stage)
                                  .isEmpty
                            ? 7
                            : _sections.indexOf(
                                _visibleSections.firstWhere(
                                  (e) => e.$3 == stage,
                                ),
                              );
                      }),
                    ),
                  Expanded(
                    child: Column(
                      children: [
                        if (!showSidebar)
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
                              decoration: const InputDecoration(
                                labelText: 'فلتر المرحلة',
                                isDense: true,
                              ),
                              items: const [
                                DropdownMenuItem(value: 0, child: Text('الكل')),
                                DropdownMenuItem(
                                  value: 1,
                                  child: Text('المرحلة الأولى'),
                                ),
                                DropdownMenuItem(
                                  value: 2,
                                  child: Text('المرحلة الثانية'),
                                ),
                                DropdownMenuItem(
                                  value: 3,
                                  child: Text('المرحلة الثالثة'),
                                ),
                                DropdownMenuItem(
                                  value: 4,
                                  child: Text('المرحلة الرابعة'),
                                ),
                              ],
                              onChanged: (value) {
                                if (value == null) return;
                                setState(() {
                                  _stage = value;
                                  final visible = _visibleSections;
                                  _section = value == 0
                                      ? 0
                                      : _sections.indexOf(
                                          visible.firstWhere(
                                            (item) =>
                                                item.$3 == value ||
                                                (value == 3 && item.$3 == 23),
                                          ),
                                        );
                                });
                              },
                            ),
                          ),
                        _NavigationBar(
                          selectedIndex: _visibleSections.indexOf(
                            _sections[_section],
                          ),
                          sections: _visibleSections,
                          showTabs: !showSidebar,
                          onSelected: (item) => setState(
                            () => _section = _sections.indexOf(item),
                          ),
                        ),
                        Expanded(
                          child: AnimatedSwitcher(
                            duration: const Duration(milliseconds: 220),
                            child: KeyedSubtree(
                              key: ValueKey(_section),
                              child: _body,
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
                const Directionality(
                  textDirection: TextDirection.ltr,
                  child: Text(
                    'ΣF = 0  ·  ΣM = 0\n'
                    'σ = P/A  ·  σ = My/I  ·  τ = VQ/Ib\n'
                    'Mu = 1.2MD + 1.6ML  ·  qall = qu/FS\n'
                    'γconcrete = 24 kN/m³  ·  γsteel = 78 kN/m³',
                    style: TextStyle(color: LabColors.teal, height: 1.8),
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
                    items.add(
                      jsonEncode({
                        'name': nameController.text.trim(),
                        'tool': _sections[_section].$1,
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

class _SideNavigation extends StatelessWidget {
  const _SideNavigation({
    required this.selectedIndex,
    required this.sections,
    required this.onSelected,
    required this.stage,
    required this.onStageChanged,
  });

  final int selectedIndex;
  final List<(String, IconData, int, String)> sections;
  final ValueChanged<(String, IconData, int, String)> onSelected;
  final int stage;
  final ValueChanged<int> onStageChanged;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 205,
      decoration: const BoxDecoration(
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
            decoration: const InputDecoration(
              labelText: 'فلتر المرحلة',
              isDense: true,
            ),
            items: const [
              DropdownMenuItem(value: 0, child: Text('الكل')),
              DropdownMenuItem(value: 1, child: Text('المرحلة الأولى')),
              DropdownMenuItem(value: 2, child: Text('المرحلة الثانية')),
              DropdownMenuItem(value: 3, child: Text('المرحلة الثالثة')),
              DropdownMenuItem(value: 4, child: Text('المرحلة الرابعة')),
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
                                      sections[index].$1,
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
                                      sections[index].$4,
                                      style: const TextStyle(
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
          const Divider(color: LabColors.border),
          const Text(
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
    required this.onSelected,
  });

  final int selectedIndex;
  final List<(String, IconData, int, String)> sections;
  final bool showTabs;
  final ValueChanged<(String, IconData, int, String)> onSelected;

  @override
  Widget build(BuildContext context) {
    return Container(
      constraints: const BoxConstraints(minHeight: 72),
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
      decoration: const BoxDecoration(
        color: LabColors.surface,
        border: Border(bottom: BorderSide(color: LabColors.border)),
      ),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1320),
          child: Row(
            children: [
              const BeamLogoWidget(
                compact: true,
                horizontal: true,
                showTagline: false,
              ),
              const SizedBox(width: 20),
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
                                    sections[index].$1,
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
                  child: const LtrText(
                    'BEAM CIVIL LAB',
                    style: TextStyle(
                      color: LabColors.teal,
                      fontSize: 9,
                      letterSpacing: 1.1,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              const SizedBox(width: 12),
              if (MediaQuery.sizeOf(context).width > 800)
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
                  child: const Row(
                    children: [
                      Icon(Icons.circle, size: 7, color: LabColors.teal),
                      SizedBox(width: 7),
                      Text(
                        'مجاني وتعليمي',
                        style: TextStyle(color: LabColors.teal, fontSize: 10),
                      ),
                    ],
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
