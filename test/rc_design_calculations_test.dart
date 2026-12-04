import 'package:civil_lab/utils/rc_design_calculations.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('beam design calculates flexural steel, strain and shear ties', () {
    final result = designRcBeam(
      width: 300,
      totalDepth: 600,
      cover: 40,
      fc: 28,
      fy: 420,
      momentPositive: 180,
      momentNegative: 120,
      shear: 120,
      mainBarDiameter: 16,
      stirrupDiameter: 10,
    );

    expect(result.effectiveDepth, 542);
    expect(result.beta1, 0.85);
    expect(result.requiredSteel, greaterThan(700));
    expect(result.minimumSteel, greaterThan(0));
    expect(result.barCount, greaterThanOrEqualTo(2));
    expect(result.providedSteel, greaterThanOrEqualTo(result.requiredSteel));
    expect(result.clearSpacing, greaterThanOrEqualTo(25));
    expect(result.tensionControlled, isTrue);
    expect(result.phiVc, greaterThan(0));
    expect(result.stirrupSpacing, greaterThan(0));
  });

  test('tied column and one-way slab produce code-based checks', () {
    final column = designTiedColumn(
      width: 400,
      depth: 400,
      fc: 28,
      fy: 420,
      axialLoad: 1000,
      longitudinalBarDiameter: 20,
      tieDiameter: 10,
      circular: false,
    );
    expect(column.barCount, greaterThanOrEqualTo(4));
    expect(column.reinforcementRatio, inInclusiveRange(.01, .08));
    expect(column.designCapacity, greaterThan(1000));
    expect(column.tieSpacing, lessThanOrEqualTo(320));
    expect(column.pass, isTrue);

    final slab = designOneWaySlab(
      span: 4,
      supportCondition: 0,
      deadLoad: 5,
      liveLoad: 2,
      fc: 28,
      fy: 420,
      thickness: 200,
      cover: 20,
      mainBarDiameter: 12,
      distributionBarDiameter: 10,
    );
    expect(slab.minimumThickness, 200);
    expect(slab.thicknessPass, isTrue);
    expect(slab.factoredLoad, 9.2);
    expect(slab.designMoment, closeTo(18.4, 1e-8));
    expect(slab.mainSteel, greaterThan(0));
    expect(slab.temperatureSteel, 360);
    expect(slab.mainBarSpacing, greaterThan(0));
    expect(slab.temperatureBarSpacing, greaterThan(0));
  });

  test('design methods reject non-positive geometry', () {
    expect(
      () => designRcBeam(
        width: 0,
        totalDepth: 600,
        cover: 40,
        fc: 28,
        fy: 420,
        momentPositive: 180,
        momentNegative: 0,
        shear: 120,
        mainBarDiameter: 16,
        stirrupDiameter: 10,
      ),
      throwsArgumentError,
    );
  });
}
