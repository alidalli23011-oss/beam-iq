import 'dart:math' as math;

import 'rc_design_profile.dart';

enum FootingMode { isolated, combined }

class FootingDesignInput {
  const FootingDesignInput({
    required this.mode,
    required this.code,
    required this.p1,
    required this.p2,
    required this.m1,
    required this.m2,
    required this.column1Length,
    required this.column1Width,
    required this.column2Length,
    required this.column2Width,
    required this.columnSpacing,
    required this.allowableBearing,
    required this.fc,
    required this.fy,
    required this.depth,
    required this.cover,
    required this.barDiameter,
  });

  final FootingMode mode;
  final RcDesignCode code;
  final double p1;
  final double p2;
  final double m1;
  final double m2;
  final double column1Length;
  final double column1Width;
  final double column2Length;
  final double column2Width;
  final double columnSpacing;
  final double allowableBearing;
  final double fc;
  final double fy;
  final double depth;
  final double cover;
  final double barDiameter;
}

class FootingShearCheck {
  const FootingShearCheck({
    required this.demand,
    required this.capacity,
  });

  final double demand;
  final double capacity;

  bool get passes => demand <= capacity;
}

class FootingFlexuralSteel {
  const FootingFlexuralSteel({
    required this.moment,
    required this.requiredAreaPerMeter,
    required this.providedAreaPerMeter,
    required this.capacityMoment,
    required this.strengthPasses,
    required this.barCount,
    required this.spacing,
  });

  final double moment;
  final double requiredAreaPerMeter;
  final double providedAreaPerMeter;
  final double capacityMoment;
  final bool strengthPasses;
  final int barCount;
  final double spacing;
}

class FootingDesignResult {
  const FootingDesignResult({
    required this.length,
    required this.width,
    required this.area,
    required this.effectiveDepth,
    required this.pressureAverage,
    required this.pressureMinimum,
    required this.pressureMaximum,
    required this.bearingPasses,
    required this.oneWayLength,
    required this.oneWayWidth,
    required this.punchingChecks,
    required this.lengthSteel,
    required this.widthSteel,
    required this.column1Offset,
    required this.column2Offset,
  });

  final double length;
  final double width;
  final double area;
  final double effectiveDepth;
  final double pressureAverage;
  final double pressureMinimum;
  final double pressureMaximum;
  final bool bearingPasses;
  final FootingShearCheck oneWayLength;
  final FootingShearCheck oneWayWidth;
  final List<FootingShearCheck> punchingChecks;
  final FootingFlexuralSteel lengthSteel;
  final FootingFlexuralSteel widthSteel;
  final double column1Offset;
  final double column2Offset;

  bool get punchingPasses => punchingChecks.every((check) => check.passes);
  bool get oneWayPasses => oneWayLength.passes && oneWayWidth.passes;
}

