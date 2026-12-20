import 'dart:math' as math;

class ForceVector {
  const ForceVector({
    required this.magnitude,
    required this.angleDegrees,
    this.label = '',
  });

  final double magnitude;
  final double angleDegrees;
  final String label;

  double get angleRadians => angleDegrees * math.pi / 180.0;
  double get fx => magnitude * math.cos(angleRadians);
  double get fy => magnitude * math.sin(angleRadians);
}

class ForceResultantStep {
  const ForceResultantStep({
    required this.index,
    required this.label,
    required this.magnitude,
    required this.angleDegrees,
    required this.fx,
    required this.fy,
  });

  final int index;
  final String label;
  final double magnitude;
  final double angleDegrees;
  final double fx;
  final double fy;
}

class ForceResultantResult {
  const ForceResultantResult({
    required this.forces,
    required this.steps,
    required this.rx,
    required this.ry,
    required this.resultant,
    required this.angleDegrees,
    required this.quadrant,
  });

  final List<ForceVector> forces;
  final List<ForceResultantStep> steps;
  final double rx;
  final double ry;
  final double resultant;
  final double angleDegrees;
  final int quadrant;
}

ForceResultantResult calculateForceResultant(List<ForceVector> forces) {
  if (forces.isEmpty) {
    return const ForceResultantResult(
      forces: [],
      steps: [],
      rx: 0,
      ry: 0,
      resultant: 0,
      angleDegrees: 0,
      quadrant: 0,
    );
  }

  final steps = <ForceResultantStep>[];
  var totalRx = 0.0;
  var totalRy = 0.0;

  for (var i = 0; i < forces.length; i++) {
    final force = forces[i];
    final fx = force.fx;
    final fy = force.fy;
    totalRx += fx;
    totalRy += fy;

    steps.add(
      ForceResultantStep(
        index: i + 1,
        label: force.label.isNotEmpty ? force.label : 'F${i + 1}',
        magnitude: force.magnitude,
        angleDegrees: force.angleDegrees,
        fx: fx,
        fy: fy,
      ),
    );
  }

  final resultant = math.sqrt(totalRx * totalRx + totalRy * totalRy);
  double rad = math.atan2(totalRy, totalRx);
  double deg = rad * 180.0 / math.pi;
  if (deg < 0) {
    deg += 360.0;
  }

  int q = 1;
  if (totalRx > 0 && totalRy >= 0) {
    q = 1;
  } else if (totalRx <= 0 && totalRy > 0) {
    q = 2;
  } else if (totalRx < 0 && totalRy <= 0) {
    q = 3;
  } else if (totalRx >= 0 && totalRy < 0) {
    q = 4;
  }

  return ForceResultantResult(
    forces: forces,
    steps: steps,
    rx: totalRx,
    ry: totalRy,
    resultant: resultant,
    angleDegrees: deg,
    quadrant: q,
  );
}


class RectPart {
  const RectPart({
    required this.x,
    required this.y,
    required this.width,
    required this.height,
    required this.label,
  });

  final double x;
  final double y;
  final double width;
  final double height;
  final String label;

  double get area => width * height;
  double get centerX => x + width / 2;
  double get centerY => y + height / 2;
  double get localIx => width * math.pow(height, 3) / 12;
  double get localIy => height * math.pow(width, 3) / 12;
}

class SectionStep {
  const SectionStep({
    required this.part,
    required this.area,
    required this.dx,
    required this.dy,
    required this.ix,
    required this.iy,
  });

  final RectPart part;
  final double area;
  final double dx;
  final double dy;
  final double ix;
  final double iy;
}

class SectionResult {
  const SectionResult({
    required this.area,
    required this.xBar,
    required this.yBar,
    required this.ix,
    required this.iy,
    required this.steps,
  });

  final double area;
  final double xBar;
  final double yBar;
  final double ix;
  final double iy;
  final List<SectionStep> steps;
}

SectionResult analyzeSection(List<RectPart> parts) {
  if (parts.isEmpty ||
      parts.any(
        (part) =>
            !part.x.isFinite ||
            !part.y.isFinite ||
            !part.width.isFinite ||
            !part.height.isFinite ||
            part.width <= 0 ||
            part.height <= 0,
      )) {
    throw ArgumentError('Section parts must have finite positive dimensions.');
  }

  final area = parts.fold<double>(0, (sum, part) => sum + part.area);
  final xBar =
      parts.fold<double>(0, (sum, part) => sum + part.area * part.centerX) /
      area;
  final yBar =
      parts.fold<double>(0, (sum, part) => sum + part.area * part.centerY) /
      area;
  final steps = parts
      .map(
        (part) => SectionStep(
          part: part,
          area: part.area,
          dx: part.centerX - xBar,
          dy: part.centerY - yBar,
          ix: part.localIx + part.area * math.pow(part.centerY - yBar, 2),
          iy: part.localIy + part.area * math.pow(part.centerX - xBar, 2),
        ),
      )
      .toList(growable: false);
  return SectionResult(
    area: area,
    xBar: xBar,
    yBar: yBar,
    ix: steps.fold<double>(0, (sum, step) => sum + step.ix),
    iy: steps.fold<double>(0, (sum, step) => sum + step.iy),
    steps: steps,
  );
}

