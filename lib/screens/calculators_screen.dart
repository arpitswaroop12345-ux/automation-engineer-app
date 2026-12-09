import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../calc/motor_sizing.dart';
import '../theme.dart';
import '../widgets/common.dart';
import '../widgets/elec_calcs.dart';
import '../widgets/part_calcs.dart';
import '../l10n/lang.dart';

/// Calculate tab: list of calculators.
class CalculatorsScreen extends StatelessWidget {
  const CalculatorsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 24, 20, 24),
        children: [
          Text(tr('Calculators'), style: TextStyle(fontSize: 28, fontWeight: FontWeight.w700)),
          const SizedBox(height: 6),
          Text(tr('Motor selection, electrical sizing and mechanical part sizing. Results update as you type.'),
              style: TextStyle(fontSize: 14, color: AppColors.grey, height: 1.45)),
          const SizedBox(height: 16),
          _CalcTile(
            icon: Icons.conveyor_belt,
            title: tr('Conveyor motor selection'),
            sub: tr('Belt pull, torque, power, gear ratio, IEC motor size'),
            open: () => Navigator.push(context, MaterialPageRoute<void>(builder: (_) => const ConveyorCalcScreen())),
          ),
          const SizedBox(height: 10),
          _CalcTile(
            icon: Icons.linear_scale,
            title: tr('Ball screw motor selection'),
            sub: tr('Speed, torque, inertia ratio, critical speed'),
            open: () => Navigator.push(context, MaterialPageRoute<void>(builder: (_) => const BallScrewCalcScreen())),
          ),
          const SizedBox(height: 22),
          Text(tr('Electrical sizing'), style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700)),
          const SizedBox(height: 4),
          Text(tr('Motor current, cables, power supplies, signals, starters, drives'),
              style: TextStyle(fontSize: 13, color: AppColors.grey)),
          const SizedBox(height: 12),
          for (final s in elecCalcSpecs.values) ...[
            _CalcTile(
              icon: s.icon,
              title: s.title,
              sub: s.sub,
              open: () => Navigator.push(context, MaterialPageRoute<void>(settings: RouteSettings(name: 'calculator', arguments: s.id), builder: (_) => PartCalcScreen(s))),
            ),
            const SizedBox(height: 10),
          ],
          const SizedBox(height: 12),
          Text(tr('Mechanical BOP sizing'), style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700)),
          const SizedBox(height: 4),
          Text(tr('Gearboxes, gears, chains, belts, bearings, guides, screws, cylinders'),
              style: TextStyle(fontSize: 13, color: AppColors.grey)),
          const SizedBox(height: 12),
          for (final s in calcSpecs.values) ...[
            _CalcTile(
              icon: s.icon,
              title: s.title,
              sub: s.sub,
              open: () => Navigator.push(context, MaterialPageRoute<void>(settings: RouteSettings(name: 'calculator', arguments: s.id), builder: (_) => PartCalcScreen(s))),
            ),
            const SizedBox(height: 10),
          ],
        ],
      ),
    );
  }
}

class _CalcTile extends StatelessWidget {
  const _CalcTile({required this.icon, required this.title, required this.sub, this.open});
  final IconData icon;
  final String title;
  final String sub;
  final VoidCallback? open;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      padding: const EdgeInsets.all(14),
      onTap: open ?? () => ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(trf('{title} is coming soon.', {'title': title})))),
      child: Row(children: [
        IconTile(icon: icon, background: AppColors.blueSoft),
        const SizedBox(width: 14),
        Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(title, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600)),
            const SizedBox(height: 3),
            Text(sub, style: const TextStyle(fontSize: 12, color: AppColors.grey)),
          ]),
        ),
        const Icon(Icons.chevron_right, color: AppColors.grey),
      ]),
    );
  }
}

// ---------------------------------------------------------------------------
// Shared form pieces
// ---------------------------------------------------------------------------

class _Field {
  _Field(this.label, this.unit, double value, {this.help})
      : controller = TextEditingController(text: _fmtInput(value));
  final String label;
  final String unit;
  final String? help;
  final TextEditingController controller;

