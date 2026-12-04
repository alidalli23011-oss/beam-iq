import 'dart:math' as math;

enum LevelingMethod { riseAndFall, heightOfCollimation }

double parseSurveyDirection(String direction, {bool bearing = false}) {
  final normalized = direction.trim().toUpperCase().replaceAll(
    RegExp(r'\s+'),
    '',
  );
  if (!bearing) {
    final azimuth = double.tryParse(normalized);
    if (azimuth == null || !azimuth.isFinite) {
      throw FormatException('Enter an azimuth in degrees.', direction);
    }
    return azimuth;
  }
  final match = RegExp(r'^([NS])(\d+(?:\.\d+)?)([EW])$').firstMatch(normalized);
  if (match == null) {
    throw FormatException('Enter a quadrant bearing such as N30E.', direction);
  }
  final angle = double.parse(match.group(2)!);
  if (angle < 0 || angle > 90) {
    throw FormatException(
      'A quadrant bearing angle must be 0 to 90 degrees.',
      direction,
    );
  }
  return switch ('${match.group(1)}${match.group(3)}') {
    'NE' => angle,
    'NW' => 360 - angle,
    'SE' => 180 - angle,
    'SW' => 180 + angle,
    _ => throw FormatException('Invalid quadrant bearing.', direction),
  };
}

class LevelingObservation {
  const LevelingObservation({
    required this.station,
    required this.chainage,
    required this.backSight,
    required this.intermediateSight,
    required this.foreSight,
    this.note = '',
  });

  final String station;
  final double chainage;
  final double? backSight;
  final double? intermediateSight;
  final double? foreSight;
  final String note;
}

class LevelingResultRow {
  const LevelingResultRow({
    required this.station,
    required this.chainage,
    required this.backSight,
    required this.intermediateSight,
    required this.foreSight,
    required this.heightOfCollimation,
    required this.reducedLevel,
    required this.rise,
    required this.fall,
    required this.adjustedReducedLevel,
    required this.note,
  });

  final String station;
  final double chainage;
  final double? backSight;
  final double? intermediateSight;
  final double? foreSight;
  final double? heightOfCollimation;
  final double reducedLevel;
  final double rise;
  final double fall;
  final double adjustedReducedLevel;
  final String note;
}

class LevelingResult {
  const LevelingResult({
    required this.rows,
    required this.sumBackSight,
    required this.sumForeSight,
    required this.sumRise,
    required this.sumFall,
    required this.closureError,
    required this.adjustedClosureError,
    required this.closureWithinTolerance,
  });

  final List<LevelingResultRow> rows;
  final double sumBackSight;
  final double sumForeSight;
  final double sumRise;
  final double sumFall;
  final double closureError;
  final double adjustedClosureError;
  final bool closureWithinTolerance;
}

class GridEarthworkResult {
  const GridEarthworkResult({
    required this.cutVolume,
    required this.fillVolume,
    required this.netVolume,
    required this.cutDepths,
    required this.fillDepths,
  });

  final double cutVolume;
  final double fillVolume;
  final double netVolume;
  final List<double> cutDepths;
  final List<double> fillDepths;
}

class CrossSection {
  const CrossSection({
    required this.chainage,
    required this.cutArea,
    required this.fillArea,
    this.midCutArea,
    this.midFillArea,
  });

  final double chainage;
  final double cutArea;
  final double fillArea;
  final double? midCutArea;
  final double? midFillArea;
}

class EarthworkVolumeResult {
  const EarthworkVolumeResult({
    required this.cutVolume,
    required this.fillVolume,
    required this.netVolume,
  });

  final double cutVolume;
  final double fillVolume;
  final double netVolume;
}

class TraverseLeg {
  const TraverseLeg({
    required this.name,
    required this.length,
    required this.azimuthDegrees,
  });

  final String name;
  final double length;
  final double azimuthDegrees;
}

class TraversePoint {
  const TraversePoint({
    required this.name,
    required this.easting,
    required this.northing,
  });

  final String name;
  final double easting;
  final double northing;
}

class TraverseResult {
  const TraverseResult({
    required this.points,
    required this.totalLength,
    required this.departureError,
    required this.latitudeError,
    required this.linearMisclosure,
    required this.relativePrecision,
    required this.area,
  });

  final List<TraversePoint> points;
  final double totalLength;
  final double departureError;
  final double latitudeError;
  final double linearMisclosure;
  final double relativePrecision;
  final double area;
}

double _positive(double value, String name) {
  if (!value.isFinite || value <= 0) {
    throw ArgumentError.value(value, name, 'Must be finite and positive.');
  }
  return value;
}

