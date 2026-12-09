import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../theme.dart';
import 'anim_kit.dart';
import 'concept_animations.dart';
import 'design_diagrams.dart';
import 'valve_anim.dart';
import 'starter_anims.dart';
import 'formula_anims.dart';
import 'gdt_animation.dart';
import 'lesson_animations.dart';
import 'mech_animations.dart';
import 'part_animations_sensors.dart';

/// The interactive animation for a part or lesson, by its key, or null when there is none.
/// A key may carry a preset after a colon, e.g. 'machining:grinding' or 'gdt:flatness'.
Widget? partAnimation(String key) {
  final i = key.indexOf(':');
  if (i > 0) {
    final name = key.substring(0, i), arg = key.substring(i + 1);
    if (name == 'formula') {
      final spec = formulaAnimFor(arg);
      return spec == null
          ? null
          : FormulaAnimView(spec, inline: true, key: ValueKey(key));
    }
    return switch (name) {
      'series-parallel' => SeriesParallelAnim(parallel: arg == 'parallel'),
      'ac-dc' => AcDcAnim(ac: arg != 'dc'),
      'vector' => VectorAnim(adding: arg == 'add'),
      'stress-strain' =>
        arg == 'labelled'
            ? const LabelledCurveAnim()
            : StressStrainAnim(ductile: arg != 'brittle'),
      'machining' => MachiningAnim(
        key: ValueKey('machining:$arg'),
        mode: math.max(
          0,
          const ['turning', 'milling', 'drilling', 'grinding'].indexOf(arg),
        ),
        fixed: const [
          'turning',
          'milling',
          'drilling',
          'grinding',
        ].contains(arg),
      ),
      'views' => ViewsAnim(first: arg != 'third'),
      'fits' =>
        arg == 'zones'
            ? const ToleranceZoneAnim()
            : FitsAnim(
                kind: math.max(
                  0,
                  const [
                    'clearance',
                    'transition',
                    'interference',
                  ].indexOf(arg),
                ),
              ),
      'gdt' => GdtAnim(symbol: arg),
      'vfd' => VfdAnim(torque: arg == 'torque'),
      'starter' => StarterAnim(
        key: ValueKey(key),
        kind: switch (arg) {
          'reversing' => StarterKind.reversing,
          'star-delta' => StarterKind.starDelta,
          _ => StarterKind.dol,
        },
      ),
      'multimeter' => MultimeterAnim(
        mode: math.max(0, const ['volts', 'continuity', 'clamp'].indexOf(arg)),
      ),
      _ => partAnimation(name),
    };
  }
  return _byKey(key);
}

Widget? _byKey(String key) => switch (key) {
  'breaker' => const BreakerAnim(),
  'breaker-motor' => const BreakerAnim(motor: true),
  'overload' => const OverloadAnim(),
  'rccb' => const RccbAnim(),
  'fuse' => const FuseAnim(),
  'coil-contactor' => const CoilAnim(),
  'coil-relay' => const CoilAnim(relay: true),
  'timer' => const TimerAnim(),
  'pushbutton' => const PushButtonAnim(),
  'estop' => const EStopAnim(),
  'lamp' => const LampAnim(),
  'selector' => const SelectorAnim(),
  'inductive' => const InductiveAnim(),
  'capacitive' => const CapacitiveAnim(),
  'photo' => const PhotoAnim(),
  'limit' => const LimitAnim(),
  'ultrasonic' => const UltrasonicAnim(),
  'rtd' => const RtdAnim(),
  'transmitter' => const TransmitterAnim(),
  'encoder' => const EncoderAnim(),
  'smps' => const SmpsAnim(),
  'vfd' => const VfdAnim(),
  'plc' => const PlcAnim(),
  'starter' => const StarterAnim(),
  // Mechanical BOPs
  'gearbox' => const GearboxAnim(),
  'gears' => const GearsAnim(),
  'chain' => const LoopDriveAnim(),
  'belt' => const LoopDriveAnim(belt: true),
  'bearing' => const BearingAnim(),
  'linear-guide' => const LinearGuideAnim(),
  'ballscrew' => const BallScrewAnim(),
  'pneumatic' => const PneumaticAnim(),
  'valve52' => const PneumaticAnim(valveFocus: true),
  'solenoid' => const SolenoidValveAnim(),
  'frl' => const FrlAnim(),
  'hydraulic' => const HydraulicAnim(),
  // Concept lessons
  'ohm' => const OhmAnim(),
  'power' => const PowerAnim(),
  'series-parallel' => const SeriesParallelAnim(),
  'ac-dc' => const AcDcAnim(),
  'three-phase' => const ThreePhaseAnim(),
  'force' => const ForceAnim(),
  'vector' => const VectorAnim(),
  'fbd' => const FbdAnim(),
  'profile' => const ProfileAnim(),
  'load-types' => const LoadTypesAnim(),
  'slope' => const SlopeAnim(),
  'motion' => const MotionAnim(),
  'torque' => const TorqueAnim(),
  'inertia' => const InertiaAnim(),
  'pressure' => const PressureAnim(),
  'stress-strain' => const StressStrainAnim(),
  'machining' => const MachiningAnim(),
  'surface-symbol' => const SurfaceSymbolAnim(),
  'laser' => const LaserAnim(),
  'views' => const ViewsAnim(),
  'fits' => const FitsAnim(),
  'gdt' => const GdtAnim(),
  'capacitor' => const CapacitorAnim(),
  'diode' => const DiodeAnim(),
  'transistor' => const TransistorAnim(),
  'multimeter' => const MultimeterAnim(),
  'lever' => const LeverAnim(),
  'bending' => const BendingAnim(),
  'drawing-sample' => const DrawingSampleAnim(),
  'section-view' => const SectionViewAnim(),
  'flat-pattern' => const FlatPatternAnim(),
  'weld-symbol' => const WeldSymbolAnim(),
  'endmill-types' => const EndMillTypesAnim(),
  'endmill-gallery' => const EndMillGallery(),
  'tapping' => const TappingAnim(),
  'poka-yoke' => const PokaYokeAnim(),
  'weld-joints' => const WeldJointsAnim(),
  'gdt-frame' => const FcfAnim(),
  'dxf' => const DxfAnim(),
  'sections' => const SectionsAnim(),
  _ => null,
};

// ===========================================================================
// MCB / MPCB
// ===========================================================================

class BreakerAnim extends StatefulWidget {
  const BreakerAnim({super.key, this.motor = false});
  final bool motor;

  @override
  State<BreakerAnim> createState() => _BreakerAnimState();
}

class _BreakerAnimState extends AnimState<BreakerAnim> {
  int mode = 0; // 0 normal, 1 overload, 2 short circuit
  bool tripped = false;
  int cause = 0; // 1 thermal, 2 magnetic
  double heat = 0, magnet = 0, open = 0, angle = 0, bang = 0;