  double? get value => double.tryParse(controller.text.replaceAll(',', '.'));

  static String _fmtInput(double v) => v == v.roundToDouble() ? v.toInt().toString() : v.toString();
}

String _fmt(double v, [int digits = 2]) {
  if (v.isNaN || v.isInfinite) return '—';
  if (v != 0 && v.abs() < 0.001) return v.toStringAsExponential(2);
  return v.toStringAsFixed(digits);
}

class _CalcScaffold extends StatelessWidget {
  const _CalcScaffold({required this.title, required this.intro, required this.children});
  final String title;
  final String intro;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 32),
          children: [
            Row(children: [
              SquareIconButton(icon: Icons.arrow_back, tooltip: tr('Back to calculators'), onPressed: () => Navigator.pop(context)),
            ]),
            const SizedBox(height: 16),
            Text(title, style: const TextStyle(fontSize: 26, height: 1.15, fontWeight: FontWeight.w700)),
            const SizedBox(height: 6),
            Text(intro, style: const TextStyle(fontSize: 14, color: AppColors.grey, height: 1.45)),
            const SizedBox(height: 16),
            ...children,
          ],
        ),
      ),
    );
  }
}

class _NumInput extends StatelessWidget {
  const _NumInput(this.f, this.onChanged);
  final _Field f;
  final VoidCallback onChanged;

  @override
  Widget build(BuildContext context) {
    final bad = f.value == null;
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: TextField(
        controller: f.controller,
        keyboardType: const TextInputType.numberWithOptions(decimal: true),
        inputFormatters: [FilteringTextInputFormatter.allow(RegExp(r'[0-9.,]'))],
        onChanged: (_) => onChanged(),
        decoration: InputDecoration(
          labelText: f.label,
          suffixText: f.unit,
          helperText: f.help,
          helperMaxLines: 2,
          errorText: bad ? tr('Enter a number') : null,
        ),
      ),
    );
  }
}

class _Section extends StatelessWidget {
  const _Section(this.text);
  final String text;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(top: 8, bottom: 10),
        child: Text(text, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: AppColors.grey)),
      );
}

class _ResultRow extends StatelessWidget {
  const _ResultRow(this.label, this.value, {this.strong = false, this.warn = false});
  final String label;
  final String value;
  final bool strong;
  final bool warn;

  @override
  Widget build(BuildContext context) {
    final color = warn ? AppColors.red : AppColors.ink;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Expanded(child: Text(label, style: const TextStyle(fontSize: 14, color: AppColors.grey, height: 1.35))),
        const SizedBox(width: 12),
        Text(value,
            textAlign: TextAlign.right,
            style: TextStyle(fontSize: strong ? 16 : 14, fontWeight: strong ? FontWeight.w700 : FontWeight.w500, color: color)),
      ]),
    );
  }
}

class _Headline extends StatelessWidget {
  const _Headline({required this.label, required this.value, required this.sub});
  final String label;
  final String value;
  final String sub;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(color: AppColors.ink, borderRadius: BorderRadius.circular(20)),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(label, style: const TextStyle(fontSize: 12, color: AppColors.amber, letterSpacing: .2)),
        const SizedBox(height: 8),
        Text(value, style: const TextStyle(color: Colors.white, fontSize: 28, fontWeight: FontWeight.w700)),
        const SizedBox(height: 6),
        Text(sub, style: const TextStyle(color: AppColors.muted, fontSize: 13, height: 1.4)),
      ]),
    );
  }
}

class _Formulas extends StatelessWidget {
  const _Formulas(this.lines);
  final List<String> lines;

  @override
  Widget build(BuildContext context) {
    return Theme(
      data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
      child: ExpansionTile(
        tilePadding: EdgeInsets.zero,
        title: Text(tr('Formulas used'), style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600)),
        children: [
          for (final l in lines)
            Align(
              alignment: Alignment.centerLeft,
              child: Padding(
                padding: const EdgeInsets.only(bottom: 6),
                child: Text(l, style: const TextStyle(fontSize: 12.5, height: 1.4)),
              ),
            ),
        ],
      ),
    );
  }
}

