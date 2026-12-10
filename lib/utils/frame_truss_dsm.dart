import 'dart:math' as math;

enum DsmStructureType { truss, frame }

class DsmNode {
  const DsmNode({
    required this.x,
    required this.y,
    this.fixX = false,
    this.fixY = false,
    this.fixRotation = false,
    this.loadX = 0,
    this.loadY = 0,
    this.loadMoment = 0,
  });

  final double x;
  final double y;
  final bool fixX;
  final bool fixY;
  final bool fixRotation;
  final double loadX;
  final double loadY;
  final double loadMoment;

  DsmNode copyWith({
    double? x,
    double? y,
    bool? fixX,
    bool? fixY,
    bool? fixRotation,
    double? loadX,
    double? loadY,
    double? loadMoment,
  }) => DsmNode(
    x: x ?? this.x,
    y: y ?? this.y,
    fixX: fixX ?? this.fixX,
    fixY: fixY ?? this.fixY,
    fixRotation: fixRotation ?? this.fixRotation,
    loadX: loadX ?? this.loadX,
    loadY: loadY ?? this.loadY,
    loadMoment: loadMoment ?? this.loadMoment,
  );
}

class DsmMember {
  const DsmMember({
    required this.start,
    required this.end,
    this.elasticModulusGpa = 200,
    this.areaCm2 = 30,
    this.inertiaCm4 = 8000,
  });

  final int start;
  final int end;
  final double elasticModulusGpa;
  final double areaCm2;
  final double inertiaCm4;

  DsmMember copyWith({
    int? start,
    int? end,
    double? elasticModulusGpa,
    double? areaCm2,
    double? inertiaCm4,
  }) => DsmMember(
    start: start ?? this.start,
    end: end ?? this.end,
    elasticModulusGpa: elasticModulusGpa ?? this.elasticModulusGpa,
    areaCm2: areaCm2 ?? this.areaCm2,
    inertiaCm4: inertiaCm4 ?? this.inertiaCm4,
  );
}

class DsmModel {
  const DsmModel({
    required this.type,
    required this.nodes,
    required this.members,
  });

  final DsmStructureType type;
  final List<DsmNode> nodes;
  final List<DsmMember> members;

  DsmModel copyWith({
    DsmStructureType? type,
    List<DsmNode>? nodes,
    List<DsmMember>? members,
  }) => DsmModel(
    type: type ?? this.type,
    nodes: nodes ?? this.nodes,
    members: members ?? this.members,
  );
}

class DsmMemberResult {
  const DsmMemberResult({
    required this.axialKn,
    required this.startShearKn,
    required this.endShearKn,
    required this.startMomentKnM,
    required this.endMomentKnM,
  });

  final double axialKn;
  final double startShearKn;
  final double endShearKn;
  final double startMomentKnM;
  final double endMomentKnM;

  double get maxShearKn => math.max(startShearKn.abs(), endShearKn.abs());
  double get maxMomentKnM => math.max(startMomentKnM.abs(), endMomentKnM.abs());
}

class DsmResult {
  const DsmResult({
    required this.displacements,
    required this.reactions,
    required this.memberResults,
    required this.freeDofCount,
    required this.equilibriumResidualX,
    required this.equilibriumResidualY,
    required this.equilibriumResidualMoment,
  });

  final List<List<double>> displacements;
  final List<List<double>> reactions;
  final List<DsmMemberResult> memberResults;
  final int freeDofCount;
  final double equilibriumResidualX;
  final double equilibriumResidualY;
  final double equilibriumResidualMoment;
}

