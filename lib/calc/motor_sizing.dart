import 'dart:math' as math;
import '../l10n/lang.dart';

/// Motor sizing math, kept free of UI so it can be unit-tested and reused on PC and web.
const g = 9.81;

/// IEC standard motor ratings, kW.
const iecMotorKw = <double>[
  0.09, 0.12, 0.18, 0.25, 0.37, 0.55, 0.75, 1.1, 1.5, 2.2, 3, 4, 5.5, 7.5, 11, 15, 18.5, 22, 30, 37, 45, 55, 75, 90, 110,
];

/// Smallest standard rating ≥ [kw], or null when above the table.
double? nextStandardKw(double kw) => iecMotorKw.where((k) => k >= kw - 1e-9).firstOrNull;

// ---------------------------------------------------------------------------
// Belt conveyor
// ---------------------------------------------------------------------------

class ConveyorInput {
  const ConveyorInput({
    required this.loadMassKg,
    required this.beltMassKg,
    required this.speedMPerMin,
    required this.pulleyDiaMm,
    this.inclineDeg = 0,
    this.friction = 0.3,
    this.efficiency = 0.85,
    this.pulleyMassKg = 0,
    this.accelTimeS = 1,
    this.safetyFactor = 1.5,
    this.motorRpm = 1440,
  });

  /// Total load on the belt at once.
  final double loadMassKg;

  /// Moving belt mass (whole belt loop).
  final double beltMassKg;
  final double speedMPerMin;
  final double pulleyDiaMm;
  final double inclineDeg;

  /// Belt on slider bed ≈ 0.3–0.5, belt on rollers ≈ 0.03–0.05.
  final double friction;

  /// Gearbox and drive efficiency (0–1).
  final double efficiency;

  /// Mass of each of the two pulleys (treated as solid cylinders).
  final double pulleyMassKg;
  final double accelTimeS;
  final double safetyFactor;

  /// Motor full-load speed (4-pole 50 Hz ≈ 1440 rpm).
  final double motorRpm;
}

class ConveyorResult {
  const ConveyorResult({
    required this.beltPullN,
    required this.pulleyRpm,
    required this.loadTorqueNm,
    required this.accelTorqueNm,
    required this.requiredTorqueNm,
    required this.runningPowerKw,
    required this.requiredPowerKw,
    required this.motorKw,
    required this.gearRatio,
    required this.inertiaKgm2,
  });

  /// Force to move the load at constant speed, N.
  final double beltPullN;
  final double pulleyRpm;

  /// At the drive pulley, including drive losses.
  final double loadTorqueNm;
  final double accelTorqueNm;

  /// (load + acceleration) × safety factor, at the drive pulley.
  final double requiredTorqueNm;

  /// Steady running power at the motor shaft, kW.
  final double runningPowerKw;

  /// Required × pulley speed, kW — pick a motor at least this size.
  final double requiredPowerKw;

  /// Suggested standard motor, kW (null if above 110 kW).
  final double? motorKw;

  /// Motor rpm ÷ pulley rpm.
  final double gearRatio;
  final double inertiaKgm2;
}

ConveyorResult sizeConveyor(ConveyorInput i) {
  final r = i.pulleyDiaMm / 1000 / 2;
  final v = i.speedMPerMin / 60;
  final theta = i.inclineDeg * math.pi / 180;
  final m = i.loadMassKg + i.beltMassKg;

  // Lift only the load (the belt loop goes up and down), friction on everything moving.
  final pull = m * g * i.friction * math.cos(theta) + i.loadMassKg * g * math.sin(theta);
  final pulleyRpm = v / (2 * math.pi * r) * 60;
  final omega = v / r;

  final loadTorque = pull * r / i.efficiency;
  final inertia = m * r * r + 2 * 0.5 * i.pulleyMassKg * r * r;
  final accelTorque = inertia * omega / i.accelTimeS / i.efficiency;
  final required = (loadTorque + accelTorque) * i.safetyFactor;
  final requiredKw = required * pulleyRpm / 9550;

  return ConveyorResult(
    beltPullN: pull,
    pulleyRpm: pulleyRpm,
    loadTorqueNm: loadTorque,
    accelTorqueNm: accelTorque,
    requiredTorqueNm: required,
    runningPowerKw: pull * v / i.efficiency / 1000,
    requiredPowerKw: requiredKw,
    motorKw: nextStandardKw(requiredKw),
    gearRatio: i.motorRpm / pulleyRpm,
    inertiaKgm2: inertia,
  );
}

// ---------------------------------------------------------------------------
// Ball screw axis (servo or stepper)
// ---------------------------------------------------------------------------