const _disclaimer = 'For preliminary sizing. Check the final choice against the motor and gearbox maker\'s data.';

// ---------------------------------------------------------------------------
// Conveyor
// ---------------------------------------------------------------------------

class ConveyorCalcScreen extends StatefulWidget {
  const ConveyorCalcScreen({super.key});

  @override
  State<ConveyorCalcScreen> createState() => _ConveyorCalcScreenState();
}

class _ConveyorCalcScreenState extends State<ConveyorCalcScreen> {
  final load = _Field(tr('Load on the belt'), 'kg', 100, help: tr('Total product weight on the belt at one time'));
  final belt = _Field(tr('Belt mass'), 'kg', 10, help: tr('Whole belt loop'));
  final speed = _Field(tr('Belt speed'), 'm/min', 30);
  final dia = _Field(tr('Drive pulley diameter'), 'mm', 100);
  final incline = _Field(tr('Incline'), '°', 0);
  final mu = _Field(tr('Friction coefficient'), 'μ', 0.3, help: tr('Belt on slider bed 0.3–0.5 · on rollers 0.03–0.05'));
  final eta = _Field(tr('Drive efficiency'), '%', 85, help: tr('Helical gearbox ≈ 90–95 % · worm gearbox ≈ 50–80 %'));
  final pulley = _Field(tr('Mass of each pulley'), 'kg', 2);
  final accel = _Field(tr('Acceleration time'), 's', 1);
  final sf = _Field(tr('Safety factor'), '×', 1.5);
  final rpm = _Field(tr('Motor speed'), 'rpm', 1440, help: tr('4-pole ≈ 1440 · 6-pole ≈ 960 (50 Hz)'));

  List<_Field> get _all => [load, belt, speed, dia, incline, mu, eta, pulley, accel, sf, rpm];

  ConveyorResult? _calc() {
    if (_all.any((f) => f.value == null)) return null;
    if (speed.value! <= 0 || dia.value! <= 0 || eta.value! <= 0 || accel.value! <= 0 || rpm.value! <= 0) return null;
    return sizeConveyor(ConveyorInput(
      loadMassKg: load.value!,
      beltMassKg: belt.value!,
      speedMPerMin: speed.value!,
      pulleyDiaMm: dia.value!,
      inclineDeg: incline.value!,
      friction: mu.value!,
      efficiency: eta.value! / 100,
      pulleyMassKg: pulley.value!,
      accelTimeS: accel.value!,
      safetyFactor: sf.value!,
      motorRpm: rpm.value!,
    ));
  }

  @override
  void dispose() {
    for (final f in _all) {
      f.controller.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final r = _calc();
    void changed() => setState(() {});
    return _CalcScaffold(
      title: tr('Conveyor motor selection'),
      intro: tr('Belt conveyor with a geared induction motor on the drive pulley.'),
      children: [
        if (r == null)
          AppCard(child: Text(tr('Fill in every field with a positive number to see the result.')))
        else ...[
          _Headline(
            label: tr('SUGGESTED MOTOR'),
            value: r.motorKw == null ? '> 110 kW' : '${_fmt(r.motorKw!, r.motorKw! < 1 ? 2 : 1)} kW',
            sub: trf('with a gearbox of about i = {i} : 1 ({rpm} rpm at the pulley)', {'i': _fmt(r.gearRatio, 1), 'rpm': _fmt(r.pulleyRpm, 1)}),
          ),
          const SizedBox(height: 12),
          AppCard(
            child: Column(children: [
              _ResultRow(tr('Belt pull'), '${_fmt(r.beltPullN, 0)} N'),
              _ResultRow(tr('Load torque at pulley'), '${_fmt(r.loadTorqueNm)} N·m'),
              _ResultRow(tr('Acceleration torque'), '${_fmt(r.accelTorqueNm)} N·m'),
              _ResultRow(tr('Required torque × SF'), '${_fmt(r.requiredTorqueNm)} N·m', strong: true),
              _ResultRow(tr('Running power'), '${_fmt(r.runningPowerKw, 3)} kW'),
              _ResultRow(tr('Required motor power'), '${_fmt(r.requiredPowerKw, 3)} kW', strong: true),
              _ResultRow(tr('Gearbox output torque needed'), '${_fmt(r.requiredTorqueNm)} N·m'),
            ]),
          ),
        ],
        const SizedBox(height: 8),
        _Section(tr('Load and belt')),
        for (final f in [load, belt, speed, dia, incline, mu]) _NumInput(f, changed),
        _Section(tr('Drive')),
        for (final f in [eta, pulley, accel, sf, rpm]) _NumInput(f, changed),
        const _Formulas([
          'F = m·g·μ·cosθ + m_load·g·sinθ',
          'n = v / (π·D)',
          'T_L = F·(D/2) / η',
          'J = m·(D/2)² + 2 · ½·m_p·(D/2)²',
          'T_a = J·ω / (t_a·η)',
          'T = (T_L + T_a) · SF',
          'P = T·n / 9550  [kW]',
          'i = n_motor / n_pulley',
        ]),
        const SizedBox(height: 8),
        Text(tr(_disclaimer), style: TextStyle(fontSize: 12, color: AppColors.grey, height: 1.4)),
      ],
    );
  }
}

// ---------------------------------------------------------------------------
// Ball screw
// ---------------------------------------------------------------------------

class BallScrewCalcScreen extends StatefulWidget {
  const BallScrewCalcScreen({super.key});

