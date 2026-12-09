// ignore_for_file: prefer_initializing_formals

import 'dart:math' as math;

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../theme.dart';
import 'common.dart';
import 'elec_calcs.dart';
import '../l10n/lang.dart';

/// Small sizing calculators for mechanical BOPs. Each one is data: inputs with defaults,
/// and a function that turns the input values into result rows.
class CalcInput {
  const CalcInput(this.key, this._label, this.unit, this.value, {String? help}) : _help = help;
  final String key;
  final String _label;
  final String unit;
  final double value;
  final String? _help;
  String get label => tr(_label);
  String? get help => _help == null ? null : tr(_help);
}

class CalcOut {
  const CalcOut(this._label, this._value, {this.strong = false, this.warn = false});
  final String _label;
  final String _value;
  String get label => tr(_label);
  String get value => tr(_value);
  final bool strong;
  final bool warn;
}

class CalcSpec {
  const CalcSpec({
    required this.id,
    required String title,
    required String sub,
    required this.icon,
    required this.inputs,
    required this.compute,
  })  : _title = title,
        _sub = sub;
  final String id;
  final String _title;
  final String _sub;
  String get title => tr(_title);
  String get sub => tr(_sub);
  final IconData icon;
  final List<CalcInput> inputs;
  final List<CalcOut> Function(Map<String, double> v) compute;
}

String f(double v, [int digits = 2]) {
  if (v.isNaN || v.isInfinite) return '—';
  if (v.abs() >= 100000) return v.toStringAsExponential(2);
  return v.toStringAsFixed(digits);
}

double _area(double d) => math.pi * d * d / 4;