  @override
  void tick(double dt) {
    if (!tripped) {
      heat = mode == 1
          ? math.min(1, heat + dt * .25)
          : math.max(0, heat - dt * .25);
      if (mode == 2) {
        tripped = true;
        cause = 2;
        magnet = 1;
        bang = 1;
      } else if (heat >= 1) {
        tripped = true;
        cause = 1;
      }
      angle += dt * (mode == 1 ? 6 : 9);
    } else {
      heat = math.max(0, heat - dt * .1);
    }
    magnet = math.max(0, magnet - dt * .8);
    bang = math.max(0, bang - dt * .7);
    open = approach(open, tripped ? 1 : 0, 6, dt);
  }

  void _reset() => setState(() {
    tripped = false;
    mode = 0;
    cause = 0;
    heat = math.min(heat, .4);
  });

  @override
  Widget build(BuildContext context) {
    final load = widget.motor ? 'motor' : 'lamp';
    final caption = tripped
        ? cause == 2
              ? 'Short circuit! A huge current turned the coil into a strong magnet. It yanked the contact open in a blink. Fix the fault, then press Reset.'
              : 'Too warm for too long: the bimetal strip bent and pushed the latch, so the contact opened. Let it cool, then press Reset.'
        : mode == 1
        ? 'Too much current. The bimetal strip is getting warm (${(heat * 100).round()} %) and starts to bend…'
        : 'All fine. Current flows through the contact, the bimetal strip and the coil to the $load.';
    return AnimFrame(
      label: widget.motor ? 'MPCB animation' : 'MCB animation',
      painter: _paint,
      caption: caption,
      controls: [
        choice('Normal', mode == 0 && !tripped, () => setState(() => mode = 0)),
        choice('Overload', mode == 1, () => setState(() => mode = 1)),
        choice('Short circuit', mode == 2, () => setState(() => mode = 2)),
        if (tripped) actionButton('Reset', Icons.refresh, _reset),
      ],
    );
  }

  void _paint(Canvas c) {
    final on = !tripped;
    // Neutral (return) and supply.
    poly(c, const [
      Offset(275, 72),
      Offset(275, 18),
      Offset(24, 18),
      Offset(24, 76),
    ], cBlueWire);
    c.drawCircle(
      const Offset(24, 90),
      14,
      Paint()..color = AppColors.amberSoft,
    );
    c.drawCircle(
      const Offset(24, 90),
      14,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.6
        ..color = AppColors.amber,
    );
    txt(c, '~', const Offset(24, 89), size: 16, bold: true);
    txt(
      c,
      widget.motor ? '415 V' : '230 V',
      const Offset(62, 90),
      size: 9,
      bold: true,
      color: AppColors.grey,
    );

    // Breaker body.
    box(
      c,
      const Rect.fromLTWH(108, 26, 104, 136),
      fill: Colors.white,
      stroke: AppColors.ink,
      radius: 8,
    );
    txt(
      c,
      widget.motor ? 'MPCB' : 'MCB',
      const Offset(124, 150),
      size: 9,
      bold: true,
      color: AppColors.grey,
    );

    // Path in → fixed contact.
    final live = [
      const Offset(24, 104),
      const Offset(24, 132),
      const Offset(108, 132),
    ];
    poly(c, live, cBrown);
    poly(c, const [
      Offset(108, 132),
      Offset(130, 132),
      Offset(130, 70),
    ], cBrown);
    box(c, const Rect.fromLTWH(125, 66, 10, 6), fill: AppColors.ink, radius: 1);

    // Moving contact arm, pivot at (176,70).
    const pivot = Offset(176, 70);
    final tip = Offset.lerp(
      const Offset(135, 70),
      const Offset(140, 52),
      open,
    )!;
    line(c, pivot, tip, AppColors.ink, width: 4);
    c.drawCircle(pivot, 3, Paint()..color = AppColors.ink);

    // Handle in a window.
    box(
      c,
      const Rect.fromLTWH(150, 30, 22, 24),
      fill: AppColors.inkSoft,
      radius: 4,
    );
    final knobY = 36 + open * 12;
    box(
      c,
      Rect.fromLTWH(152, knobY, 18, 7),
      fill: on ? AppColors.green : AppColors.red,
      radius: 2,
    );
    txt(
      c,
      on ? 'ON' : 'OFF',
      const Offset(194, 40),
      size: 9,
      bold: true,
      color: on ? AppColors.green : AppColors.red,
    );
    line(
      c,
      Offset(161, knobY + 7),
      Offset.lerp(pivot, tip, .5)!,
      AppColors.muted,
      width: 1.4,
    );

    // Bimetal strip x=188, y 78..118, bends right with heat.
    poly(c, const [Offset(176, 70), Offset(188, 70), Offset(188, 78)], cBrown);
    final bend = heat * 14;
    final strip = Path()
      ..moveTo(188, 78)
      ..quadraticBezierTo(188 + bend * 1.6, 98, 188 + bend, 118);
    final hot = Color.lerp(AppColors.grey, cHot, heat)!;
    c.drawPath(
      strip,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 6
        ..strokeCap = StrokeCap.round
        ..color = hot,
    );
    txt(c, 'bimetal', const Offset(162, 100), size: 7.5, color: AppColors.grey);

    // Coil around the wire, x=188 y 130..150.
    poly(c, [
      Offset(188 + bend, 118),
      const Offset(188, 130),
      const Offset(188, 152),
      const Offset(212, 152),
    ], cBrown);
    if (magnet > 0 || mode == 2 && on) {
      c.drawCircle(
        const Offset(188, 141),
        16,
        Paint()
          ..color = AppColors.amber.withValues(
            alpha: .35 * math.max(magnet, .4),
          ),
      );
    }
    final coil = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.8
      ..color = AppColors.amberDark;
    for (var i = 0; i < 5; i++) {
      c.drawOval(
        Rect.fromCenter(
          center: Offset(188, 132 + i * 4.5),
          width: 14,
          height: 5,
        ),
        coil,
      );
    }
    txt(c, 'coil', const Offset(164, 141), size: 7.5, color: AppColors.grey);

    // Out to the load.
    poly(c, const [
      Offset(212, 152),
      Offset(275, 152),
      Offset(275, 108),
    ], cBrown);
    if (widget.motor) {
      motor(c, const Offset(275, 90), 18, angle);
    } else {
      lamp(c, const Offset(275, 90), 14, AppColors.amber, on && mode != 2);
    }

    if (on) {
      final speed = mode == 1 ? 60.0 : 30.0;
      final col = mode == 1 ? cHot : AppColors.amber;
      final path = [
        ...live,
        const Offset(130, 132),
        const Offset(130, 70),
        pivot,
        const Offset(188, 70),
        const Offset(188, 152),
        const Offset(275, 152),
        const Offset(275, 108),
      ];
      flow(c, path, time, color: col, speed: speed);
      flow(
        c,
        const [
          Offset(275, 72),
          Offset(275, 18),
          Offset(24, 18),
          Offset(24, 76),
        ],
        time,
        color: col,
        speed: speed,
      );
    }
    if (bang > 0) {
      final p = Paint()
        ..strokeWidth = 3
        ..strokeCap = StrokeCap.round
        ..color = AppColors.red.withValues(alpha: bang);
      for (var i = 0; i < 8; i++) {
        final a = i * math.pi / 4;
        c.drawLine(
          const Offset(275, 90) + Offset(math.cos(a), math.sin(a)) * 22,
          const Offset(275, 90) +
              Offset(math.cos(a), math.sin(a)) * (30 + 8 * (1 - bang)),
          p,
        );
      }
      txt(
        c,
        'SHORT!',
        const Offset(275, 128),
        size: 10,
        bold: true,
        color: AppColors.red.withValues(alpha: bang),
      );
    }
  }
}

