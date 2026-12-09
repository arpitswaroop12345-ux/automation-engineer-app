import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import 'part_calcs.dart' show CalcSpec, CalcInput, CalcOut, f;

/// Electrical sizing calculators. Same data style as the mechanical ones in part_calcs.dart.

const _sqrt3 = 1.7320508;

/// Common MPCB setting ranges (A), as on most makers' 0.1–40 A frame (e.g. Siemens 3RV2, Schneider GV2).
const mpcbRanges = <(double, double)>[
  (0.11, 0.16), (0.14, 0.2), (0.18, 0.25), (0.22, 0.32), (0.28, 0.4), (0.35, 0.5), (0.45, 0.63),
  (0.55, 0.8), (0.7, 1.0), (0.9, 1.25), (1.1, 1.6), (1.4, 2.0), (1.8, 2.5), (2.2, 3.2), (2.8, 4.0),
  (3.5, 5.0), (4.5, 6.3), (5.5, 8.0), (7.0, 10.0), (9.0, 12.5), (11.0, 16.0), (14.0, 20.0),
  (17.0, 22.0), (20.0, 25.0), (23.0, 28.0), (27.0, 32.0), (30.0, 36.0), (34.0, 40.0),
];

/// The MPCB setting range for [amps], or null above 40 A. Where ranges overlap, pick the
/// first one whose dial still has 10 % left above the setting, as makers' selection tables do.
(double, double)? mpcbRangeFor(double amps) {
  for (final r in mpcbRanges) {
    if (amps >= r.$1 && amps <= r.$2 * 0.9) return r;
  }
  for (final r in mpcbRanges) {
    if (amps >= r.$1 && amps <= r.$2) return r;
  }
  return null;
}

/// Standard 24 V DC power supply sizes (A).
const psuSizes = <double>[1.3, 2.5, 3.8, 5, 10, 20, 40];