FootingDesignResult designFooting(FootingDesignInput input) {
  final numbers = [
    input.p1,
    input.m1,
    input.column1Length,
    input.column1Width,
    input.allowableBearing,
    input.fc,
    input.fy,
    input.depth,
    input.cover,
    input.barDiameter,
    if (input.mode == FootingMode.combined) ...[
      input.p2,
      input.m2,
      input.column2Length,
      input.column2Width,
      input.columnSpacing,
    ],
  ];
  if (numbers.any((value) => !value.isFinite)) {
    throw ArgumentError('All footing inputs must be finite.');
  }
  if (input.p1 <= 0 ||
      input.column1Length <= 0 ||
      input.column1Width <= 0 ||
      input.allowableBearing <= 0 ||
      input.fc <= 0 ||
      input.fy <= 0 ||
      input.depth <= input.cover + input.barDiameter / 2 ||
      input.cover < 0 ||
      input.barDiameter <= 0) {
    throw ArgumentError('Provide positive loads, dimensions, and strengths.');
  }
  if (input.mode == FootingMode.combined &&
      (input.p2 <= 0 ||
          input.column2Length <= 0 ||
          input.column2Width <= 0 ||
          input.columnSpacing <= 0)) {
    throw ArgumentError('Combined footing requires a second column and spacing.');
  }
  if (input.mode == FootingMode.isolated && input.p2 < 0) {
    throw ArgumentError('The second column load cannot be negative.');
  }

  const strengthLoadFactor = 1.4;
  const edgeAllowance = .30;
  final isCombined = input.mode == FootingMode.combined;
  final pTotal = input.p1 + (isCombined ? input.p2 : 0);
  final requiredArea = pTotal / input.allowableBearing;
  final xResultant = isCombined
      ? (input.p2 * input.columnSpacing + input.m1 + input.m2) / pTotal
      : 0.0;

  late double length;
  late double width;
  if (isCombined) {
    final halfSpan = math.max(
      input.column1Length / 2000 + xResultant.abs(),
      input.column2Length / 2000 + (input.columnSpacing - xResultant).abs(),
    );
    length = math.max(math.sqrt(requiredArea), 2 * halfSpan + edgeAllowance);
    width = math.max(
      math.sqrt(requiredArea),
      math.max(input.column1Width, input.column2Width) / 1000 + edgeAllowance,
    );
    if (length * width < requiredArea) {
      width = requiredArea / length;
    }
  } else {
    width = math.max(
      math.sqrt(requiredArea),
      input.column1Width / 1000 + edgeAllowance,
    );
    length = math.max(
      math.sqrt(requiredArea),
      input.column1Length / 1000 + edgeAllowance,
    );
    final eccentricity = input.m1.abs() / input.p1;
    length = math.max(length, eccentricity * 6 * 1.02);
    for (var iteration = 0; iteration < 80; iteration++) {
      final average = input.p1 / (length * width);
      final bending = 6 * input.m1.abs() / (width * length * length);
      final maximum = average + bending;
      if (maximum <= input.allowableBearing) break;
      final scale = math.sqrt(maximum / input.allowableBearing) * 1.005;
      length *= scale;
      width *= scale;
    }
  }

  length = _roundUp(length, .1);
  width = _roundUp(width, .1);
  final area = length * width;
  final pressureAverage = pTotal / area;
  final pressureMoment = isCombined
      ? 0.0
      : 6 * input.m1.abs() / (width * length * length);
  final pressureMinimum = pressureAverage - pressureMoment;
  final pressureMaximum = pressureAverage + pressureMoment;
  final effectiveDepth = input.depth - input.cover - input.barDiameter / 2;
  final factoredPressure = pressureAverage * strengthLoadFactor;
  final designProfile = input.code == RcDesignCode.aci318m
      ? RcDesignProfile.aci318m
      : RcDesignProfile.iraqiSbc304;
  final phiShear = designProfile.shearPhi;
  final phiFlexure = designProfile.flexurePhi;

  final columnData = isCombined
      ? [
          (
            x: -xResultant,
            load: input.p1,
            columnLength: input.column1Length,
            columnWidth: input.column1Width,
          ),
          (
            x: input.columnSpacing - xResultant,
            load: input.p2,
            columnLength: input.column2Length,
            columnWidth: input.column2Width,
          ),
        ]
      : [
          (
            x: 0.0,
            load: input.p1,
            columnLength: input.column1Length,
            columnWidth: input.column1Width,
          ),
        ];
  final oneWayLengthCantilever = columnData
      .map(
        (column) => math.max(
          0.0,
          math.max(
            length / 2 +
                column.x -
                column.columnLength / 2000 -
                effectiveDepth / 1000,
            length / 2 -
                column.x -
                column.columnLength / 2000 -
                effectiveDepth / 1000,
          ),
        ),
      )
      .reduce(math.max);
  final oneWayLengthDemand = factoredPressure * oneWayLengthCantilever;
  final smallestColumnWidth = columnData
      .map((column) => column.columnWidth)
      .reduce(math.min);
  final oneWayWidthDemand =
      factoredPressure *
      math.max(
        0.0,
        width / 2 - smallestColumnWidth / 2000 - effectiveDepth / 1000,
      );
  final oneWayCapacity =
      phiShear * .17 * math.sqrt(input.fc) * 1000 * effectiveDepth / 1000;

  final punchingChecks = <FootingShearCheck>[];
  for (final column in columnData) {
    final columnLength = column.columnLength;
    final columnWidth = column.columnWidth;
    final d = effectiveDepth;
    final perimeter =
        2 * (columnLength + columnWidth + 2 * d);
    final beta = math.max(columnLength, columnWidth) /
        math.min(columnLength, columnWidth);
    final sizeEffect =
        .083 * (2 + 40 * d / perimeter) * math.sqrt(input.fc);
    final concreteStress = math.min(
      .33 * math.sqrt(input.fc),
      math.min(
        (.17 + .33 / beta) * math.sqrt(input.fc),
        sizeEffect,
      ),
    );
    final criticalArea =
        (columnLength + d) * (columnWidth + d) / 1e6;
    final enclosedLoad = columnData
        .where(
          (other) =>
              (other.x - column.x).abs() <=
              (other.columnLength + columnLength) / 2000 + d / 1000,
        )
        .fold<double>(0, (total, enclosed) => total + enclosed.load);
    final demand = math.max(
      0.0,
      strengthLoadFactor * enclosedLoad -
          factoredPressure * criticalArea,
    );
    final capacity =
        phiShear * concreteStress * perimeter * d / 1000;
    punchingChecks.add(
      FootingShearCheck(demand: demand, capacity: capacity),
    );
  }

  final longDirectionMoment = _longitudinalMomentPerMeter(
    input: input,
    isCombined: isCombined,
    length: length,
    width: width,
    pressure: factoredPressure,
    resultantOffset: xResultant,
    loadFactor: strengthLoadFactor,
  );
  final transverseCantilever = math.max(
    0.0,
    width / 2 -
        math.max(input.column1Width, isCombined ? input.column2Width : 0) /
            2000,
  );
  final transverseMoment =
      factoredPressure * transverseCantilever * transverseCantilever / 2;
  final lengthSteel = _designSteel(
    momentPerMeter: longDirectionMoment,
    depth: effectiveDepth,
    totalDepth: input.depth,
    fy: input.fy,
    fc: input.fc,
    phi: phiFlexure,
    barsAcross: width,
    cover: input.cover,
    barDiameter: input.barDiameter,
  );
  final widthSteel = _designSteel(
    momentPerMeter: transverseMoment,
    depth: effectiveDepth,
    totalDepth: input.depth,
    fy: input.fy,
    fc: input.fc,
    phi: phiFlexure,
    barsAcross: length,
    cover: input.cover,
    barDiameter: input.barDiameter,
  );

  return FootingDesignResult(
    length: length,
    width: width,
    area: area,
    effectiveDepth: effectiveDepth,
    pressureAverage: pressureAverage,
    pressureMinimum: pressureMinimum,
    pressureMaximum: pressureMaximum,
    bearingPasses: pressureMaximum <= input.allowableBearing &&
        pressureMinimum >= 0,
    oneWayLength: FootingShearCheck(
      demand: oneWayLengthDemand,
      capacity: oneWayCapacity,
    ),
    oneWayWidth: FootingShearCheck(
      demand: oneWayWidthDemand,
      capacity: oneWayCapacity,
    ),
    punchingChecks: punchingChecks,
    lengthSteel: lengthSteel,
    widthSteel: widthSteel,
    column1Offset: isCombined ? -xResultant : 0,
    column2Offset: isCombined ? input.columnSpacing - xResultant : 0,
  );
}