// ===========================================================================
// Thermal overload relay
// ===========================================================================

class OverloadAnim extends StatefulWidget {
  const OverloadAnim({super.key});
  @override
  State<OverloadAnim> createState() => _OverloadAnimState();
}

class _OverloadAnimState extends AnimState<OverloadAnim> {
  double load = 80, heat = 0, angle = 0, contacts = 1;
  bool tripped = false;

  @override
  void tick(double dt) {
    final over = (load - 105) / 100;
    if (!tripped) {
      heat = over > 0
          ? math.min(1, heat + dt * over * 1.2)
          : math.max(0, heat - dt * .15);
      if (heat >= 1) tripped = true;
      angle += dt * 9 * (1.4 - load / 250);
    } else {
      heat = math.max(0, heat - dt * .1);
    }
    contacts = approach(contacts, tripped ? 0 : 1, 6, dt);
  }

  @override
  Widget build(BuildContext context) {
    final caption = tripped
        ? 'Tripped! The bimetal strips bent so far that contact 95–96 opened. The contactor coil lost power and the motor stopped. Press the blue Reset button when it cools.'
        : load > 105
        ? 'The motor is working too hard (${load.round()} % load). More current → the strips get warm (${(heat * 100).round()} %).'
        : 'Normal load. The strips stay cool and contact 95–96 stays closed, so the contactor stays on.';
    return AnimFrame(
      label: 'Overload relay animation',
      painter: _paint,
      caption: caption,
      controls: [
        sliderRow(
          'Load',
          load,
          50,
          150,
          (v) => setState(() => load = v),
          '${load.round()} %',
        ),
        if (tripped)
          actionButton(
            'Reset',
            Icons.refresh,
            () => setState(() {
              tripped = false;
              heat = math.min(heat, .5);
              load = 80;
            }),
          ),
      ],
    );
  }

  void _paint(Canvas c) {
    const ys = [56.0, 76.0, 96.0];
    const cols = [cBrown, AppColors.ink, AppColors.placeholder];
    // Contactor and overload bodies.
    box(
      c,
      const Rect.fromLTWH(60, 40, 56, 72),
      fill: Colors.white,
      stroke: AppColors.ink,
    );
    txt(c, 'K1', const Offset(88, 32), size: 9, bold: true);
    box(
      c,
      const Rect.fromLTWH(140, 40, 76, 72),
      fill: Colors.white,
      stroke: AppColors.ink,
    );
    txt(c, 'Overload F2', const Offset(178, 32), size: 9, bold: true);
    final hot = Color.lerp(AppColors.grey, cHot, heat)!;
    for (var i = 0; i < 3; i++) {
      final y = ys[i];
      poly(c, [Offset(8, y), Offset(70, y)], cols[i]);
      // Contactor contact gap.
      line(
        c,
        Offset(70, y),
        Offset(84, y - (1 - contacts) * 9),
        AppColors.ink,
        width: 2.5,
      );
      poly(c, [Offset(86, y), Offset(150, y)], cols[i]);
      // Bimetal heater: little zigzag that bends.
      final b = heat * 6;
      poly(
        c,
        [
          Offset(150, y),
          Offset(160, y - 4 + b),
          Offset(170, y + 4 + b),
          Offset(180, y - 4 + b),
          Offset(190, y + 4 + b),
          Offset(200, y),
        ],
        hot,
        width: 3,
      );
      // Each phase runs straight to its own motor terminal (U, V, W).
      poly(c, [Offset(200, y), Offset(258, y)], cols[i]);
      if (!tripped)
        flow(
          c,
          [Offset(8, y), Offset(258, y)],
          time,
          speed: 20 + load / 3,
          color: load > 105 ? cHot : AppColors.amber,
        );
      c.drawCircle(Offset(258, y), 2.6, Paint()..color = AppColors.ink);
      txt(
        c,
        const ['U', 'V', 'W'][i],
        Offset(250, y - 7),
        size: 7,
        fixed: true,
        color: AppColors.grey,
      );
    }
    box(
      c,
      const Rect.fromLTWH(258, 46, 8, 60),
      fill: AppColors.inkSoft,
      stroke: AppColors.ink,
      radius: 2,
    );
    motor(c, const Offset(290, 76), 22, angle);

    // Contact 95–96 and the coil circuit.
    box(
      c,
      const Rect.fromLTWH(150, 128, 56, 30),
      fill: AppColors.inkSoft,
      radius: 4,
    );
    txt(
      c,
      '95',
      const Offset(158, 165),
      size: 8,
      fixed: true,
      color: AppColors.grey,
    );
    txt(
      c,
      '96',
      const Offset(198, 165),
      size: 8,
      fixed: true,
      color: AppColors.grey,
    );
    line(
      c,
      const Offset(160, 150),
      Offset.lerp(const Offset(194, 136), const Offset(196, 150), contacts)!,
      AppColors.ink,
      width: 2.5,
    );
    c.drawCircle(const Offset(160, 150), 2.5, Paint()..color = AppColors.ink);
    c.drawCircle(const Offset(196, 150), 2.5, Paint()..color = AppColors.ink);
    final dash = Paint()
      ..strokeWidth = 1.2
      ..color = AppColors.grey;
    for (var y = 112.0; y < 130; y += 6) {
      c.drawLine(Offset(178, y), Offset(178, y + 3), dash);
    }
    // Coil K1.
    poly(
      c,
      const [
        Offset(150, 150),
        Offset(120, 150),
        Offset(120, 140),
        Offset(100, 140),
      ],
      AppColors.blueText,
      width: 2,
    );
    box(
      c,
      const Rect.fromLTWH(64, 128, 36, 24),
      fill: tripped ? AppColors.inkSoft : AppColors.amberSoft,
      stroke: AppColors.ink,
      radius: 3,
    );
    txt(c, 'coil', const Offset(82, 140), size: 8.5, bold: true);
    poly(
      c,
      const [
        Offset(206, 150),
        Offset(230, 150),
        Offset(230, 172),
        Offset(20, 172),
        Offset(20, 140),
        Offset(64, 140),
      ],
      AppColors.blueText,
      width: 2,
    );
    txt(c, '24 V', const Offset(36, 162), size: 8, color: AppColors.grey);
    if (!tripped) {
      flow(
        c,
        const [Offset(20, 140), Offset(64, 140)],
        time,
        speed: 18,
        color: AppColors.blue,
        r: 1.6,
      );
    }
  }
}

// ===========================================================================
// RCCB
// ===========================================================================

class RccbAnim extends StatefulWidget {
  const RccbAnim({super.key});
  @override
  State<RccbAnim> createState() => _RccbAnimState();
}

class _RccbAnimState extends AnimState<RccbAnim> {
  bool touching = false, tripped = false, testing = false;
  double leakTime = 0, open = 0, ring = 0;

