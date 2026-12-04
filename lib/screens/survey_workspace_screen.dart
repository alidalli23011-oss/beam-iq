import 'package:flutter/material.dart';

import '../beam_language.dart';
import '../lab_theme.dart';
import 'survey_soil_screen.dart';
import 'surveying_geomatics_screen.dart';

class SurveyWorkspaceScreen extends StatelessWidget {
  const SurveyWorkspaceScreen({super.key, this.initialLevelingWorkspace});

  final Map<String, dynamic>? initialLevelingWorkspace;

  @override
  Widget build(BuildContext context) => DefaultTabController(
    length: 2,
    initialIndex: initialLevelingWorkspace == null ? 1 : 0,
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
          'التسوية وحساب المناسيب والتربة، مع حساب الكميات الأرضية والمضلعات والجيوماتكس.',
          'Leveling, elevation and soil calculations alongside earthwork quantities, traverse geometry, and geomatics.',
        ),
        icon: Icons.map_rounded,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            TabBar(
              isScrollable: true,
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
                  SurveySoilScreen(initialWorkspace: initialLevelingWorkspace),
                  SurveyingGeomaticsScreen(),
                ],
              ),
            ),
          ],
        ),
      ),
    ),
  );
}