final calcSpecs = <String, CalcSpec>{
  'gearbox': CalcSpec(
    id: 'gearbox',
    title: 'Gearbox selection',
    sub: 'Ratio, output torque, design torque with service factor',
    icon: Icons.settings,
    inputs: const [
      CalcInput('p', 'Motor power', 'kW', 0.75),
      CalcInput('nm', 'Motor speed', 'rpm', 1440),
      CalcInput('no', 'Required output speed', 'rpm', 72),
      CalcInput('eta', 'Gearbox efficiency', '', 0.95, help: 'Helical 0.95–0.97 · bevel-helical 0.94 · worm 0.5–0.9'),
      CalcInput('sf', 'Service factor', '', 1.25, help: '1.0 smooth · 1.25–1.5 moderate shock · 1.75+ heavy shock'),
    ],
    compute: (v) {
      final i = v['nm']! / v['no']!;
      final tm = 9550 * v['p']! / v['nm']!;
      final to = tm * i * v['eta']!;
      return [
        CalcOut('Ratio i', i >= 1 ? '${f(i, 1)} : 1' : f(i, 2), strong: true),
        CalcOut('Type of ratio', tr(i >= 1 ? 'Reduction: output slower, more torque' : 'Speed increase: output faster, less torque')),
        CalcOut('Motor torque', '${f(tm)} N·m'),
        CalcOut('Output torque', '${f(to, 1)} N·m', strong: true),
        CalcOut('Gearbox must be rated for at least', '${f(to * v['sf']!, 1)} N·m', strong: true),
      ];
    },
  ),
  'gear': CalcSpec(
    id: 'gear',
    title: 'Spur gear pair',
    sub: 'Diameters, centre distance, ratio, tooth force',
    icon: Icons.settings_suggest,
    inputs: const [
      CalcInput('m', 'Module', 'mm', 2),
      CalcInput('z1', 'Teeth, driving gear', '', 20),
      CalcInput('z2', 'Teeth, driven gear', '', 60),
      CalcInput('t', 'Torque on driving gear', 'N·m', 10),
    ],
    compute: (v) {
      final m = v['m']!, z1 = v['z1']!, z2 = v['z2']!;
      final d1 = m * z1, d2 = m * z2;
      return [
        CalcOut('Pitch diameters d₁ / d₂', '${f(d1, 1)} / ${f(d2, 1)} mm'),
        CalcOut('Outside diameters', '${f(m * (z1 + 2), 1)} / ${f(m * (z2 + 2), 1)} mm'),
        CalcOut('Centre distance', '${f(m * (z1 + z2) / 2, 2)} mm', strong: true),
        CalcOut('Ratio', z2 >= z1 ? '${f(z2 / z1, 2)} : 1' : f(z2 / z1, 2), strong: true),
        CalcOut('Type of ratio', tr(z2 >= z1 ? 'Reduction: output slower, more torque' : 'Speed increase: output faster, less torque')),
        CalcOut('Tangential tooth force', '${f(2000 * v['t']! / d1, 0)} N'),
        if (z1 < 17) const CalcOut('Fewer than 17 teeth', 'undercut risk', warn: true),
      ];
    },
  ),
  'chain': CalcSpec(
    id: 'chain',
    title: 'Chain drive',
    sub: 'Ratio, chain speed, chain length in links, chain pull',
    icon: Icons.link,
    inputs: const [
      CalcInput('p', 'Chain pitch', 'mm', 12.7, help: '08B = 12.7 · 10B = 15.875 · 12B = 19.05'),
      CalcInput('z1', 'Teeth, small sprocket', '', 17),
      CalcInput('z2', 'Teeth, large sprocket', '', 34),
      CalcInput('n1', 'Small sprocket speed', 'rpm', 100),
      CalcInput('c', 'Centre distance', 'mm', 400),
      CalcInput('kw', 'Power', 'kW', 0.75),
    ],
    compute: (v) {
      final p = v['p']!, z1 = v['z1']!, z2 = v['z2']!, c = v['c']!;
      final speed = z1 * p * v['n1']! / 60000;
      var links = 2 * c / p + (z1 + z2) / 2 + p * math.pow(z2 - z1, 2) / (4 * math.pi * math.pi * c);
      links = (links / 2).ceil() * 2.0;
      return [
        CalcOut('Ratio', z2 >= z1 ? '${f(z2 / z1, 2)} : 1' : f(z2 / z1, 2)),
        CalcOut('Type of ratio', tr(z2 >= z1 ? 'Reduction: output slower, more torque' : 'Speed increase: output faster, less torque')),
        CalcOut('Large sprocket speed', '${f(v['n1']! * z1 / z2, 1)} rpm'),
        CalcOut('Chain speed', '${f(speed)} m/s', warn: speed > 12),
        CalcOut('Chain length', '${links.toInt()} links (${f(links * p, 0)} mm)', strong: true),
        CalcOut('Chain pull', '${f(1000 * v['kw']! / speed, 0)} N', strong: true),
        if (z1 < 17) const CalcOut('Small sprocket under 17 teeth', 'rough running', warn: true),
      ];
    },
  ),
  'belt': CalcSpec(
    id: 'belt',
    title: 'Timing belt drive',
    sub: 'Pulley diameters, belt length, speed, torque, travel per revolution',
    icon: Icons.sync_alt,
    inputs: const [
      CalcInput('pitch', 'Belt pitch', 'mm', 5, help: 'HTD 5M = 5 · 8M = 8 · GT2 = 2'),
      CalcInput('z1', 'Teeth, driving pulley', '', 20),
      CalcInput('z2', 'Teeth, driven pulley', '', 40),
      CalcInput('n1', 'Driving pulley speed', 'rpm', 1000),
      CalcInput('c', 'Centre distance', 'mm', 200),
      CalcInput('kw', 'Motor power', 'kW', 1.5),
    ],
    compute: (v) {
      final p = v['pitch']!, c = v['c']!;
      final i = v['z2']! / v['z1']!, t1 = 9550 * v['kw']! / v['n1']!;
      final d1 = v['z1']! * p / math.pi, d2 = v['z2']! * p / math.pi;
      final len = 2 * c + math.pi * (d1 + d2) / 2 + math.pow(d2 - d1, 2) / (4 * c);
      return [
        CalcOut('Pitch diameters', '${f(d1, 1)} / ${f(d2, 1)} mm'),
        CalcOut('Ratio', i >= 1 ? '${f(i, 2)} : 1' : f(i, 2)),
        CalcOut('Type of ratio', tr(i >= 1 ? 'Reduction: output slower, more torque' : 'Speed increase: output faster, less torque')),
        CalcOut('Output speed', '${f(v['n1']! / i, 0)} rpm'),
        CalcOut('Torque in → out', '${f(t1, 1)} → ${f(t1 * i * 0.98, 1)} N·m', strong: true),
        CalcOut('Belt speed', '${f(math.pi * d1 * v['n1']! / 60000)} m/s'),
        CalcOut('Belt length', '${f(len, 0)} mm ≈ ${(len / p).round()} teeth', strong: true),
        CalcOut('Linear travel per rev (driving pulley)', '${f(v['z1']! * p, 0)} mm', strong: true),
      ];
    },
  ),
  'coupling': CalcSpec(
    id: 'coupling',
    title: 'Coupling torque',
    sub: 'Nominal and design torque',
    icon: Icons.join_inner,
    inputs: const [
      CalcInput('p', 'Power', 'kW', 1.5),
      CalcInput('n', 'Speed', 'rpm', 1440),
      CalcInput('sf', 'Service factor', '', 1.5),
    ],
    compute: (v) {
      final t = 9550 * v['p']! / v['n']!;
      return [
        CalcOut('Nominal torque', '${f(t)} N·m'),
        CalcOut('Coupling rated torque ≥', '${f(t * v['sf']!)} N·m', strong: true),
      ];
    },
  ),
  'bearing': CalcSpec(
    id: 'bearing',
    title: 'Ball bearing life',
    sub: 'L10 life in revolutions and hours',
    icon: Icons.radio_button_checked,
    inputs: const [
      CalcInput('c', 'Dynamic load rating C', 'kN', 14.8, help: 'From the catalogue. 6205 ≈ 14.8 kN'),
      CalcInput('p', 'Equivalent load P', 'kN', 1.5),
      CalcInput('n', 'Speed', 'rpm', 500),
    ],
    compute: (v) {
      final l10 = math.pow(v['c']! / v['p']!, 3).toDouble();
      final h = l10 * 1e6 / (60 * v['n']!);
      return [
        CalcOut('L10 life', '${f(l10, 0)} million rev'),
        CalcOut('L10h life', '${f(h, 0)} h', strong: true, warn: h < 20000),
        CalcOut('Good for', h >= 40000 ? 'continuous duty' : h >= 20000 ? '8 h/day machines' : 'light duty only — pick a bigger bearing',
            warn: h < 20000),
      ];
    },
  ),
  'guide': CalcSpec(
    id: 'guide',
    title: 'Linear guide life',
    sub: 'Rated life in km and hours per block',
    icon: Icons.straighten,
    inputs: const [
      CalcInput('c', 'Dynamic load rating C', 'kN', 17.75, help: 'From the catalogue, e.g. size 20 standard block'),
      CalcInput('p', 'Load per block P', 'kN', 2),
      CalcInput('fw', 'Load factor fw', '', 1.5, help: '1.0–1.5 smooth · 1.5–2.0 normal · 2.0–3.5 shocks'),
      CalcInput('s', 'Stroke', 'mm', 300),
      CalcInput('cpm', 'Cycles per minute', '', 10),
    ],
    compute: (v) {
      final km = 50 * math.pow(v['c']! / (v['fw']! * v['p']!), 3).toDouble();
      final h = km * 1e6 / (2 * v['s']! * v['cpm']! * 60);
      return [
        CalcOut('Rated life', '${f(km, 0)} km', strong: true),
        CalcOut('Life in hours', '${f(h, 0)} h', strong: true, warn: h < 20000),
      ];
    },
  ),
  'ballscrew': CalcSpec(
    id: 'ballscrew',
    title: 'Ball screw check',
    sub: 'Linear speed, drive torque, critical speed',
    icon: Icons.linear_scale,
    inputs: const [
      CalcInput('l', 'Lead', 'mm', 5),
      CalcInput('n', 'Screw speed', 'rpm', 1500),
      CalcInput('f', 'Axial force', 'N', 200),
      CalcInput('eta', 'Efficiency', '', 0.9),
      CalcInput('dr', 'Root diameter', 'mm', 12.9, help: 'Ø16 screw ≈ 12.9 mm'),
      CalcInput('len', 'Unsupported length', 'mm', 500),
      CalcInput('k', 'End fixing factor', '', 15.1, help: 'Fixed–free 3.4 · supported–supported 9.7 · fixed–supported 15.1 · fixed–fixed 21.9'),
    ],
    compute: (v) {
      final nc = v['k']! * v['dr']! / math.pow(v['len']!, 2) * 1e7;
      final allowed = 0.8 * nc;
      return [
        CalcOut('Linear speed', '${f(v['l']! * v['n']! / 1000, 1)} m/min', strong: true),
        CalcOut('Drive torque', '${f(v['f']! * v['l']! / (2000 * math.pi * v['eta']!), 3)} N·m', strong: true),
        CalcOut('Critical speed', '${f(nc, 0)} rpm'),
        CalcOut('Allowed (80 %)', '${f(allowed, 0)} rpm', warn: v['n']! > allowed),
        if (v['n']! > allowed) const CalcOut('Too fast for this length', 'use a bigger screw or shorter span', warn: true),
      ];
    },
  ),
  'cylinder': CalcSpec(
    id: 'cylinder',
    title: 'Pneumatic cylinder',
    sub: 'Push and pull force, usable force, air consumption',
    icon: Icons.compress,
    inputs: const [
      CalcInput('d', 'Bore', 'mm', 50),
      CalcInput('rod', 'Rod diameter', 'mm', 20),
      CalcInput('p', 'Air pressure', 'bar', 6),
      CalcInput('s', 'Stroke', 'mm', 100),
      CalcInput('cpm', 'Cycles per minute', '', 10),
    ],
    compute: (v) {
      final ap = _area(v['d']!), ar = ap - _area(v['rod']!);
      final p = v['p']!;
      final push = p * ap / 10, pull = p * ar / 10;
      final litres = (ap + ar) * v['s']! * (p + 1.013) / 1.013 / 1e6;
      return [
        CalcOut('Push force (theory)', '${f(push, 0)} N'),
        CalcOut('Pull force (theory)', '${f(pull, 0)} N'),
        CalcOut('Usable push force (≈ 60 %)', '${f(push * .6, 0)} N  ≈ ${f(push * .6 / 9.81, 0)} kg', strong: true),
        CalcOut('Free air per cycle', '${f(litres, 2)} L'),
        CalcOut('Air consumption', '${f(litres * v['cpm']!, 1)} NL/min', strong: true),
      ];
    },
  ),
  'hydraulic': CalcSpec(
    id: 'hydraulic',
    title: 'Hydraulic cylinder & pump',
    sub: 'Force, speed and motor power',
    icon: Icons.water_drop,
    inputs: const [
      CalcInput('d', 'Bore', 'mm', 63),
      CalcInput('rod', 'Rod diameter', 'mm', 36),
      CalcInput('p', 'Working pressure', 'bar', 160),
      CalcInput('q', 'Pump flow', 'L/min', 10),
      CalcInput('eta', 'Overall efficiency', '', 0.85),
    ],
    compute: (v) {
      final ap = _area(v['d']!), ar = ap - _area(v['rod']!);
      final p = v['p']!, q = v['q']!;
      return [
        CalcOut('Push force', '${f(p * ap / 10 / 1000, 1)} kN', strong: true),
        CalcOut('Pull force', '${f(p * ar / 10 / 1000, 1)} kN'),
        CalcOut('Extend speed', '${f(q / (6 * ap / 100), 3)} m/s'),
        CalcOut('Retract speed', '${f(q / (6 * ar / 100), 3)} m/s'),
        CalcOut('Motor power', '${f(p * q / (600 * v['eta']!))} kW', strong: true),
      ];
    },
  ),
};