  @override
  void tick(double dt) {
    final leaking = (touching || testing) && !tripped;
    leakTime = leaking ? leakTime + dt : 0;
    if (leakTime > .45) {
      tripped = true;
      testing = false;
    }
    ring = approach(ring, leaking ? 1 : 0, 4, dt);
    open = approach(open, tripped ? 1 : 0, 6, dt);
  }

  @override
  Widget build(BuildContext context) {
    final caption = tripped
        ? touching
              ? 'Tripped in a fraction of a second! The person is safe. Let go of the wire, then press Reset.'
              : 'Tripped. 30 mA was missing, so the RCCB switched off. Press Reset.'
        : touching
        ? 'Danger! Some current goes through the person into the ground. Out ≠ back, the ring feels the difference…'
        : 'All current that goes out on the brown wire comes back on the blue wire. Out = back, the ring feels nothing.';
    return AnimFrame(
      label: 'RCCB animation',
      painter: _paint,
      caption: caption,
      controls: [
        choice(
          'Touch the live wire',
          touching,
          () => setState(() => touching = !touching),
        ),
        actionButton(
          'Test button',
          Icons.touch_app_outlined,
          () => setState(() => testing = true),
        ),
        if (tripped)
          actionButton(
            'Reset',
            Icons.refresh,
            () => setState(() {
              if (!touching) tripped = false;
            }),
          ),
      ],
    );
  }

  void _paint(Canvas c) {
    final on = !tripped;
    final leaking = (touching || testing) && on;
    // Supply.
    c.drawCircle(
      const Offset(22, 90),
      14,
      Paint()..color = AppColors.amberSoft,
    );
    txt(c, '~', const Offset(22, 89), size: 16, bold: true);
    poly(c, const [Offset(22, 76), Offset(22, 50), Offset(120, 50)], cBrown);
    poly(c, const [
      Offset(22, 104),
      Offset(22, 130),
      Offset(120, 130),
    ], cBlueWire);
    // Toroid ring around both wires.
    c.drawOval(
      Rect.fromCenter(center: const Offset(110, 90), width: 30, height: 112),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 7
        ..color = Color.lerp(AppColors.muted, AppColors.amber, ring)!,
    );
    txt(c, 'ring', const Offset(110, 165), size: 8, color: AppColors.grey);
    // Breaker contacts at x 140..156.
    for (final y in const [50.0, 130.0]) {
      line(c, Offset(120, y), Offset(140, y), y == 50 ? cBrown : cBlueWire);
      line(
        c,
        Offset(140, y),
        Offset(156, y - open * 12),
        AppColors.ink,
        width: 3,
      );
      line(c, Offset(158, y), Offset(178, y), y == 50 ? cBrown : cBlueWire);
    }
    txt(
      c,
      on ? 'ON' : 'TRIPPED',
      const Offset(150, 90),
      size: 9,
      bold: true,
      color: on ? AppColors.green : AppColors.red,
    );
    poly(c, const [Offset(178, 50), Offset(285, 50), Offset(285, 76)], cBrown);
    poly(c, const [
      Offset(178, 130),
      Offset(285, 130),
      Offset(285, 104),
    ], cBlueWire);
    lamp(c, const Offset(285, 90), 13, AppColors.amber, on);

    // Person.
    final reach = touching ? 1.0 : 0.0;
    person(c, const Offset(232, 166), leaking ? AppColors.red : AppColors.grey);
    if (reach > 0)
      line(
        c,
        const Offset(232, 116),
        const Offset(232, 52),
        leaking ? AppColors.red : AppColors.grey,
        width: 3,
      );
    earth(c, const Offset(232, 170));

    // Readings.
    const out = 0.43;
    final back = leaking ? 0.40 : out;
    txt(
      c,
      'Out ${out.toStringAsFixed(2)} A',
      const Offset(66, 40),
      size: 9,
      fixed: true,
      color: cBrown,
    );
    txt(
      c,
      'Back ${back.toStringAsFixed(2)} A',
      const Offset(66, 142),
      size: 9,
      fixed: true,
      color: leaking ? AppColors.red : cBlueWire,
    );
    if (leaking)
      txt(
        c,
        'difference 30 mA',
        const Offset(170, 104),
        size: 9,
        bold: true,
        color: AppColors.red,
      );

    if (on) {
      flow(c, const [
        Offset(22, 76),
        Offset(22, 50),
        Offset(285, 50),
        Offset(285, 76),
      ], time);
      flow(c, const [
        Offset(285, 104),
        Offset(285, 130),
        Offset(22, 130),
        Offset(22, 104),
      ], time);
      if (touching)
        flow(
          c,
          const [Offset(232, 52), Offset(232, 166)],
          time,
          color: AppColors.red,
          speed: 25,
        );
    }
  }
}

// ===========================================================================
// Fuse
// ===========================================================================

class FuseAnim extends StatefulWidget {
  const FuseAnim({super.key});
  @override
  State<FuseAnim> createState() => _FuseAnimState();
}

class _FuseAnimState extends AnimState<FuseAnim> {
  int mode = 0;
  double temp = .1;
  bool blown = false;

  @override
  void tick(double dt) {
    if (blown) return;
    temp = switch (mode) {
      1 => math.min(1, temp + dt * .22),
      2 => math.min(1, temp + dt * 4),
      _ => math.max(.1, temp - dt * .3),
    };
    if (temp >= 1) blown = true;
  }

  @override
  Widget build(BuildContext context) {
    final caption = blown
        ? 'The thin wire melted and broke the circuit. The lamp is off, the cable is safe. Fix the cause, then put in a NEW fuse of the same rating.'
        : switch (mode) {
            1 =>
              'Too much current: the thin wire inside gets hotter and hotter…',
            2 => 'Short circuit: the wire melts almost instantly!',
            _ => 'Normal current. The thin wire inside the fuse stays cool.',
          };
    return AnimFrame(
      label: 'Fuse animation',
      painter: _paint,
      caption: caption,
      controls: [
        choice('Normal', mode == 0, () => setState(() => mode = 0)),
        choice('Overload', mode == 1, () => setState(() => mode = 1)),
        choice('Short circuit', mode == 2, () => setState(() => mode = 2)),
        if (blown)
          actionButton(
            'Replace fuse',
            Icons.autorenew,
            () => setState(() {
              blown = false;
              temp = .1;
              mode = 0;
            }),
          ),
      ],
    );
  }

