import 'dart:math' as math;

import 'package:civil_lab/utils/beam_stiffness_engine.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const engine = BeamStiffnessEngine();

  test('solves a simply supported center point load', () {
    final result = engine.solve(
      const BeamStiffnessInput(
        length: 6,
        elasticModulusGpa: 30,
        inertiaCm4: 80000,
        supports: [
          BeamSupport(position: 0, kind: BeamSupportKind.pin, name: 'A'),
          BeamSupport(position: 6, kind: BeamSupportKind.roller, name: 'B'),
        ],
        pointLoads: [BeamPointLoad(position: 3, magnitude: 12)],
      ),
    );

    expect(result.reactions[0].verticalKn, closeTo(6, 1e-6));
    expect(result.reactions[1].verticalKn, closeTo(6, 1e-6));
    expect(result.responseAt(3).momentKnM, closeTo(18, 1e-6));
    expect(result.equilibriumResidualKn, closeTo(0, 1e-8));
    expect(
      result.responseAt(3).deflectionMm,
      closeTo(
        -12 * 1000 * math.pow(6, 3) / (48 * 30e9 * 80000e-8) * 1000,
        1e-5,
      ),
    );
  });

  test('solves a fixed cantilever with an end point load', () {
    final result = engine.solve(
      const BeamStiffnessInput(
        length: 3,
        elasticModulusGpa: 30,
        inertiaCm4: 80000,
        supports: [
          BeamSupport(position: 0, kind: BeamSupportKind.fixed, name: 'A'),
        ],
        pointLoads: [BeamPointLoad(position: 3, magnitude: 10)],
      ),
    );

    expect(result.reactions.single.verticalKn, closeTo(10, 1e-6));
    expect(result.reactions.single.momentKnM, closeTo(30, 1e-6));
    expect(result.responseAt(3).momentKnM, closeTo(0, 1e-6));
    expect(result.responseAt(1.5).momentKnM, closeTo(-15, 1e-6));
    expect(result.maxDeflectionMm, lessThan(0));
  });

  test(
    'solves a two-span continuous beam and reports intermediate hogging',
    () {
      final result = engine.solve(
        const BeamStiffnessInput(
          length: 8,
          elasticModulusGpa: 30,
          inertiaCm4: 80000,
          supports: [
            BeamSupport(position: 0, kind: BeamSupportKind.pin, name: 'A'),
            BeamSupport(position: 4, kind: BeamSupportKind.roller, name: 'B'),
            BeamSupport(position: 8, kind: BeamSupportKind.roller, name: 'C'),
          ],
          distributedLoads: [
            BeamDistributedLoad(start: 0, end: 8, magnitude: 10),
          ],
        ),
      );

      expect(result.reactions[0].verticalKn, closeTo(15, .02));
      expect(result.reactions[1].verticalKn, closeTo(50, .02));
      expect(result.reactions[2].verticalKn, closeTo(15, .02));
      expect(result.responseAt(4).momentKnM, closeTo(-20, .02));
      expect(result.equilibriumResidualKn, closeTo(0, 1e-7));
      expect(result.contraflexurePoints, isNotEmpty);
    },
  );

  test('solves a beam with two overhangs and symmetric uniform load', () {
    final result = engine.solve(
      const BeamStiffnessInput(
        length: 5,
        elasticModulusGpa: 30,
        inertiaCm4: 80000,
        supports: [
          BeamSupport(position: 1, kind: BeamSupportKind.pin, name: 'A'),
          BeamSupport(position: 4, kind: BeamSupportKind.roller, name: 'B'),
        ],
        distributedLoads: [
          BeamDistributedLoad(start: 0, end: 5, magnitude: 10),
        ],
      ),
    );

    expect(result.reactions[0].verticalKn, closeTo(25, 1e-5));
    expect(result.reactions[1].verticalKn, closeTo(25, 1e-5));
    expect(result.responseAt(1).momentKnM, closeTo(-5, 1e-5));
    expect(result.responseAt(4).momentKnM, closeTo(-5, 1e-5));
    expect(result.equilibriumResidualKn, closeTo(0, 1e-8));
  });

  test('rejects a support arrangement with a rigid-body mechanism', () {
    expect(
      () => engine.solve(
        const BeamStiffnessInput(
          length: 4,
          elasticModulusGpa: 30,
          inertiaCm4: 80000,
          supports: [
            BeamSupport(position: 0, kind: BeamSupportKind.pin, name: 'A'),
          ],
        ),
      ),
      throwsStateError,
    );
  });
}
