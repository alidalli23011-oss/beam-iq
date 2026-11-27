import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../lab_theme.dart';
import '../models/mesh_model.dart';

class ProjectedPoint {
  const ProjectedPoint(this.offset, this.depth);

  final Offset offset;
  final double depth;
}

class MeshProjectionPainter extends CustomPainter {
  const MeshProjectionPainter({
    required this.meshes,
    required this.yaw,
    required this.pitch,
    required this.zoom,
  });

  final List<MeshModel> meshes;
  final double yaw;
  final double pitch;
  final double zoom;

  @override
  void paint(Canvas canvas, Size size) {
    if (meshes.isEmpty || size.isEmpty) return;
    final bounds = _bounds(meshes);
    final largest = math.max(
      bounds.width,
      math.max(bounds.height, bounds.depth),
    );
    if (largest <= 0) return;
    final scale = math.min(size.width, size.height) * .68 / largest * zoom;
    final projected = <MeshModel, List<ProjectedPoint>>{};
    for (final mesh in meshes) {
      projected[mesh] = [
        for (final vertex in mesh.vertices)
          _project(vertex, bounds.center, size.center(Offset.zero), scale),
      ];
    }

    final faces = <_ProjectedFace>[];
    for (final mesh in meshes) {
      final points = projected[mesh]!;
      for (final face in mesh.faces) {
        if (face.length < 3) continue;
        final depth =
            face.fold<double>(0, (sum, index) => sum + points[index].depth) /
            face.length;
        faces.add(_ProjectedFace(mesh, face, depth));
      }
    }
    faces.sort((a, b) => a.depth.compareTo(b.depth));
    for (final item in faces) {
      final points = projected[item.mesh]!;
      final path = Path()
        ..moveTo(
          points[item.indices.first].offset.dx,
          points[item.indices.first].offset.dy,
        );
      for (final index in item.indices.skip(1)) {
        path.lineTo(points[index].offset.dx, points[index].offset.dy);
      }
      path.close();
      if (item.mesh.fillFaces) {
        canvas.drawPath(
          path,
          Paint()
            ..color = item.mesh.color.withValues(alpha: item.mesh.fillAlpha)
            ..style = PaintingStyle.fill,
        );
      }
      canvas.drawPath(
        path,
        Paint()
          ..color = item.mesh.color.withValues(alpha: .8)
          ..strokeWidth = item.mesh.edgeWidth
          ..style = PaintingStyle.stroke
          ..strokeJoin = StrokeJoin.round,
      );
    }
    for (final mesh in meshes) {
      final points = projected[mesh]!;
      for (final edge in mesh.edges) {
        _drawEdge(
          canvas,
          points[edge.start].offset,
          points[edge.end].offset,
          Paint()
            ..color = edge.color ?? mesh.color
            ..strokeWidth = mesh.edgeWidth
            ..strokeCap = StrokeCap.round,
          dashed: edge.dashed,
        );
      }
    }
  }

  ProjectedPoint _project(
    Vec3 point,
    Vec3 center,
    Offset canvasCenter,
    double scale,
  ) {
    final translated = point - center;
    final cy = math.cos(yaw);
    final sy = math.sin(yaw);
    final cp = math.cos(pitch);
    final sp = math.sin(pitch);
    final rx = translated.x * cy + translated.z * sy;
    final rz = -translated.x * sy + translated.z * cy;
    final ry = translated.y * cp - rz * sp;
    final depth = translated.y * sp + rz * cp;
    final perspective = 1.0 / (1.0 + depth / 1500);
    return ProjectedPoint(
      Offset(
        canvasCenter.dx + rx * scale * perspective,
        canvasCenter.dy - ry * scale * perspective,
      ),
      depth,
    );
  }

  _MeshBounds _bounds(List<MeshModel> models) {
    final vertices = models.expand((mesh) => mesh.vertices).toList();
    final minX = vertices.map((point) => point.x).reduce(math.min);
    final maxX = vertices.map((point) => point.x).reduce(math.max);
    final minY = vertices.map((point) => point.y).reduce(math.min);
    final maxY = vertices.map((point) => point.y).reduce(math.max);
    final minZ = vertices.map((point) => point.z).reduce(math.min);
    final maxZ = vertices.map((point) => point.z).reduce(math.max);
    return _MeshBounds(
      maxX - minX,
      maxY - minY,
      maxZ - minZ,
      Vec3((minX + maxX) / 2, (minY + maxY) / 2, (minZ + maxZ) / 2),
    );
  }

  void _drawEdge(
    Canvas canvas,
    Offset from,
    Offset to,
    Paint paint, {
    required bool dashed,
  }) {
    if (!dashed) {
      canvas.drawLine(from, to, paint);
      return;
    }
    final delta = to - from;
    final count = (delta.distance / 8).ceil().clamp(1, 1000);
    for (var index = 0; index < count; index += 2) {
      final start = index / count;
      final end = math.min((index + 1) / count, 1.0);
      canvas.drawLine(from + delta * start, from + delta * end, paint);
    }
  }

  @override
  bool shouldRepaint(covariant MeshProjectionPainter oldDelegate) =>
      meshes != oldDelegate.meshes ||
      yaw != oldDelegate.yaw ||
      pitch != oldDelegate.pitch ||
      zoom != oldDelegate.zoom;
}

class OrthographicMeshPainter extends CustomPainter {
  const OrthographicMeshPainter({
    required this.mesh,
    this.yaw = 0,
    this.pitch = 0,
  });

  final MeshModel mesh;
  final double yaw;
  final double pitch;