  void _paint(Canvas c) {
    c.drawCircle(
      const Offset(24, 90),
      14,
      Paint()..color = AppColors.amberSoft,
    );
    txt(c, '~', const Offset(24, 89), size: 16, bold: true);
    poly(c, const [
      Offset(24, 76),
      Offset(24, 40),
      Offset(96, 40),
      Offset(96, 90),
      Offset(110, 90),
    ], cBrown);
    poly(c, const [Offset(210, 90), Offset(270, 90), Offset(270, 76)], cBrown);
    poly(c, const [
      Offset(270, 104),
      Offset(270, 150),
      Offset(24, 150),
      Offset(24, 104),
    ], cBlueWire);
    lamp(c, const Offset(270, 90), 13, AppColors.amber, !blown);
    // Glass body and end caps.
    box(
      c,
      const Rect.fromLTWH(118, 74, 84, 32),
      fill: const Color(0x22B0C4DE),
      stroke: AppColors.grey,
      radius: 6,
    );
    box(
      c,
      const Rect.fromLTWH(106, 72, 16, 36),
      fill: AppColors.muted,
      stroke: AppColors.grey,
      radius: 3,
    );
    box(
      c,
      const Rect.fromLTWH(198, 72, 16, 36),
      fill: AppColors.muted,
      stroke: AppColors.grey,
      radius: 3,
    );
    final col = Color.lerp(
      AppColors.grey,
      temp > .8 ? const Color(0xFFFFD54F) : cHot,
      temp,
    )!;
    if (temp > .5 && !blown) {
      c.drawOval(
        Rect.fromCenter(center: const Offset(160, 90), width: 80, height: 24),
        Paint()..color = cHot.withValues(alpha: (temp - .5) * .5),
      );
    }
    if (blown) {
      line(
        c,
        const Offset(122, 90),
        const Offset(152, 90),
        AppColors.grey,
        width: 2,
      );
      line(
        c,
        const Offset(168, 90),
        const Offset(198, 90),
        AppColors.grey,
        width: 2,
      );
      c.drawCircle(const Offset(152, 92), 2.5, Paint()..color = AppColors.grey);
      c.drawCircle(const Offset(168, 92), 2.5, Paint()..color = AppColors.grey);
      txt(
        c,
        'melted',
        const Offset(160, 120),
        size: 9,
        bold: true,
        color: AppColors.red,
      );
    } else {
      line(
        c,
        const Offset(122, 90),
        const Offset(198, 90),
        col,
        width: 2 + temp,
      );
      flow(
        c,
        const [
          Offset(24, 76),
          Offset(24, 40),
          Offset(96, 40),
          Offset(96, 90),
          Offset(270, 90),
          Offset(270, 76),
        ],
        time,
        speed: 25 + mode * 25.0,
        color: mode > 0 ? cHot : AppColors.amber,
      );
      flow(
        c,
        const [
          Offset(270, 104),
          Offset(270, 150),
          Offset(24, 150),
          Offset(24, 104),
        ],
        time,
        speed: 25 + mode * 25.0,
      );
      txt(
        c,
        '${(25 + temp * 300).round()} °C',
        const Offset(160, 62),
        size: 9,
        fixed: true,
        color: col,
      );
    }
    txt(
      c,
      'F1',
      const Offset(160, 126),
      size: 9,
      bold: true,
      color: AppColors.grey,
    );
  }
}

// ===========================================================================
// Contactor / relay coil
// ===========================================================================

class CoilAnim extends StatefulWidget {
  const CoilAnim({super.key, this.relay = false});
  final bool relay;
  @override
  State<CoilAnim> createState() => _CoilAnimState();
}

class _CoilAnimState extends AnimState<CoilAnim> {
  bool on = false;
  double pos = 0, angle = 0, speed = 0;

  @override
  void tick(double dt) {
    pos = approach(pos, on ? 1 : 0, 7, dt);
    speed = approach(speed, pos == 1 ? 9 : 0, 6, dt);
    angle += dt * speed;
  }

  @override
  Widget build(BuildContext context) {
    final big = widget.relay ? 'lamp (230 V)' : 'motor (415 V)';
    final small = widget.relay ? 'The PLC output' : 'The START button';
    final caption = !on
        ? pos > 0
              ? 'Coil off: the spring pushes the iron plate back up and the contacts open.'
              : 'Coil off: the spring holds the contacts open. The $big is off.'
        : pos < 1
        ? 'Coil on: it becomes a magnet and pulls the iron plate down…'
        : 'Contacts closed! $small sends a small 24 V signal, and the contacts switch the big $big.';
    return AnimFrame(
      label: widget.relay ? 'Relay animation' : 'Contactor animation',
      painter: _paint,
      caption: caption,
      controls: [
        choice(
          widget.relay ? 'PLC output ON' : 'Coil ON',
          on,
          () => setState(() => on = true),
        ),
        choice(
          widget.relay ? 'PLC output OFF' : 'Coil OFF',
          !on,
          () => setState(() => on = false),
        ),
      ],
    );
  }

  void _paint(Canvas c) {
    // Control circuit (left).
    box(
      c,
      const Rect.fromLTWH(10, 118, 50, 36),
      fill: widget.relay ? AppColors.ink : AppColors.amberSoft,
      stroke: AppColors.ink,
      radius: 4,
    );
    txt(
      c,
      widget.relay ? 'PLC Q0.0' : '24 V',
      const Offset(35, 136),
      size: 9,
      bold: true,
      color: widget.relay ? AppColors.amber : AppColors.ink,
    );
    poly(
      c,
      const [Offset(60, 130), Offset(116, 130)],
      on ? AppColors.blueText : AppColors.muted,
      width: 2,
    );
    poly(
      c,
      const [
        Offset(60, 146),
        Offset(80, 146),
        Offset(80, 166),
        Offset(200, 166),
        Offset(200, 150),
        Offset(196, 150),
      ],
      AppColors.blue,
      width: 2,
    );
    if (on)
      flow(
        c,
        const [Offset(60, 130), Offset(116, 130)],
        time,
        color: AppColors.blue,
        speed: 20,
        r: 1.6,
      );
    txt(
      c,
      'A1',
      const Offset(108, 122),
      size: 8,
      fixed: true,
      color: AppColors.grey,
    );
    txt(
      c,
      'A2',
      const Offset(208, 158),
      size: 8,
      fixed: true,
      color: AppColors.grey,
    );

    // Iron core (E shape) and coil.
    box(
      c,
      const Rect.fromLTWH(118, 108, 78, 50),
      fill: AppColors.muted,
      stroke: AppColors.grey,
      radius: 3,
    );
    box(
      c,
      const Rect.fromLTWH(130, 112, 54, 30),
      fill: on ? AppColors.amber : const Color(0xFFE7B85C),
      stroke: AppColors.amberDark,
      radius: 3,
    );
    for (var i = 0; i < 6; i++) {
      line(
        c,
        Offset(134 + i * 9.0, 113),
        Offset(134 + i * 9.0, 141),
        AppColors.amberDark,
        width: 1,
      );
    }
    txt(c, 'coil', const Offset(157, 150), size: 8, color: AppColors.ink);
    if (on) {
      final field = Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.4
        ..color = AppColors.amber.withValues(
          alpha: .4 + .3 * math.sin(time * 6),
        );
      for (var i = 0; i < 3; i++) {
        c.drawOval(
          Rect.fromCenter(
            center: const Offset(157, 116),
            width: 96.0 + i * 16,
            height: 30.0 + i * 10,
          ),
          field,
        );
      }
    }

    // Armature (moves down 14 when pulled), springs, contact bridge.
    final dy = pos * 14;
    box(
      c,
      Rect.fromLTWH(118, 86 + dy, 78, 10),
      fill: AppColors.grey,
      radius: 2,
    );
    spring(c, Offset(112, 108), Offset(112, 91 + dy), coils: 4, amp: 4);
    spring(c, Offset(202, 108), Offset(202, 91 + dy), coils: 4, amp: 4);
    line(
      c,
      Offset(157, 86 + dy),
      Offset(157, 50 + dy),
      AppColors.ink,
      width: 3,
    );
    box(c, Rect.fromLTWH(128, 44 + dy, 58, 7), fill: AppColors.ink, radius: 2);
    // Fixed contacts at y 58.
    box(
      c,
      const Rect.fromLTWH(118, 58, 18, 6),
      fill: AppColors.amberDark,
      radius: 1,
    );
    box(
      c,
      const Rect.fromLTWH(178, 58, 18, 6),
      fill: AppColors.amberDark,
      radius: 1,
    );
    txt(
      c,
      widget.relay ? '11' : '1',
      const Offset(110, 72),
      size: 8,
      fixed: true,
      color: AppColors.grey,
    );
    txt(
      c,
      widget.relay ? '14' : '2',
      const Offset(206, 72),
      size: 8,
      fixed: true,
      color: AppColors.grey,
    );

    // Power circuit.
    poly(c, const [Offset(14, 61), Offset(118, 61)], cBrown);
    txt(
      c,
      widget.relay ? 'L 230 V' : 'L1 415 V',
      const Offset(40, 50),
      size: 8.5,
      color: AppColors.grey,
    );
    poly(c, const [Offset(196, 61), Offset(272, 61), Offset(272, 72)], cBrown);
    if (widget.relay) {
      lamp(c, const Offset(272, 88), 14, AppColors.amber, pos == 1);
    } else {
      motor(c, const Offset(272, 92), 20, angle);
    }
    if (pos == 1)
      flow(c, const [
        Offset(14, 61),
        Offset(118, 61),
        Offset(132, 54),
        Offset(182, 54),
        Offset(196, 61),
        Offset(272, 61),
        Offset(272, 72),
      ], time);
  }
}

