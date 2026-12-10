enum RcDesignCode { aci318m, iraqiSbc304 }

class RcDesignProfile {
  const RcDesignProfile({
    required this.code,
    required this.deadLoadFactor,
    required this.liveLoadFactor,
    required this.flexurePhi,
    required this.shearPhi,
    required this.columnPhi,
  });

  final RcDesignCode code;
  final double deadLoadFactor;
  final double liveLoadFactor;
  final double flexurePhi;
  final double shearPhi;
  final double columnPhi;

  String get reference => switch (code) {
    RcDesignCode.aci318m => 'ACI 318M',
    RcDesignCode.iraqiSbc304 => 'Iraqi SBC 304 / IQS',
  };

  static const aci318m = RcDesignProfile(
    code: RcDesignCode.aci318m,
    deadLoadFactor: 1.2,
    liveLoadFactor: 1.6,
    flexurePhi: 0.9,
    shearPhi: 0.75,
    columnPhi: 0.65,
  );

  static const iraqiSbc304 = RcDesignProfile(
    code: RcDesignCode.iraqiSbc304,
    deadLoadFactor: 1.4,
    liveLoadFactor: 1.7,
    flexurePhi: 0.9,
    shearPhi: 0.75,
    columnPhi: 0.65,
  );
}
