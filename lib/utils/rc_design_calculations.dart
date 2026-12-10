import 'dart:math' as math;

class RcBeamDesignResult {
  const RcBeamDesignResult({
    required this.effectiveDepth,
    required this.beta1,
    required this.requiredSteel,
    required this.minimumSteel,
    required this.providedSteel,
    required this.barCount,
    required this.clearSpacing,
    required this.tensionStrain,
    required this.phiVc,
    required this.stirrupSpacing,
    required this.maximumStirrupSpacing,
    required this.shearSteelRequired,
    required this.flexurePass,
    required this.spacingPass,
    required this.tensionControlled,
    required this.shearPass,
  });

  final double effectiveDepth;
  final double beta1;
  final double requiredSteel;
  final double minimumSteel;
  final double providedSteel;
  final int barCount;
  final double clearSpacing;
  final double tensionStrain;
  final double phiVc;
  final double stirrupSpacing;
  final double maximumStirrupSpacing;
  final double shearSteelRequired;
  final bool flexurePass;
  final bool spacingPass;
  final bool tensionControlled;
  final bool shearPass;
}

class RcColumnDesignResult {
  const RcColumnDesignResult({
    required this.grossArea,
    required this.steelArea,
    required this.reinforcementRatio,
    required this.designCapacity,
    required this.barCount,
    required this.tieSpacing,
    required this.pass,
  });

  final double grossArea;
  final double steelArea;
  final double reinforcementRatio;
  final double designCapacity;
  final int barCount;
  final double tieSpacing;
  final bool pass;
}

class RcSlabDesignResult {
  const RcSlabDesignResult({
    required this.minimumThickness,
    required this.providedThickness,
    required this.factoredLoad,
    required this.designMoment,
    required this.positiveMoment,
    required this.negativeMoment,
    required this.effectiveDepth,
    required this.mainSteel,
    required this.supportSteel,
    required this.temperatureSteel,
    required this.mainBarSpacing,
    required this.supportBarSpacing,
    required this.temperatureBarSpacing,
    required this.thicknessPass,
  });

  final double minimumThickness;
  final double providedThickness;
  final double factoredLoad;
  final double designMoment;
  final double positiveMoment;
  final double negativeMoment;
  final double effectiveDepth;
  final double mainSteel;
  final double supportSteel;
  final double temperatureSteel;
  final double mainBarSpacing;
  final double supportBarSpacing;
  final double temperatureBarSpacing;
  final bool thicknessPass;
}

double _positive(double value, String name) {
  if (!value.isFinite || value <= 0) {
    throw ArgumentError.value(value, name, 'Must be finite and positive.');
  }
  return value;
}

double _beta1(double fc) {
  _positive(fc, 'fc');
  if (fc <= 28) return 0.85;
  return (0.85 - 0.05 * (fc - 28) / 7).clamp(0.65, 0.85).toDouble();
}

double _barArea(double diameter) => math.pi * diameter * diameter / 4;