DsmResult solveFrameTruss(DsmModel model) {
  _validateModel(model);
  final dofsPerNode = model.type == DsmStructureType.frame ? 3 : 2;
  final dofCount = model.nodes.length * dofsPerNode;
  final stiffness = List.generate(
    dofCount,
    (_) => List<double>.filled(dofCount, 0),
  );
  final loads = List<double>.filled(dofCount, 0);
  for (var nodeIndex = 0; nodeIndex < model.nodes.length; nodeIndex++) {
    final node = model.nodes[nodeIndex];
    final offset = nodeIndex * dofsPerNode;
    loads[offset] = node.loadX * 1000;
    loads[offset + 1] = node.loadY * 1000;
    if (dofsPerNode == 3) loads[offset + 2] = node.loadMoment * 1000;
  }

  final elementData = <_ElementData>[];
  for (var memberIndex = 0; memberIndex < model.members.length; memberIndex++) {
    final member = model.members[memberIndex];
    final first = model.nodes[member.start];
    final second = model.nodes[member.end];
    final dx = second.x - first.x;
    final dy = second.y - first.y;
    final length = math.sqrt(dx * dx + dy * dy);
    final cosine = dx / length;
    final sine = dy / length;
    final local = model.type == DsmStructureType.frame
        ? _frameLocalStiffness(member, length)
        : _trussLocalStiffness(member, length);
    final transform = _transformation(
      model.type == DsmStructureType.frame,
      cosine,
      sine,
    );
    final global = _transformStiffness(local, transform);
    final elementDofs = [
      for (var dof = 0; dof < dofsPerNode; dof++)
        member.start * dofsPerNode + dof,
      for (var dof = 0; dof < dofsPerNode; dof++)
        member.end * dofsPerNode + dof,
    ];
    for (var row = 0; row < elementDofs.length; row++) {
      for (var column = 0; column < elementDofs.length; column++) {
        stiffness[elementDofs[row]][elementDofs[column]] += global[row][column];
      }
    }
    elementData.add(
      _ElementData(
        localStiffness: local,
        transformation: transform,
        globalDofs: elementDofs,
        length: length,
        cosine: cosine,
        sine: sine,
      ),
    );
  }

  final fixed = <int>{};
  for (var index = 0; index < model.nodes.length; index++) {
    final node = model.nodes[index];
    final offset = index * dofsPerNode;
    if (node.fixX) fixed.add(offset);
    if (node.fixY) fixed.add(offset + 1);
    if (dofsPerNode == 3 && node.fixRotation) fixed.add(offset + 2);
  }
  final free = [
    for (var index = 0; index < dofCount; index++)
      if (!fixed.contains(index)) index,
  ];
  final reduced = [
    for (final row in free) [for (final column in free) stiffness[row][column]],
  ];
  final reducedLoads = [for (final dof in free) loads[dof]];
  final freeDisplacements = _solveLinearSystem(reduced, reducedLoads);
  final displacement = List<double>.filled(dofCount, 0);
  for (var index = 0; index < free.length; index++) {
    displacement[free[index]] = freeDisplacements[index];
  }

  final residual = List<double>.filled(dofCount, 0);
  for (var row = 0; row < dofCount; row++) {
    var value = -loads[row];
    for (var column = 0; column < dofCount; column++) {
      value += stiffness[row][column] * displacement[column];
    }
    residual[row] = value;
  }

  final nodeDisplacements = <List<double>>[];
  final reactions = <List<double>>[];
  for (var node = 0; node < model.nodes.length; node++) {
    final offset = node * dofsPerNode;
    nodeDisplacements.add(
      List.unmodifiable([
        displacement[offset],
        displacement[offset + 1],
        if (dofsPerNode == 3) displacement[offset + 2],
      ]),
    );
    reactions.add(
      List.unmodifiable([
        model.nodes[node].fixX ? residual[offset] / 1000 : 0,
        model.nodes[node].fixY ? residual[offset + 1] / 1000 : 0,
        dofsPerNode == 3 && model.nodes[node].fixRotation
            ? residual[offset + 2] / 1000
            : 0,
      ]),
    );
  }
  final memberResults = <DsmMemberResult>[];
  for (var index = 0; index < model.members.length; index++) {
    final element = elementData[index];
    final globalDisplacements = [
      for (final dof in element.globalDofs) displacement[dof],
    ];
    final localDisplacements = _multiply(
      element.transformation,
      globalDisplacements,
    );
    final localForces = _multiply(element.localStiffness, localDisplacements);
    memberResults.add(
      DsmMemberResult(
        axialKn:
            (localForces[localForces.length ~/ 2] - localForces[0]) / 2 / 1000,
        startShearKn: model.type == DsmStructureType.frame
            ? localForces[1] / 1000
            : 0,
        endShearKn: model.type == DsmStructureType.frame
            ? localForces[4] / 1000
            : 0,
        startMomentKnM: model.type == DsmStructureType.frame
            ? localForces[2] / 1000
            : 0,
        endMomentKnM: model.type == DsmStructureType.frame
            ? localForces[5] / 1000
            : 0,
      ),
    );
  }
  var totalLoadX = 0.0;
  var totalLoadY = 0.0;
  var totalLoadMoment = 0.0;
  var totalReactionX = 0.0;
  var totalReactionY = 0.0;
  var totalReactionMoment = 0.0;
  for (var index = 0; index < model.nodes.length; index++) {
    final node = model.nodes[index];
    totalLoadX += node.loadX;
    totalLoadY += node.loadY;
    totalLoadMoment +=
        node.loadMoment + node.loadX * node.y - node.loadY * node.x;
    totalReactionX += reactions[index][0];
    totalReactionY += reactions[index][1];
    totalReactionMoment +=
        reactions[index][2] +
        reactions[index][0] * node.y -
        reactions[index][1] * node.x;
  }
  return DsmResult(
    displacements: List.unmodifiable(nodeDisplacements),
    reactions: List.unmodifiable(reactions),
    memberResults: List.unmodifiable(memberResults),
    freeDofCount: free.length,
    equilibriumResidualX: totalReactionX + totalLoadX,
    equilibriumResidualY: totalReactionY + totalLoadY,
    equilibriumResidualMoment: totalReactionMoment + totalLoadMoment,
  );
}