double _nonNegative(double value, String name) {
  if (!value.isFinite || value < 0) {
    throw ArgumentError.value(value, name, 'Must be finite and non-negative.');
  }
  return value;
}

LevelingResult calculateLeveling({
  required double benchmarkLevel,
  required List<LevelingObservation> observations,
  LevelingMethod method = LevelingMethod.heightOfCollimation,
  double? closingBenchmarkLevel,
  double allowableMisclosureMm = 20,
  bool adjustMisclosure = false,
}) {
  if (!benchmarkLevel.isFinite) {
    throw ArgumentError.value(benchmarkLevel, 'benchmarkLevel');
  }
  _nonNegative(allowableMisclosureMm, 'allowableMisclosureMm');
  if (observations.isEmpty) {
    throw ArgumentError('At least one observation is required.');
  }

  var currentLevel = benchmarkLevel;
  double? heightOfCollimation;
  var sumBs = 0.0;
  var sumFs = 0.0;
  var sumRise = 0.0;
  var sumFall = 0.0;
  double? previousPointLevel = benchmarkLevel;
  var previousChainage = 0.0;
  final rows = <LevelingResultRow>[];

  for (var index = 0; index < observations.length; index++) {
    final observation = observations[index];
    if (!observation.chainage.isFinite ||
        observation.chainage < previousChainage) {
      throw ArgumentError.value(
        observation.chainage,
        'chainage',
        'Must be finite and non-decreasing.',
      );
    }
    previousChainage = observation.chainage;
    final readings = [
      observation.backSight,
      observation.intermediateSight,
      observation.foreSight,
    ].whereType<double>().toList();
    if (readings.length != 1 ||
        readings.any((value) => !value.isFinite || value < 0)) {
      throw ArgumentError(
        'Each leveling row must contain exactly one non-negative reading.',
      );
    }
    final bs = observation.backSight;
    final isReading = observation.intermediateSight;
    final fs = observation.foreSight;
    if (bs != null) {
      sumBs += bs;
      heightOfCollimation = currentLevel + bs;
    }
    if (fs != null) sumFs += fs;
    if ((isReading != null || fs != null) && heightOfCollimation == null) {
      throw ArgumentError(
        'A back sight must establish height of collimation before IS or FS.',
      );
    }

    final observedPointLevel = bs != null
        ? currentLevel
        : isReading != null
        ? heightOfCollimation! - isReading
        : fs != null
        ? heightOfCollimation! - fs
        : null;
    var rise = 0.0;
    var fall = 0.0;
    if (observedPointLevel != null) {
      if (previousPointLevel != null) {
        final difference = observedPointLevel - previousPointLevel;
        if (difference > 0) {
          rise = difference;
          sumRise += rise;
        } else {
          fall = -difference;
          sumFall += fall;
        }
      }
      currentLevel = observedPointLevel;
      previousPointLevel = observedPointLevel;
    }
    final rlForRow = observedPointLevel ?? currentLevel;
    rows.add(
      LevelingResultRow(
        station: observation.station,
        chainage: observation.chainage,
        backSight: bs,
        intermediateSight: isReading,
        foreSight: fs,
        heightOfCollimation: heightOfCollimation,
        reducedLevel: rlForRow,
        rise: rise,
        fall: fall,
        adjustedReducedLevel: rlForRow,
        note: observation.note,
      ),
    );
  }

  if (observations.first.backSight == null) {
    throw ArgumentError(
      'The first reading must be a back sight on the benchmark.',
    );
  }
  final rawLastLevel = currentLevel;
  final hasClosingBenchmark = closingBenchmarkLevel != null;
  final closureError = hasClosingBenchmark
      ? rawLastLevel - closingBenchmarkLevel
      : sumBs - sumFs - (rawLastLevel - benchmarkLevel);
  final closureWithinTolerance =
      !hasClosingBenchmark ||
      closureError.abs() <= allowableMisclosureMm / 1000;
  var adjustedClosureError = closureError;
  if (adjustMisclosure &&
      hasClosingBenchmark &&
      closureWithinTolerance &&
      closureError != 0) {
    final startChainage = observations.first.chainage;
    final totalChainage = observations.last.chainage;
    final routeLength = totalChainage - startChainage;
    for (var index = 0; index < rows.length; index++) {
      final row = rows[index];
      final fraction = routeLength > 0
          ? (row.chainage - startChainage) / routeLength
          : 0.0;
      rows[index] = LevelingResultRow(
        station: row.station,
        chainage: row.chainage,
        backSight: row.backSight,
        intermediateSight: row.intermediateSight,
        foreSight: row.foreSight,
        heightOfCollimation: row.heightOfCollimation,
        reducedLevel: row.reducedLevel,
        rise: row.rise,
        fall: row.fall,
        adjustedReducedLevel: row.reducedLevel - closureError * fraction,
        note: row.note,
      );
    }
    adjustedClosureError =
        rows.last.adjustedReducedLevel - closingBenchmarkLevel;
  }

  if (method == LevelingMethod.riseAndFall &&
      (sumRise - sumFall - (rawLastLevel - benchmarkLevel)).abs() > 1e-7) {
    throw StateError('Rise and fall arithmetic check failed.');
  }
  return LevelingResult(
    rows: rows,
    sumBackSight: sumBs,
    sumForeSight: sumFs,
    sumRise: sumRise,
    sumFall: sumFall,
    closureError: closureError,
    adjustedClosureError: adjustedClosureError,
    closureWithinTolerance: closureWithinTolerance,
  );
}