RcBeamDesignResult designRcBeam({
  required double width,
  required double totalDepth,
  required double cover,
  required double fc,
  required double fy,
  required double momentPositive,
  required double momentNegative,
  required double shear,
  required double mainBarDiameter,
  required double stirrupDiameter,
  double flexurePhi = 0.9,
  double shearPhi = 0.75,
}) {
  _positive(width, 'width');
  _positive(totalDepth, 'totalDepth');
  _positive(fc, 'fc');
  _positive(fy, 'fy');
  _positive(mainBarDiameter, 'mainBarDiameter');
  _positive(stirrupDiameter, 'stirrupDiameter');
  _positive(flexurePhi, 'flexurePhi');
  _positive(shearPhi, 'shearPhi');
  if (!cover.isFinite ||
      cover < 0 ||
      !momentPositive.isFinite ||
      momentPositive < 0 ||
      !momentNegative.isFinite ||
      momentNegative < 0 ||
      !shear.isFinite ||
      shear < 0) {
    throw ArgumentError(
      'Cover and design actions must be finite and non-negative.',
    );
  }

  final d = totalDepth - cover - stirrupDiameter - mainBarDiameter / 2;
  _positive(d, 'effectiveDepth');
  final moment = math.max(momentPositive, momentNegative);
  final coefficient = 0.85 * fc * width;
  final targetMoment = moment * 1e6 / flexurePhi;
  final discriminant = d * d - 2 * targetMoment / coefficient;
  final required = discriminant >= 0
      ? coefficient / fy * (d - math.sqrt(discriminant))
      : double.infinity;
  final minimum = math.max(0.25 * math.sqrt(fc) / fy, 1.4 / fy) * width * d;
  final steelNeeded = math.max(required, minimum);
  final barArea = _barArea(mainBarDiameter);
  final barCount = steelNeeded.isFinite
      ? math.max(2, (steelNeeded / barArea).ceil())
      : 0;
  final provided = barCount * barArea;
  final clearSpacing = barCount > 1
      ? (width - 2 * (cover + stirrupDiameter) - barCount * mainBarDiameter) /
            (barCount - 1)
      : double.negativeInfinity;
  final a = provided * fy / coefficient;
  final c = a / _beta1(fc);
  final tensionStrain = c > 0 ? 0.003 * (d - c) / c : double.infinity;
  final tensionControlled = required.isFinite && tensionStrain >= 0.005;

  final vc = 0.17 * math.sqrt(fc) * width * d;
  final phiVc = shearPhi * vc / 1000;
  final shearN = shear * 1000 / shearPhi - vc;
  final stirrupArea = 2 * _barArea(stirrupDiameter);
  final spacingByStrength = shearN > 0
      ? stirrupArea * fy * d / shearN
      : double.infinity;
  final maximumSpacing =
      (shear <= phiVc / 2
              ? math.min(d / 2, 600)
              : shear <=
                    phiVc + shearPhi * 0.33 * math.sqrt(fc) * width * d / 1000
              ? math.min(d / 2, 600)
              : math.min(d / 4, 300))
          .toDouble();
  final stirrupSpacing = math.min(spacingByStrength, maximumSpacing);
  final maximumShearCapacity =
      shearPhi * (vc + 0.66 * math.sqrt(fc) * width * d) / 1000;
  final shearCapacity =
      phiVc +
      shearPhi * (stirrupArea * fy * d / math.max(stirrupSpacing, 1)) / 1000;

  return RcBeamDesignResult(
    effectiveDepth: d,
    beta1: _beta1(fc),
    requiredSteel: required,
    minimumSteel: minimum,
    providedSteel: provided,
    barCount: barCount,
    clearSpacing: clearSpacing,
    tensionStrain: tensionStrain,
    phiVc: phiVc,
    stirrupSpacing: stirrupSpacing,
    maximumStirrupSpacing: maximumSpacing,
    shearSteelRequired: math.max(0, shearN) / 1000,
    flexurePass: required.isFinite && required > 0 && provided >= steelNeeded,
    spacingPass: clearSpacing >= math.max(25, mainBarDiameter),
    tensionControlled: tensionControlled,
    shearPass: shearCapacity >= shear && shear <= maximumShearCapacity,
  );
}

RcColumnDesignResult designTiedColumn({
  required double width,
  required double depth,
  required double fc,
  required double fy,
  required double axialLoad,
  required double longitudinalBarDiameter,
  required double tieDiameter,
  required bool circular,
  double columnPhi = 0.65,
  double axialLimitFactor = 0.80,
}) {
  _positive(width, 'width');
  _positive(depth, 'depth');
  _positive(fc, 'fc');
  _positive(fy, 'fy');
  _positive(longitudinalBarDiameter, 'longitudinalBarDiameter');
  _positive(tieDiameter, 'tieDiameter');
  _positive(columnPhi, 'columnPhi');
  _positive(axialLimitFactor, 'axialLimitFactor');
  if (!axialLoad.isFinite || axialLoad < 0) {
    throw ArgumentError.value(axialLoad, 'axialLoad');
  }
  final grossArea = circular ? math.pi * width * width / 4 : width * depth;
  final minBars = circular ? 6 : 4;
  final minSteel = grossArea * 0.01;
  final barArea = _barArea(longitudinalBarDiameter);
  final bars = math.max(minBars, (minSteel / barArea).ceil()).toInt();
  final steelArea = bars * barArea;
  final ratio = steelArea / grossArea;
  final capacity =
      columnPhi *
      axialLimitFactor *
      (0.85 * fc * (grossArea - steelArea) + fy * steelArea) /
      1000;
  final leastDimension = circular ? width : math.min(width, depth);
  final tieSpacing = math
      .min(
        leastDimension,
        math.min(16 * longitudinalBarDiameter, 48 * tieDiameter),
      )
      .toDouble();
  return RcColumnDesignResult(
    grossArea: grossArea,
    steelArea: steelArea,
    reinforcementRatio: ratio,
    designCapacity: capacity,
    barCount: bars,
    tieSpacing: tieSpacing,
    pass: ratio >= 0.01 && ratio <= 0.08 && capacity >= axialLoad,
  );
}