  @override
  State<BallScrewCalcScreen> createState() => _BallScrewCalcScreenState();
}

class _BallScrewCalcScreenState extends State<BallScrewCalcScreen> {
  final mass = _Field(tr('Moving mass'), 'kg', 50, help: tr('Table, carriage and workpiece'));
  final force = _Field(tr('External axial force'), 'N', 0, help: tr('Pressing or cutting force along the axis'));
  final incline = _Field(tr('Axis angle'), '°', 0, help: tr('0 = horizontal, 90 = vertical (lifting)'));
  final mu = _Field(tr('Guide friction'), 'μ', 0.01, help: tr('Linear guide 0.003–0.01 · sliding 0.1'));
  final speed = _Field(tr('Max speed'), 'mm/s', 500);
  final accel = _Field(tr('Acceleration time'), 's', 0.2);
  final lead = _Field(tr('Screw lead'), 'mm', 10);
  final dia = _Field(tr('Screw diameter'), 'mm', 20);
  final len = _Field(tr('Length between bearings'), 'mm', 800);
  final eta = _Field(tr('Screw efficiency'), '%', 90);
  final sf = _Field(tr('Safety factor'), '×', 1.5);
  final ratio = _Field(tr('Inertia ratio limit'), '×', 10, help: tr('Servo ≤ 10 typical · ≤ 5 for fast, stiff response'));
  ScrewSupport support = ScrewSupport.fixedSupported;

  List<_Field> get _all => [mass, force, incline, mu, speed, accel, lead, dia, len, eta, sf, ratio];

  BallScrewResult? _calc() {
    if (_all.any((f) => f.value == null)) return null;
    if ([speed, accel, lead, dia, len, eta, ratio].any((f) => f.value! <= 0)) return null;
    return sizeBallScrew(BallScrewInput(
      massKg: mass.value!,
      externalForceN: force.value!,
      inclineDeg: incline.value!,
      friction: mu.value!,
      speedMmPerS: speed.value!,
      accelTimeS: accel.value!,
      leadMm: lead.value!,
      screwDiaMm: dia.value!,
      screwLengthMm: len.value!,
      efficiency: eta.value! / 100,
      safetyFactor: sf.value!,
      inertiaRatioLimit: ratio.value!,
      support: support,
    ));
  }

