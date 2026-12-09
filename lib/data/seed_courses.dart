import 'modules.dart';

export 'seed_elec_basics.dart';

/// Basics and design courses for the Electrical and Mechanical areas.
/// The automation electrical course lives in seed_content.dart.

// ---------------------------------------------------------------------------
// Electrical · Basics
// ---------------------------------------------------------------------------

const elBasicsModules = <LearningModule>[
  LearningModule(id: 'eb-01', number: 1, title: 'Voltage, current and resistance', meta: 'The water-pipe picture, wire resistance · 10 min', tier: Tier.free, track: 'el-basics'),
  LearningModule(id: 'eb-02', number: 2, title: "Ohm's law and electrical power", meta: 'V = I × R, P = V × I, kWh, power factor · 12 min', tier: Tier.free, track: 'el-basics'),
  LearningModule(id: 'eb-03', number: 3, title: 'Series and parallel circuits', meta: 'Sharing voltage and current, dividers · 10 min', tier: Tier.free, track: 'el-basics'),
  LearningModule(id: 'eb-04', number: 4, title: 'DC and AC', meta: '50 Hz, RMS and peak, DC in the panel · 10 min', tier: Tier.free, track: 'el-basics'),
  LearningModule(id: 'eb-05', number: 5, title: 'Single-phase and three-phase', meta: '230/415 V, √3, star and delta, phase loss · 12 min', tier: Tier.free, track: 'el-basics'),
  LearningModule(id: 'eb-06', number: 6, title: 'Basic components', meta: 'Resistor, capacitor, inductor, diode, transistor · 11 min', tier: Tier.free, track: 'el-basics'),
  LearningModule(id: 'eb-07', number: 7, title: 'Earthing and electrical safety', meta: 'PE, fault loop, insulation, RCCB, IP, LOTO · 12 min', tier: Tier.free, track: 'el-basics'),
  LearningModule(id: 'eb-08', number: 8, title: 'Measuring with a multimeter', meta: 'Volts, amps, ohms, windings, CAT ratings · 10 min', tier: Tier.free, track: 'el-basics'),
];

// ---------------------------------------------------------------------------
// Mechanical · Basics
// ---------------------------------------------------------------------------

const meBasicsModules = <LearningModule>[
  LearningModule(id: 'mb-01', number: 1, title: "Force, mass and Newton's laws", meta: 'F = m × a, weight, units, free-body diagram · 10 min', tier: Tier.free, track: 'me-basics'),
  LearningModule(id: 'mb-02', number: 2, title: 'Speed, velocity and acceleration', meta: 'v, a, rpm, motion profiles · 10 min', tier: Tier.free, track: 'me-basics'),
  LearningModule(id: 'mb-03', number: 3, title: 'Torque and moments', meta: 'T = F × r, levers, motor torque · 10 min', tier: Tier.free, track: 'me-basics'),
  LearningModule(id: 'mb-04', number: 4, title: 'Moment of inertia', meta: 'J, T = J × α, gearbox ratio · 9 min', tier: Tier.free, track: 'me-basics'),
  LearningModule(id: 'mb-05', number: 5, title: 'Work, energy and power', meta: 'Joules, watts, efficiency, motor power · 9 min', tier: Tier.free, track: 'me-basics'),
  LearningModule(id: 'mb-06', number: 6, title: 'Stress, strain and pressure', meta: 'σ = F ÷ A, E, bar, factor of safety · 10 min', tier: Tier.free, track: 'me-basics'),
  LearningModule(id: 'mb-07', number: 7, title: 'Material properties', meta: 'Stress–strain curve, yield, UTS, hardness, toughness · 12 min', tier: Tier.free, track: 'me-basics'),
  LearningModule(id: 'mb-08', number: 8, title: 'Friction and lubrication', meta: 'μ, static vs moving, sliding vs rolling · 8 min', tier: Tier.free, track: 'me-basics'),
];