GridEarthworkResult calculateGridEarthwork({
  required double spacingX,
  required double spacingY,
  required double formationLevel,
  required List<double> spotLevels,
}) {
  _positive(spacingX, 'spacingX');
  _positive(spacingY, 'spacingY');
  if (!formationLevel.isFinite ||
      spotLevels.length != 4 ||
      spotLevels.any((level) => !level.isFinite)) {
    throw ArgumentError(
      'A cell requires four finite spot levels and a finite formation level.',
    );
  }
  final cutDepths = spotLevels
      .map((level) => math.max(0, level - formationLevel).toDouble())
      .toList();
  final fillDepths = spotLevels
      .map((level) => math.max(0, formationLevel - level).toDouble())
      .toList();
  final corners = [
    _GridPoint(0, 0, spotLevels[0] - formationLevel),
    _GridPoint(spacingX, 0, spotLevels[1] - formationLevel),
    _GridPoint(spacingX, spacingY, spotLevels[2] - formationLevel),
    _GridPoint(0, spacingY, spotLevels[3] - formationLevel),
  ];
  final cellArea = spacingX * spacingY;
  final signedDepths = spotLevels.map((level) => level - formationLevel);
  final cutVolume = signedDepths.every((depth) => depth >= 0)
      ? cutDepths.reduce((a, b) => a + b) / 4 * cellArea
      : _integrateTriangle([
              corners[0],
              corners[1],
              corners[2],
            ], keepPositive: true) +
            _integrateTriangle([
              corners[0],
              corners[2],
              corners[3],
            ], keepPositive: true);
  final fillVolume = signedDepths.every((depth) => depth <= 0)
      ? fillDepths.reduce((a, b) => a + b) / 4 * cellArea
      : _integrateTriangle([
              corners[0],
              corners[1],
              corners[2],
            ], keepPositive: false) +
            _integrateTriangle([
              corners[0],
              corners[2],
              corners[3],
            ], keepPositive: false);
  return GridEarthworkResult(
    cutVolume: cutVolume,
    fillVolume: fillVolume,
    netVolume: cutVolume - fillVolume,
    cutDepths: cutDepths,
    fillDepths: fillDepths,
  );
}

class _GridPoint {
  const _GridPoint(this.x, this.y, this.depth);
  final double x;
  final double y;
  final double depth;
}

double _integrateTriangle(
  List<_GridPoint> triangle, {
  required bool keepPositive,
}) {
  final clipped = <_GridPoint>[];
  for (var index = 0; index < triangle.length; index++) {
    final current = triangle[index];
    final next = triangle[(index + 1) % triangle.length];
    final currentDepth = keepPositive ? current.depth : -current.depth;
    final nextDepth = keepPositive ? next.depth : -next.depth;
    final currentInside = currentDepth >= 0;
    final nextInside = nextDepth >= 0;
    if (currentInside) {
      clipped.add(_GridPoint(current.x, current.y, currentDepth));
    }
    if (currentInside != nextInside) {
      final fraction = currentDepth / (currentDepth - nextDepth);
      clipped.add(
        _GridPoint(
          current.x + fraction * (next.x - current.x),
          current.y + fraction * (next.y - current.y),
          0,
        ),
      );
    }
  }
  if (clipped.length < 3) return 0;
  var volume = 0.0;
  final origin = clipped.first;
  for (var index = 1; index < clipped.length - 1; index++) {
    final first = clipped[index];
    final second = clipped[index + 1];
    final area =
        ((first.x - origin.x) * (second.y - origin.y) -
                (second.x - origin.x) * (first.y - origin.y))
            .abs() /
        2;
    volume += area * (origin.depth + first.depth + second.depth) / 3;
  }
  return volume;
}

