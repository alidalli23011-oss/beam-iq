import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';

import '../lab_theme.dart';
import '../models/mesh_model.dart';
import '../painters/mesh_projection_painter.dart';

class Interactive3DViewer extends StatefulWidget {
  const Interactive3DViewer({
    super.key,
    required this.meshes,
    required this.resetToken,
    this.height = 360,
    this.onTransform,
    this.showInstructions = true,
  });

  final List<MeshModel> meshes;
  final int resetToken;
  final double height;
  final ValueChanged<(double, double, double)>? onTransform;
  final bool showInstructions;

  @override
  State<Interactive3DViewer> createState() => _Interactive3DViewerState();
}

class _Interactive3DViewerState extends State<Interactive3DViewer> {
  double _yaw = -.65;
  double _pitch = -.42;
  double _zoom = 1;
  double _startYaw = -.65;
  double _startPitch = -.42;
  double _startZoom = 1;
  Offset _startPoint = Offset.zero;

  @override
  void didUpdateWidget(covariant Interactive3DViewer oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.resetToken != widget.resetToken) {
      _yaw = -.65;
      _pitch = -.42;
      _zoom = 1;
    }
  }

  void _notify() => widget.onTransform?.call((_yaw, _pitch, _zoom));

  @override
  Widget build(BuildContext context) {
    return Container(
      height: widget.height,
      decoration: BoxDecoration(
        color: LabColors.background,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: LabColors.border),
      ),
      child: Stack(
        children: [
          Positioned.fill(
            child: Listener(
              onPointerSignal: (event) {
                if (event is PointerScrollEvent) {
                  setState(() {
                    _zoom = (_zoom * (event.scrollDelta.dy > 0 ? .9 : 1.1))
                        .clamp(.55, 2.4)
                        .toDouble();
                  });
                  _notify();
                }
              },
              child: GestureDetector(
                onScaleStart: (details) {
                  _startYaw = _yaw;
                  _startPitch = _pitch;
                  _startZoom = _zoom;
                  _startPoint = details.focalPoint;
                },
                onScaleUpdate: (details) {
                  setState(() {
                    _yaw =
                        _startYaw +
                        (details.focalPoint.dx - _startPoint.dx) * .009;
                    _pitch =
                        (_startPitch -
                                (details.focalPoint.dy - _startPoint.dy) * .009)
                            .clamp(-1.35, 1.35)
                            .toDouble();
                    _zoom = (_startZoom * details.scale)
                        .clamp(.55, 2.4)
                        .toDouble();
                  });
                  _notify();
                },
                child: CustomPaint(
                  painter: MeshProjectionPainter(
                    meshes: widget.meshes,
                    yaw: _yaw,
                    pitch: _pitch,
                    zoom: _zoom,
                  ),
                  child: const SizedBox.expand(),
                ),
              ),
            ),
          ),
          Positioned(
            top: 8,
            left: 8,
            child: Row(
              children: [
                _ViewerTool(
                  icon: Icons.remove_rounded,
                  onTap: () => setState(() {
                    _zoom = (_zoom - .12).clamp(.55, 2.4).toDouble();
                    _notify();
                  }),
                ),
                const SizedBox(width: 4),
                _ViewerTool(
                  icon: Icons.add_rounded,
                  onTap: () => setState(() {
                    _zoom = (_zoom + .12).clamp(.55, 2.4).toDouble();
                    _notify();
                  }),
                ),
              ],
            ),
          ),
          if (widget.showInstructions)
            const Positioned(
              bottom: 9,
              right: 11,
              child: Text(
                'اسحب للتدوير · عجلة/أزرار للتكبير',
                style: TextStyle(color: LabColors.muted, fontSize: 9),
              ),
            ),
        ],
      ),
    );
  }
}

class _ViewerTool extends StatelessWidget {
  const _ViewerTool({required this.icon, required this.onTap});

  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: LabColors.surfaceRaised,
      borderRadius: BorderRadius.circular(8),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(8),
        child: SizedBox(
          width: 30,
          height: 30,
          child: Icon(icon, size: 15, color: LabColors.teal),
        ),
      ),
    );
  }
}