void _validateModel(DsmModel model) {
  if (model.nodes.length < 2 || model.members.isEmpty) {
    throw ArgumentError('The model needs at least two nodes and one member.');
  }
  if (model.nodes.length > 100 || model.members.length > 200) {
    throw ArgumentError('The model exceeds the interactive solver size limit.');
  }
  for (final node in model.nodes) {
    if (!node.x.isFinite ||
        !node.y.isFinite ||
        !node.loadX.isFinite ||
        !node.loadY.isFinite ||
        !node.loadMoment.isFinite) {
      throw ArgumentError('Node coordinates and loads must be finite.');
    }
  }
  for (final member in model.members) {
    if (member.start < 0 ||
        member.end < 0 ||
        member.start >= model.nodes.length ||
        member.end >= model.nodes.length ||
        member.start == member.end ||
        !member.elasticModulusGpa.isFinite ||
        member.elasticModulusGpa <= 0 ||
        !member.areaCm2.isFinite ||
        member.areaCm2 <= 0 ||
        !member.inertiaCm4.isFinite ||
        member.inertiaCm4 <= 0) {
      throw ArgumentError('Invalid member connectivity or section properties.');
    }
    final first = model.nodes[member.start];
    final second = model.nodes[member.end];
    if ((first.x - second.x).abs() + (first.y - second.y).abs() < 1e-10) {
      throw ArgumentError('Member length must be greater than zero.');
    }
  }
  if (!model.nodes.any((node) => node.fixX || node.fixY)) {
    throw ArgumentError('At least one support is required.');
  }
}

List<List<double>> _trussLocalStiffness(DsmMember member, double length) {
  final ea = member.elasticModulusGpa * 1e9 * member.areaCm2 * 1e-4;
  final value = ea / length;
  return [
    [value, 0, -value, 0],
    [0, 0, 0, 0],
    [-value, 0, value, 0],
    [0, 0, 0, 0],
  ];
}