// ===========================================================================
// On-delay timer
// ===========================================================================

class TimerAnim extends StatefulWidget {
  const TimerAnim({super.key});
  @override
  State<TimerAnim> createState() => _TimerAnimState();
}

class _TimerAnimState extends AnimState<TimerAnim> {
  bool s1 = false;
  double elapsed = 0, set = 5;

  @override
  void tick(double dt) => elapsed = s1 ? math.min(set, elapsed + dt) : 0;

  bool get done => s1 && elapsed >= set;

  @override
  Widget build(BuildContext context) {
    final caption = !s1
        ? 'Switch S1 on. The timer will count to ${set.round()} seconds before it closes its contact.'
        : done
        ? 'Time is up: contact 15–18 closed and the lamp is on. Switch S1 off and the timer resets at once.'
        : 'Counting… ${elapsed.toStringAsFixed(1)} s of ${set.round()} s. The lamp waits.';
    return AnimFrame(
      label: 'Timer animation',
      painter: _paint,
      caption: caption,
      controls: [
        choice(
          s1 ? 'S1 is ON' : 'Switch S1 ON',
          s1,
          () => setState(() => s1 = !s1),
        ),
        sliderRow(
          'Time',
          set,
          1,
          10,
          (v) => setState(() => set = v.roundToDouble()),
          '${set.round()} s',
        ),
      ],
    );
  }

  void _paint(Canvas c) {
    // S1 switch.
    poly(
      c,
      const [Offset(14, 40), Offset(40, 40)],
      AppColors.blueText,
      width: 2,
    );
    line(
      c,
      const Offset(40, 40),
      Offset(70, s1 ? 40 : 28),
      AppColors.ink,
      width: 3,
    );
    poly(
      c,
      const [Offset(72, 40), Offset(112, 40), Offset(112, 50)],
      AppColors.blueText,
      width: 2,
    );
    txt(
      c,
      'S1',
      const Offset(56, 54),
      size: 9,
      bold: true,
      color: AppColors.grey,
    );
    txt(c, '+24 V', const Offset(22, 28), size: 8, color: AppColors.grey);
    if (s1)
      flow(
        c,
        const [Offset(14, 40), Offset(112, 40), Offset(112, 50)],
        time,
        color: AppColors.blue,
        speed: 20,
        r: 1.6,
      );

    // Timer body and dial.
    box(
      c,
      const Rect.fromLTWH(92, 50, 120, 116),
      fill: Colors.white,
      stroke: AppColors.ink,
      radius: 8,
    );
    txt(
      c,
      'KT1',
      const Offset(112, 60),
      size: 9,
      bold: true,
      color: AppColors.grey,
    );
    const cen = Offset(152, 108);
    c.drawCircle(cen, 36, Paint()..color = AppColors.inkSoft);
    c.drawArc(
      Rect.fromCircle(center: cen, radius: 36),
      -math.pi / 2,
      2 * math.pi * elapsed / set,
      true,
      Paint()..color = done ? AppColors.green : AppColors.amber,
    );
    c.drawCircle(cen, 24, Paint()..color = Colors.white);
    txt(
      c,
      '${elapsed.toStringAsFixed(1)} s',
      cen,
      size: 12,
      bold: true,
      fixed: true,
    );
    for (var i = 0; i < 12; i++) {
      final a = i * math.pi / 6;
      line(
        c,
        cen + Offset(math.cos(a), math.sin(a)) * 38,
        cen + Offset(math.cos(a), math.sin(a)) * 42,
        AppColors.muted,
        width: 1.5,
      );
    }

    // Contact 15–18 and lamp.
    poly(
      c,
      const [Offset(14, 172), Offset(232, 172), Offset(232, 120)],
      AppColors.blueText,
      width: 2,
    );
    line(
      c,
      const Offset(232, 120),
      Offset(done ? 232 : 244, 96),
      AppColors.ink,
      width: 3,
    );
    txt(
      c,
      '15',
      const Offset(244, 126),
      size: 8,
      fixed: true,
      color: AppColors.grey,
    );
    txt(
      c,
      '18',
      const Offset(244, 88),
      size: 8,
      fixed: true,
      color: AppColors.grey,
    );
    poly(
      c,
      const [
        Offset(232, 96),
        Offset(232, 80),
        Offset(278, 80),
        Offset(278, 92),
      ],
      AppColors.blueText,
      width: 2,
    );
    lamp(c, const Offset(278, 108), 15, AppColors.amber, done);
    if (done)
      flow(
        c,
        const [
          Offset(14, 172),
          Offset(232, 172),
          Offset(232, 80),
          Offset(278, 80),
          Offset(278, 92),
        ],
        time,
        color: AppColors.blue,
        speed: 20,
        r: 1.6,
      );
  }
}

// ===========================================================================
// Push buttons NO / NC
// ===========================================================================

class PushButtonAnim extends StatefulWidget {
  const PushButtonAnim({super.key});
  @override
  State<PushButtonAnim> createState() => _PushButtonAnimState();
}

class _PushButtonAnimState extends AnimState<PushButtonAnim> {
  bool start = false, stop = false;
  double ps = 0, pt = 0;

  @override
  void tick(double dt) {
    ps = approach(ps, start ? 1 : 0, 10, dt);
    pt = approach(pt, stop ? 1 : 0, 10, dt);
  }

