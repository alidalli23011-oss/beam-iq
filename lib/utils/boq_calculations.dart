import 'dart:convert';
import 'dart:math' as math;

class ConcreteEstimate {
  const ConcreteEstimate({
    required this.volume,
    required this.cementKg,
    required this.sandM3,
    required this.gravelM3,
    required this.waterLitres,
    required this.rebarKg,
  });

  final double volume;
  final double cementKg;
  final double sandM3;
  final double gravelM3;
  final double waterLitres;
  final double rebarKg;

  double get cementBags => cementKg / 50;
  double get cementTonnes => cementKg / 1000;
  double get rebarTonnes => rebarKg / 1000;
}

ConcreteEstimate estimateConcrete({
  required String mix,
  required double wastagePercent,
  double? volumeM3,
  double? lengthM,
  double? widthM,
  double? thicknessM,
  double rebarRateKgPerM3 = 0,
  double? directRebarKg,
}) {
  final volume = math.max(
    0.0,
    volumeM3 ??
        _nonNegative(lengthM) * _nonNegative(widthM) * _nonNegative(thicknessM),
  );
  final wasteFactor = 1 + _nonNegative(wastagePercent) / 100;
  double cementKg;
  double sandM3;
  double gravelM3;
  double waterLitres;
  if (mix == 'C25' || mix == 'C30') {
    final cementPerM3 = mix == 'C25' ? 400.0 : 450.0;
    final sandPerM3 = mix == 'C25' ? 0.45 : 0.42;
    final gravelPerM3 = mix == 'C25' ? 0.85 : 0.82;
    cementKg = volume * cementPerM3;
    sandM3 = volume * sandPerM3;
    gravelM3 = volume * gravelPerM3;
    waterLitres = volume * cementPerM3 * 0.5;
  } else {
    final parts = switch (mix) {
      '1:1.5:3' => const [1.0, 1.5, 3.0],
      '1:3:6' => const [1.0, 3.0, 6.0],
      _ => const [1.0, 2.0, 4.0],
    };
    final dryVolume = volume * 1.54;
    final totalParts = parts.reduce((a, b) => a + b);
    cementKg = dryVolume * parts[0] / totalParts * 1440;
    sandM3 = dryVolume * parts[1] / totalParts;
    gravelM3 = dryVolume * parts[2] / totalParts;
    waterLitres = cementKg * 0.5;
  }
  final rebarKg = directRebarKg == null
      ? volume * _nonNegative(rebarRateKgPerM3)
      : _nonNegative(directRebarKg);
  return ConcreteEstimate(
    volume: volume * wasteFactor,
    cementKg: cementKg * wasteFactor,
    sandM3: sandM3 * wasteFactor,
    gravelM3: gravelM3 * wasteFactor,
    waterLitres: waterLitres * wasteFactor,
    rebarKg: rebarKg * wasteFactor,
  );
}

class MasonryEstimate {
  const MasonryEstimate({
    required this.netWallAreaM2,
    required this.brickCount,
    required this.mortarCementKg,
    required this.mortarSandM3,
    required this.plasterCementKg,
    required this.plasterSandM3,
  });

  final double netWallAreaM2;
  final int brickCount;
  final double mortarCementKg;
  final double mortarSandM3;
  final double plasterCementKg;
  final double plasterSandM3;

  double get totalCementKg => mortarCementKg + plasterCementKg;
  double get totalSandM3 => mortarSandM3 + plasterSandM3;
  double get totalCementBags => totalCementKg / 50;
}

MasonryEstimate estimateMasonry({
  required double wallAreaM2,
  required double wallLengthM,
  required double wallHeightM,
  required bool useDirectArea,
  required double wallThicknessM,
  required double openingsM2,
  required String mortarRatio,
  required double wastagePercent,
  required bool includePlaster,
}) {
  final area = math.max(
    0.0,
    (useDirectArea
            ? _nonNegative(wallAreaM2)
            : _nonNegative(wallLengthM) * _nonNegative(wallHeightM)) -
        _nonNegative(openingsM2),
  );
  final thickness = wallThicknessM >= 0.24 ? 0.24 : 0.12;
  const brickFaceModuleArea = 0.25 * 0.085;
  const brickSolidVolume = 0.24 * 0.115 * 0.075;
  final thicknessFactor = thickness / 0.12;
  final baseBrickCount = area / brickFaceModuleArea * thicknessFactor;
  final brickCount = (baseBrickCount * (1 + _nonNegative(wastagePercent) / 100))
      .ceil();
  final wallVolume = area * thickness;
  final mortarVolume = math.max(
    0.0,
    wallVolume - baseBrickCount * brickSolidVolume,
  );
  final mortarMaterials = _mortarMaterials(
    mortarVolume,
    mortarRatio,
    wastagePercent,
  );
  final plasterArea = includePlaster ? area * 2 : 0.0;
  final plasterMaterials = _mortarMaterials(
    plasterArea * 0.015,
    mortarRatio,
    wastagePercent,
  );
  return MasonryEstimate(
    netWallAreaM2: area,
    brickCount: brickCount,
    mortarCementKg: mortarMaterials.$1,
    mortarSandM3: mortarMaterials.$2,
    plasterCementKg: plasterMaterials.$1,
    plasterSandM3: plasterMaterials.$2,
  );
}

(double, double) _mortarMaterials(
  double wetVolume,
  String ratio,
  double wastagePercent,
) {
  const cementParts = 1.0;
  final sandParts = ratio == '1:4' ? 4.0 : 3.0;
  final dryVolume = wetVolume * 1.33;
  final totalParts = cementParts + sandParts;
  final wasteFactor = 1 + _nonNegative(wastagePercent) / 100;
  return (
    dryVolume * cementParts / totalParts * 1440 * wasteFactor,
    dryVolume * sandParts / totalParts * wasteFactor,
  );
}

double _nonNegative(double? value) =>
    value != null && value.isFinite && value > 0 ? value : 0;

List<int> encodeBoqCsv(List<List<String>> rows) {
  final contents = rows
      .map(
        (row) =>
            row.map((value) => '"${value.replaceAll('"', '""')}"').join(','),
      )
      .join('\r\n');
  return [0xEF, 0xBB, 0xBF, ...utf8.encode(contents)];
}
