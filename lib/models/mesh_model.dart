import 'package:flutter/material.dart';

class Vec3 {
  const Vec3(this.x, this.y, this.z);

  final double x;
  final double y;
  final double z;

  Vec3 operator +(Vec3 other) => Vec3(x + other.x, y + other.y, z + other.z);
  Vec3 operator -(Vec3 other) => Vec3(x - other.x, y - other.y, z - other.z);
  Vec3 operator *(double factor) => Vec3(x * factor, y * factor, z * factor);
  static Vec3 boxSurfaceNormal(Vec3 a, Vec3 b, Vec3 c) {
    final ab = b - a;
    final ac = c - a;
    return Vec3(
      ab.y * ac.z - ab.z * ac.y,
      ab.z * ac.x - ab.x * ac.z,
      ab.x * ac.y - ab.y * ac.x,
    );
  }
}

class MeshEdge {
  const MeshEdge(this.start, this.end, {this.color, this.dashed = false});

  final int start;
  final int end;
  final Color? color;
  final bool dashed;
}

class MeshModel {
  const MeshModel({
    required this.name,
    required this.vertices,
    this.faces = const [],
    this.edges = const [],
    this.color = const Color(0xFF35D8F2),
    this.fillAlpha = .075,
    this.edgeWidth = 1.5,
    this.fillFaces = true,
  });

  final String name;
  final List<Vec3> vertices;
  final List<List<int>> faces;
  final List<MeshEdge> edges;
  final Color color;
  final double fillAlpha;
  final double edgeWidth;
  final bool fillFaces;

  factory MeshModel.box({
    required String name,
    required double width,
    required double height,
    required double depth,
    Color color = const Color(0xFF35D8F2),
    double fillAlpha = .075,
    double edgeWidth = 1.5,
    bool fillFaces = true,
    List<MeshEdge> edges = const [],
  }) {
    final x = width / 2;
    final y = height / 2;
    final z = depth / 2;
    return MeshModel(
      name: name,
      vertices: [
        Vec3(-x, -y, -z),
        Vec3(x, -y, -z),
        Vec3(x, y, -z),
        Vec3(-x, y, -z),
        Vec3(-x, -y, z),
        Vec3(x, -y, z),
        Vec3(x, y, z),
        Vec3(-x, y, z),
      ],
      faces: const [
        [0, 1, 2, 3],
        [4, 7, 6, 5],
        [0, 4, 5, 1],
        [3, 2, 6, 7],
        [0, 3, 7, 4],
        [1, 5, 6, 2],
      ],
      edges: edges,
      color: color,
      fillAlpha: fillAlpha,
      edgeWidth: edgeWidth,
      fillFaces: fillFaces,
    );
  }

  factory MeshModel.extrudedPolygon({
    required String name,
    required List<Offset> outline,
    required double depth,
    Color color = const Color(0xFF35D8F2),
  }) {
    final half = depth / 2;
    final count = outline.length;
    final vertices = [
      for (final z in [-half, half])
        for (final point in outline) Vec3(point.dx, point.dy, z),
    ];
    final faces = <List<int>>[
      List.generate(count, (index) => count - 1 - index),
      List.generate(count, (index) => count + index),
      for (var index = 0; index < count; index++)
        [
          index,
          (index + 1) % count,
          count + (index + 1) % count,
          count + index,
        ],
    ];
    return MeshModel(
      name: name,
      vertices: vertices,
      faces: faces,
      color: color,
      fillAlpha: .1,
    );
  }
}

MeshModel makeStudioMesh(int index) {
  switch (index) {
    case 1:
      return MeshModel.extrudedPolygon(
        name: 'كتلة ذات سطح مائل',
        outline: const [
          Offset(-1, -.75),
          Offset(.7, -.75),
          Offset(.7, -.25),
          Offset(.15, .75),
          Offset(-1, .75),
        ],
        depth: 1.2,
      );
    case 2:
      return MeshModel.extrudedPolygon(
        name: 'كتلة مشطوفة',
        outline: const [
          Offset(-.8, -.75),
          Offset(.48, -.75),
          Offset(.8, -.43),
          Offset(.8, .75),
          Offset(-.8, .75),
        ],
        depth: 1.2,
        color: const Color(0xFFFFB84D),
      );
    case 3:
      return MeshModel(
        name: 'صندوق مجوف',
        vertices: const [
          Vec3(-.8, -.75, -.65),
          Vec3(.8, -.75, -.65),
          Vec3(.8, -.75, .65),
          Vec3(-.8, -.75, .65),
          Vec3(-.8, .75, -.65),
          Vec3(.8, .75, -.65),
          Vec3(.8, .75, .65),
          Vec3(-.8, .75, .65),
          Vec3(-.48, .75, -.35),
          Vec3(.48, .75, -.35),
          Vec3(.48, .75, .35),
          Vec3(-.48, .75, .35),
          Vec3(-.48, -.45, -.35),
          Vec3(.48, -.45, -.35),
          Vec3(.48, -.45, .35),
          Vec3(-.48, -.45, .35),
        ],
        faces: const [
          [0, 1, 5, 4],
          [1, 2, 6, 5],
          [2, 3, 7, 6],
          [3, 0, 4, 7],
          [0, 3, 2, 1],
          [8, 9, 13, 12],
          [9, 10, 14, 13],
          [10, 11, 15, 14],
          [11, 8, 12, 15],
          [12, 13, 14, 15],
          [4, 5, 9, 8],
          [5, 6, 10, 9],
          [6, 7, 11, 10],
          [7, 4, 8, 11],
        ],
        color: const Color(0xFF72E0C0),
        fillAlpha: .09,
      );
    default:
      return MeshModel.box(
        name: 'كتلة مشطوفة',
        width: 1.6,
        height: 1.5,
        depth: 1.2,
      );
  }
}
