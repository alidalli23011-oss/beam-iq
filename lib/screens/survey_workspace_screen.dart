import 'package:flutter/material.dart';

import '../beam_language.dart';
import '../lab_theme.dart';
import '../utils/navigation_history_controller.dart';
import 'survey_soil_screen.dart';
import 'surveying_geomatics_screen.dart';

class SurveyWorkspaceScreen extends StatelessWidget {
  const SurveyWorkspaceScreen({
    super.key,
    this.initialLevelingWorkspace,
    this.initialTabIndex,
    this.onNavigation,
  });

  final Map<String, dynamic>? initialLevelingWorkspace;
  final int? initialTabIndex;
  final NavigationStepCallback? onNavigation;

  @override
  Widget build(BuildContext context) => DefaultTabController(
    length: 2,
    initialIndex: initialTabIndex ?? (initialLevelingWorkspace == null ? 1 : 0),
    child: Builder(
      builder: (context) => LabPage(
        eyebrow: context.beamText(
          'المساحة والجيوماتكس · مساحة عمل موحدة',
          'SURVEYING & GEOMATICS · UNIFIED WORKSPACE',
        ),
        title: context.beamText(
          'مختبر المساحة الهندسية الشامل',
          'Comprehensive Surveying & Geomatics Lab',
        ),
        description: context.beamText(
          'احسب المناسيب والتربة وكميات الحفر والمساحة.',
          'Calculate elevations, soils, earthwork, and land area.',
        ),
        icon: Icons.map_rounded,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            TabBar(
              isScrollable: true,
              onTap: (index) {
                final tabs = DefaultTabController.of(context);
                onNavigation?.call(
                  index == 0 ? 'التسوية والتربة' : 'الجيوماتكس والحفر والردم',
                  index == 0 ? 'Leveling & Soil' : 'Geomatics & Earthwork',
                  index,
                  () => tabs.animateTo(index),
                );
              },
              tabs: [
                Tab(
                  text: context.beamText('التسوية والتربة', 'Leveling & Soil'),
                ),
                Tab(
                  text: context.beamText(
                    'الجيوماتكس والحفر والردم',
                    'Geomatics & Earthwork',
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            SizedBox(
              height: MediaQuery.sizeOf(context).height < 720
                  ? 560
                  : MediaQuery.sizeOf(context).height - 150,
              child: TabBarView(
                children: [
                  SurveySoilScreen(
                    initialWorkspace: initialLevelingWorkspace,
                    embedded: true,
                  ),
                  const SurveyingGeomaticsScreen(embedded: true),
                ],
              ),
            ),
          ],
        ),
      ),
    ),
  );
}