const meBasicsLessons = <Lesson>[
  // ---------------------------------------------------------------- 01
  Lesson(
    moduleId: 'mb-01',
    title: "Force, mass and Newton's laws",
    intro: 'A force is a push or a pull. Mass is how much material an object has. '
        "Newton's laws connect the two, and every motor, cylinder and frame calculation in a machine starts from here.",
    diagram: 'force',
    diagramCaption: 'Push the box: while the push is smaller than friction it stays still (red); once the push is bigger it moves (green).',
    sections: [
      LessonSection('What is a force?',
          'A force is anything that pushes or pulls a body: a cylinder rod pushing a part, a belt pulling a load, gravity pulling a mass down, '
          'a spring pushing back. A force has a size (how strong) and a direction (which way). That is why we draw forces as arrows.\n'
          'A force can start a body moving, stop it, change its direction or change its shape.'),
      LessonSection('Units of mass and force',
          'Mass is measured in kilograms (kg). Force is measured in newtons (N). One newton is the force that speeds up 1 kg by 1 m/s every second.\n'
          'Bigger forces are written in kilonewtons: 1 kN = 1000 N.\n'
          'In the factory people often say "kg" for a force. They mean kgf: the weight of 1 kg, which is about 9.81 N (round it to 10 N for a quick check).',
          formulas: ['1 N = 1 kg × 1 m/s² | N = newton, the unit of force; kg = kilogram, the unit of mass; m/s² = metre per second per second, the unit of acceleration', '1 kN = 1000 N | kN = kilonewton; N = newton', '1 kgf ≈ 9.81 N | kgf = kilogram-force: the weight of a 1 kg mass; N = newton']),
      LessonSection("Newton's first law: inertia",
          'A body stays still, or keeps moving at the same speed in a straight line, until a force makes it change. '
          'This "laziness" is called inertia. A box on a conveyor keeps sliding forward when the belt stops suddenly; '
          'that is why fast stops need guides or stoppers.'),
      LessonSection("Newton's second law: F = m × a",
          'The force needed to speed up a body is its mass times the acceleration you want. Double the mass, double the force. '
          'Double the acceleration, double the force.\n'
          'If friction or another force works against the push, only the net force (push minus the resisting forces) accelerates the body.\n'
          'Example: a 20 kg carriage must speed up at 2 m/s². F = 20 × 2 = 40 N, plus whatever friction needs.',
          formulas: ['F = m × a | F = force (N); m = mass (kg); a = acceleration (m/s²)', 'F(net) = F(push) − F(friction) | F(net) = the force left over that speeds the body up (N); F(push) = the push you apply (N); F(friction) = friction acting against the push (N)'],
          diagram: 'force',
          caption: 'Raise the push above friction and the box accelerates: a = F(net) ÷ m.'),
      LessonSection("Newton's third law: action and reaction",
          'Every force has an equal and opposite partner. When a cylinder pushes a part with 1000 N, the part pushes the cylinder back with 1000 N, '
          'and that force goes into the cylinder mounting and the frame. So the mounting bolts must be sized for the full cylinder force too.'),
      LessonSection('Weight',
          'Weight is the force with which gravity pulls a mass down. On Earth g = 9.81 m/s².\n'
          'Example: a 50 kg load on a lift needs at least 50 × 9.81 ≈ 490 N just to hold it. To lift it upward with an acceleration, add m × a on top.',
          formulas: ['W = m × g | W = weight (N); m = mass (kg); g = acceleration due to gravity = 9.81 m/s²', 'F(lift) = m × (g + a) | F(lift) = force needed to lift the load while speeding it up (N); m = mass (kg); g = 9.81 m/s²; a = upward acceleration (m/s²)']),
      LessonSection('Free-body diagram',
          'Draw the part on its own and add every force on it as an arrow: weight down, support reactions, friction, pushes and pulls. '
          'If the part is still, or moves at a steady speed, the forces in each direction add up to zero. '
          'If they do not add up to zero, the leftover force accelerates the part. This one sketch solves most machine problems.',
          formulas: ['ΣF = 0 | Σ (sigma) = "add up all of"; ΣF = all forces in one direction added together (N); Use it when the part is still or moves at a steady speed', 'ΣF = m × a | ΣF = all forces in one direction added together (N); m = mass (kg); a = acceleration (m/s²); Use it when the part speeds up or slows down'],
          diagram: 'fbd',
          caption: 'Cut the part free and draw every force on it: then ΣF = 0 (still) or ΣF = m × a (moving).'),
    ],
    quiz: [
      QuizQuestion('What force accelerates 20 kg at 2 m/s²?', ['10 N', '22 N', '40 N'], 2, 'F = m × a = 20 × 2 = 40 N.'),
      QuizQuestion('A 100 kg mass weighs about…', ['100 N', '981 N', '9.81 N'], 1, 'W = m × g = 100 × 9.81 ≈ 981 N.'),
      QuizQuestion('A cylinder pushes a part with 800 N. The force on its mounting is…', ['0 N', '400 N', '800 N'], 2,
          'Third law: the part pushes back with the same 800 N, and it goes into the mounting.'),
    ],
  ),
  // ---------------------------------------------------------------- 02
  Lesson(
    moduleId: 'mb-02',
    title: 'Speed, velocity and acceleration',
    intro: 'Speed is how fast something moves. Velocity is speed with a direction. Acceleration is how quickly the velocity changes. '
        'Every machine axis follows a motion profile: speed up, run at constant speed, slow down and stop.',
    diagram: 'motion',
    diagramCaption: 'Constant acceleration: the marks every 0.5 s get further apart because the speed keeps rising.',
    sections: [
      LessonSection('Speed and velocity',
          'Speed is the distance moved divided by the time taken. Velocity is the same number with a direction (left, right, up, down).\n'
          'Units: m/s, or mm/s for small axes, or m/min for conveyors. 1 m/s = 60 m/min = 1000 mm/s.\n'
          'Example: a conveyor carries a box 3 m in 6 s → v = 3 ÷ 6 = 0.5 m/s = 30 m/min.',
          formulas: ['v = s ÷ t | v = speed (m/s); s = distance moved (m); t = time taken (s)', '1 m/s = 60 m/min = 1000 mm/s | m/s = metres per second; m/min = metres per minute; mm/s = millimetres per second']),
      LessonSection('Acceleration',
          'Acceleration is the change in speed divided by the time it takes. Slowing down is a negative acceleration (deceleration).\n'
          'Example: a conveyor reaches 0.5 m/s from rest in 0.25 s → a = 0.5 ÷ 0.25 = 2 m/s².',
          formulas: ['a = (v₂ − v₁) ÷ t | a = acceleration (m/s²); v₁ = speed at the start (m/s); v₂ = speed at the end (m/s); t = time the change takes (s)']),
      LessonSection('Distance while speeding up',
          'During a constant acceleration from rest, the distance grows with the square of time: in twice the time the axis moves four times as far.\n'
          'Example: a = 2 m/s² for 0.5 s → s = ½ × 2 × 0.25 = 0.25 m.',
          formulas: ['v = a × t | v = speed reached (m/s); a = acceleration (m/s²); t = time (s); Starting from rest', 's = ½ × a × t² | s = distance moved (m); a = acceleration (m/s²); t = time (s); Starting from rest', 'v² = 2 × a × s | v = speed reached (m/s); a = acceleration (m/s²); s = distance moved (m); Starting from rest']),
      LessonSection('Rotation: rpm and angular velocity',
          'Rotating parts are measured in revolutions per minute (rpm, n). For calculations we use angular velocity ω in radians per second. '
          'The surface of a roller or pulley moves at v = ω × r.\n'
          'Example: a Ø100 mm roller at 120 rpm → v = 3.14 × 0.1 × 120 ÷ 60 ≈ 0.63 m/s.',
          formulas: ['ω = 2π × n ÷ 60 | ω (omega) = angular velocity (rad/s); π (pi) = 3.1416; n = rotational speed (rpm, revolutions per minute)', 'v = ω × r = π × D × n ÷ 60 | v = surface speed (m/s); ω = angular velocity (rad/s); r = radius (m); D = diameter (m); n = speed (rpm)']),
      LessonSection('The trapezoidal motion profile',
          'Machine axes move in three phases: accelerate, cruise at a constant top speed, then decelerate to a stop. '
          'Plotted as speed against time it looks like a trapezoid.\n'
          'Example: 200 mm in 1 s with 0.2 s ramps at each end → top speed = 200 ÷ (1 − 0.2) = 250 mm/s, '
          'acceleration = 0.25 ÷ 0.2 = 1.25 m/s². Shorter ramps need more force and torque.',
          formulas: ['v(max) = s ÷ (t − t(ramp)) | v(max) = top speed (m/s); s = total distance (m); t = total move time (s); t(ramp) = time of one ramp, speeding up or slowing down (s); Both ramps take the same time', 'a = v(max) ÷ t(ramp) | a = acceleration (m/s²); v(max) = top speed (m/s); t(ramp) = ramp time (s)'],
          diagram: 'profile',
          caption: 'The area under the speed line is the distance moved.'),
      LessonSection('From rotation to a straight line',
          'A ball screw turns rotation into a straight move. Every turn moves the nut by one lead.\n'
          'Example: a 10 mm lead at 1500 rpm → 10 × 1500 = 15 000 mm/min = 15 m/min = 0.25 m/s.',
          formulas: ['v = lead × n | v = nut speed (mm/min); lead = distance the nut moves in one screw turn (mm); n = screw speed (rpm)'],
          diagram: 'ballscrew'),
      LessonSection('Why it matters',
          'Acceleration needs force (F = m × a), so fast starts and stops need bigger motors and stronger frames. '
          'Smooth S-curve profiles (where the acceleration itself rises gently) reduce jerk, vibration and spilled products.'),
    ],
    quiz: [
      QuizQuestion('A conveyor reaches 1 m/s in 0.5 s. Its acceleration is…', ['0.5 m/s²', '2 m/s²', '1.5 m/s²'], 1, 'a = 1 ÷ 0.5 = 2 m/s².'),
      QuizQuestion('Surface speed of a 200 mm roller at 60 rpm?', ['0.63 m/s', '6.3 m/s', '12 m/s'], 0, 'v = π × 0.2 × 60 ÷ 60 ≈ 0.63 m/s.'),
      QuizQuestion('A 5 mm lead ball screw turns at 600 rpm. The nut moves at…', ['3 m/min', '30 m/min', '0.3 m/min'], 0, 'v = 5 × 600 = 3000 mm/min = 3 m/min.'),
    ],
  ),
  // ---------------------------------------------------------------- 03
  Lesson(
    moduleId: 'mb-03',
    title: 'Torque and moments',
    intro: 'Torque is a turning force: force × distance from the pivot. A longer spanner turns a tight nut with less effort, '
        'because the same torque comes from a smaller force on a longer arm.',
    diagram: 'torque',
    diagramCaption: 'The curved arrow shows the torque on the nut: it grows with the force and the arm length, and turns green when it is enough.',
    sections: [
      LessonSection('What is torque?',
          'Torque (T) is the twisting effect of a force about a point or an axis. It depends on two things: how big the force is, '
          'and how far from the axis it acts (the arm, r). The arm is measured at right angles to the force.\n'
          'Unit: newton-metre (N·m). Example: 100 N on a 0.3 m spanner = 30 N·m.',
          formulas: ['T = F × r | T = torque (N·m); F = force (N); r = arm: distance from the axis to the line of the force, measured at right angles (m)']),
      LessonSection('Same torque, less force',
          'Because T = F × r, a longer arm needs a smaller force for the same torque. Double the arm and you need half the force. '
          'This is why big valves have long handles and why a pipe on a spanner "helps" (and also why it can break a bolt).\n'
          'Example: a nut needs 25 N·m. With a 0.25 m spanner you need 100 N; with 0.5 m only 50 N.',
          formulas: ['F = T ÷ r | F = force needed (N); T = torque needed (N·m); r = arm length (m)']),
      LessonSection('Moments and balance',
          'A moment is the same idea used for beams and levers: force × distance from the pivot. '
          'A beam is balanced when the clockwise moments equal the anticlockwise moments. '
          'Use this to find support reactions, bolt loads and how far a load can overhang before a machine tips.\n'
          'Example: 200 N at 0.3 m on one side balances 100 N at 0.6 m on the other.',
          formulas: ['Σ M(clockwise) = Σ M(anticlockwise) | M = moment = force × distance from the pivot (N·m); Σ = "add up all of"', 'F₁ × r₁ = F₂ × r₂ | F₁, F₂ = the forces on each side (N); r₁, r₂ = their distances from the pivot (m)'],
          diagram: 'lever',
          caption: 'Slide the 20 kg load until the moments are equal and the beam balances.'),
      LessonSection('Motor torque from power and speed',
          'A motor nameplate gives power (kW) and speed (rpm), not torque. Torque follows from them.\n'
          'Example: 1.5 kW at 1440 rpm → T = 9550 × 1.5 ÷ 1440 ≈ 9.9 N·m.',
          formulas: ['T = 9550 × P ÷ n | T = torque (N·m); P = power (kW); n = speed (rpm); 9550 = 60 000 ÷ 2π, a number that joins these units', 'P = T × n ÷ 9550 | P = power (kW); T = torque (N·m); n = speed (rpm)']),
      LessonSection('Torque through a gearbox',
          'A gearbox multiplies torque by its ratio i and divides speed by the same ratio. Some torque is lost to friction (efficiency η).\n'
          'Example: the 9.9 N·m motor through a 20:1 gearbox with η = 0.9 → 9.9 × 20 × 0.9 ≈ 178 N·m at 1440 ÷ 20 = 72 rpm.',
          formulas: ['T(out) = T(in) × i × η | T(out) = output torque (N·m); T(in) = input torque (N·m); i = gear ratio = input speed ÷ output speed; η (eta) = efficiency, between 0 and 1', 'n(out) = n(in) ÷ i | n(out) = output speed (rpm); n(in) = input speed (rpm); i = gear ratio'],
          diagram: 'gearbox',
          caption: 'A gearbox multiplies torque by the ratio and divides speed by it.'),
      LessonSection('Torque on a pulley or roller',
          'A belt pulling with force F on a pulley of radius r needs a torque F × r from the drive. '
          'Example: a belt pull of 300 N on a Ø100 mm drive pulley (r = 0.05 m) → T = 300 × 0.05 = 15 N·m at the pulley.',
          formulas: ['T = F × D ÷ 2 | T = torque at the pulley (N·m); F = belt pull (N); D = pulley diameter (m)']),
    ],
    quiz: [
      QuizQuestion('50 N applied on a 0.4 m lever gives…', ['20 N·m', '125 N·m', '200 N·m'], 0, 'T = 50 × 0.4 = 20 N·m.'),
      QuizQuestion('Torque of a 0.75 kW motor at 1440 rpm is about…', ['5 N·m', '50 N·m', '0.5 N·m'], 0, 'T = 9550 × 0.75 ÷ 1440 ≈ 4.97 N·m.'),
      QuizQuestion('A 10:1 gearbox (η 0.9) gets 5 N·m in. Output torque?', ['45 N·m', '50 N·m', '0.5 N·m'], 0, 'T = 5 × 10 × 0.9 = 45 N·m.'),
    ],
  ),
  // ---------------------------------------------------------------- 04
  Lesson(
    moduleId: 'mb-04',
    title: 'Moment of inertia',
    intro: 'Mass resists being accelerated in a straight line. Moment of inertia (J) resists being spun up or slowed down. '
        'It depends on the mass and on how far that mass sits from the axis: mass far out is much harder to spin.',
    diagram: 'inertia',
    diagramCaption: 'Same mass, same torque: the ring (mass far out) spins up slower than the disc.',
    sections: [
      LessonSection('What is moment of inertia?',
          'For straight-line motion, mass decides how much force you need to accelerate. For rotation the same job is done by the moment of inertia J. '
          'Each bit of mass counts with the square of its distance from the axis, so mass at twice the radius counts four times as much.\n'
          'Unit: kg·m².'),
      LessonSection('Formulas for common shapes',
          'Solid disc, roller or shaft: J = ½ × m × r². Thin ring or rim: J = m × r² (twice the disc of the same mass and radius).\n'
          'Example: a 10 kg solid roller with r = 0.05 m → J = 0.5 × 10 × 0.05² = 0.0125 kg·m².',
          formulas: ['J(solid disc) = ½ × m × r² | J = moment of inertia (kg·m²); m = mass (kg); r = outer radius (m)', 'J(thin ring) = m × r² | J = moment of inertia (kg·m²); m = mass (kg); r = radius of the ring (m)', 'J(hollow roller) = ½ × m × (r(out)² + r(in)²) | J = moment of inertia (kg·m²); m = mass (kg); r(out) = outer radius (m); r(in) = inner radius (m)']),
      LessonSection('Torque to spin up',
          'Rotation has its own version of F = m × a: torque = moment of inertia × angular acceleration α.\n'
          'Example: from 0 to 1500 rpm (157 rad/s) in 0.5 s → α = 157 ÷ 0.5 = 314 rad/s². T = 0.0125 × 314 ≈ 3.9 N·m, on top of the friction and load torque.',
          formulas: ['T = J × α | T = torque to speed it up (N·m); J = moment of inertia (kg·m²); α (alpha) = angular acceleration (rad/s²)', 'α = Δω ÷ t | α = angular acceleration (rad/s²); Δω = change in angular velocity (rad/s); t = time (s)']),
      LessonSection('Load inertia through a gearbox',
          'The motor "feels" the load inertia divided by the gear ratio squared. A 10:1 gearbox makes the load look 100 times lighter to the motor. '
          'This is why servo systems almost always use a gearbox.',
          formulas: ['J(seen by motor) = J(load) ÷ i² | J(load) = inertia of the load (kg·m²); i = gear ratio'],
          diagram: 'gearbox',
          caption: 'Bigger ratio → the load inertia the motor feels drops by ratio².'),
      LessonSection('Linear loads: conveyors and screws',
          'A mass moving in a straight line also adds inertia at the motor. For a belt or rack on a pulley of radius r it is m × r². '
          'For a ball screw it is m × (lead ÷ 2π)².\n'
          'Example: 50 kg on a 10 mm lead screw → J = 50 × (0.01 ÷ 6.28)² ≈ 0.000127 kg·m².',
          formulas: ['J = m × r² | J = inertia felt at the pulley (kg·m²); m = moving mass (kg); r = pulley radius (m); For a belt or rack on a pulley', 'J = m × (lead ÷ 2π)² | J = inertia felt at the screw (kg·m²); m = moving mass (kg); lead = travel per screw turn (m); For a ball screw']),
      LessonSection('Inertia ratio for servos',
          'Keep the load inertia (as seen by the motor) within about 10 times the motor rotor inertia for a servo, and below 3–5 times for very fast, '
          'precise moves. A larger ratio makes the axis overshoot and ring.',
          formulas: ['Ratio = J(load at motor) ÷ J(motor) | J(load at motor) = load inertia after the gearbox (kg·m²); J(motor) = rotor inertia from the motor catalogue (kg·m²); Aim for 10 or less']),
    ],
    quiz: [
      QuizQuestion('Which is harder to spin up, same mass and radius?', ['Solid disc', 'Thin ring', 'Both the same'], 1, 'Ring: J = m r²; disc: J = ½ m r². The ring has twice the inertia.'),
      QuizQuestion('A 5:1 gearbox makes the load inertia seen by the motor…', ['5× smaller', '25× smaller', '5× bigger'], 1, 'Reflected inertia divides by i² = 25.'),
    ],
  ),
  // ---------------------------------------------------------------- 05
  Lesson(
    moduleId: 'mb-05',
    title: 'Work, energy and power',
    intro: 'Work is force × distance. Energy is the ability to do work. Power is how fast the work is done. '
        'A motor rating in kW is a power: how many joules per second it can deliver.',
    sections: [
      LessonSection('Work',
          'Work is done when a force moves something along its own direction. No movement means no work, however hard you push.\n'
          'Unit: joule (J) = N·m. Example: lifting 100 kg by 2 m → W = 981 × 2 ≈ 1962 J.',
          formulas: ['W = F × s | W = work done (J, joule); F = force (N); s = distance moved in the direction of the force (m)']),
      LessonSection('Energy: moving and raised',
          'A moving mass stores kinetic energy; a raised mass stores potential energy. A brake or a stopper must take the kinetic energy away when a load stops.\n'
          'Example: 20 kg moving at 1 m/s → E = ½ × 20 × 1² = 10 J.',
          formulas: ['E(kinetic) = ½ × m × v² | E = energy (J); m = mass (kg); v = speed (m/s)', 'E(potential) = m × g × h | E = energy (J); m = mass (kg); g = 9.81 m/s²; h = height raised (m)', 'E(rotating) = ½ × J × ω² | E = energy (J); J = moment of inertia (kg·m²); ω = angular velocity (rad/s)'],
          diagram: 'hydraulic',
          caption: 'Work in = work out: small force × long stroke = big force × short stroke.'),
      LessonSection('Power',
          'Power is work divided by the time taken. Units: watt (W); 1 kW = 1000 W; 1 HP ≈ 0.746 kW.\n'
          'Example: lifting the 100 kg by 2 m in 4 s → P = 1962 ÷ 4 ≈ 490 W at the load.',
          formulas: ['P = W ÷ t | P = power (W, watt); W = work done (J); t = time taken (s)', 'P = F × v | P = power (W); F = force (N); v = speed (m/s); For straight-line motion', 'P = T × ω = T × n ÷ 9550 | P = power (W with ω, kW with n); T = torque (N·m); ω = angular velocity (rad/s); n = speed (rpm)', '1 HP ≈ 0.746 kW | HP = horsepower; kW = kilowatt = 1000 W']),
      LessonSection('Efficiency',
          'No machine gives out all the power put in; part of it turns into heat by friction. Efficiency η is the share that comes out as useful work.\n'
          'Typical values:\n'
          '| Drive | Efficiency η |\n'
          '| Gearbox (spur or helical), per stage | 0.9–0.98 |\n'
          '| Worm gear | 0.5–0.9 |\n'
          '| Ball screw | about 0.9 |\n'
          '| Lead screw (sliding) | 0.3–0.5 |\n'
          '| Belt drive | about 0.95 |',
          formulas: ['η = P(out) ÷ P(in) | η (eta) = efficiency, between 0 and 1; P(out) = useful power that comes out (W); P(in) = power put in (W)', 'η(total) = η₁ × η₂ × η₃ … | η(total) = efficiency of the whole drive; η₁, η₂, η₃ = efficiency of each stage (gearbox, belt, screw…)'],
          diagram: 'ballscrew',
          caption: 'Ball screws roll on balls: about 90 % efficient, against 30–50 % for a sliding lead screw.'),
      LessonSection('Choosing motor power',
          'Work out the power at the load, divide by all the efficiencies multiplied together, then add a service margin (often 20–30 %) and pick the next standard motor size.\n'
          'Example: 0.45 kW at the load, gearbox η = 0.9 → 0.45 ÷ 0.9 = 0.5 kW; with 25 % margin → 0.63 kW → choose a 0.75 kW motor.',
          formulas: ['P(motor) = P(load) ÷ η(total) × margin | P(motor) = motor power to choose (kW); P(load) = power needed at the load (kW); η(total) = total efficiency; margin = safety margin, often 1.2 to 1.3']),
    ],
    quiz: [
      QuizQuestion('Lifting 50 kg by 1 m takes about…', ['50 J', '490 J', '4.9 J'], 1, 'W = m g h = 50 × 9.81 × 1 ≈ 490 J.'),
      QuizQuestion('Load needs 0.45 kW; gearbox efficiency 0.9. Motor power needed (before margin)?', ['0.40 kW', '0.50 kW', '0.45 kW'], 1, 'P = 0.45 ÷ 0.9 = 0.5 kW.'),
    ],
  ),
  // ---------------------------------------------------------------- 06
  Lesson(
    moduleId: 'mb-06',
    title: 'Stress, strain and pressure',
    intro: 'Stress is a force spread over an area inside a material. Pressure is a force spread over an area on a surface or in a fluid. '
        'Same formula, same units, and it decides whether a part survives.',
    diagram: 'pressure',
    diagramCaption: 'Same force on a smaller area → much higher pressure.',
    sections: [
      LessonSection('Stress',
          'When a bar is pulled or pushed, every square millimetre of its cross-section carries a share of the force. That share is the stress σ (sigma).\n'
          'Unit: N/mm² = MPa. Example: an M10 bolt (stress area 58 mm²) carrying 10 kN → σ = 10 000 ÷ 58 ≈ 172 MPa.',
          formulas: ['σ = F ÷ A | σ (sigma) = stress (MPa = N/mm²); F = force (N); A = cross-section area carrying the force (mm²)'],
          diagram: 'stress-strain:ductile'),
      LessonSection('Tension, compression and shear',
          'Tension pulls the material apart, compression squeezes it, shear slides one layer over the next (like scissors, or a pin in a clevis). '
          'Shear stress is written τ (tau). A pin in double shear has two cut faces carrying the load.',
          formulas: ['τ = F ÷ A | τ (tau) = shear stress (MPa); F = force (N); A = area of the cut face (mm²); Single shear: one cut face', 'τ = F ÷ (2 × A) | τ = shear stress (MPa); F = force (N); A = area of one cut face (mm²); Double shear: two cut faces share the load'],
          diagram: 'load-types',
          caption: 'Same force, three ways to load a part.'),
      LessonSection('Strain',
          'Strain ε (epsilon) is how much a part stretches compared with its length. It has no unit (often shown in %).\n'
          'Example: a 1000 mm bar stretches 0.5 mm → ε = 0.5 ÷ 1000 = 0.0005 = 0.05 %.',
          formulas: ['ε = ΔL ÷ L | ε (epsilon) = strain (no unit); ΔL = change in length (mm); L = original length (mm)']),
      LessonSection("Stiffness: Young's modulus",
          'In the elastic range stress and strain are proportional (Hooke\'s law). The constant is Young\'s modulus E: 210 000 MPa for steel, '
          '70 000 MPa for aluminium. So an aluminium part bends three times more than the same steel part under the same load.',
          formulas: ['σ = E × ε | σ = stress (MPa); E = Young\'s modulus (MPa); ε = strain (no unit)', 'ΔL = F × L ÷ (A × E) | ΔL = stretch (mm); F = force (N); L = length (mm); A = area (mm²); E = Young\'s modulus (MPa)']),
      LessonSection('Pressure',
          'Pressure is force per area in a fluid or on a contact face. 1 bar = 0.1 MPa = 100 kPa ≈ 1 kgf/cm². '
          'Factory compressed air is about 6 bar; hydraulics 100–250 bar.',
          formulas: ['p = F ÷ A | p = pressure (MPa = N/mm²); F = force (N); A = area (mm²)', '1 bar = 0.1 MPa = 100 kPa | bar = a pressure unit; MPa = megapascal = N/mm²; kPa = kilopascal'],
          diagram: 'pressure'),
      LessonSection("Pascal's law",
          'Pressure in a closed liquid acts equally everywhere. A small piston with a small force makes the pressure; a big piston with 16× the area gives 16× the force. '
          'This is how hydraulic jacks and presses work.',
          formulas: ['F₂ = F₁ × A₂ ÷ A₁ | F₁ = force on the small piston (N); A₁ = area of the small piston; F₂ = force from the big piston (N); A₂ = area of the big piston (same unit as A₁)'],
          diagram: 'hydraulic'),
      LessonSection('Pneumatic cylinder force',
          'Push force = pressure × piston area. A Ø50 cylinder at 6 bar: A = 1963 mm², F = 0.6 × 1963 ≈ 1178 N (about 120 kgf) before friction. '
          'Use 50–70 % of this as the working force. On the return stroke the rod area is lost.',
          formulas: ['F = p × π × D² ÷ 4 | F = push force (N); p = air pressure (MPa; 6 bar = 0.6 MPa); D = piston (bore) diameter (mm)'],
          diagram: 'pneumatic'),
      LessonSection('Factor of safety',
          'The factor of safety (FoS) compares what the material can take with what it actually carries. '
          'Use 1.5–2 for steady, well-known loads; 3 or more for shock, fatigue or unknown loads.\n'
          'Example: the M10 bolt at 172 MPa, bolt yield 640 MPa (class 8.8) → FoS = 640 ÷ 172 ≈ 3.7.',
          formulas: ['FoS = strength ÷ actual stress | FoS = factor of safety (no unit); strength = yield or ultimate strength of the material (MPa); actual stress = stress in the part (MPa)', 'σ(allowed) = strength ÷ FoS | σ(allowed) = the highest stress you allow in the part (MPa); FoS = factor of safety']),
    ],
    quiz: [
      QuizQuestion('1000 N on 10 mm² gives a stress of…', ['10 MPa', '100 MPa', '1 MPa'], 1, 'σ = 1000 ÷ 10 = 100 N/mm² = 100 MPa.'),
      QuizQuestion('6 bar is how many MPa?', ['6 MPa', '0.6 MPa', '60 MPa'], 1, '1 bar = 0.1 MPa.'),
      QuizQuestion('Same shape and load: an aluminium part bends compared with steel about…', ['The same', '3× more', '3× less'], 1, 'E(steel) 210 000 ÷ E(aluminium) 70 000 = 3.'),
    ],
  ),
  // ---------------------------------------------------------------- 07
  Lesson(
    moduleId: 'mb-07',
    title: 'Material properties',
    intro: 'Before choosing a material for a shaft, bracket or bolt, you need to know how strong it is, how much it stretches before breaking, '
        'how hard it is and how well it takes a knock. Most of these numbers come from one test: the tensile test and its stress–strain curve.',
    sections: [
      LessonSection('The tensile test',
          'A standard bar is pulled slowly in a testing machine until it breaks. The machine records the force F and the stretch ΔL. '
          'Dividing by the original area and length turns them into stress and strain, so the result does not depend on the bar size.',
          formulas: ['σ = F ÷ A₀ | σ = stress (MPa); F = force (N); A₀ = original cross-section area of the test bar (mm²)', 'ε = ΔL ÷ L₀ | ε = strain (no unit); ΔL = stretch (mm); L₀ = original gauge length (mm)']),
      LessonSection('Reading the stress–strain curve',
          'O → A: proportional limit. The curve is a straight line; stress and strain grow together (Hooke\'s law).\n'
          'A → B: elastic limit. Up to here the bar still springs fully back when unloaded.\n'
          'B → C → D: yield. At the upper yield point (C) the steel suddenly gives, drops to the lower yield point (D) and stretches with almost no extra load.\n'
          'D → E: strain hardening. The material gets stronger as it stretches, up to the highest point E: the ultimate tensile strength.\n'
          'E → F: necking. One spot gets thinner, the force drops, and the bar breaks at F (fracture).',
          diagram: 'stress-strain:labelled',
          caption: 'O origin · A proportional limit · B elastic limit · C upper yield · D lower yield · E ultimate strength · F fracture.'),
      LessonSection("Young's modulus (E): stiffness",
          'The slope of the straight part O–A is Young\'s modulus. A steeper line means a stiffer material. '
          'It tells you how much a part bends, not when it breaks.\n'
          '| Material | E (MPa) |\n'
          '| Steel | 210 000 |\n'
          '| Cast iron | about 110 000 |\n'
          '| Aluminium | 70 000 |\n'
          '| Nylon | about 3000 |',
          formulas: ['E = σ ÷ ε | E = Young\'s modulus (MPa); σ = stress (MPa); ε = strain; Read only on the straight part of the curve']),
      LessonSection('Yield strength (Re, Rp0.2)',
          'Yield strength is the stress at which permanent bending starts. Mild steel shows a clear yield point (ReH upper, ReL lower). '
          'Aluminium and hardened steels have no clear yield point, so we draw a line parallel to O–A starting at 0.2 % strain; '
          'where it cuts the curve is the 0.2 % proof stress, Rp0.2.\n'
          'Machine parts must stay below yield, so most designs use yield strength with a factor of safety.\n'
          'Typical values:\n'
          '| Material | Yield strength (MPa) |\n'
          '| IS 2062 E250 (S235) mild steel | 250 |\n'
          '| EN8 (C45), normalised as supplied | about 300 |\n'
          '| EN8 (C45), hardened and tempered | about 430 |\n'
          '| Aluminium 6061-T6 | about 275 |',
          formulas: ['σ(allowed) = Re ÷ FoS | σ(allowed) = highest stress allowed in the part (MPa); Re = yield strength (MPa); FoS = factor of safety']),
      LessonSection('Ultimate tensile strength (Rm, UTS)',
          'The highest stress on the curve (point E). After this the bar necks and breaks. Brittle materials are designed against Rm because they have no useful yield.\n'
          'Typical values:\n'
          '| Material | Tensile strength Rm (MPa) |\n'
          '| IS 2062 E250 (S235) mild steel | 410–510 |\n'
          '| EN8 (C45), normalised | about 600 |\n'
          '| EN8 (C45), hardened and tempered | about 700 |\n'
          '| Grey cast iron | 150–300 |',
          formulas: ['Rm = F(max) ÷ A₀ | Rm = ultimate tensile strength (MPa); F(max) = highest force in the test (N); A₀ = original area (mm²)']),
      LessonSection('Ductility: elongation and reduction of area',
          'Ductility is how much the material stretches before it breaks. It is given as elongation A % (stretch of the gauge length at fracture) '
          'and reduction of area Z % (how much the neck shrank). A ductile part bends and warns you before it fails.\n'
          'Mild steel 20–30 % · aluminium alloys 8–15 % · grey cast iron under 1 %.',
          formulas: ['A % = (L(u) − L₀) ÷ L₀ × 100 | A % = elongation after fracture; L(u) = gauge length after breaking (mm); L₀ = original gauge length (mm)', 'Z % = (A₀ − A(u)) ÷ A₀ × 100 | Z % = reduction of area; A₀ = original area (mm²); A(u) = smallest area at the fracture (mm²)']),
      LessonSection('Ductile and brittle materials',
          'Ductile: mild steel, aluminium, copper, brass. Large stretch, necking before fracture, absorbs impact. Design against yield strength.\n'
          'Brittle: grey cast iron, glass, ceramics, hardened tool steel, some plastics in the cold. A straight line then a sudden snap, no warning. '
          'Strong in compression, weak in tension. Design against Rm with larger safety factors and avoid sharp corners.',
          diagram: 'stress-strain',
          caption: 'Run the test for both materials and compare: long curve with a neck (ductile) or a short straight line (brittle).'),
      LessonSection('Toughness',
          'Toughness is the energy a material absorbs before it breaks: roughly the area under the stress–strain curve. '
          'It is checked with an impact test (Charpy, in joules). Tough materials survive shocks and knocks; brittle ones crack.'),
      LessonSection('Hardness',
          'Hardness is resistance to indentation, scratching and wear. It is measured by pressing a ball or diamond into the surface: '
          'Brinell (HB), Rockwell (HRC) or Vickers (HV). Hardened guide rails and shafts are about 58–62 HRC. '
          'For steels, the tensile strength is roughly 3.4 × HB (200 HB ≈ 680 MPa).\n'
          'Hardening makes steel harder but more brittle; tempering gives back some toughness.',
          formulas: ['Rm ≈ 3.4 × HB | Rm = tensile strength (MPa); HB = Brinell hardness; For steel only, a rough guide']),
      LessonSection('Other properties to check',
          'Density: steel 7.85 g/cm³, aluminium 2.7 g/cm³ (a third of the weight). '
          'Thermal expansion: steel grows about 0.012 mm per metre per °C, aluminium about twice that. '
          'Fatigue strength: under repeated loading, parts break well below Rm; for steel the endurance limit is about 0.5 × Rm. '
          'Corrosion resistance: stainless steel and aluminium resist rust; plain steel needs paint or plating.',
          formulas: ['ΔL = α × L × ΔT | ΔL = growth in length (mm); α (alpha) = expansion coefficient (steel ≈ 12 × 10⁻⁶ per °C); L = length (mm); ΔT = temperature rise (°C)']),
    ],
    quiz: [
      QuizQuestion('Which point on the curve is the highest stress the material can take?', ['Yield point', 'Ultimate tensile strength', 'Proportional limit'], 1,
          'The ultimate tensile strength (Rm) is the top of the curve; after it the bar necks and breaks.'),
      QuizQuestion('The slope of the straight part of the curve is…', ['Hardness', "Young's modulus", 'Toughness'], 1, 'E = σ ÷ ε on the straight, elastic part.'),
      QuizQuestion('Aluminium has no clear yield point. Which value is used instead?', ['Rp0.2', 'HRC', 'Rm ÷ 2'], 0, 'The 0.2 % proof stress Rp0.2.'),
      QuizQuestion('Which is brittle?', ['Mild steel', 'Grey cast iron', 'Copper'], 1, 'Grey cast iron breaks with almost no elongation.'),
    ],
  ),
  // ---------------------------------------------------------------- 08
  Lesson(
    moduleId: 'mb-08',
    title: 'Friction and lubrication',
    intro: 'Friction is the force that resists sliding. It wastes energy and causes wear, but it also lets belts drive, brakes stop and bolts stay tight.',
    diagram: 'force',
    diagramCaption: 'Friction pushes back as hard as you push, up to its maximum μ × N. Only then does the box start to slide.',
    sections: [
      LessonSection('Friction force',
          'Friction acts along the contact surface, against the direction of sliding. Its maximum size depends on how hard the surfaces are pressed together '
          '(the normal force N) and on the coefficient of friction μ (mu), not on the contact area.\n'
          'Example: a 200 N block on steel with μ = 0.2 → F = 0.2 × 200 = 40 N to slide it.',
          formulas: ['F = μ × N | F = friction force (N); μ (mu) = coefficient of friction (no unit); N = normal force: how hard the surfaces are pressed together (N)', 'N = m × g | N = normal force (N); m = mass (kg); g = 9.81 m/s²; On a flat surface']),
      LessonSection('Static and moving friction',
          'Before a part moves, friction matches the push exactly, up to its maximum (static friction, μs). Once it slides, friction drops a little (kinetic friction, μk). '
          'That drop causes stick-slip: jerky, juddering motion on slow plain slides.',
          formulas: ['F(static) ≤ μs × N | F(static) = friction before the part slides (N); μs = static coefficient of friction; N = normal force (N)', 'F(moving) = μk × N | F(moving) = friction while sliding (N); μk = kinetic (moving) coefficient, a little smaller than μs; N = normal force (N)']),
      LessonSection('Typical coefficients',
          'How easily two surfaces slide depends on the materials and on lubrication. Typical values:\n'
          '| Surfaces | μ (friction coefficient) |\n'
          '| Steel on steel, dry | 0.15–0.3 |\n'
          '| Steel on steel, lubricated | 0.05–0.1 |\n'
          '| Rubber belt on steel | 0.3–0.6 |\n'
          '| PTFE on steel | 0.05–0.1 |\n'
          '| Rolling bearing | 0.001–0.005 |\n'
          '| Linear guide | 0.002–0.003 (about 0.005 with seals) |'),
      LessonSection('Friction on a slope',
          'On an incline the weight splits into a part along the slope and a part pressing into it. '
          'A part slides down by itself when tan θ is bigger than μ. Conveyors and chutes are sized with this.',
          formulas: ['N = m × g × cos θ | N = normal force on the slope (N); m = mass (kg); g = 9.81 m/s²; θ (theta) = slope angle', 'F(down slope) = m × g × sin θ | F(down slope) = part of the weight pulling along the slope (N); m = mass (kg); θ = slope angle', 'Slides by itself when tan θ > μ | θ = slope angle; μ = coefficient of friction'],
          diagram: 'slope',
          caption: 'The block starts to slide when tan θ is bigger than μ.'),
      LessonSection('Sliding vs rolling',
          'Rolling elements (ball bearings, linear guides, ball screws) have about 50–100× less friction than sliding. '
          'They give smooth motion with no stick-slip and need much smaller motors.',
          diagram: 'bearing',
          caption: 'Switch between the ball bearing and rubbing to compare the friction and heat.'),
      LessonSection('Lubrication',
          'Oil or grease separates the surfaces with a thin film, so friction and wear drop. Re-grease bearings and guides on the maker\'s schedule; '
          'over-greasing makes bearings run hot. Use dry or self-lubricating bushes (PTFE, bronze-graphite) where oil is not allowed, such as food machines.',
          diagram: 'linear-guide',
          caption: 'Linear guide balls recirculate in a greased track: re-grease on schedule.'),
    ],
    quiz: [
      QuizQuestion('A 200 N block on steel with μ = 0.2 needs how much force to slide?', ['20 N', '40 N', '200 N'], 1, 'F = 0.2 × 200 = 40 N.'),
      QuizQuestion('You push a box with 30 N; its maximum friction is 50 N. The friction force now is…', ['50 N', '30 N', '0 N'], 1,
          'Static friction only matches the push, up to its maximum. 30 N push → 30 N friction, and the box stays still.'),
      QuizQuestion('Why do machines use linear guides instead of plain slides?', ['They are cheaper', 'Much lower friction and smooth motion', 'They need no mounting'], 1,
          'Rolling contact cuts friction and removes stick-slip.'),
    ],
  ),
];