EarthworkVolumeResult calculateCrossSectionVolumes({
  required List<CrossSection> sections,
  required bool prismoidal,
}) {
  if (sections.length < 2) {
    throw ArgumentError('At least two cross sections are required.');
  }
  var cut = 0.0;
  var fill = 0.0;
  for (var index = 0; index < sections.length - 1; index++) {
    final first = sections[index];
    final second = sections[index + 1];
    final length = second.chainage - first.chainage;
    if (!length.isFinite || length <= 0) {
      throw ArgumentError('Section chainages must increase.');
    }
    for (final area in [
      first.cutArea,
      first.fillArea,
      second.cutArea,
      second.fillArea,
    ]) {
      _nonNegative(area, 'crossSectionArea');
    }
    if (prismoidal) {
      final midCut = first.midCutArea;
      final midFill = first.midFillArea;
      if (midCut == null || midFill == null) {
        throw ArgumentError(
          'Prismoidal rule requires intermediate cut and fill areas for each interval.',
        );
      }
      _nonNegative(midCut, 'midCutArea');
      _nonNegative(midFill, 'midFillArea');
      cut += length / 6 * (first.cutArea + 4 * midCut + second.cutArea);
      fill += length / 6 * (first.fillArea + 4 * midFill + second.fillArea);
    } else {
      cut += length * (first.cutArea + second.cutArea) / 2;
      fill += length * (first.fillArea + second.fillArea) / 2;
    }
  }
  return EarthworkVolumeResult(
    cutVolume: cut,
    fillVolume: fill,
    netVolume: cut - fill,
  );
}

TraverseResult calculateTraverse({
  required List<TraverseLeg> legs,
  double startEasting = 0,
  double startNorthing = 0,
}) {
  if (legs.length < 3) {
    throw ArgumentError('A closed traverse requires at least three legs.');
  }
  if (!startEasting.isFinite || !startNorthing.isFinite) {
    throw ArgumentError('Starting coordinates must be finite.');
  }
  var totalLength = 0.0;
  var sumDeparture = 0.0;
  var sumLatitude = 0.0;
  final departures = <double>[];
  final latitudes = <double>[];
  for (final leg in legs) {
    _positive(leg.length, 'leg.length');
    if (!leg.azimuthDegrees.isFinite) {
      throw ArgumentError.value(leg.azimuthDegrees, 'azimuthDegrees');
    }
    final radians = leg.azimuthDegrees * math.pi / 180;
    final departure = leg.length * math.sin(radians);
    final latitude = leg.length * math.cos(radians);
    departures.add(departure);
    latitudes.add(latitude);
    sumDeparture += departure;
    sumLatitude += latitude;
    totalLength += leg.length;
  }
  final rawMisclosure = math.sqrt(
    sumDeparture * sumDeparture + sumLatitude * sumLatitude,
  );
  final linearMisclosure = rawMisclosure < 1e-10 ? 0.0 : rawMisclosure;
  final points = <TraversePoint>[
    TraversePoint(name: 'P1', easting: startEasting, northing: startNorthing),
  ];
  var easting = startEasting;
  var northing = startNorthing;
  var twiceArea = 0.0;
  for (var index = 0; index < legs.length; index++) {
    final correctionE = -sumDeparture * legs[index].length / totalLength;
    final correctionN = -sumLatitude * legs[index].length / totalLength;
    easting += departures[index] + correctionE;
    northing += latitudes[index] + correctionN;
    points.add(
      TraversePoint(
        name: index == legs.length - 1 ? 'P1 (close)' : 'P${index + 2}',
        easting: easting,
        northing: northing,
      ),
    );
  }
  for (var index = 0; index < points.length - 1; index++) {
    final firstE = points[index].easting - startEasting;
    final firstN = points[index].northing - startNorthing;
    final secondE = points[index + 1].easting - startEasting;
    final secondN = points[index + 1].northing - startNorthing;
    twiceArea += firstE * secondN - secondE * firstN;
  }
  return TraverseResult(
    points: points,
    totalLength: totalLength,
    departureError: sumDeparture,
    latitudeError: sumLatitude,
    linearMisclosure: linearMisclosure,
    relativePrecision: linearMisclosure == 0
        ? double.infinity
        : totalLength / linearMisclosure,
    area: twiceArea.abs() / 2,
  );
}
