import 'package:flutter/material.dart';

import '../beam_language.dart';
import '../lab_theme.dart';
import '../utils/navigation_history_controller.dart';
import 'cad_2d_studio_screen.dart';
import 'isometric_studio_screen.dart';

class DrawingWorkspaceScreen extends StatelessWidget {
  const DrawingWorkspaceScreen({
    super.key,
    this.initialSelection = 0,
    this.onNavigation,
  });

  final int initialSelection;
  final NavigationStepCallback? onNavigation;

  @override
  Widget build(BuildContext context) => DefaultTabController(
    length: 2,
    initialIndex: initialSelection.clamp(0, 1).toInt(),
    child: Builder(
      builder: (context) => LabPage(
        eyebrow: context.beamText(
          'الرسم الهندسي · مساحة عمل موحدة',
          'ENGINEERING DRAWING · UNIFIED WORKSPACE',
        ),
        title: context.beamText(
          'مختبر الرسم الهندسي الشامل',
          'Comprehensive Engineering Drawing Lab',
        ),
        description: context.beamText(
          'استوديو الإسقاطات والمناظير الهندسية مع أدوات AutoCAD ثنائية الأبعاد وتصدير DXF في مساحة واحدة.',
          'Explore engineering projections and isometric views alongside 2D AutoCAD tools and DXF export in one workspace.',
        ),
        icon: Icons.draw_rounded,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            TabBar(
              key: const ValueKey('combined-drawing-tabs'),
              isScrollable: true,
              onTap: (index) {
                final tabs = DefaultTabController.of(context);
                final arabic = index == 0
                    ? 'الرسم الهندسي'
                    : 'استوديو AutoCAD ثنائي الأبعاد';
                final english = index == 0
                    ? 'Engineering Drawing'
                    : 'AutoCAD 2D Studio';
                onNavigation?.call(
                  arabic,
                  english,
                  index,
                  () => tabs.animateTo(index),
                );
              },
              tabs: [
                Tab(
                  text: context.beamText(
                    'الرسم الهندسي · 5 تبويبات',
                    'Engineering Drawing · 5 tabs',
                  ),
                ),
                Tab(
                  text: context.beamText(
                    'AutoCAD 2D · DXF',
                    'AutoCAD 2D · DXF',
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
                  IsometricStudioScreen(
                    initialTabIndex: initialSelection >= 2
                        ? initialSelection - 2
                        : 0,
                    onNavigation: onNavigation,
                  ),
                  Cad2DStudioScreen(),
                ],
              ),
            ),
          ],
        ),
      ),
    ),
  );
}
