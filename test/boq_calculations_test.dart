import 'dart:convert';

import 'package:civil_lab/utils/boq_calculations.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('estimates nominal concrete constituents and wastage', () {
    final estimate = estimateConcrete(
      mix: '1:2:4',
      volumeM3: 10,
      wastagePercent: 5,
      rebarRateKgPerM3: 100,
    );

    expect(estimate.volume, closeTo(10.5, 1e-8));
    expect(estimate.cementKg, closeTo(3326.4, 1e-8));
    expect(estimate.cementBags, closeTo(66.528, 1e-8));
    expect(estimate.sandM3, closeTo(4.62, 1e-8));
    expect(estimate.gravelM3, closeTo(9.24, 1e-8));
    expect(estimate.waterLitres, closeTo(1663.2, 1e-8));
    expect(estimate.rebarKg, closeTo(1050, 1e-8));
  });

  test(
    'supports dimension volume, grade assumptions and direct rebar weight',
    () {
      final estimate = estimateConcrete(
        mix: 'C25',
        lengthM: 4,
        widthM: 3,
        thicknessM: 0.2,
        wastagePercent: 0,
        directRebarKg: 250,
      );

      expect(estimate.volume, closeTo(2.4, 1e-8));
      expect(estimate.cementKg, closeTo(960, 1e-8));
      expect(estimate.sandM3, closeTo(1.08, 1e-8));
      expect(estimate.gravelM3, closeTo(2.04, 1e-8));
      expect(estimate.waterLitres, closeTo(480, 1e-8));
      expect(estimate.rebarKg, closeTo(250, 1e-8));
    },
  );

  test('deducts openings and estimates optional two-sided plaster', () {
    final withoutPlaster = estimateMasonry(
      wallAreaM2: 30,
      wallLengthM: 10,
      wallHeightM: 3,
      useDirectArea: false,
      wallThicknessM: 0.12,
      openingsM2: 2,
      mortarRatio: '1:3',
      wastagePercent: 5,
      includePlaster: false,
    );
    final withPlaster = estimateMasonry(
      wallAreaM2: 30,
      wallLengthM: 10,
      wallHeightM: 3,
      useDirectArea: false,
      wallThicknessM: 0.12,
      openingsM2: 2,
      mortarRatio: '1:3',
      wastagePercent: 5,
      includePlaster: true,
    );

    expect(withPlaster.netWallAreaM2, 28);
    expect(withPlaster.brickCount, 1384);
    expect(
      withPlaster.totalCementKg,
      greaterThan(withoutPlaster.totalCementKg),
    );
    expect(withPlaster.totalSandM3, greaterThan(withoutPlaster.totalSandM3));
  });

  test('CSV uses UTF-8 BOM and escapes quotes and commas', () {
    final bytes = encodeBoqCsv([
      ['البند', 'الكمية'],
      ['حديد، قطر "16"', '12.5'],
    ]);

    expect(bytes.take(3), [0xEF, 0xBB, 0xBF]);
    expect(
      utf8.decode(bytes.skip(3).toList()),
      '"البند","الكمية"\r\n"حديد، قطر ""16""","12.5"',
    );
  });
}