RcSlabDesignResult designOneWaySlab({
  required double span,
  required int supportCondition,
  required double deadLoad,
  required double liveLoad,
  required double fc,
  required double fy,
  required double thickness,
  required double cover,
  required double mainBarDiameter,
  required double distributionBarDiameter,
  double deadLoadFactor = 1.2,
  double liveLoadFactor = 1.6,
  double flexurePhi = 0.9,
}) {
  _positive(span, 'span');
  _positive(fc, 'fc');
  _positive(fy, 'fy');
  _positive(thickness, 'thickness');
  _positive(mainBarDiameter, 'mainBarDiameter');
  _positive(distributionBarDiameter, 'distributionBarDiameter');
  _positive(deadLoadFactor, 'deadLoadFactor');
  _positive(liveLoadFactor, 'liveLoadFactor');
  _positive(flexurePhi, 'flexurePhi');
  if (supportCondition < 0 ||
      supportCondition > 3 ||
      !deadLoad.isFinite ||
      deadLoad < 0 ||
      !liveLoad.isFinite ||
      liveLoad < 0 ||
      !cover.isFinite ||
      cover < 0) {
    throw ArgumentError('Invalid slab design input.');
  }
  const ratios = [20.0, 24.0, 28.0, 10.0];
  const positiveMomentCoefficients = [1 / 8, 1 / 14, 1 / 16, 0.0];
  const negativeMomentCoefficients = [0.0, 1 / 9, 1 / 11, 1 / 2];
  final minimumThickness = span * 1000 / ratios[supportCondition];
  final wu = deadLoadFactor * deadLoad + liveLoadFactor * liveLoad;
  final positiveMoment =
      wu * span * span * positiveMomentCoefficients[supportCondition];
  final negativeMoment =
      wu * span * span * negativeMomentCoefficients[supportCondition];
  final mu = math.max(positiveMoment, negativeMoment).toDouble();
  final d = thickness - cover - mainBarDiameter / 2;
  _positive(d, 'effectiveDepth');
  const b = 1000.0;
  final coefficient = 0.85 * fc * b;
  final minimumFlexural = math.max(0.25 * math.sqrt(fc) / fy, 1.4 / fy) * b * d;
  double requiredSteel(double moment) {
    final discriminant = d * d - 2 * moment * 1e6 / (flexurePhi * coefficient);
    return moment == 0
        ? 0
        : discriminant >= 0
        ? coefficient / fy * (d - math.sqrt(discriminant))
        : double.infinity;
  }

  final mainSteel = math
      .max(requiredSteel(positiveMoment), minimumFlexural)
      .toDouble();
  final supportSteel = math
      .max(requiredSteel(negativeMoment), minimumFlexural)
      .toDouble();
  final temperatureSteel = 0.0018 * b * thickness;
  final mainArea = _barArea(mainBarDiameter);
  final distributionArea = _barArea(distributionBarDiameter);
  final mainSpacing = mainSteel.isFinite && mainSteel > 0
      ? math
            .min(1000 * mainArea / mainSteel, math.min(3 * thickness, 450))
            .toDouble()
      : 0.0;
  final supportSpacing = supportSteel.isFinite && supportSteel > 0
      ? math
            .min(1000 * mainArea / supportSteel, math.min(3 * thickness, 450))
            .toDouble()
      : 0.0;
  final temperatureSpacing = math
      .min(
        1000 * distributionArea / temperatureSteel,
        math.min(5 * thickness, 450),
      )
      .toDouble();
  return RcSlabDesignResult(
    minimumThickness: minimumThickness,
    providedThickness: thickness,
    factoredLoad: wu,
    designMoment: mu,
    positiveMoment: positiveMoment,
    negativeMoment: negativeMoment,
    effectiveDepth: d,
    mainSteel: mainSteel,
    supportSteel: supportSteel,
    temperatureSteel: temperatureSteel,
    mainBarSpacing: mainSpacing,
    supportBarSpacing: supportSpacing,
    temperatureBarSpacing: temperatureSpacing,
    thicknessPass: thickness >= minimumThickness,
  );
}