// ---------------------------------------------------------------------------
// Mechanical · Design engineer
// ---------------------------------------------------------------------------

const meDesignModules = <LearningModule>[
  LearningModule(id: 'md-01', number: 1, title: 'Selecting the right material', meta: 'Steel, stainless, aluminium, plastics · 9 min', tier: Tier.free, track: 'me-design'),
  LearningModule(id: 'md-02', number: 2, title: 'Fabrication: cutting, bending, welding', meta: 'Sheet metal and weldments · 9 min', tier: Tier.free, track: 'me-design'),
  LearningModule(id: 'md-03', number: 3, title: 'Machining processes', meta: 'Turning, milling, drilling, grinding · 9 min', tier: Tier.free, track: 'me-design'),
  LearningModule(id: 'md-04', number: 4, title: 'Laser, plasma and waterjet cutting', meta: 'Profile cutting and DXF rules · 7 min', tier: Tier.free, track: 'me-design'),
  LearningModule(id: 'md-05', number: 5, title: 'Engineering drawings and views', meta: 'Projection, sections, title block · 9 min', tier: Tier.free, track: 'me-design'),
  LearningModule(id: 'md-06', number: 6, title: 'Dimensions, tolerances and fits', meta: 'ISO 286, H7/g6, H7/p6 · 9 min', tier: Tier.free, track: 'me-design'),
  LearningModule(id: 'md-07', number: 7, title: 'GD&T part 1 — datums, frames, form and orientation', meta: 'Datums, frame, 7 symbols · 14 min', tier: Tier.free, track: 'me-design'),
  LearningModule(id: 'md-10', number: 8, title: 'GD&T part 2 — location, profile, runout and MMC', meta: '7 symbols, bonus tolerance · 14 min', tier: Tier.free, track: 'me-design'),
  LearningModule(id: 'md-08', number: 9, title: 'Surface and heat treatment', meta: 'Plating, anodising, powder coat, hardening · 8 min', tier: Tier.free, track: 'me-design'),
  LearningModule(id: 'md-09', number: 10, title: 'Design for manufacture and standard parts', meta: 'DFMA, MISUMI-first, fewer parts · 8 min', tier: Tier.free, track: 'me-design'),
];