  @override
  void dispose() {
    for (final f in _all) {
      f.controller.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final r = _calc();
    void changed() => setState(() {});
    return _CalcScaffold(
      title: tr('Ball screw motor selection'),
      intro: tr('Servo or stepper motor driving a ball screw axis directly through a coupling.'),
      children: [
        if (r == null)
          AppCard(child: Text(tr('Fill in every field with a positive number to see the result.')))
        else ...[
          _Headline(
            label: tr('MOTOR NEEDS'),
            value: '${_fmt(r.peakTorqueNm)} N·m peak',
            sub: '${_fmt(r.continuousTorqueNm, 3)} N·m rated · ${_fmt(r.screwRpm, 0)} rpm · '
                'rotor inertia ≥ ${_fmt(r.minRotorInertia * 1e4, 3)} kg·cm²',
          ),
          const SizedBox(height: 12),
          AppCard(
            child: Column(children: [
              _ResultRow(tr('Screw speed'), '${_fmt(r.screwRpm, 0)} rpm'),
              _ResultRow(tr('Axial force'), '${_fmt(r.axialForceN, 1)} N'),
              _ResultRow(tr('Load torque'), '${_fmt(r.loadTorqueNm, 3)} N·m'),
              _ResultRow(tr('Screw inertia'), '${_fmt(r.screwInertia * 1e4, 3)} kg·cm²'),
              _ResultRow(tr('Load inertia (at motor)'), '${_fmt(r.loadInertia * 1e4, 3)} kg·cm²'),
              _ResultRow(tr('Acceleration torque'), '${_fmt(r.accelTorqueNm, 3)} N·m'),
              _ResultRow(tr('Peak torque × SF'), '${_fmt(r.peakTorqueNm, 3)} N·m', strong: true),
              _ResultRow(tr('Rated torque × SF'), '${_fmt(r.continuousTorqueNm, 3)} N·m', strong: true),
              _ResultRow(tr('Peak power'), '${_fmt(r.peakPowerW, 0)} W'),
              _ResultRow(tr('Min. rotor inertia'), '${_fmt(r.minRotorInertia * 1e4, 3)} kg·cm²'),
              _ResultRow(tr('Critical speed (80 % allowed)'), '${_fmt(r.allowableRpm, 0)} rpm', warn: !r.speedOk),
              _ResultRow(tr('DN value (limit ≈ 70 000)'), _fmt(r.dnValue, 0), warn: !r.dnOk),
            ]),
          ),
          if (!r.speedOk || !r.dnOk) ...[
            const SizedBox(height: 10),
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(color: AppColors.redSoft, borderRadius: BorderRadius.circular(14)),
              child: Text(
                [
                  if (!r.speedOk) tr('The screw would whip: speed is above 80 % of its critical speed. Use a thicker screw, a longer lead, a shorter span or fixed bearings.'),
                  if (!r.dnOk) 'DN value is high: use a longer lead to lower the screw speed, or check the maker\'s limit.',
                ].join('\n\n'),
                style: const TextStyle(fontSize: 13, height: 1.5, color: AppColors.redText),
              ),
            ),
          ],
        ],
        const SizedBox(height: 8),
        _Section(tr('Load and motion')),
        for (final f in [mass, force, incline, mu, speed, accel]) _NumInput(f, changed),
        _Section(tr('Ball screw')),
        for (final f in [lead, dia, len]) _NumInput(f, changed),
        Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: DropdownButtonFormField<ScrewSupport>(
            initialValue: support,
            decoration: InputDecoration(labelText: tr('End bearings')),
            items: [for (final s in ScrewSupport.values) DropdownMenuItem(value: s, child: Text(s.label))],
            onChanged: (s) => setState(() => support = s ?? support),
          ),
        ),
        for (final f in [eta, sf, ratio]) _NumInput(f, changed),
        const _Formulas([
          'n = v / lead · 60',
          'F = F_ext + m·g·(sinθ + μ·cosθ)',
          'T_L = F·lead / (2π·η)',
          'J_screw = π·ρ·L·d⁴ / 32   (ρ = 7850)',
          'J_load = m·(lead / 2π)²',
          'T_a = (J_screw + J_load/η)·ω / t_a',
          'T_peak = (T_L + T_a) · SF',
          'J_rotor ≥ (J_screw + J_load) / ratio',
          'N_c = f · d_r / L² · 10⁷,  d_r ≈ 0.8·d',
        ]),
        const SizedBox(height: 8),
        Text(tr(_disclaimer), style: TextStyle(fontSize: 12, color: AppColors.grey, height: 1.4)),
      ],
    );
  }
}