double _longitudinalMomentPerMeter({
  required FootingDesignInput input,
  required bool isCombined,
  required double length,
  required double width,
  required double pressure,
  required double resultantOffset,
  required double loadFactor,
}) {
  final columnPositions = isCombined
      ? [
          (length / 2 - resultantOffset, input.p1, input.m1),
          (
            length / 2 + input.columnSpacing - resultantOffset,
            input.p2,
            input.m2,
          ),
        ]
      : [(length / 2, input.p1, input.m1)];
  var maximumMoment = 0.0;
  const samples = 400;
  for (var sample = 0; sample <= samples; sample++) {
    final x = length * sample / samples;
    var moment = pressure * width * x * x / 2;
    if (!isCombined) {
      final gradient = 12 * input.m1 * loadFactor /
          (width * length * length * length);
      moment += gradient * width *
          (x * x * x / 6 - length * x * x / 4);
    }
    for (final (position, load, appliedMoment) in columnPositions) {
      if (x >= position) {
        moment -= loadFactor * load * (x - position);
        moment -= loadFactor * appliedMoment;
      }
    }
    maximumMoment = math.max(maximumMoment, moment.abs());
  }
  return maximumMoment / width;
}

FootingFlexuralSteel _designSteel({
  required double momentPerMeter,
  required double depth,
  required double totalDepth,
  required double fy,
  required double fc,
  required double phi,
  required double barsAcross,
  required double cover,
  required double barDiameter,
}) {
  final b = 1000.0;
  final momentNmm = momentPerMeter * 1e6;
  final quadratic = phi * fy * fy / (2 * .85 * fc * b);
  final linear = phi * fy * depth;
  final discriminant = math.max(
    0.0,
    linear * linear - 4 * quadratic * momentNmm,
  );
  final flexuralArea = quadratic == 0
      ? 0.0
      : (linear - math.sqrt(discriminant)) / (2 * quadratic);
  final minimumArea = .0018 * b * totalDepth;
  final requiredArea = math.max(flexuralArea, minimumArea);
  final barArea = math.pi * barDiameter * barDiameter / 4;
  final spacing = math.min(
    300.0,
    math.max(75.0, barArea * 1000 / requiredArea),
  );
  final netSpan = math.max(0.0, barsAcross * 1000 - 2 * cover);
  final count = math.max(2, (netSpan / spacing).ceil() + 1);
  final providedArea = barArea * 1000 / spacing;
  final compressionBlock = providedArea * fy / (.85 * fc * b);
  final capacityMoment =
      phi *
      providedArea *
      fy *
      math.max(0.0, depth - compressionBlock / 2) /
      1e6;
  return FootingFlexuralSteel(
    moment: momentPerMeter,
    requiredAreaPerMeter: requiredArea,
    providedAreaPerMeter: providedArea,
    capacityMoment: capacityMoment,
    strengthPasses: capacityMoment >= momentPerMeter,
    barCount: count,
    spacing: spacing,
  );
}

double _roundUp(double value, double increment) =>
    (value / increment).ceil() * increment;