enum ScrewSupport {
  fixedFree('Fixed – free', 3.4),
  supportedSupported('Supported – supported', 9.7),
  fixedSupported('Fixed – supported', 15.1),
  fixedFixed('Fixed – fixed', 21.9);

  const ScrewSupport(this._label, this.factor);
  final String _label;
  String get label => tr(_label);

  /// Critical-speed factor f in Nc = f · dr / L² · 10⁷.
  final double factor;
}

class BallScrewInput {
  const BallScrewInput({
    required this.massKg,
    required this.speedMmPerS,
    required this.leadMm,
    required this.screwDiaMm,
    required this.screwLengthMm,
    this.inclineDeg = 0,
    this.externalForceN = 0,
    this.friction = 0.01,
    this.efficiency = 0.9,
    this.accelTimeS = 0.2,
    this.safetyFactor = 1.5,
    this.support = ScrewSupport.fixedSupported,
    this.inertiaRatioLimit = 10,
  });

  /// Moving mass: table + workpiece.
  final double massKg;
  final double speedMmPerS;
  final double leadMm;
  final double screwDiaMm;

  /// Unsupported length between bearings.
  final double screwLengthMm;

  /// 0 = horizontal, 90 = vertical (lifting).
  final double inclineDeg;

  /// Process force along the axis (cutting, pressing).
  final double externalForceN;

  /// Linear guide ≈ 0.003–0.01, sliding ≈ 0.1.
  final double friction;
  final double efficiency;
  final double accelTimeS;
  final double safetyFactor;
  final ScrewSupport support;

  /// Load-to-rotor inertia ratio allowed (servo ≤ 10 typical, high response ≤ 5).
  final double inertiaRatioLimit;
}

class BallScrewResult {
  const BallScrewResult({
    required this.screwRpm,
    required this.axialForceN,
    required this.loadTorqueNm,
    required this.screwInertia,
    required this.loadInertia,
    required this.accelTorqueNm,
    required this.peakTorqueNm,
    required this.continuousTorqueNm,
    required this.peakPowerW,
    required this.minRotorInertia,
    required this.criticalRpm,
    required this.allowableRpm,
    required this.dnValue,
  });

  final double screwRpm;
  final double axialForceN;
  final double loadTorqueNm;

  /// kg·m²
  final double screwInertia;
  final double loadInertia;
  final double accelTorqueNm;

  /// (load + acceleration) × SF — the motor's peak (max) torque must reach this.
  final double peakTorqueNm;

  /// Load torque × SF — the motor's rated torque must reach this.
  final double continuousTorqueNm;
  final double peakPowerW;

  /// Rotor inertia needed to stay within the inertia ratio, kg·m².
  final double minRotorInertia;
  final double criticalRpm;

  /// 80 % of the critical speed.
  final double allowableRpm;

  /// Screw diameter × rpm (rolled screws typically ≤ 70 000).
  final double dnValue;

  bool get speedOk => screwRpm <= allowableRpm;
  bool get dnOk => dnValue <= 70000;
  double get totalInertia => screwInertia + loadInertia;
}

BallScrewResult sizeBallScrew(BallScrewInput i) {
  final lead = i.leadMm / 1000;
  final theta = i.inclineDeg * math.pi / 180;
  final rpm = i.speedMmPerS / i.leadMm * 60;
  final omega = rpm * 2 * math.pi / 60;

  final force = i.externalForceN + i.massKg * g * (math.sin(theta) + i.friction * math.cos(theta));
  final loadTorque = force * lead / (2 * math.pi * i.efficiency);

  final d = i.screwDiaMm / 1000;
  final l = i.screwLengthMm / 1000;
  const steelDensity = 7850.0;
  final screwJ = math.pi * steelDensity * l * math.pow(d, 4) / 32;
  final loadJ = i.massKg * math.pow(lead / (2 * math.pi), 2);
  final totalJ = screwJ + loadJ;

  final accelTorque = (screwJ + loadJ / i.efficiency) * omega / i.accelTimeS;
  final peak = (loadTorque + accelTorque) * i.safetyFactor;

  final rootDia = 0.8 * i.screwDiaMm;
  final critical = i.support.factor * rootDia / (i.screwLengthMm * i.screwLengthMm) * 1e7;

  return BallScrewResult(
    screwRpm: rpm,
    axialForceN: force,
    loadTorqueNm: loadTorque,
    screwInertia: screwJ,
    loadInertia: loadJ,
    accelTorqueNm: accelTorque,
    peakTorqueNm: peak,
    continuousTorqueNm: loadTorque * i.safetyFactor,
    peakPowerW: peak * omega,
    minRotorInertia: totalJ / i.inertiaRatioLimit,
    criticalRpm: critical,
    allowableRpm: 0.8 * critical,
    dnValue: i.screwDiaMm * rpm,
  );
}
