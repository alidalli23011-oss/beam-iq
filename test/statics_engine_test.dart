import 'package:civil_lab/statics_engine.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('rectangle centroid and central inertias use standard formulas', () {
    final result = analyzeSection([
      const RectPart(x: 0, y: 0, width: 200, height: 300, label: 'R1'),
    ]);

    expect(result.area, 60000);
    expect(result.xBar, 100);
    expect(result.yBar, 150);
    expect(result.ix, 450000000);
    expect(result.iy, 200000000);
  });

  test('composite section uses the parallel-axis theorem', () {
    final result = analyzeSection([
      const RectPart(x: 0, y: 0, width: 100, height: 10, label: 'flange'),
      const RectPart(x: 45, y: 10, width: 10, height: 90, label: 'web'),
    ]);

    expect(result.area, 1900);
    expect(result.xBar, closeTo(50, 1e-10));
    expect(result.yBar, closeTo(54500 / 1900, 1e-10));
    expect(
      result.ix,
      closeTo(
        100 * 10 * 10 * 10 / 12 +
            1000 * (5 - 54500 / 1900) * (5 - 54500 / 1900) +
            10 * 90 * 90 * 90 / 12 +
            900 * (55 - 54500 / 1900) * (55 - 54500 / 1900),
        .001,
      ),
    );
    expect(result.iy, closeTo(840833.3333333334, .001));
  });

  test('simple triangular truss solves reactions and member forces', () {
    const model = TrussModel(
      nodes: [TrussNode(0, 0), TrussNode(8, 0), TrussNode(4, 3, loadY: -20)],
      members: [
        TrussMember(0, 1, 'M1'),
        TrussMember(0, 2, 'M2'),
        TrussMember(1, 2, 'M3'),
      ],
      pinNode: 0,
      rollerNode: 1,
    );

    final result = solveTruss(model);

    expect(result.reactionX, 0);
    expect(result.reactionPinY, 10);
    expect(result.reactionRollerY, 10);
    expect(result.memberForces[0], closeTo(13.3333333333, 1e-8));
    expect(result.memberForces[1], closeTo(-16.6666666667, 1e-8));
    expect(result.memberForces[2], closeTo(-16.6666666667, 1e-8));
  });
}