  @override
  void paint(Canvas canvas, Size size) {
    final views = [(0, 'FRONT'), (1, 'TOP'), (2, 'SIDE')];
    for (var i = 0; i < views.length; i++) {
      final width = size.width / 3;
      final rect = Rect.fromLTWH(width * i, 0, width, size.height);
      _paintView(canvas, rect, views[i].$1, views[i].$2);
      if (i > 0) {
        canvas.drawLine(
          Offset(rect.left, 0),
          Offset(rect.left, size.height),
          Paint()..color = LabColors.border,
        );
      }
    }
  }

  void _paintView(Canvas canvas, Rect rect, int view, String title) {
    final bounds = _bounds(mesh.vertices);
    final projected = mesh.vertices.map(_rotate).toList();
    final values = projected
        .map(
          (point) => switch (view) {
            0 => Offset(point.x, point.y),
            1 => Offset(point.x, point.z),
            _ => Offset(point.z, point.y),
          },
        )
        .toList();
    final minX = values.map((point) => point.dx).reduce(math.min);
    final maxX = values.map((point) => point.dx).reduce(math.max);
    final minY = values.map((point) => point.dy).reduce(math.min);
    final maxY = values.map((point) => point.dy).reduce(math.max);
    final extentX = math.max(maxX - minX, .01);
    final extentY = math.max(maxY - minY, .01);
    final scale = math.min(
      (rect.width - 22) / extentX,
      (rect.height - 42) / extentY,
    );
    final origin = Offset(
      rect.center.dx - (minX + maxX) / 2 * scale,
      rect.center.dy + 7 + (minY + maxY) / 2 * scale,
    );
    Offset map(Offset point) =>
        Offset(origin.dx + point.dx * scale, origin.dy - point.dy * scale);

    final edges = <String, (int, int)>{};
    for (final face in mesh.faces) {
      for (var i = 0; i < face.length; i++) {
        final a = face[i];
        final b = face[(i + 1) % face.length];
        final key = a < b ? '$a:$b' : '$b:$a';
        edges[key] = (a, b);
      }
    }
    for (final edge in mesh.edges) {
      final key = edge.start < edge.end
          ? '${edge.start}:${edge.end}'
          : '${edge.end}:${edge.start}';
      edges[key] = (edge.start, edge.end);
    }
    final allDepths = projected.map(
      (point) => switch (view) {
        0 => point.z,
        1 => point.y,
        _ => point.x,
      },
    );
    final depthCenter =
        (allDepths.reduce(math.min) + allDepths.reduce(math.max)) / 2;
    for (final edge in edges.values) {
      final from = projected[edge.$1];
      final to = projected[edge.$2];
      final depth = switch (view) {
        0 => (from.z + to.z) / 2,
        1 => (from.y + to.y) / 2,
        _ => (from.x + to.x) / 2,
      };
      final hidden = depth < depthCenter - .001;
      final paint = Paint()
        ..color = hidden
            ? LabColors.muted.withValues(alpha: .72)
            : mesh.color.withValues(alpha: .9)
        ..strokeWidth = hidden ? 1 : 1.6;
      final start = map(values[edge.$1]);
      final end = map(values[edge.$2]);
      if (hidden) {
        _drawDashed(canvas, start, end, paint);
      } else {
        canvas.drawLine(start, end, paint);
      }
    }
    final label = TextPainter(
      text: TextSpan(
        text: title,
        style: const TextStyle(
          color: LabColors.muted,
          fontSize: 8,
          letterSpacing: 1,
          fontWeight: FontWeight.w700,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    label.paint(canvas, Offset(rect.center.dx - label.width / 2, 5));
    canvas.drawLine(
      Offset(rect.left + 12, rect.bottom - 10),
      Offset(rect.right - 12, rect.bottom - 10),
      Paint()..color = LabColors.grid,
    );
    if (bounds.width.isNaN) return;
  }

  Vec3 _rotate(Vec3 point) {
    final cy = math.cos(yaw);
    final sy = math.sin(yaw);
    final cp = math.cos(pitch);
    final sp = math.sin(pitch);
    final x = point.x * cy + point.z * sy;
    final z = -point.x * sy + point.z * cy;
    return Vec3(x, point.y * cp - z * sp, point.y * sp + z * cp);
  }

  _MeshBounds _bounds(List<Vec3> vertices) {
    final xs = vertices.map((point) => point.x);
    final ys = vertices.map((point) => point.y);
    final zs = vertices.map((point) => point.z);
    return _MeshBounds(
      xs.reduce(math.max) - xs.reduce(math.min),
      ys.reduce(math.max) - ys.reduce(math.min),
      zs.reduce(math.max) - zs.reduce(math.min),
      const Vec3(0, 0, 0),
    );
  }

  void _drawDashed(Canvas canvas, Offset from, Offset to, Paint paint) {
    final delta = to - from;
    final count = (delta.distance / 7).ceil().clamp(1, 1000);
    for (var i = 0; i < count; i += 2) {
      canvas.drawLine(
        from + delta * (i / count),
        from + delta * (math.min(i + 1, count) / count),
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant OrthographicMeshPainter oldDelegate) =>
      mesh != oldDelegate.mesh ||
      yaw != oldDelegate.yaw ||
      pitch != oldDelegate.pitch;
}

class _ProjectedFace {
  const _ProjectedFace(this.mesh, this.indices, this.depth);

  final MeshModel mesh;
  final List<int> indices;
  final double depth;
}

class _MeshBounds {
  const _MeshBounds(this.width, this.height, this.depth, this.center);

  final double width;
  final double height;
  final double depth;
  final Vec3 center;
}