const meDesignLessons = <Lesson>[
  Lesson(
    moduleId: 'md-01',
    title: 'Selecting the right material',
    intro: 'Every part of a machine is made of some material: steel, stainless steel, aluminium, plastic. The choice decides how strong and stiff the part is, how heavy, whether it rusts, how it can be made and what it costs.\n'
        'The idea is simple: first write down what the part has to do (carry a load, stay dry or get wet, slide, look clean), then pick the cheapest material that can do it safely. '
        'This chapter introduces the five families of material you will meet most in machine building, in plain words. The exact grade names and standards are in Study more under each topic.',
    sections: [
      LessonSection('Mild / structural steel',
          'Mild steel is ordinary low-carbon steel: the plates, angles, tubes and bars that most machine frames are made of.\n'
          'Why it is used so much: it is strong, it is stiff (bends very little under load), it is the cheapest metal, it is easy to cut, bend, drill and weld, and every shop has it.\n'
          'Its big weakness: it rusts. So a mild steel part is always painted, powder coated or plated.\n'
          'There is also a slightly stronger kind with more carbon (called medium-carbon steel). It is used for shafts and pins, and it can be hardened by heat treatment.\n'
          'Where you will see it: machine frames, base plates, brackets, conveyor stands, shafts.'),
      LessonSection('Stainless steel',
          'Stainless steel is steel with chromium (about 18 %) and nickel added. The chromium forms a very thin protective layer on the surface, so it does not rust.\n'
          'Why it is used: food, medicine and wet or washed-down machines must not rust, and the surface must be easy to clean. There are two common grades: one for general use, and a better one with molybdenum for salt water and chemicals.\n'
          'The downsides: it costs about 3 to 4 times as much as mild steel, it is harder to machine, and a stainless screw in a stainless thread can seize (gall) while tightening, so use anti-seize paste.\n'
          'Where you will see it: food and pharma machines, tanks, parts that get wet.'),
      LessonSection('Aluminium',
          'Aluminium is a light metal: a part made of aluminium weighs about one third of the same part in steel.\n'
          'Why it is used: it is light, it does not rust in normal air, it is very easy and fast to machine, and it can be given a hard coloured surface (anodising). The aluminium profiles with T-slots used for light frames and guards are aluminium too.\n'
          'The downsides: it is about 3 times more flexible than steel (the same plate bends 3 times more), it wears quickly when something slides on it, and it costs more than mild steel per kilogram.\n'
          'Where you will see it: fixture plates, moving parts that must be light, profile frames, covers.'),
      LessonSection('Engineering plastics',
          'Engineering plastics are strong plastics made for machine parts, not for packaging. They are bought as sheets and rods and machined like metal.\n'
          'Why they are used: they are light, quiet, need no oil and slide very well, so they make good guide strips, wear pads, rollers, small gears and transparent guards.\n'
          'The downsides: they are much weaker and more flexible than metal, they slowly sag under a constant load (creep), and they grow much more than steel when they get warm.\n'
          'Where you will see them: white or black guide strips on conveyors, rollers, bushes, clear machine guards (polycarbonate).'),
      LessonSection('Other',
          'A few more materials come up often:\n'
          '- Bronze: a copper alloy that slides well on steel. Used for bushes (plain bearings) and worm wheels.\n'
          '- Cast iron: poured into moulds to make heavy bases and housings. It absorbs vibration, which is why big machine tools have cast iron beds.\n'
          '- Tool steel: special steel that can be made very hard (hardened). Used for punches, dies, wear plates and locating pins. It is machined soft, then hardened, then ground.'),
      LessonSection('Comparing the numbers',
          'Three numbers tell you most of what you need to compare materials:\n'
          '- Stiffness (E, Young\'s modulus): how much the material resists bending or stretching. Higher E = it deflects less. Steel is about 3 times stiffer than aluminium.\n'
          '- Yield strength: the stress at which the material bends for good (permanently). Below it, the part springs back.\n'
          '- Density: how heavy it is for its size.\n'
          '| Material | Stiffness E (GPa) | Yield strength (MPa) | Density (g/cm³) | Cost (steel = 1) |\n'
          '| Mild steel | 210 | 250 | 7.85 | 1 |\n'
          '| Stainless steel | 193 | 215 | 8.0 | 3–4 |\n'
          '| Aluminium | 70 | 250 | 2.7 | 3 |\n'
          '| Plastic (acetal) | 3 | 65 | 1.4 | 4–5 |\n'
          'Read it like this: aluminium is as strong as mild steel but only a third as stiff and a third as heavy. Plastic is far weaker and more flexible than both. The units (GPa, MPa) are explained in the chapters these ideas build on.',
          diagram: 'stress-strain:ductile', caption: 'Steel and aluminium are ductile: they bend before they break.'),
    ],
    stepsTitle: 'A quick selection routine',
    steps: [
      'Write the requirements: load, stiffness, environment (wet, food, chemicals), temperature, weight, quantity.',
      'Check stress and deflection with a first-choice material (usually mild steel or aluminium).',
      'Check corrosion and hygiene needs — they often decide stainless vs coated steel.',
      'Pick the process (laser + bend, machining, extrusion) and choose a stock size that is easy to buy.',
      'Write the exact material on the drawing (grade and thickness), so the shop buys the right one. Study more lists the usual grade names.',
    ],
    quiz: [
      QuizQuestion('Best general choice for a food-contact machine frame?', ['Mild steel, painted', 'SS304', 'Grey cast iron'], 1, 'SS304 resists corrosion and is accepted for hygiene.'),
      QuizQuestion('Swapping a steel bracket for the same shape in aluminium makes it…', ['Stiffer', 'About 3× more flexible', 'Exactly the same'], 1,
          'E for aluminium is about one third of steel, so deflection triples.'),
    ],
  ),
  Lesson(
    moduleId: 'md-02',
    title: 'Fabrication: cutting, bending, welding',
    intro: 'Fabrication turns flat sheet, plate and long bars into parts and frames: cut, bend, weld or bolt. It is the quickest and cheapest way to make brackets, guards, covers and machine frames.\n'
          'This chapter goes in the order a part is made: bending sheet, welding, the bars and tubes a frame is built from, how all this is written on a drawing, and how the flat shape is worked out before cutting.',
    sections: [
      LessonSection('Sheet metal bending', 'Press brakes bend sheet along a line. Inside bend radius ≈ material thickness. '
          'Keep holes at least 2–3 × thickness away from a bend, flanges at least 4 × thickness long, and add bend reliefs at corners. '
          'Use the K-factor (≈0.33–0.45) or the shop\'s bend table to get the flat pattern right.', diagram: 'bending', caption: 'Punch, V-die and the neutral axis that keeps its length.'),
      LessonSection('Welding',
          'Welding joins two metal parts by melting their edges together, usually with extra filler metal, so that they become one piece when it cools. Most machine-building welding is ARC welding: an electric arc between the electrode and the job makes about 3 000–6 000 °C, enough to melt steel in a small pool. A shielding gas or a flux keeps air away from the pool, or the weld would be porous and brittle.\n'
          'Four words you will meet all the time:\n'
          '- Weld pool: the small puddle of molten metal under the arc.\n'
          '- Filler: the wire or rod that is melted into the joint to fill it.\n'
          '- Heat-affected zone (HAZ): the metal next to the weld that was heated but not melted; its strength and hardness change.\n'
          '- Distortion: weld metal shrinks as it cools and pulls the parts out of shape.\n'
          'The main processes and where each is used:\n'
          '| Process | How it works | Used for |\n'
          '| MIG / MAG (GMAW) | Wire fed through a gun, shielded by gas (Ar + CO₂ for steel) | Steel frames and brackets: fast, the workshop standard |\n'
          '| TIG (GTAW) | Tungsten electrode, filler added by hand, argon gas | Stainless steel, aluminium, thin sheet: neat and precise, slower |\n'
          '| Stick / MMA (SMAW) | Coated rod; the coating makes the shielding | Site work, repairs, thick structural steel: cheap, works outdoors |\n'
          '| Spot (resistance) | Current through two electrodes squeezes and melts a spot | Sheet-metal panels and enclosures |\n'
          '| Laser | Focused laser beam, little heat | Thin precise parts, very low distortion |\n'
          'Joints come in four basic shapes: butt, T, lap and corner. Tap through them below.\n'
          'Because welding heats and distorts the part, tack the parts in a jig, weld symmetrically, and machine critical faces and bores AFTER welding.',
          diagram: 'weld-joints',
          caption: 'The four basic joints. Grey: the plates cut through; yellow: the weld metal.'),
      LessonSection('Structural sections',
          'A machine frame is built from long bars of standard cross-section, bought in stock lengths and cut to size. Know the common ones:\n'
          '| Section | Standard (India) | Material | Typical size | Use |\n'
          '| SHS (square tube) | IS 4923 | YSt 310 / IS 2062 E250 | 40 × 40 × 3, 50 × 50 × 3 | Machine frames: stiff in every direction |\n'
          '| RHS (rectangular tube) | IS 4923 | YSt 310 / E250 | 60 × 40 × 3, 80 × 40 × 3 | Beams: tall side upright |\n'
          '| Angle (ISA) | IS 808 | IS 2062 E250 | 50 × 50 × 6 | Brackets, small frames, stiffeners |\n'
          '| Channel (ISMC) | IS 808 | IS 2062 E250 | ISMC 75, ISMC 100 | Base frames, skids |\n'
          '| I-beam (ISMB) | IS 808 | IS 2062 E250 | ISMB 100, ISMB 150 | Heavy bases, gantries |\n'
          '| Aluminium profile | EN 755 / supplier | 6063-T5, A6N01-T5 | 20 × 20, 30 × 30, 40 × 40 | Light frames, guards, fixtures |\n'
          'Steel sections come in stock lengths of 6 m (some sizes 5.5–12 m); plan cuts so little is wasted. Write them on a drawing as "SHS 40 × 40 × 3, IS 4923, YSt 310".\n'
          'Aluminium profile frames bolt together with T-nuts and brackets, with no welding or painting, and are easy to change. MISUMI sells them cut to length: for example HFS8-4040-800 is the 8 series 40 × 40 profile, 800 mm long (see Study more).',
          diagram: 'sections',
          caption: 'Tap each section to see its shape, standard and use.'),
      LessonSection('Drawing callouts',
          'A drawing of a fabricated part must tell the workshop three things that a machined part does not need: where and how to weld, where and which way to bend, and which flat shape to cut.\n'
          '- Welds are shown with a WELD SYMBOL: an arrow to the joint, a horizontal reference line, and on it the weld type, size and length. Walk through one below.\n'
          '- Bends are shown with the bend line, the direction (UP or DOWN), the angle and the inside radius, for example "UP 90° R2".\n'
          '- The material and thickness go in the title block, for example "IS 2062 E250, 3 mm".\n'
          '- The flat shape is sent as a separate DXF file for the laser (Module 4).',
          diagram: 'weld-symbol',
          caption: 'Tap Next to read the symbol one part at a time.'),
      LessonSection('Flat pattern (bend allowance)',
          'A sheet-metal part is cut flat and then bent. The FLAT PATTERN is that flat shape: the part "unfolded". It is what the laser cuts, so it must be exactly the right size, or the bent part comes out too long or too short.\n'
          'Why it is not simply the sum of the sides: in a bend the outside of the sheet stretches and the inside squeezes. Only one layer, the neutral line, keeps its length. It sits at K × t from the inside (K ≈ 0.33–0.45). The length of the neutral line in the bend is the bend allowance, BA.\n'
          'Example: 2 mm sheet, inside radius 2 mm, K = 0.4, 90° bend: BA = π × (2 + 0.4 × 2) × 90 ÷ 180 ≈ 4.4 mm. Flat length = the straight legs (up to where each bend starts) + BA for each bend. CAD sheet-metal tools work this out once K is set to the shop\'s value.',
          formulas: ['BA = π × (R + K × t) × θ ÷ 180 | BA = bend allowance (mm); R = inside bend radius (mm); K = K-factor (0.33–0.45); t = sheet thickness (mm); θ = bend angle (degrees)'],
          diagram: 'flat-pattern',
          caption: 'Watch the U-channel unfold into its flat pattern; drag the slider to fold it yourself.'),
      LessonSection('Profile cutting before bending', 'Flat patterns are laser cut first, then bent. Bend lines go on a separate DXF layer so the laser does not cut them.', diagram: 'laser'),
    ],
    quiz: [
      QuizQuestion('Minimum distance from a hole to a bend line is about…', ['0.5 × thickness', '2–3 × thickness', '20 mm always'], 1,
          'Closer holes stretch into ovals during bending.'),
      QuizQuestion('Bearing bores in a welded frame should be machined…', ['Before welding', 'After welding', 'Never'], 1, 'Welding distorts; machine critical features afterwards.'),
    ],
  ),
  Lesson(
    moduleId: 'md-03',
    title: 'Machining processes',
    intro: 'Machining removes material with a cutting tool to make accurate shapes. Knowing how each machine works lets you design parts that are cheap to make.',
    diagram: 'machining',
    diagramCaption: 'Pick a process and watch which part moves: the job or the tool.',
    sections: [
      LessonSection('Turning (lathe / CNC turning)', 'The part spins, a single-point tool moves along it. For round parts: shafts, pins, bushes, pulleys. '
          'Typical tolerance ±0.01–0.02 mm; add chamfers and undercuts, avoid long thin shafts (L/D > 10 needs a tailstock or steady).', diagram: 'machining:turning'),
      LessonSection('Milling (VMC / HMC)', 'The tool spins, the part moves under it. For flat faces, pockets, slots and plates. '
          'Inside corners are always rounded by the cutter radius — give pockets a corner radius ≥ 1/3 depth. Keep pocket depth under 4 × cutter diameter.', diagram: 'machining:milling'),
      LessonSection('Drilling, reaming, tapping',
          'These are three different jobs done on a hole, usually one after another:\n'
          '- DRILLING makes a new hole in solid metal with a twist drill. It is fast, but the hole is not very exact: a little oversize, not perfectly round, with a rough wall.\n'
          '- REAMING makes an existing hole exact. A reamer is a tool with many straight edges that removes only a thin layer (about 0.1–0.3 mm), so the hole comes out at the exact size, round and smooth. Used for holes where a pin or shaft must fit precisely, for example dowel pin holes.\n'
          '- TAPPING cuts a screw thread inside a drilled hole, so that a bolt can be screwed into it. The tap is a hardened tool shaped like a screw with cutting edges.\n'
          '| | Drilling | Reaming | Tapping |\n'
          '| What it does | Makes the hole | Makes the hole exact | Cuts a thread in the hole |\n'
          '| Starts from | Solid metal | A drilled hole, slightly smaller | A drilled hole, smaller than the thread |\n'
          '| Tool | Twist drill | Reamer | Tap |\n'
          '| Accuracy | Rough (about ±0.1 mm) | Very exact (about 0.015 mm band for an Ø8 H7 hole) | Thread fits a standard bolt |\n'
          '| Example | Ø9 hole for an M8 bolt to pass through | Ø8 hole for a dowel pin | M8 thread for a bolt to screw into |\n'
          'So for a dowel hole you drill slightly undersize, then ream. For a threaded hole you drill the smaller "tap drill" size, then tap. A hole a bolt only passes through (a clearance hole) is just drilled.\n'
          'Use standard drill and thread sizes (M4, M5, M6, M8…). A thread length of about 1.5 × the diameter is enough. Study more has the tap drill table and a step-by-step drawing of tapping.',
          diagram: 'machining:drilling'),
      LessonSection('Grinding', 'An abrasive wheel for very fine finish and tight tolerance (±0.002–0.005 mm), and for hardened parts. Expensive — use only where needed.', diagram: 'machining:grinding'),
      LessonSection('Surface finish', 'Ra 3.2 µm is normal machining, Ra 1.6 for fits and sealing faces, Ra 0.8 or finer for bearing seats and sliding surfaces (often ground).'),
    ],
    quiz: [
      QuizQuestion('A shaft with steps and grooves is made mainly by…', ['Milling', 'Turning', 'Laser cutting'], 1, 'Round parts are turned.'),
      QuizQuestion('Why must a milled pocket have rounded inside corners?', ['For looks', 'The cutter is round', 'To reduce weight'], 1, 'A rotating end mill cannot cut a sharp inside corner.'),
    ],
  ),
  Lesson(
    moduleId: 'md-04',
    title: 'Laser, plasma and waterjet cutting',
    intro: 'Profile cutting machines follow a DXF outline to cut flat parts from sheet and plate — fast, accurate and needing no tooling.',
    diagram: 'laser',
    diagramCaption: 'The cutting head follows the DXF contour, piercing first, then cutting.',
    sections: [
      LessonSection('Fibre laser', 'Most common for MS, SS and aluminium up to about 20–25 mm. Accuracy ±0.1 mm, narrow kerf (≈0.2–0.4 mm). '
          'Best for brackets, guards, gussets and sheet-metal flat patterns.', diagram: 'laser', caption: 'Holes first, outer profile last, so the part does not move while it is cut.'),
      LessonSection('Plasma', 'Cheaper for thick mild steel (10–50 mm). Rougher edge, slight bevel, larger kerf. Fine for base plates that are machined later.'),
      LessonSection('Waterjet', 'Cuts almost anything — steel, stone, glass, rubber, plastics — with no heat-affected zone. Slower and costlier.'),
      LessonSection('Which one to choose',
          'Choose by material, thickness, edge quality and cost:\n'
          '| | Fibre laser | Plasma | Waterjet |\n'
          '| Materials | MS, SS, aluminium, brass | Only metals (MS, SS, Al) | Almost anything: metal, stone, glass, rubber, plastic |\n'
          '| Best thickness | 0.5–20 mm | 6–50 mm | Any, even 100 mm+ |\n'
          '| Accuracy | ±0.05–0.1 mm | ±0.5–1 mm | ±0.1–0.2 mm |\n'
          '| Edge | Clean and square | Rough, slight bevel, dross | Smooth, slight taper |\n'
          '| Heat-affected zone | Small | Large | None |\n'
          '| Speed on thin steel | Fastest | Fast | Slow |\n'
          '| Cost per metre of cut | Lowest on thin sheet | Lowest on thick MS | Highest, often 3–5× laser |\n'
          'For mild steel plate above about 50 mm, oxy-fuel (gas) cutting is the cheapest of all, but slow and rough.'),
      LessonSection('When to use which, and why',
          '- Fibre laser: brackets, guards, covers, sheet-metal flat patterns and anything with small holes or fine detail. '
          'Why: the beam is focused to a tiny spot, so the kerf is narrow and holes come out round and accurate. The edge is ready for bending, welding or powder coating. '
          'Nitrogen assist gas gives a bright, oxide-free edge on SS; oxygen cuts thicker MS faster.\n'
          '- Plasma: thick MS base plates, gussets and parts that will be welded or machined anyway. '
          'Why: the machine costs a fraction of a laser and the running cost is low, and the arc cuts thick steel quickly. '
          'But the edge has a 1–3° bevel, some dross and a hardened layer, so holes for bolts are usually drilled afterwards.\n'
          '- Waterjet: heat-sensitive or non-metal material, such as hardened tool steel, titanium, rubber gaskets, glass, stone and composites, or very thick parts. '
          'Why: it cuts cold, so there is no heat-affected zone, no hardening and no distortion. '
          'It costs the most because it is slow and uses abrasive garnet sand (about 0.3–0.5 kg per minute) and a high-pressure pump that needs regular maintenance.'),
      LessonSection('How cutting is priced',
          'Most job shops price a laser or plasma part by its total cutting length and the number of pierces (every hole and every start point), '
          'plus the material. Rates per metre rise with thickness and are higher for SS and aluminium than for MS, so always ask the vendor for their rate card.\n'
          'Example with assumed rates (₹20 per metre and ₹2 per pierce, 5 mm MS): a 300 × 200 mm plate with four Ø12 holes. '
          'Cut length = 1.0 m outline + 4 × π × 0.012 = 1.15 m; pierces = 4 holes + 1 outline = 5. Cost = 1.15 × 20 + 5 × 2 = ₹33, plus the steel.\n'
          'To cut the cost: fewer and larger holes, parts nested close on standard sheet sizes, shared (common-line) edges, and no tighter tolerance than needed.',
          formulas: [
            'Cost = L(cut) × rate + n(pierce) × rate(pierce) + material | Cost = price of the part (₹); L(cut) = total cutting length (m); '
                'rate = price per metre for that material and thickness (₹/m); n(pierce) = number of pierces: holes and start points; '
                'rate(pierce) = price per pierce (₹); material = cost of the sheet used by the part (₹)',
          ]),
      LessonSection('What a DXF file is',
          'Every profile-cutting machine is fed a drawing, and that drawing is almost always a DXF file. DXF (Drawing Exchange Format, made by Autodesk) is a simple 2D file that holds only geometry: lines, arcs and circles at their true size. Almost every CAD program can save one and every laser, plasma and waterjet machine can read one.\n'
          'The machine\'s software (CAM) reads the outline, adds the lead-ins and the cutting order, and nests many parts on one sheet. So the DXF must contain the cut shape and nothing else on the cut layer.\n'
          'The lines are sorted into LAYERS, like transparent sheets laid on top of each other: one for cutting, one for bend lines, one for notes. Step through them below, then read the rules.',
          diagram: 'dxf',
          caption: 'One DXF, three layers. Only the CUT layer is cut.'),
      LessonSection('DXF rules', 'Draw at 1:1 in mm with closed contours, no duplicate lines, no text or dimensions on the cut layer. '
          'Smallest hole ≈ material thickness. Keep slots and tabs ≥ 1 × thickness wide. Add bend lines on a separate layer.'),
    ],
    quiz: [
      QuizQuestion('Which process gives no heat-affected zone?', ['Laser', 'Plasma', 'Waterjet'], 2, 'Waterjet cuts cold.'),
      QuizQuestion('Smallest hole you can reliably laser cut in 6 mm steel is about…', ['1 mm', '6 mm', '20 mm'], 1, 'Rule of thumb: hole ≥ material thickness.'),
    ],
  ),
  Lesson(
    moduleId: 'md-05',
    title: 'Engineering drawings and views',
    intro: 'A drawing is the contract between the designer and the workshop. Whatever it says is what gets made, and whatever it leaves out is guessed. Every drawing answers four questions: what shape (views), what size (dimensions), how accurate (tolerances) and from what (material, finish).\n'
          'First look at a complete sample drawing below, then learn each part of it in turn.',
    diagram: 'drawing-sample',
    diagramCaption: 'Start here: one complete drawing. Tap Next to meet each part of it; the sections below explain each one in detail.',
    sections: [
      LessonSection('Orthographic projection', 'The part is drawn from the front, top and side, each view flat-on. '
          'India and Europe use First-angle projection (top view BELOW the front view, right side view on the LEFT); USA uses Third-angle. '
          'The projection symbol in the title block tells you which.', diagram: 'views:first', caption: 'First angle: top view below, left view on the right.'),
      LessonSection('Other views',
          'Three views are not always enough. Four other kinds of view are used:\n'
          '| View | What it shows | When to use it |\n'
          '| Section view | The part cut open; cut metal is hatched | Inside features: bores, grooves, wall thickness |\n'
          '| Detail view | A small area enlarged, e.g. scale 5:1 | Small grooves, undercuts, chamfers |\n'
          '| Auxiliary view | A face seen square-on | Faces at an angle, so their true shape shows |\n'
          '| Isometric view | A 3D picture | Helps understanding; never dimensioned |\n'
          'The section view is the most important. Compare the two below: the outside view hides the bore behind dashed lines, the section shows it clearly.',
          diagram: 'section-view',
          caption: 'Switch between the outside view and section A–A.'),
      LessonSection('Title block', 'Part name and number, material, finish, scale, projection, general tolerance (ISO 2768-m), units (mm), '
          'revision, drawn/checked/approved names and dates.'),
      LessonSection('Line types', 'Thick continuous: visible edges. Thin dashed: hidden edges. Thin chain: centre lines and axes. Thin continuous: dimensions and hatching.'),
      LessonSection('Third-angle projection', 'Used in the USA and by many US customers. The top view goes ABOVE the front view and the right view goes on the RIGHT — each view sits on the side it is seen from. Always check the projection symbol before reading a drawing.', diagram: 'views:third', caption: 'Third angle: top view above, right view on the right.'),
    ],
    quiz: [
      QuizQuestion('In first-angle projection the top view is placed…', ['Above the front view', 'Below the front view', 'To the right'], 1,
          'First-angle: top view below, left view on the right side, right view on the left.'),
      QuizQuestion('Which view shows hidden inside features clearly?', ['Isometric', 'Section view', 'Top view'], 1, 'A section cuts the part open.'),
    ],
  ),
  Lesson(
    moduleId: 'md-06',
    title: 'Dimensions, tolerances and fits',
    intro: 'No part is made exactly to size. A tolerance says how much variation is allowed. A fit says how a shaft and hole go together: loose, snug or pressed.',
    diagram: 'fits:zones',
    diagramCaption: 'First learn to read this picture: tap steps 1 to 4. Every fit in this chapter is drawn this way.',
    sections: [
      LessonSection('How to read the fit diagram',
          'The picture at the top of this lesson (steps 1 to 4) is how every fit is drawn. Learn to read it first; then tolerances and fits become easy.\n'
          '- Zero line: the black horizontal line is the basic size, for example Ø20.000 mm.\n'
          '- Up and down: above the line means bigger than the basic size, below means smaller. The scale is thousandths of a millimetre (µm), hugely enlarged.\n'
          '- A box is a tolerance zone: a good part may have any size inside it. The height of the box is the tolerance.\n'
          '- Colours: blue box = hole, yellow box = shaft.\n'
          '- Letter and number: the letter (H, g, k, p) sets how far the box sits from the zero line; the number (6, 7) sets how tall the box is.\n'
          'Read the fit by comparing the two boxes:\n'
          '| Position of the boxes | Fit | What happens |\n'
          '| Shaft box fully below the hole box | Clearance | Always a gap: it slides |\n'
          '| Boxes overlap | Transition | A tiny gap or a tiny squeeze |\n'
          '| Shaft box fully above the hole box | Interference | Always a squeeze: press it in |',
          diagram: 'fits', caption: 'Now the same idea on real parts: pick a fit and watch the gap or the squeeze.'),
      LessonSection('Dimensioning rules', 'Rules every drawing should follow:\n'
          '- Dimension from the functional datums (the faces that locate the part).\n'
          '- Never close a chain of dimensions: leave one dimension out, or the tolerances fight each other.\n'
          '- Do not dimension to hidden lines.\n'
          '- Give each feature only once.\n'
          'General tolerance: put it in the title block, for example ISO 2768-m (for example ±0.2 mm for sizes over 6 up to 30 mm).'),
      LessonSection('ISO 286 fits', 'How a fit is written:\n'
          '- Letters: capital letter = hole, small letter = shaft.\n'
          '- Number: the tolerance grade. A smaller number is a tighter tolerance.\n'
          '- Hole basis: the hole is kept at H7 and only the shaft letter changes. This is the usual system.\n'
          'The four fits you will use most:\n'
          '| Fit | Type | Typical use |\n'
          '| H7/g6 | Sliding clearance | Guide pins, sliding gears |\n'
          '| H7/h6 | Close clearance, by hand | Locating parts that must come apart |\n'
          '| H7/k6 | Transition, light press | Bearing inner rings, couplings |\n'
          '| H7/p6 | Interference, press fit | Bushes, gears and hubs pressed on shafts |\n'
          'Dowel pins are different: they are ground to m6 and pressed into H7 holes (ISO 8734, MISUMI dowels).'),
      LessonSection('Worked example', 'Find the gap for Ø20 H7/g6.\n'
          '1. Hole Ø20 H7: +0.000 / +0.021, so 20.000 to 20.021 mm.\n'
          '2. Shaft Ø20 g6: −0.007 / −0.020, so 19.980 to 19.993 mm.\n'
          '3. Smallest gap = smallest hole − biggest shaft = 20.000 − 19.993 = 0.007 mm.\n'
          '4. Biggest gap = biggest hole − smallest shaft = 20.021 − 19.980 = 0.041 mm.\n'
          'Result: always a gap of 0.007 to 0.041 mm, a smooth sliding fit.', diagram: 'fits:clearance', caption: 'H7/g6: always a small gap — it slides.'),
      LessonSection('Bearings', 'Rotating ring gets the interference fit: shaft k5/k6 for a rotating shaft, housing H7 for a fixed outer ring.', diagram: 'fits:interference', caption: 'Interference: the shaft is bigger than the hole and must be pressed in.'),
      LessonSection('Transition fits', 'H7/k6 and H7/n6 can give a tiny gap or a tiny squeeze depending on where in the tolerance each part ends up. Parts go together with a light tap or a small press — used for gear hubs with keys, couplings and locating pins.', diagram: 'fits:transition', caption: 'Transition: sometimes a gap, sometimes a squeeze.'),
    ],
    quiz: [
      QuizQuestion('Which fit is a press fit?', ['H7/g6', 'H7/h6', 'H7/p6'], 2, 'p6 is above the H7 hole size: interference.'),
      QuizQuestion('A smaller tolerance grade number means…', ['Looser tolerance', 'Tighter tolerance', 'Bigger part'], 1, 'IT6 is tighter than IT7.'),
    ],
  ),
  Lesson(
    moduleId: 'md-07',
    title: 'GD&T part 1 — datums, frames, form and orientation',
    intro: 'GD&T (Geometric Dimensioning and Tolerancing, ISO 1101 / ASME Y14.5) is a language of symbols for saying how accurate a part\'s SHAPE, ORIENTATION and POSITION must be, not only its size. With it, the designer, the machinist and the inspector read one drawing the same way.\n'
          'We build it up from the ground: first the basic ideas (feature, tolerance zone, datum, frame), then why ± sizes are not enough, then datums and the frame, and then the seven form and orientation symbols one by one.',
    sections: [
      LessonSection('The building blocks of GD&T',
          'Four ideas carry the whole of GD&T. Learn them first and every symbol becomes easy.\n'
          '1. FEATURE: one surface or one size feature of a part, such as a face, a hole, a pin or a slot. Every GD&T rule controls one feature.\n'
          '2. TOLERANCE ZONE: the space the real feature must stay inside, such as two parallel lines 0.05 apart, or a small cylinder Ø0.1 around the true hole centre. If every point of the feature is inside the zone, the part is good.\n'
          '3. DATUM: a reference face or axis that measurements start from, marked A, B, C on the drawing. It is the face the part sits on in the machine.\n'
          '4. FEATURE CONTROL FRAME: the row of boxes that writes the rule: which symbol, how big the zone, and from which datums.\n'
          'Why use GD&T at all? A ± size says how big; it cannot say how flat, how square, or exactly where. GD&T says it in one small frame, the same way all over the world, and tells the inspector how to check it.\n'
          'The 14 symbols fall into five families:\n'
          '| Family | Symbols | Datum needed? |\n'
          '| Form | Straightness, flatness, circularity, cylindricity | Never |\n'
          '| Orientation | Perpendicularity, parallelism, angularity | Always |\n'
          '| Location | Position, concentricity, symmetry | Always |\n'
          '| Profile | Profile of a line, profile of a surface | Sometimes |\n'
          '| Runout | Circular runout, total runout | Always |\n'
          'This chapter covers form and orientation; part 2 covers the rest. Step through all 14 symbols in the animation below.',
          diagram: 'gdt',
          caption: 'Tap Next to walk through all 14 symbols. Each one shows its frame and its tolerance zone.'),
      LessonSection('Why ± dimensions are not enough', 'A ± tolerance only controls size. A plate can be 10 ± 0.1 thick everywhere and still be bent like a banana, and a hole can be ± in X and Y but land in a square zone that rejects good parts. GD&T adds the missing rules: how flat, how square, how round and exactly where.'),
      LessonSection('Datums A, B, C — the 3-2-1 rule', 'Datums are the reference surfaces the part is located on, chosen from the faces that locate it in the assembly. Primary A: the part rests on it at 3 points (a plane). Secondary B: pushed against it at 2 points. Tertiary C: against 1 point. 3 + 2 + 1 locks all 6 degrees of freedom, exactly like a fixture. On the drawing a datum is a letter in a box joined to a filled triangle on the surface.', diagram: 'gdt:datum', caption: 'The part slides onto 3, then 2, then 1 locating points.'),
      LessonSection('Reading the feature control frame',
          'The frame is a row of boxes read from left to right, like a sentence: [symbol | tolerance | modifier | datum A | datum B | datum C].\n'
          '- Symbol: WHAT is controlled (flatness, position…).\n'
          '- Tolerance: HOW MUCH. Ø in front means a round (cylindrical) zone; no Ø means a band between two parallel lines or planes.\n'
          '- Modifier: such as (M), maximum material condition (part 2).\n'
          '- Datums: FROM WHERE, in order of importance.\n'
          'Example: [position | Ø0.1 | A | B | C] = the hole axis must be inside a Ø0.1 cylinder at the exact boxed (basic) distances from A, B and C.\n'
          'Form symbols never have datums; orientation, location and runout always do; profile may or may not.',
          diagram: 'gdt-frame',
          caption: 'Tap Next to read each box of the frame.'),
      LessonSection('Straightness (form)', 'Each line element of a surface (or the axis of a pin) must lie between two parallel lines t apart. Used for long shafts, pins and guide rods. With Ø in front it controls the axis and allows a bent pin to still fit a hole.', diagram: 'gdt:straightness'),
      LessonSection('Flatness (form)', 'The whole surface must lie between two parallel planes t apart. No datum — it controls the face on its own. Used on mounting faces of linear guides, sealing faces and machine bases. Typical: 0.02–0.05 mm on machined faces.', diagram: 'gdt:flatness'),
      LessonSection('Circularity / roundness (form)', 'Every cross-section must lie between two concentric circles t apart (on radius). An oval or lobed shaft fails. Checked on a roundness tester, or by rotating in a V-block. It does not control taper along the length.', diagram: 'gdt:circularity'),
      LessonSection('Cylindricity (form)', 'The whole surface must lie between two coaxial cylinders t apart. It combines roundness, straightness and taper in one control. Used on bearing seats, hydraulic piston rods and precision bores.', diagram: 'gdt:cylindricity'),
      LessonSection('Perpendicularity (orientation)', 'A surface or axis must lie in a zone exactly 90° to a datum. Example: a bracket wall perpendicular within 0.05 to base A, so a motor bolted to it is square to the machine. With Ø it controls a pin or hole axis.', diagram: 'gdt:perpendicularity'),
      LessonSection('Parallelism (orientation)', 'A surface must lie between two planes t apart that are parallel to the datum. It controls tilt and waviness, but not the distance — the size tolerance does that. Used for guide rail mounting faces and spacer plates.', diagram: 'gdt:parallelism'),
      LessonSection('Angularity (orientation)', 'A surface at any angle other than 90° must lie between two planes t apart at the exact (boxed, basic) angle to the datum. Used for chamfered seats, wedges and inclined mounting faces.', diagram: 'gdt:angularity'),
    ],
    stepsTitle: 'How to read any GD&T callout',
    steps: [
      'Look at the symbol: which family (form, orientation, location, profile, runout)?',
      'Look for Ø: round zone (axis) or two planes/lines (surface)?',
      'Read the tolerance value and any modifier such as (M).',
      'Find the datums in order: A is located first, then B, then C.',
      'Picture the zone, then ask: does every point of the feature fit inside it?',
    ],
    quiz: [
      QuizQuestion('Which control needs no datum?', ['Perpendicularity', 'Flatness', 'Parallelism'], 1, 'Form controls (straightness, flatness, circularity, cylindricity) never use a datum.'),
      QuizQuestion('The primary datum is contacted at…', ['1 point', '2 points', '3 points'], 2, '3-2-1: primary 3, secondary 2, tertiary 1.'),
      QuizQuestion('Parallelism 0.05 to A controls…', ['The height of the face', 'The tilt and waviness of the face', 'The roundness'], 1,
          'Parallelism is orientation only; the height comes from the size tolerance.'),
      QuizQuestion('Cylindricity combines…', ['Roundness, straightness and taper', 'Position and size', 'Flatness and parallelism'], 0,
          'It controls the whole cylindrical surface between two coaxial cylinders.'),
    ],
  ),
  Lesson(
    moduleId: 'md-10',
    title: 'GD&T part 2 — location, profile, runout and MMC',
    intro: 'The second half of the 14 symbols: where features are (position, concentricity, symmetry), complex shapes (profile of a line and of a surface) '
        'and spinning parts (circular and total runout). Then the (M) modifier that gives bonus tolerance and lets you use simple go gauges.',
    diagram: 'gdt:position',
    diagramCaption: 'Position: the hole centre (red) must stay inside the green zone at the boxed distances from the datums.',
    sections: [
      LessonSection('Position (location)', 'The most used GD&T symbol. The axis of a hole or pin must lie inside a zone (usually a Ø cylinder) centred at the TRUE position, set by basic (boxed) dimensions from the datums. Basic dimensions have no ± — all the allowed error is in the position tolerance.', diagram: 'gdt:position'),
      LessonSection('Why a round zone is better', 'A ±0.05 tolerance in X and Y gives a 0.1 × 0.1 square zone. Its corners are 0.071 from the centre, so a round Ø0.14 zone would accept every square-zone part and more: the round zone has 57 % more area. More good parts pass, and the hole still fits.'),
      LessonSection('Concentricity (location)', 'The median points of a feature must lie inside a Ø zone around the datum axis. Hard to measure, so ASME Y14.5-2018 removed it — ISO 1101 still has it. In practice use position (for fits) or runout (for spinning parts) instead.', diagram: 'gdt:concentricity'),
      LessonSection('Symmetry (location)', 'The centre plane of a slot or tab must lie between two planes t apart, centred on the datum plane. Also removed from ASME 2018; use position with no Ø instead. Used for keyways and centred slots.', diagram: 'gdt:symmetry'),
      LessonSection('Profile of a line', 'Each cross-section of a curved edge must lie inside a band t wide around the true shape from CAD. Used for cam profiles, aerofoil sections and extrusion outlines.', diagram: 'gdt:line-profile'),
      LessonSection('Profile of a surface', 'The whole surface must lie inside a 3D shell t thick around the true shape. With datums it controls size, form, orientation and location together — the most powerful symbol. Very common on laser-cut and sheet-metal parts: "profile 0.5 A B C" on all outer edges.', diagram: 'gdt:surface-profile'),
      LessonSection('Circular runout', 'Spin the part on its datum axis (between centres or in V-blocks) with a dial indicator on the surface. At each cross-section the needle may move at most t (full indicator movement, FIM). It catches wobble and out-of-round together. Used on pulleys, gear seats and shafts.', diagram: 'gdt:circular-runout'),
      LessonSection('Total runout', 'As circular runout, but the indicator slides along the whole surface while the part spins: the total needle movement must stay within t. It also catches taper and bend. Used on bearing journals and long rollers.', diagram: 'gdt:total-runout'),
      LessonSection('MMC, LMC and bonus tolerance', 'MMC (maximum material condition, an M in a circle) is the size with the most material: the SMALLEST hole or the BIGGEST pin. LMC (an L in a circle) is the opposite. RFS (no modifier) means the tolerance is the same at any size. With (M), the position tolerance applies at MMC; as the hole grows towards LMC, the extra size is added as BONUS tolerance. Example: hole Ø10.0–10.4, position Ø0.1 (M). At Ø10.0 the zone is Ø0.1; at Ø10.2 it is Ø0.3; at Ø10.4 it is Ø0.5.', diagram: 'gdt:mmc', caption: 'Slide the hole size: the allowed position zone grows with it.'),
      LessonSection('Virtual condition and go gauges', 'For a hole at MMC: virtual condition = MMC size − position tolerance = 10.0 − 0.1 = Ø9.9. A fixed Ø9.9 pin gauge on the true positions checks every hole at once: if it goes in, the part is good. This is why (M) is used for bolt and dowel clearance holes.'),
    ],
    stepsTitle: 'Picking the right control',
    steps: [
      'Bolt or dowel hole pattern → position Ø… (M) to A B C.',
      'Spinning part (pulley, shaft seat) → circular or total runout to the bearing axis.',
      'Laser-cut or complex outline → profile of a surface to A B C.',
      'Flat mounting face → flatness; square wall → perpendicularity.',
      'Everything else → the general tolerance in the title block (ISO 2768-mK or ISO 22081).',
    ],
    quiz: [
      QuizQuestion('Basic (boxed) dimensions have…', ['A ± tolerance', 'No tolerance of their own', 'Twice the general tolerance'], 1,
          'They give the exact true position; the error allowed is in the frame.'),
      QuizQuestion('Hole Ø10.0–10.4, position Ø0.1 (M). Made at Ø10.3, the position zone is…', ['Ø0.1', 'Ø0.4', 'Ø0.3'], 1,
          'Bonus = 10.3 − 10.0 = 0.3, so 0.1 + 0.3 = Ø0.4.'),
      QuizQuestion('Which symbol checks a shaft while it spins with an indicator sliding along it?', ['Circular runout', 'Total runout', 'Concentricity'], 1,
          'Total runout moves the indicator along the whole surface.'),
      QuizQuestion('ASME Y14.5-2018 removed…', ['Position and profile', 'Concentricity and symmetry', 'Flatness'], 1,
          'Use position or runout instead.'),
    ],
  ),
  Lesson(
    moduleId: 'md-08',
    title: 'Surface and heat treatment',
    intro: 'Treatments protect parts from rust and wear, or make them harder. Always write the treatment, thickness and colour on the drawing.',
    sections: [
      LessonSection('For steel parts',
          'Steel rusts, so almost every steel part gets a coating. Choose by what the part must survive and how precise it is:\n'
          '| Treatment | Thickness | Gives | Typical use |\n'
          '| Zinc plating (clear, yellow or black passivation) | 8–12 µm | Cheap rust protection | Screws, small brackets |\n'
          '| Chemical blackening | about 1 µm | Looks, needs oil; little protection | Tooling, inside parts |\n'
          '| Electroless nickel (ENP) | 10–25 µm, even all over | Rust and wear resistance | Precision parts, bores |\n'
          '| Hard chrome | 20–50 µm | Very hard and smooth | Piston rods, rollers |\n'
          '| Powder coating | 60–100 µm | Tough coloured finish | Frames, guards, covers |\n'
          '| Paint (primer + PU) | 80–120 µm | Coloured finish, repairable | Large welded frames |\n'
          'Write the colour as a RAL number, for example RAL 7035 (light grey). Mask threads and bores, or allow for the coating thickness.'),
      LessonSection('For aluminium',
          'Aluminium does not rust like steel, but it scratches and stains. It is anodised: an electric process grows a hard oxide layer out of the metal itself.\n'
          '| Treatment | Thickness | Gives | Typical use |\n'
          '| Clear or coloured anodising | 10–25 µm | Corrosion and scratch resistance | Plates, covers, profiles |\n'
          '| Hard anodising | 25–50 µm | Wear resistance | Sliding parts, pistons |\n'
          '| Chromate / Alodine | under 1 µm | Conducts electricity, paint base | Electrical earthing faces |\n'
          'Anodising grows the part slightly (about half the layer outwards): mask precise bores or allow for it.'),
      LessonSection('Heat treatment',
          'Heat treatment changes the hardness and toughness of steel by heating and cooling it in a controlled way.\n'
          '| Treatment | Steel | Hardness | What it gives | Typical use |\n'
          '| Hardening and tempering | EN19 (42CrMo4), EN24 | 28–35 HRC | Strong and tough right through | Shafts, highly loaded pins |\n'
          '| Induction hardening | EN8 (C45), EN9 | 50–55 HRC surface | Hard skin, tough core | Shaft journals, gear teeth |\n'
          '| Case carburising | EN353, 20MnCr5 | 58–62 HRC surface | Very hard skin, tough core | Gears, pins, cams |\n'
          '| Nitriding | EN41B, 42CrMo4 | 60–70 HRC, thin layer | Hard surface, very little distortion | Precision parts, dies |\n'
          '| Through hardening | EN31, D2 | 58–62 HRC | Hard all through | Wear plates, bushes |\n'
          'Hardening distorts the part slightly, so parts that need tight tolerances are ground AFTER heat treatment.'),
    ],
    quiz: [
      QuizQuestion('Best finish for a machined aluminium plate?', ['Zinc plating', 'Anodising', 'Hard chrome'], 1, 'Aluminium is anodised.'),
      QuizQuestion('Induction hardening gives…', ['Hard surface, tough core', 'Soft surface', 'Rust protection only'], 0, 'Only the surface layer is hardened.'),
    ],
  ),
  Lesson(
    moduleId: 'md-09',
    title: 'Design for manufacture and standard parts',
    intro: 'The cheapest part is the one you do not make. Good designs use standard bought-out parts (BOPs), fewer custom parts and simple processes.',
    sections: [
      LessonSection('Use standard parts first', 'Shafts, bearings and housings, linear guides, ball screws, couplings, pulleys, sprockets, locating pins, '
          'levelling feet and fasteners are all catalogue items (MISUMI, SKF, HIWIN, SMC, Festo…). Size by calculation, choose from the catalogue, '
          'then design your custom parts around their mounting holes.'),
      LessonSection('Fewer parts (DFMA)', 'For each part ask: does it move relative to others? Must it be a different material? Must it come apart for service? '
          'If all three are "no", combine it with a neighbour. Use one screw size across the machine where possible.'),
      LessonSection('Easy to make', 'Prefer laser-cut + bent sheet over welded and machined blocks. Use standard stock sizes, standard drill and thread sizes, '
          'and the loosest tolerance that works. Make parts symmetric or impossible to fit the wrong way.'),
      LessonSection('Easy to assemble and service', 'Assemble from the top on a base part, give tool access, and make wear parts (belts, bearings) replaceable without stripping the machine.'),
    ],
    stepsTitle: 'Before you release a drawing',
    steps: [
      'Can this be a catalogue part instead?',
      'Is every tolerance really needed? Loosen the rest to ISO 2768-m.',
      'Is the material a common stock size?',
      'Can the workshop make and measure it with normal tools?',
      'Is the finish written (and masked where it matters)?',
    ],
    quiz: [
      QuizQuestion('First question for any new part?', ['Which colour?', 'Can I buy it as a standard part?', 'How heavy is it?'], 1, 'Standard parts are cheaper, faster and proven.'),
      QuizQuestion('Two parts do not move relative to each other, are the same material and never come apart. You should…', ['Keep them separate', 'Consider combining them', 'Weld them always'], 1,
          'That is the DFMA functional test — candidates to combine.'),
    ],
  ),
];