/// Every calculator, mechanical and electrical (for search and part pages).
final allCalcSpecs = <String, CalcSpec>{...calcSpecs, ...elecCalcSpecs};

/// The calculator as a card, for a part page or its own screen.
class PartCalcCard extends StatefulWidget {
  const PartCalcCard(this.spec, {super.key});
  final CalcSpec spec;

  @override
  State<PartCalcCard> createState() => _PartCalcCardState();
}

class _PartCalcCardState extends State<PartCalcCard> {
  late final Map<String, TextEditingController> _c = {
    for (final i in widget.spec.inputs) i.key: TextEditingController(text: _fmtIn(i.value)),
  };

  static String _fmtIn(double v) => v == v.roundToDouble() ? v.toInt().toString() : v.toString();

  @override
  void dispose() {
    for (final c in _c.values) {
      c.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final values = <String, double>{};
    var ok = true;
    for (final i in widget.spec.inputs) {
      final x = double.tryParse(_c[i.key]!.text.replaceAll(',', '.'));
      if (x == null || x <= 0) ok = false;
      values[i.key] = x ?? 0;
    }
    final out = ok ? widget.spec.compute(values) : const <CalcOut>[];
    return AppCard(
      padding: const EdgeInsets.all(16),
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Row(children: [
          Icon(widget.spec.icon, color: AppColors.amberDark, size: 20),
          const SizedBox(width: 8),
          Flexible(child: Text(widget.spec.title, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700))),
        ]),
        const SizedBox(height: 12),
        for (final i in widget.spec.inputs)
          Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: TextField(
              controller: _c[i.key],
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
              inputFormatters: [FilteringTextInputFormatter.allow(RegExp(r'[0-9.,]'))],
              onChanged: (_) => setState(() {}),
              decoration: InputDecoration(
                isDense: true,
                labelText: i.label,
                suffixText: i.unit.isEmpty ? null : i.unit,
                helperText: i.help,
                helperMaxLines: 2,
              ),
            ),
          ),
        const SizedBox(height: 4),
        Container(
          padding: const EdgeInsets.fromLTRB(14, 8, 14, 8),
          decoration: BoxDecoration(color: AppColors.ink, borderRadius: BorderRadius.circular(14)),
          child: ok
              ? Column(children: [
                  for (final o in out)
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 5),
                      child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        Expanded(
                          child: Text(o.label, style: const TextStyle(fontSize: 13, color: AppColors.muted, height: 1.3)),
                        ),
                        const SizedBox(width: 10),
                        Flexible(
                          child: Text(o.value,
                              textAlign: TextAlign.right,
                              style: TextStyle(
                                fontFamily: mono,
                                fontSize: o.strong ? 15 : 13,
                                fontWeight: o.strong ? FontWeight.w700 : FontWeight.w500,
                                color: o.warn ? const Color(0xFFFF8A7A) : o.strong ? AppColors.amber : Colors.white,
                              )),
                        ),
                      ]),
                    ),
                ])
              : const Padding(
                  padding: EdgeInsets.symmetric(vertical: 6),
                  child: Text('Enter positive numbers in every box.', style: TextStyle(color: AppColors.muted)),
                ),
        ),
        const SizedBox(height: 8),
        const Text('Preliminary sizing — confirm with the maker\'s catalogue.',
            style: TextStyle(fontSize: 11.5, color: AppColors.grey)),
      ]),
    );
  }
}

/// A calculator on its own screen (from the Calculate tab or search).
class PartCalcScreen extends StatelessWidget {
  const PartCalcScreen(this.spec, {super.key});
  final CalcSpec spec;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 32),
          children: [
            Row(children: [
              SquareIconButton(icon: Icons.arrow_back, tooltip: 'Back', onPressed: () => Navigator.pop(context)),
            ]),
            const SizedBox(height: 16),
            Text(spec.title, style: const TextStyle(fontSize: 26, height: 1.15, fontWeight: FontWeight.w700)),
            const SizedBox(height: 6),
            Text(spec.sub, style: const TextStyle(fontSize: 14, color: AppColors.grey, height: 1.45)),
            const SizedBox(height: 16),
            PartCalcCard(spec),
          ],
        ),
      ),
    );
  }
}
