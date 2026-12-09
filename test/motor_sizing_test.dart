import 'package:automation_app/calc/motor_sizing.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('standard motor sizes round up', () {
    expect(nextStandardKw(0.334), 0.37);
    expect(nextStandardKw(0.37), 0.37);
    expect(nextStandardKw(7.6), 11);
    expect(nextStandardKw(500), isNull);
  });

  test('horizontal belt conveyor, hand-checked', () {
    final r = sizeConveyor(const ConveyorInput(
      loadMassKg: 100,
      beltMassKg: 10,
      speedMPerMin: 30,
      pulleyDiaMm: 100,
    ));
    expect(r.beltPullN, closeTo(323.73, 0.01)); // 110 · 9.81 · 0.3
    expect(r.pulleyRpm, closeTo(95.49, 0.01));
    expect(r.loadTorqueNm, closeTo(19.04, 0.01));
    expect(r.accelTorqueNm, closeTo(3.235, 0.001));
    expect(r.requiredTorqueNm, closeTo(33.42, 0.01));
    expect(r.requiredPowerKw, closeTo(0.334, 0.001));
    expect(r.motorKw, 0.37);
    expect(r.gearRatio, closeTo(15.08, 0.01));
    expect(r.runningPowerKw, closeTo(0.190, 0.001));
  });

  test('incline adds lift force for the load only', () {
    final flat = sizeConveyor(const ConveyorInput(loadMassKg: 100, beltMassKg: 10, speedMPerMin: 30, pulleyDiaMm: 100));
    final up = sizeConveyor(const ConveyorInput(loadMassKg: 100, beltMassKg: 10, speedMPerMin: 30, pulleyDiaMm: 100, inclineDeg: 10));
    expect(up.beltPullN - flat.beltPullN, closeTo(100 * 9.81 * 0.17365 - 110 * 9.81 * 0.3 * (1 - 0.98481), 0.05));
  });

  test('horizontal ball screw axis, hand-checked', () {
    final r = sizeBallScrew(const BallScrewInput(
      massKg: 50,
      speedMmPerS: 500,
      leadMm: 10,
      screwDiaMm: 20,
      screwLengthMm: 800,
    ));
    expect(r.screwRpm, closeTo(3000, 1e-9));
    expect(r.axialForceN, closeTo(4.905, 0.001));
    expect(r.loadTorqueNm, closeTo(0.00867, 0.00001));
    expect(r.screwInertia, closeTo(9.865e-5, 1e-8));
    expect(r.loadInertia, closeTo(1.2665e-4, 1e-8));
    expect(r.accelTorqueNm, closeTo(0.376, 0.001));
    expect(r.peakTorqueNm, closeTo(0.577, 0.001));
    expect(r.criticalRpm, closeTo(3775, 1));
    expect(r.speedOk, isTrue);
    expect(r.dnValue, 60000);
    expect(r.minRotorInertia, closeTo(2.253e-5, 1e-8));
  });

  test('vertical axis carries the full weight', () {
    final r = sizeBallScrew(const BallScrewInput(
        massKg: 20, speedMmPerS: 200, leadMm: 5, screwDiaMm: 16, screwLengthMm: 500, inclineDeg: 90));
    expect(r.axialForceN, closeTo(20 * 9.81, 0.01));
  });

  test('long thin screw flags critical speed', () {
    final r = sizeBallScrew(const BallScrewInput(
        massKg: 10, speedMmPerS: 1000, leadMm: 10, screwDiaMm: 12, screwLengthMm: 1500, support: ScrewSupport.fixedFree));
    expect(r.speedOk, isFalse);
  });
}