  @override
  Widget build(BuildContext context) {
    final a = start
        ? 'START (NO) is pressed: its contact closes and its lamp lights.'
        : 'START (NO) is open until you press it.';
    final b = stop
        ? 'STOP (NC) is pressed: its contact opens and its lamp goes out.'
        : 'STOP (NC) is closed until you press it.';
    return AnimFrame(
      label: 'Push button animation',
      painter: _paint,
      caption: '$a $b',
      controls: [
        HoldButton(
          label: 'START',
          color: AppColors.green,
          onChanged: (v) => setState(() => start = v),
        ),
        HoldButton(
          label: 'STOP',
          color: AppColors.red,
          onChanged: (v) => setState(() => stop = v),
        ),
      ],
    );
  }

  void _button(
    Canvas c,
    double x,
    Color color,
    String name,
    String type,
    double press,
    bool nc,
  ) {
    final dy = press * 12;
    // Housing.
    box(c, Rect.fromLTWH(x - 34, 36, 68, 8), fill: AppColors.grey, radius: 2);
    box(c, Rect.fromLTWH(x - 22, 18 + dy, 44, 18), fill: color, radius: 6);
    line(
      c,
      Offset(x, 36 + dy),
      Offset(x, (nc ? 110 : 90) + dy),
      AppColors.ink,
      width: 4,
    );
    spring(c, Offset(x + 16, 44), Offset(x + 16, 92), coils: 5, amp: 4);
    // Contacts.
    const padY = 104.0;
    // NO: the bridge hangs above the pads and is pushed onto them.
    // NC: the bridge rests under the pads and is pushed away from them.
    final bridgeY = nc ? padY + 6 + dy : 90 + dy;
    box(
      c,
      Rect.fromLTWH(x - 26, bridgeY, 52, 6),
      fill: AppColors.ink,
      radius: 2,
    );
    final closed = nc ? press < .4 : press > .6;
    box(
      c,
      Rect.fromLTWH(x - 32, padY, 12, 6),
      fill: AppColors.amberDark,
      radius: 1,
    );
    box(
      c,
      Rect.fromLTWH(x + 20, padY, 12, 6),
      fill: AppColors.amberDark,
      radius: 1,
    );
    txt(c, name, Offset(x, 10), size: 10, bold: true, color: color);
    txt(c, type, Offset(x, 150), size: 9, bold: true, color: AppColors.grey);
    txt(
      c,
      nc ? '11' : '13',
      Offset(x - 26, 122),
      size: 8,
      fixed: true,
      color: AppColors.grey,
    );
    txt(
      c,
      nc ? '12' : '14',
      Offset(x + 26, 122),
      size: 8,
      fixed: true,
      color: AppColors.grey,
    );
    // Lamp fed through the contact.
    lamp(c, Offset(x + 70, 107), 11, nc ? AppColors.red : cLampGreen, closed);
    poly(
      c,
      [Offset(x + 32, padY + 3), Offset(x + 59, 107)],
      closed ? cBrown : AppColors.muted,
      width: 2,
    );
    txt(
      c,
      closed ? 'closed' : 'open',
      Offset(x + 70, 134),
      size: 9,
      bold: true,
      color: closed ? AppColors.green : AppColors.grey,
    );
  }

  void _paint(Canvas c) {
    // The NO bridge is drawn above the pads; the NC version draws its own bridge under them.
    _button(c, 60, AppColors.green, 'START', 'NO · normally open', ps, false);
    _button(c, 210, AppColors.red, 'STOP', 'NC · normally closed', pt, true);
  }
}

// ===========================================================================
// Emergency stop
// ===========================================================================

class EStopAnim extends StatefulWidget {
  const EStopAnim({super.key});
  @override
  State<EStopAnim> createState() => _EStopAnimState();
}

class _EStopAnimState extends AnimState<EStopAnim> {
  bool latched = false, running = true;
  double pos = 0, twist = -1, angle = 0, speed = 9;

  @override
  void tick(double dt) {
    pos = approach(pos, latched ? 1 : 0, 10, dt);
    if (twist >= 0) {
      twist += dt * 1.4;
      if (twist >= 1) {
        twist = -1;
        latched = false;
      }
    }
    speed = approach(speed, running ? 9 : 0, running ? 6 : 14, dt);
    angle += speed * dt;
  }

  @override
  Widget build(BuildContext context) {
    final caption = latched
        ? twist >= 0
              ? 'Twisting to release…'
              : 'STOPPED. The button stays down (latched), so nobody can restart by mistake. Twist it to release.'
        : running
        ? 'The machine is running. If anything goes wrong, hit the big red button!'
        : 'Released. The machine does NOT start by itself — someone must press START on purpose.';
    return AnimFrame(
      label: 'Emergency stop animation',
      painter: _paint,
      caption: caption,
      controls: [
        actionButton(
          'Hit E-STOP',
          Icons.front_hand_outlined,
          () => setState(() {
            latched = true;
            running = false;
            twist = -1;
          }),
        ),
        if (latched && twist < 0)
          actionButton(
            'Twist to release',
            Icons.rotate_right,
            () => setState(() => twist = 0),
          ),
        if (!latched && !running)
          actionButton(
            'Press START',
            Icons.play_arrow,
            () => setState(() => running = true),
          ),
      ],
    );
  }

  void _paint(Canvas c) {
    // Yellow plate and mushroom (side view).
    box(
      c,
      const Rect.fromLTWH(30, 70, 110, 14),
      fill: const Color(0xFFF2D400),
      stroke: AppColors.ink,
      radius: 3,
    );
    txt(c, 'EMERGENCY STOP', const Offset(85, 77), size: 7, bold: true);
    final dy = pos * 12;
    final head = Path()
      ..moveTo(45, 62 + dy)
      ..quadraticBezierTo(85, 6 + dy, 125, 62 + dy)
      ..close();
    c.drawPath(head, Paint()..color = AppColors.red);
    box(
      c,
      Rect.fromLTWH(72, 62 + dy, 26, 10),
      fill: AppColors.redText,
      radius: 2,
    );
    if (twist >= 0) {
      final p = Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.5
        ..color = AppColors.ink;
      c.drawArc(
        Rect.fromCenter(center: Offset(85, 40 + dy), width: 70, height: 26),
        math.pi * .1,
        math.pi * (.2 + twist * .7),
        false,
        p,
      );
    }
    // Stem and NC contacts.
    line(c, Offset(85, 84), Offset(85, 120 + dy), AppColors.ink, width: 4);
    box(
      c,
      const Rect.fromLTWH(46, 126, 14, 6),
      fill: AppColors.amberDark,
      radius: 1,
    );
    box(
      c,
      const Rect.fromLTWH(110, 126, 14, 6),
      fill: AppColors.amberDark,
      radius: 1,
    );
    box(c, Rect.fromLTWH(52, 132 + dy, 66, 6), fill: AppColors.ink, radius: 2);
    final closed = pos < .4;
    txt(
      c,
      closed ? 'NC contacts closed' : 'NC contacts OPEN',
      const Offset(85, 156),
      size: 9,
      bold: true,
      color: closed ? AppColors.green : AppColors.red,
    );
    // Machine.
    poly(
      c,
      const [
        Offset(124, 129),
        Offset(200, 129),
        Offset(200, 96),
        Offset(232, 96),
      ],
      closed ? cBrown : AppColors.muted,
      width: 2.5,
    );
    motor(c, const Offset(262, 96), 28, angle);
    txt(
      c,
      running ? 'RUNNING' : 'STOPPED',
      const Offset(262, 140),
      size: 10,
      bold: true,
      color: running ? AppColors.green : AppColors.red,
    );
    if (running)
      flow(c, const [
        Offset(124, 129),
        Offset(200, 129),
        Offset(200, 96),
        Offset(232, 96),
      ], time);
  }
}

