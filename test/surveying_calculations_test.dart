import 'package:civil_lab/utils/surveying_calculations.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('leveling arithmetic checks and adjusts allowable closure', () {
    final result = calculateLeveling(
      benchmarkLevel: 100,
      closingBenchmarkLevel: 99.49,
      allowableMisclosureMm: 20,
      adjustMisclosure: true,
      method: LevelingMethod.riseAndFall,
      observations: const [
        LevelingObservation(
          station: 'BM1',
          chainage: 0,
          backSight: 1.5,
          intermediateSight: null,
          foreSight: null,
        ),
        LevelingObservation(
          station: 'TP1',
          chainage: 50,
          backSight: null,
          intermediateSight: null,
          foreSight: 2.1,
        ),
        LevelingObservation(
          station: 'TP1',
          chainage: 50,
          backSight: 1.8,
          intermediateSight: null,
          foreSight: null,
        ),
        LevelingObservation(
          station: 'P1',
          chainage: 100,
          backSight: null,
          intermediateSight: 1.25,
          foreSight: null,
        ),
        LevelingObservation(
          station: 'TP2',
          chainage: 150,
          backSight: null,
          intermediateSight: null,
          foreSight: 2,
        ),
        LevelingObservation(
          station: 'TP2',
          chainage: 150,
          backSight: 1.6,
          intermediateSight: null,
          foreSight: null,
        ),
        LevelingObservation(
          station: 'BM2',
          chainage: 200,
          backSight: null,
          intermediateSight: null,
          foreSight: 1.3,
        ),
      ],
    );

    expect(result.sumBackSight, closeTo(4.9, 1e-10));
    expect(result.sumForeSight, closeTo(5.4, 1e-10));
    expect(result.rows.last.reducedLevel, closeTo(99.5, 1e-10));
    expect(result.closureWithinTolerance, isTrue);
    expect(result.rows.last.adjustedReducedLevel, closeTo(99.49, 1e-10));
    expect(result.sumRise - result.sumFall, closeTo(-0.5, 1e-10));
  });

  test(
    'grid and cross-section methods calculate cut, fill and net quantities',
    () {
      final grid = calculateGridEarthwork(
        spacingX: 20,
        spacingY: 20,
        formationLevel: 99.5,
        spotLevels: const [100.2, 100, 99.8, 99.6],
      );
      expect(grid.cutVolume, closeTo(160, 1e-10));
      expect(grid.fillVolume, 0);
      expect(grid.netVolume, closeTo(160, 1e-10));

      final mixedCell = calculateGridEarthwork(
        spacingX: 1,
        spacingY: 1,
        formationLevel: 0,
        spotLevels: const [1, -1, -1, -1],
      );
      expect(mixedCell.cutVolume, closeTo(1 / 12, 1e-10));
      expect(mixedCell.fillVolume, closeTo(5 / 12, 1e-10));

      const sections = [
        CrossSection(chainage: 0, cutArea: 10, fillArea: 0),
        CrossSection(chainage: 10, cutArea: 20, fillArea: 5),
      ];
      final trapezoidal = calculateCrossSectionVolumes(
        sections: sections,
        prismoidal: false,
      );
      expect(trapezoidal.cutVolume, 150);
      expect(trapezoidal.fillVolume, 25);
      expect(trapezoidal.netVolume, 125);

      final prismoidal = calculateCrossSectionVolumes(
        sections: const [
          CrossSection(
            chainage: 0,
            cutArea: 10,
            fillArea: 0,
            midCutArea: 15,
            midFillArea: 2,
          ),
          CrossSection(chainage: 10, cutArea: 20, fillArea: 5),
        ],
        prismoidal: true,
      );
      expect(prismoidal.cutVolume, closeTo(150, 1e-10));
      expect(prismoidal.fillVolume, closeTo(21.6666666667, 1e-8));
    },
  );

  test('closed traverse applies Bowditch and computes coordinate area', () {
    final result = calculateTraverse(
      legs: const [
        TraverseLeg(name: 'L1', length: 100, azimuthDegrees: 0),
        TraverseLeg(name: 'L2', length: 100, azimuthDegrees: 90),
        TraverseLeg(name: 'L3', length: 100, azimuthDegrees: 180),
        TraverseLeg(name: 'L4', length: 100, azimuthDegrees: 270),
      ],
      startEasting: 500000,
      startNorthing: 4000000,
    );
    expect(result.linearMisclosure, closeTo(0, 1e-10));
    expect(result.relativePrecision, double.infinity);
    expect(result.area, closeTo(10000, 1e-6));
    expect(result.points.last.easting, closeTo(500000, 1e-8));
    expect(result.points.last.northing, closeTo(4000000, 1e-8));
  });

  test('quadrant bearings convert to azimuths', () {
    expect(parseSurveyDirection('N30E', bearing: true), 30);
    expect(parseSurveyDirection('N 30 W', bearing: true), 330);
    expect(parseSurveyDirection('S45E', bearing: true), 135);
    expect(parseSurveyDirection('S 45 W', bearing: true), 225);
    expect(parseSurveyDirection('270'), 270);
    expect(
      () => parseSurveyDirection('N100E', bearing: true),
      throwsFormatException,
    );
  });
}
