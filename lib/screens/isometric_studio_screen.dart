import 'package:flutter/material.dart';

import '../lab_theme.dart';
import '../models/mesh_model.dart';
import '../painters/mesh_projection_painter.dart';
import '../widgets/interactive_3d_viewer.dart';
import 'cad_helper_screen.dart';

class IsometricStudioScreen extends StatefulWidget {
  const IsometricStudioScreen({super.key});

  @override
  State<IsometricStudioScreen> createState() => _IsometricStudioScreenState();
}

class _IsometricStudioScreenState extends State<IsometricStudioScreen> {
  int _shape = 0;
  int _resetToken = 0;
  double _yaw = -.65;
  double _pitch = -.42;

  static const _shapeNames = [
    'كتلة مصمتة',
    'سطح مائل',
    'كتلة مشطوفة',
    'صندوق مجوف',
  ];

  @override
  Widget build(BuildContext context) {
    final mesh = makeStudioMesh(_shape);
    final scene = [mesh];
    return LabPage(
      eyebrow: 'مختبر الرسم والإسقاط',
      title: 'استوديو الأيزومتريك والمساقط',
      description:
          'دوّر المجسم ثلاثي الأبعاد واستكشف أثر الشطفات والأسطح المائلة والتجاويف على المساقط المتعامدة.',
      icon: Icons.draw_rounded,
      child: Column(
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
                        label: Text(_shapeNames[index]),
                        selected: _shape == index,
                        onSelected: (_) => setState(() {
                          _shape = index;
                          _yaw = -.65;
                          _pitch = -.42;
                          _resetToken++;
                        }),
                      ),
                    ActionChip(
                      avatar: const Icon(
                        Icons.view_in_ar_rounded,
                        size: 15,
                        color: LabColors.teal,
                      ),
                      label: const Text('منظور أيزومتريك'),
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
                          _meshViewer(scene),
                          const SizedBox(height: 12),
                          _orthographicPanel(mesh),
                        ],
                      );
                    }
                    return Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(flex: 6, child: _meshViewer(scene)),
                        const SizedBox(width: 12),
                        Expanded(flex: 5, child: _orthographicPanel(mesh)),
                      ],
                    );
                  },
                ),
                const SizedBox(height: 10),
                const Text(
                  'الخطوط المتصلة تمثل الحواف المرئية، والخطوط المتقطعة تمثل الحواف المخفية في المسقط.',
                  style: TextStyle(
                    color: LabColors.muted,
                    fontSize: 9,
                    height: 1.5,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          const CadCommandSearchPanel(),
        ],
      ),
    );
  }

  Widget _meshViewer(List<MeshModel> meshes) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            const Expanded(
              child: Text(
                'المجسم ثلاثي الأبعاد',
                style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700),
              ),
            ),
            LtrText(
              _shapeNames[_shape].toUpperCase(),
              style: const TextStyle(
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
          key: ValueKey('studio-$_shape'),
          meshes: meshes,
          resetToken: _resetToken,
          height: 340,
          onTransform: (value) {
            setState(() {
              _yaw = value.$1;
              _pitch = value.$2;
            });
          },
        ),
      ],
    );
  }

  Widget _orthographicPanel(MeshModel mesh) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const Row(
          children: [
            Expanded(
              child: Text(
                'لوحة المساقط المتعامدة',
                style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700),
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
          height: 340,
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
        const Wrap(
          spacing: 10,
          runSpacing: 6,
          children: [
            _LegendItem(color: LabColors.teal, label: 'مرئي'),
            _LegendItem(color: LabColors.muted, label: 'مخفي'),
          ],
        ),
      ],
    );
  }
}

class _LegendItem extends StatelessWidget {
  const _LegendItem({required this.color, required this.label});

  final Color color;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(width: 12, height: 2, color: color),
        const SizedBox(width: 5),
        Text(
          label,
          style: const TextStyle(color: LabColors.muted, fontSize: 9),
        ),
      ],
    );
  }
}
