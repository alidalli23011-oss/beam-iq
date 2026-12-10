import 'dart:math' as math;

import 'rc_design_profile.dart';

enum ColumnTransverseReinforcement { tied, spiral }

class ColumnPmInput {
  const ColumnPmInput({
    required this.width,
    required this.depth,
    required this.cover,
    required this.tieDiameter,
    required this.barDiameter,
    required this.barCount,
    required this.fc,
    required this.fy,
    required this.pu,
    required this.mu,
    required this.reinforcement,
    required this.code,
  });

  final double width;
  final double depth;
  final double cover;
  final double tieDiameter;
  final double barDiameter;
  final int barCount;
  final double fc;
  final double fy;
  final double pu;
  final double mu;
  final ColumnTransverseReinforcement reinforcement;
  final RcDesignCode code;
}

class ColumnPmPoint {
  const ColumnPmPoint({
    required this.pn,
    required this.mn,
    required this.phiPn,
    required this.phiMn,
    required this.tensionStrain,
    required this.neutralAxis,
    required this.label,
  });

  final double pn;
  final double mn;
  final double phiPn;
  final double phiMn;
  final double tensionStrain;
  final double neutralAxis;
  final String label;
}

class ColumnPmResult {
  const ColumnPmResult({
    required this.points,
    required this.pureCompression,
    required this.balanced,
    required this.tensionControlled,
    required this.pureBending,
    required this.momentCapacity,
    required this.utilization,
    required this.passes,
  });

  final List<ColumnPmPoint> points;
  final ColumnPmPoint pureCompression;
  final ColumnPmPoint balanced;
  final ColumnPmPoint tensionControlled;
  final ColumnPmPoint pureBending;
  final double momentCapacity;
  final double utilization;
  final bool passes;
}