final elecCalcSpecs = <String, CalcSpec>{
  'motor-current': CalcSpec(
    id: 'motor-current',
    title: 'Motor current and protection',
    sub: 'Full-load current, overload setting, MPCB range, starting current, torque',
    icon: Icons.electric_bolt,
    inputs: const [
      CalcInput('p', 'Motor rated power (shaft)', 'kW', 2.2),
      CalcInput('v', 'Line voltage', 'V', 415, help: 'India: 415 V (also written 400 V) between phases'),
      CalcInput('pf', 'Power factor cos φ', '', 0.80, help: 'From the rating plate. Small motors 0.75–0.82, large 0.85–0.9'),
      CalcInput('eta', 'Efficiency η', '', 0.84, help: 'From the plate or IE class. 0.8 (small) to 0.95 (large)'),
      CalcInput('n', 'Rated speed', 'rpm', 1440),
      CalcInput('k', 'Starting current ratio', '× FLC', 7, help: 'Plate value IA/IN; 6–8 for DOL'),
    ],
    compute: (v) {
      final i = v['p']! * 1000 / (_sqrt3 * v['v']! * v['pf']! * v['eta']!);
      final r = mpcbRangeFor(i);
      return [
        CalcOut('Full-load current (FLC)', '${f(i)} A', strong: true),
        CalcOut('Overload / MPCB setting', '${f(i)} A (the plate current; never higher)', strong: true),
        CalcOut('MPCB setting range', r == null ? 'above 40 A: use a bigger frame or breaker + overload relay' : '${f(r.$1)}–${f(r.$2)} A'),
        CalcOut('Contactor AC-3 rating at least', '${f(i, 1)} A'),
        CalcOut('DOL starting current', '${f(i * v['k']!, 1)} A for a few seconds', warn: v['p']! > 3.7),
        CalcOut('Rated torque T = 9550 × P ÷ n', '${f(9550 * v['p']! / v['n']!)} N·m'),
        if (v['p']! > 3.7) const CalcOut('Note', 'Above about 5 HP (3.7 kW) many electricity boards do not allow DOL: check, or use star-delta, soft starter or VFD', warn: true),
      ];
    },
  ),
  'vdrop': CalcSpec(
    id: 'vdrop',
    title: 'Cable voltage drop',
    sub: 'Volts lost in a cable run, percent, heat in the cable',
    icon: Icons.cable,
    inputs: const [
      CalcInput('ph', 'Phases (1 or 3)', '', 3),
      CalcInput('v', 'Supply voltage', 'V', 415, help: '3-phase: line voltage (415 V). 1-phase: 230 V'),
      CalcInput('i', 'Load current', 'A', 20),
      CalcInput('l', 'Cable length, one way', 'm', 60),
      CalcInput('a', 'Conductor size', 'mm²', 4),
      CalcInput('rho', 'Resistivity ρ', 'Ω·mm²/m', 0.0225, help: 'Copper 0.0225 · aluminium 0.036 (at working temperature)'),
    ],
    compute: (v) {
      final three = v['ph']! >= 2;
      final rWire = v['rho']! * v['l']! / v['a']!;
      final dv = (three ? _sqrt3 : 2) * v['i']! * rWire;
      final pct = dv / v['v']! * 100;
      final loss = (three ? 3 : 2) * v['i']! * v['i']! * rWire;
      return [
        CalcOut('Resistance of one conductor', '${f(rWire, 3)} Ω'),
        CalcOut('Voltage drop ΔV', '${f(dv)} V', strong: true),
        CalcOut('Voltage drop', '${f(pct)} %', strong: true, warn: pct > 5),
        CalcOut('Voltage at the load', '${f(v['v']! - dv, 1)} V'),
        CalcOut('Heat lost in the cable', '${f(loss, 0)} W'),
        CalcOut('Verdict', pct > 5 ? 'Too much: use the next bigger cable or a shorter run' : (pct > 3 ? 'OK for motors; for lighting keep under 3 %' : 'Good'), warn: pct > 5),
      ];
    },
  ),
  'psu24': CalcSpec(
    id: 'psu24',
    title: '24 V DC power supply sizing',
    sub: 'Add up PLC, sensors, coils and valves, then pick the supply',
    icon: Icons.power,
    inputs: const [
      CalcInput('plc', 'PLC CPU and I/O modules', 'A', 0.6),
      CalcInput('ns', 'Number of sensors', '', 12),
      CalcInput('is', 'Current per sensor', 'mA', 20, help: 'Proximity and photo sensors 10–30 mA'),
      CalcInput('nr', 'Number of relay / contactor coils on 24 V', '', 6),
      CalcInput('ir', 'Current per coil', 'mA', 50, help: 'Interface relay 20–40 mA; small contactor 24 V DC about 100–250 mA'),
      CalcInput('nv', 'Number of solenoid valves', '', 4),
      CalcInput('wv', 'Power per valve', 'W', 2.5, help: 'Typical pneumatic valve coil 1–5 W'),
      CalcInput('other', 'Other loads (HMI, lamps, fans)', 'A', 0.5),
      CalcInput('m', 'Margin', '%', 30),
    ],
    compute: (v) {
      final total = v['plc']! + v['ns']! * v['is']! / 1000 + v['nr']! * v['ir']! / 1000 + v['nv']! * v['wv']! / 24 + v['other']!;
      final need = total * (1 + v['m']! / 100);
      final pick = psuSizes.firstWhere((s) => s >= need, orElse: () => double.nan);
      return [
        CalcOut('Total load', '${f(total)} A (${f(total * 24, 0)} W)'),
        CalcOut('With margin', '${f(need)} A', strong: true),
        CalcOut('Choose a 24 V supply of', pick.isNaN ? 'more than 40 A: split into two supplies' : '${f(pick, 1)} A (${f(pick * 24, 0)} W)', strong: true),
        CalcOut('Protect each output group', 'with its own MCB or electronic fuse (e.g. 2–4 A each)'),
      ];
    },
  ),
  'ma420': CalcSpec(
    id: 'ma420',
    title: '4–20 mA scaling',
    sub: 'Value ↔ milliamps ↔ PLC counts',
    icon: Icons.speed,
    inputs: const [
      CalcInput('lo', 'Range start (at 4 mA)', 'unit', 0),
      CalcInput('hi', 'Range end (at 20 mA)', 'unit', 10, help: 'e.g. 0–10 bar, 0–100 °C, 0–5 m level'),
      CalcInput('pv', 'Measured value', 'unit', 6),
      CalcInput('ma', 'Current read on a meter', 'mA', 12),
      CalcInput('full', 'PLC counts at 20 mA', 'counts', 27648, help: 'Siemens S7: 27648. Others: 4000, 16000, 32000 — see the card manual'),
    ],
    compute: (v) {
      final span = v['hi']! - v['lo']!;
      final ma = 4 + 16 * (v['pv']! - v['lo']!) / span;
      final pv = v['lo']! + (v['ma']! - 4) / 16 * span;
      final counts = (ma - 4) / 16 * v['full']!;
      final ma0 = v['ma']!;
      return [
        CalcOut('Value → current', '${f(ma)} mA', strong: true),
        CalcOut('PLC reading for that value', '${f(counts, 0)} counts'),
        CalcOut('Meter reading → value', '${f(pv)} units', strong: true),
        CalcOut('Signal check', ma0 < 3.8 ? 'Below 3.8 mA: broken wire or sensor fault' : (ma0 > 20.5 ? 'Above 20.5 mA: over range or sensor fault' : 'Healthy signal'), warn: ma0 < 3.8 || ma0 > 20.5),
      ];
    },
  ),
  'pt100': CalcSpec(
    id: 'pt100',
    title: 'PT100 temperature ↔ resistance',
    sub: 'Check a PT100 with a multimeter',
    icon: Icons.thermostat,
    inputs: const [
      CalcInput('t', 'Temperature', '°C', 100),
      CalcInput('r', 'Resistance measured', 'Ω', 119.4),
    ],
    compute: (v) {
      // IEC 60751 (Callendar–Van Dusen, 0–850 °C): R = 100 (1 + A t + B t²).
      const a = 3.9083e-3, b = -5.775e-7;
      final t = v['t']!, r = v['r']!;
      final rt = 100 * (1 + a * t + b * t * t);
      final tr = (-a + math.sqrt(a * a - 4 * b * (1 - r / 100))) / (2 * b);
      return [
        CalcOut('Resistance at that temperature', '${f(rt)} Ω', strong: true),
        CalcOut('Temperature for that resistance', '${f(tr, 1)} °C', strong: true),
        const CalcOut('Quick check', '100 Ω at 0 °C, about 0.385 Ω more for every °C'),
        CalcOut('Open circuit / short', r > 400 ? 'Very high: broken sensor or wire' : (r < 80 ? 'Below 80 Ω (≈ −50 °C): short circuit or wrong sensor' : 'Plausible reading'), warn: r > 400 || r < 80),
      ];
    },
  ),
  'encoder': CalcSpec(
    id: 'encoder',
    title: 'Encoder resolution and pulse frequency',
    sub: 'mm per count and the input speed the counter needs',
    icon: Icons.track_changes,
    inputs: const [
      CalcInput('ppr', 'Pulses per revolution', 'PPR', 1000),
      CalcInput('x', 'Counting mode', '×1, ×2 or ×4', 4, help: 'Quadrature ×4 counts every edge of A and B'),
      CalcInput('mm', 'Travel per encoder revolution', 'mm', 5, help: 'Ball screw lead, or π × roller diameter'),
      CalcInput('n', 'Maximum speed', 'rpm', 3000),
    ],
    compute: (v) {
      final counts = v['ppr']! * v['x']!;
      final res = v['mm']! / counts;
      final fkHz = v['ppr']! * v['n']! / 60 / 1000;
      return [
        CalcOut('Counts per revolution', f(counts, 0)),
        CalcOut('Resolution', '${f(res * 1000, 2)} µm per count', strong: true),
        CalcOut('Pulse frequency (A channel)', '${f(fkHz, 1)} kHz', strong: true, warn: fkHz > 100),
        CalcOut('Counter input needed', fkHz > 100 ? 'Above 100 kHz: use a fast counter card or a lower PPR' : 'A high-speed counter input of at least ${f(fkHz * 1.2, 0)} kHz'),
      ];
    },
  ),
  'star-delta': CalcSpec(
    id: 'star-delta',
    title: 'Star-delta starter sizing',
    sub: 'Overload setting, contactor sizes, starting current',
    icon: Icons.change_history,
    inputs: const [
      CalcInput('flc', 'Motor full-load current (delta, at 415 V)', 'A', 42),
      CalcInput('k', 'DOL starting current ratio', '× FLC', 7),
      CalcInput('t', 'Starting time in star', 's', 6, help: 'Set the timer just past the time the motor needs to reach about 90 % speed'),
    ],
    compute: (v) {
      final flc = v['flc']!;
      return [
        CalcOut('Overload relay setting (in the winding line)', '${f(flc / _sqrt3, 1)} A = FLC ÷ √3', strong: true),
        CalcOut('Main contactor K1', '≥ ${f(flc * 0.58, 1)} A AC-3'),
        CalcOut('Delta contactor K3', '≥ ${f(flc * 0.58, 1)} A AC-3'),
        CalcOut('Star contactor K2', '≥ ${f(flc / 3, 1)} A AC-3'),
        CalcOut('Starting current in star', '${f(flc * v['k']! / 3, 0)} A (DOL would be ${f(flc * v['k']!, 0)} A)', strong: true),
        CalcOut('Timer setting', '${f(v['t']!, 0)} s, then a 30–50 ms gap before delta'),
        const CalcOut('Remember', 'Torque in star is also only one third: only for pumps, fans and machines started without load'),
      ];
    },
  ),
  'vfd-speed': CalcSpec(
    id: 'vfd-speed',
    title: 'VFD speed and torque',
    sub: 'Speed, available torque and power at any frequency',
    icon: Icons.tune,
    inputs: const [
      CalcInput('p', 'Motor rated power', 'kW', 2.2),
      CalcInput('n', 'Rated speed at 50 Hz', 'rpm', 1440),
      CalcInput('f', 'Set frequency', 'Hz', 30),
    ],
    compute: (v) {
      final fr = v['f']!;
      final n = v['n']! * fr / 50;
      final tRated = 9550 * v['p']! / v['n']!;
      final t = fr <= 50 ? tRated : tRated * 50 / fr;
      final p = t * n / 9550;
      return [
        CalcOut('Motor speed', '${f(n, 0)} rpm', strong: true),
        CalcOut('Torque available', '${f(t, 1)} N·m${fr > 50 ? ' (falls as 50 ÷ f above 50 Hz)' : ' (rated)'}', strong: true),
        CalcOut('Shaft power at this speed', '${f(p)} kW'),
        if (fr < 25) const CalcOut('Cooling', 'Below about 25 Hz a self-cooled (TEFC) motor’s fan is too slow for full torque all day: derate or add a separate fan', warn: true),
        if (fr > 60) const CalcOut('Check', 'Above 60 Hz check the motor and the load (bearings, balance) are fit for that speed', warn: true),
      ];
    },
  ),
  'transformer': CalcSpec(
    id: 'transformer',
    title: 'Transformer current and short circuit',
    sub: 'Full-load current, fault level, breaker breaking capacity',
    icon: Icons.electrical_services,
    inputs: const [
      CalcInput('kva', 'Transformer rating', 'kVA', 500),
      CalcInput('v', 'Secondary line voltage', 'V', 415),
      CalcInput('z', 'Impedance', '%', 5, help: 'On the plate. Distribution transformers 4–6 %'),
    ],
    compute: (v) {
      final iFl = v['kva']! * 1000 / (_sqrt3 * v['v']!);
      final isc = iFl * 100 / v['z']!;
      return [
        CalcOut('Full-load current', '${f(iFl, 0)} A', strong: true),
        CalcOut('Fault current at the terminals', '${f(isc / 1000, 1)} kA', strong: true),
        CalcOut('Main breaker Icu at least', '${f((isc / 1000).ceilToDouble(), 0)} kA'),
        const CalcOut('Note', 'This ignores the grid and cables, so it is the worst case. Far from the transformer the fault current is lower.'),
      ];
    },
  ),
  'pf-correction': CalcSpec(
    id: 'pf-correction',
    title: 'Power factor correction',
    sub: 'Capacitor kVAr to raise the power factor',
    icon: Icons.battery_charging_full,
    inputs: const [
      CalcInput('p', 'Real power of the load', 'kW', 100),
      CalcInput('pf1', 'Power factor now', '', 0.75),
      CalcInput('pf2', 'Target power factor', '', 0.95, help: 'Many boards want 0.9 or better; 0.95–0.98 is usual'),
    ],
    compute: (v) {
      double tanOf(double pf) => math.tan(math.acos(pf.clamp(0.01, 1.0)));
      final q = v['p']! * (tanOf(v['pf1']!) - tanOf(v['pf2']!));
      final s1 = v['p']! / v['pf1']!, s2 = v['p']! / v['pf2']!;
      return [
        CalcOut('Capacitor bank needed', '${f(q, 1)} kVAr', strong: true),
        CalcOut('Apparent power before → after', '${f(s1, 0)} → ${f(s2, 0)} kVA'),
        CalcOut('Current falls by', '${f((1 - s2 / s1) * 100, 0)} %', strong: true),
      ];
    },
  ),
  'energy-cost': CalcSpec(
    id: 'energy-cost',
    title: 'Energy and running cost',
    sub: 'kWh (units) and rupees per day, month and year',
    icon: Icons.currency_rupee,
    inputs: const [
      CalcInput('p', 'Power drawn from the supply', 'kW', 7.5, help: 'Shaft kW ÷ efficiency, or V × I measured'),
      CalcInput('h', 'Hours per day', 'h', 16),
      CalcInput('d', 'Working days per month', 'days', 26),
      CalcInput('rate', 'Tariff', '₹ per unit', 9, help: '1 unit = 1 kWh'),
    ],
    compute: (v) {
      final day = v['p']! * v['h']!;
      final month = day * v['d']!;
      return [
        CalcOut('Energy per day', '${f(day, 0)} kWh (units)'),
        CalcOut('Energy per month', '${f(month, 0)} kWh', strong: true),
        CalcOut('Cost per month', '₹${f(month * v['rate']!, 0)}', strong: true),
        CalcOut('Cost per year', '₹${f(month * v['rate']! * 12, 0)}'),
      ];
    },
  ),
};