class TrussNode {
  const TrussNode(this.x, this.y, {this.loadY = 0});

  final double x;
  final double y;
  final double loadY;
}

class TrussMember {
  const TrussMember(this.start, this.end, this.label);

  final int start;
  final int end;
  final String label;
}

class TrussModel {
  const TrussModel({
    required this.nodes,
    required this.members,
    required this.pinNode,
    required this.rollerNode,
  });

  final List<TrussNode> nodes;
  final List<TrussMember> members;
  final int pinNode;
  final int rollerNode;
}

class TrussResult {
  const TrussResult({
    required this.memberForces,
    required this.reactionX,
    required this.reactionPinY,
    required this.reactionRollerY,
  });

  final List<double> memberForces;
  final double reactionX;
  final double reactionPinY;
  final double reactionRollerY;
}

TrussResult solveTruss(TrussModel model) {
  final nodes = model.nodes;
  final members = model.members;
  if (nodes.length < 3 ||
      members.length != 2 * nodes.length - 3 ||
      model.pinNode == model.rollerNode ||
      model.pinNode < 0 ||
      model.rollerNode < 0 ||
      model.pinNode >= nodes.length ||
      model.rollerNode >= nodes.length) {
    throw ArgumentError('The truss must be a stable, determinate plane truss.');
  }
  final pin = nodes[model.pinNode];
  final roller = nodes[model.rollerNode];
  final supportSpan = roller.x - pin.x;
  if (supportSpan.abs() < 1e-10) {
    throw ArgumentError(
      'Pin and roller supports must be horizontally separated.',
    );
  }

  var totalLoadY = 0.0;
  var totalMomentAtPin = 0.0;
  for (final node in nodes) {
    if (!node.x.isFinite || !node.y.isFinite || !node.loadY.isFinite) {
      throw ArgumentError('Node coordinates and loads must be finite.');
    }
    totalLoadY += node.loadY;
    totalMomentAtPin += (node.x - pin.x) * node.loadY;
  }
  final rollerY = -totalMomentAtPin / supportSpan;
  final pinY = -totalLoadY - rollerY;

  final forces = List<double?>.filled(members.length, null);
  final solvedNodes = <int>{};
  var progressed = true;
  while (solvedNodes.length < nodes.length && progressed) {
    progressed = false;
    for (var nodeIndex = 0; nodeIndex < nodes.length; nodeIndex++) {
      final connected = <(int, double, double)>[];
      for (var memberIndex = 0; memberIndex < members.length; memberIndex++) {
        final member = members[memberIndex];
        if (member.start != nodeIndex && member.end != nodeIndex) continue;
        final other = member.start == nodeIndex ? member.end : member.start;
        final dx = nodes[other].x - nodes[nodeIndex].x;
        final dy = nodes[other].y - nodes[nodeIndex].y;
        final length = math.sqrt(dx * dx + dy * dy);
        if (length < 1e-10) {
          throw ArgumentError('A truss member cannot have zero length.');
        }
        connected.add((memberIndex, dx / length, dy / length));
      }

      final known = connected.where((entry) => forces[entry.$1] != null);
      final unknown = connected
          .where((entry) => forces[entry.$1] == null)
          .toList();
      var rhsX = 0.0;
      var rhsY = -nodes[nodeIndex].loadY;
      for (final entry in known) {
        final force = forces[entry.$1]!;
        rhsX -= force * entry.$2;
        rhsY -= force * entry.$3;
      }
      if (nodeIndex == model.pinNode) {
        rhsX -= 0;
        rhsY -= pinY;
      }
      if (nodeIndex == model.rollerNode) rhsY -= rollerY;

      if (unknown.isEmpty) {
        if (rhsX.abs() > 1e-6 || rhsY.abs() > 1e-6) continue;
        solvedNodes.add(nodeIndex);
        continue;
      }
      if (unknown.length == 1) {
        final entry = unknown.single;
        final useX = entry.$2.abs() >= entry.$3.abs();
        final coefficient = useX ? entry.$2 : entry.$3;
        final rhs = useX ? rhsX : rhsY;
        if (coefficient.abs() < 1e-10) continue;
        final force = rhs / coefficient;
        final residualX = rhsX - force * entry.$2;
        final residualY = rhsY - force * entry.$3;
        if (residualX.abs() > 1e-6 || residualY.abs() > 1e-6) continue;
        forces[entry.$1] = force;
        solvedNodes.add(nodeIndex);
        progressed = true;
      } else if (unknown.length == 2) {
        final first = unknown[0];
        final second = unknown[1];
        final determinant = first.$2 * second.$3 - second.$2 * first.$3;
        if (determinant.abs() < 1e-10) continue;
        forces[first.$1] = (rhsX * second.$3 - second.$2 * rhsY) / determinant;
        forces[second.$1] = (first.$2 * rhsY - rhsX * first.$3) / determinant;
        solvedNodes.add(nodeIndex);
        progressed = true;
      }
    }
  }

  if (forces.any((force) => force == null)) {
    throw StateError(
      'تعذر حل الجملون؛ تحقق من استقراره ومن كفاية المساند والأعضاء.',
    );
  }
  return TrussResult(
    memberForces: forces.cast<double>(),
    reactionX: 0,
    reactionPinY: pinY,
    reactionRollerY: rollerY,
  );
}