ColumnPmResult calculateColumnPmInteraction(ColumnPmInput input) {
  final numericInputs = [
    input.width,
    input.depth,
    input.cover,
    input.tieDiameter,
    input.barDiameter,
    input.fc,
    input.fy,
    input.pu,
    input.mu,
  ];
  if (numericInputs.any((value) => !value.isFinite) ||
      input.width <= 0 ||
      input.depth <= 0 ||
      input.cover < 0 ||
      input.tieDiameter <= 0 ||
      input.barDiameter <= 0 ||
      input.fc <= 0 ||
      input.fy <= 0 ||
      input.pu < 0 ||
      input.mu < 0 ||
      input.barCount < 4) {
    throw ArgumentError('Invalid column P-M interaction inputs.');
  }
  final steelY = input.cover + input.tieDiameter + input.barDiameter / 2;
  if (steelY * 2 >= input.depth || steelY * 2 >= input.width) {
    throw ArgumentError('Column cover leaves no room for longitudinal bars.');
  }

  const steelModulus = 200000.0;
  const concreteUltimateStrain = .003;
  final grossArea = input.width * input.depth;
  final barArea = math.pi * input.barDiameter * input.barDiameter / 4;
  final steelArea = barArea * input.barCount;
  if (steelArea >= grossArea) {
    throw ArgumentError(
      'Longitudinal steel area must be less than gross area.',
    );
  }
  final beta1 = input.fc <= 28
      ? .85
      : (0.85 - 0.05 * (input.fc - 28) / 7).clamp(.65, .85).toDouble();
  final phiCompression =
      input.reinforcement == ColumnTransverseReinforcement.tied
      ? (input.code == RcDesignCode.aci318m
            ? RcDesignProfile.aci318m.columnPhi
            : RcDesignProfile.iraqiSbc304.columnPhi)
      : .75;
  final axialLimitFactor =
      input.reinforcement == ColumnTransverseReinforcement.tied ? .80 : .85;
  final barPositions = _barPositions(
    count: input.barCount,
    width: input.width,
    depth: input.depth,
    cover: steelY,
  );
  final d = input.depth - steelY;
  final balancedNeutralAxis =
      concreteUltimateStrain *
      d /
      (concreteUltimateStrain + input.fy / steelModulus);
  final tensionControlledNeutralAxis =
      concreteUltimateStrain * d / (concreteUltimateStrain + .005);

  ColumnPmPoint pointAt(double c, String label) {
    final blockDepth = math.min(beta1 * c, input.depth);
    final concreteForce = .85 * input.fc * input.width * blockDepth;
    var axialForce = concreteForce;
    var moment = concreteForce * (input.depth / 2 - blockDepth / 2);
    var maximumTensionStrain = 0.0;
    for (final y in barPositions) {
      final strain = concreteUltimateStrain * (1 - y / c);
      final steelStress = (strain * steelModulus)
          .clamp(-input.fy, input.fy)
          .toDouble();
      final inCompressionBlock = y <= blockDepth;
      final steelForce =
          barArea * (steelStress - (inCompressionBlock ? .85 * input.fc : 0));
      axialForce += steelForce;
      moment += steelForce * (input.depth / 2 - y);
      maximumTensionStrain = math.max(maximumTensionStrain, -strain);
    }
    final phi = maximumTensionStrain <= .002
        ? phiCompression
        : maximumTensionStrain >= .005
        ? .90
        : phiCompression +
              (.90 - phiCompression) * (maximumTensionStrain - .002) / .003;
    return ColumnPmPoint(
      pn: axialForce / 1000,
      mn: moment.abs() / 1e6,
      phiPn: phi * axialForce / 1000,
      phiMn: phi * moment.abs() / 1e6,
      tensionStrain: maximumTensionStrain,
      neutralAxis: c,
      label: label,
    );
  }

  final pureCompressionPn =
      axialLimitFactor *
      (.85 * input.fc * (grossArea - steelArea) + input.fy * steelArea) /
      1000;
  final pureCompression = ColumnPmPoint(
    pn: pureCompressionPn,
    mn: 0,
    phiPn: phiCompression * pureCompressionPn,
    phiMn: 0,
    tensionStrain: 0,
    neutralAxis: input.depth * 1000,
    label: 'Pure compression',
  );
  final balanced = pointAt(balancedNeutralAxis, 'Balanced');
  final tensionControlled = pointAt(
    tensionControlledNeutralAxis,
    'Tension-controlled',
  );

  var low = input.depth * .0001;
  var high = input.depth * 1000;
  for (var iteration = 0; iteration < 80; iteration++) {
    final middle = (low + high) / 2;
    if (pointAt(middle, '').pn > 0) {
      high = middle;
    } else {
      low = middle;
    }
  }
  final pureBending = pointAt((low + high) / 2, 'Pure bending');

  final points = <ColumnPmPoint>[pureCompression];
  for (var index = 0; index <= 180; index++) {
    final fraction = index / 180;
    final c = input.depth * math.pow(100000, 1 - fraction);
    points.add(pointAt(c.toDouble(), ''));
  }
  points.addAll([balanced, tensionControlled, pureBending]);
  points.sort((a, b) => b.neutralAxis.compareTo(a.neutralAxis));
  final uniquePoints = <ColumnPmPoint>[];
  for (final point in points) {
    if (uniquePoints.isEmpty ||
        (point.neutralAxis - uniquePoints.last.neutralAxis).abs() >
            input.depth * .00001) {
      uniquePoints.add(point);
    }
  }
  if (uniquePoints.first.neutralAxis > input.depth * 999) {
    uniquePoints.insert(0, pureCompression);
  } else {
    uniquePoints[0] = pureCompression;
  }
  final capacity = _momentCapacityAtAxialLoad(uniquePoints, input.pu);
  final utilization = capacity > 0 ? input.mu / capacity : double.infinity;
  return ColumnPmResult(
    points: List.unmodifiable(uniquePoints),
    pureCompression: pureCompression,
    balanced: balanced,
    tensionControlled: tensionControlled,
    pureBending: pureBending,
    momentCapacity: capacity,
    utilization: utilization,
    passes: utilization <= 1,
  );
}

List<double> _barPositions({
  required int count,
  required double width,
  required double depth,
  required double cover,
}) {
  final pairCount = count ~/ 2;
  final positions = <double>[];
  for (var index = 0; index < pairCount; index++) {
    final y = pairCount == 1
        ? depth / 2
        : cover + (depth - 2 * cover) * index / (pairCount - 1);
    positions
      ..add(y)
      ..add(y);
  }
  if (count.isOdd) positions.add(depth / 2);
  return positions;
}

double _momentCapacityAtAxialLoad(
  List<ColumnPmPoint> points,
  double axialLoad,
) {
  var maximum = 0.0;
  for (var index = 0; index < points.length - 1; index++) {
    final first = points[index];
    final second = points[index + 1];
    final minP = math.min(first.phiPn, second.phiPn);
    final maxP = math.max(first.phiPn, second.phiPn);
    if (axialLoad < minP || axialLoad > maxP) continue;
    final deltaP = second.phiPn - first.phiPn;
    if (deltaP.abs() < 1e-9) {
      maximum = math.max(maximum, math.max(first.phiMn, second.phiMn));
      continue;
    }
    final ratio = (axialLoad - first.phiPn) / deltaP;
    maximum = math.max(
      maximum,
      first.phiMn + ratio * (second.phiMn - first.phiMn),
    );
  }
  return maximum;
}