// ===========================================================================
// Pilot lamps
// ===========================================================================

class LampAnim extends StatefulWidget {
  const LampAnim({super.key});
  @override
  State<LampAnim> createState() => _LampAnimState();
}

class _LampAnimState extends AnimState<LampAnim> {
  int sel = 0;
  static const _lamps = [
    ('Running', cLampGreen, 'Green = normal. "I\'m running fine."'),
    (
      'Fault',
      Color(0xFFE53935),
      'Red = danger or fault. "Help, something is wrong!" (often flashing)',
    ),
    (
      'Warning',
      Color(0xFFFFC107),
      'Yellow = abnormal. "Careful, something needs attention soon."',
    ),
    (
      'Action',
      Color(0xFF1E88E5),
      'Blue = action needed. "Please press Reset" or "check me".',
    ),
    (
      'Info',
      Color(0xFFF5F5F5),
      'White = general information, e.g. "power on".',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return AnimFrame(
      label: 'Pilot lamp colours',
      painter: _paint,
      caption: _lamps[sel].$3,
      controls: [
        for (final (i, l) in _lamps.indexed)
          choice(l.$1, sel == i, () => setState(() => sel = i)),
      ],
    );
  }

  void _paint(Canvas c) {
    box(
      c,
      const Rect.fromLTWH(14, 30, 292, 110),
      fill: AppColors.inkSoft,
      stroke: AppColors.muted,
      radius: 10,
    );
    for (final (i, l) in _lamps.indexed) {
      final center = Offset(46 + i * 57.0, 78);
      final blink = sel == 1 ? (time * 2.5 % 1) < .6 : true;
      c.drawCircle(center, 22, Paint()..color = AppColors.grey);
      lamp(c, center, 17, l.$2, sel == i && blink);
      txt(
        c,
        l.$1,
        center + const Offset(0, 40),
        size: 9,
        bold: sel == i,
        color: sel == i ? AppColors.ink : AppColors.grey,
      );
    }
    txt(
      c,
      'Control panel door',
      const Offset(160, 160),
      size: 9,
      color: AppColors.grey,
    );
  }
}

// ===========================================================================
// Selector switch Hand–Off–Auto
// ===========================================================================

class SelectorAnim extends StatefulWidget {
  const SelectorAnim({super.key});
  @override
  State<SelectorAnim> createState() => _SelectorAnimState();
}

class _SelectorAnimState extends AnimState<SelectorAnim> {
  int pos = 1; // 0 hand, 1 off, 2 auto
  double knob = 0, angle = 0, speed = 0;

  bool get plcOut => (time % 5) < 3;
  bool get running => pos == 0 || (pos == 2 && plcOut);

  @override
  void tick(double dt) {
    knob = approach(knob, (pos - 1) * math.pi / 4, 6, dt);
    speed = approach(speed, running ? 9 : 0, 8, dt);
    angle += dt * speed;
  }

  @override
  Widget build(BuildContext context) {
    final caption = switch (pos) {
      0 => 'HAND: contact 13–14 closes and the motor runs directly. A person is in control.',
      2 =>
        'AUTO: contact 23–24 tells the PLC it may run the motor. The PLC decides — now it is ${plcOut ? 'ON' : 'OFF'}.',
      _ => 'OFF: both contacts are open. The motor cannot run.',
    };
    return AnimFrame(
      label: 'Selector switch animation',
      painter: _paint,
      caption: caption,
      controls: [
        choice('HAND', pos == 0, () => setState(() => pos = 0)),
        choice('OFF', pos == 1, () => setState(() => pos = 1)),
        choice('AUTO', pos == 2, () => setState(() => pos = 2)),
      ],
    );
  }

  void _paint(Canvas c) {
    const cen = Offset(62, 96);
    c.drawCircle(cen, 40, Paint()..color = AppColors.inkSoft);
    for (final (i, l) in const ['HAND', 'OFF', 'AUTO'].indexed) {
      final a = -math.pi / 2 + (i - 1) * math.pi / 4;
      txt(
        c,
        l,
        cen + Offset(math.cos(a), math.sin(a)) * 54,
        size: 8.5,
        bold: pos == i,
        color: pos == i ? AppColors.ink : AppColors.grey,
      );
    }
    c.save();
    c.translate(cen.dx, cen.dy);
    c.rotate(knob);
    box(
      c,
      const Rect.fromLTWH(-9, -32, 18, 64),
      fill: AppColors.ink,
      radius: 8,
    );
    line(
      c,
      const Offset(0, -26),
      const Offset(0, -12),
      AppColors.amber,
      width: 3,
    );
    c.restore();

    // Contacts.
    void contact(double y, bool closed, String a, String b) {
      line(c, Offset(130, y), Offset(150, y), AppColors.blueText, width: 2);
      line(
        c,
        Offset(150, y),
        Offset(176, closed ? y : y - 12),
        AppColors.ink,
        width: 3,
      );
      line(c, Offset(178, y), Offset(196, y), AppColors.blueText, width: 2);
      txt(
        c,
        a,
        Offset(146, y + 10),
        size: 8,
        fixed: true,
        color: AppColors.grey,
      );
      txt(
        c,
        b,
        Offset(182, y + 10),
        size: 8,
        fixed: true,
        color: AppColors.grey,
      );
    }

    contact(56, pos == 0, '13', '14');
    contact(126, pos == 2, '23', '24');
    txt(
      c,
      'HAND',
      const Offset(163, 36),
      size: 8.5,
      bold: true,
      color: AppColors.grey,
    );
    txt(
      c,
      'AUTO',
      const Offset(163, 106),
      size: 8.5,
      bold: true,
      color: AppColors.grey,
    );
    // PLC.
    box(
      c,
      const Rect.fromLTWH(200, 112, 46, 30),
      fill: AppColors.ink,
      radius: 4,
    );
    txt(
      c,
      'PLC',
      const Offset(223, 121),
      size: 9,
      bold: true,
      color: Colors.white,
    );
    led(c, const Offset(223, 134), pos == 2 && plcOut);
    poly(
      c,
      const [Offset(196, 56), Offset(272, 56), Offset(272, 72)],
      pos == 0 ? cBrown : AppColors.muted,
      width: 2.5,
    );
    poly(
      c,
      const [
        Offset(246, 127),
        Offset(258, 127),
        Offset(258, 66),
        Offset(272, 66),
      ],
      pos == 2 && plcOut ? cBrown : AppColors.muted,
      width: 2,
    );
    motor(c, const Offset(280, 96), 22, angle);
    if (pos == 0)
      flow(c, const [Offset(130, 56), Offset(272, 56), Offset(272, 72)], time);
  }
}