List<List<double>> _frameLocalStiffness(DsmMember member, double length) {
  final e = member.elasticModulusGpa * 1e9;
  final area = member.areaCm2 * 1e-4;
  final inertia = member.inertiaCm4 * 1e-8;
  final axial = e * area / length;
  final b = 12 * e * inertia / math.pow(length, 3);
  final c = 6 * e * inertia / math.pow(length, 2);
  final d = 4 * e * inertia / length;
  final f = 2 * e * inertia / length;
  return [
    [axial, 0, 0, -axial, 0, 0],
    [0, b, c, 0, -b, c],
    [0, c, d, 0, -c, f],
    [-axial, 0, 0, axial, 0, 0],
    [0, -b, -c, 0, b, -c],
    [0, c, f, 0, -c, d],
  ];
}

List<List<double>> _transformation(bool frame, double c, double s) => frame
    ? [
        [c, s, 0, 0, 0, 0],
        [-s, c, 0, 0, 0, 0],
        [0, 0, 1, 0, 0, 0],
        [0, 0, 0, c, s, 0],
        [0, 0, 0, -s, c, 0],
        [0, 0, 0, 0, 0, 1],
      ]
    : [
        [c, s, 0, 0],
        [-s, c, 0, 0],
        [0, 0, c, s],
        [0, 0, -s, c],
      ];

List<List<double>> _transformStiffness(
  List<List<double>> local,
  List<List<double>> transform,
) {
  final transpose = List.generate(
    transform.length,
    (row) => [
      for (var column = 0; column < transform.length; column++)
        transform[column][row],
    ],
  );
  return _multiplyMatrices(_multiplyMatrices(transpose, local), transform);
}

List<double> _multiply(List<List<double>> matrix, List<double> vector) =>
    List.generate(
      matrix.length,
      (row) => List.generate(
        vector.length,
        (column) => matrix[row][column] * vector[column],
      ).reduce((sum, value) => sum + value),
    );

List<List<double>> _multiplyMatrices(
  List<List<double>> first,
  List<List<double>> second,
) => List.generate(
  first.length,
  (row) => List.generate(
    second.first.length,
    (column) => List.generate(
      second.length,
      (index) => first[row][index] * second[index][column],
    ).reduce((sum, value) => sum + value),
  ),
);

List<double> _solveLinearSystem(List<List<double>> matrix, List<double> rhs) {
  final size = rhs.length;
  if (size == 0) return const [];
  final a = [
    for (var row = 0; row < size; row++) [...matrix[row], rhs[row]],
  ];
  for (var pivot = 0; pivot < size; pivot++) {
    var best = pivot;
    for (var row = pivot + 1; row < size; row++) {
      if (a[row][pivot].abs() > a[best][pivot].abs()) best = row;
    }
    if (a[best][pivot].abs() < 1e-12) {
      throw StateError(
        'The structure is unstable or improperly constrained. Check supports and connectivity.',
      );
    }
    final swap = a[pivot];
    a[pivot] = a[best];
    a[best] = swap;
    final divisor = a[pivot][pivot];
    for (var column = pivot; column <= size; column++) {
      a[pivot][column] /= divisor;
    }
    for (var row = 0; row < size; row++) {
      if (row == pivot) continue;
      final factor = a[row][pivot];
      for (var column = pivot; column <= size; column++) {
        a[row][column] -= factor * a[pivot][column];
      }
    }
  }
  return [for (var row = 0; row < size; row++) a[row][size]];
}

class _ElementData {
  const _ElementData({
    required this.localStiffness,
    required this.transformation,
    required this.globalDofs,
    required this.length,
    required this.cosine,
    required this.sine,
  });

  final List<List<double>> localStiffness;
  final List<List<double>> transformation;
  final List<int> globalDofs;
  final double length;
  final double cosine;
  final double sine;
}
