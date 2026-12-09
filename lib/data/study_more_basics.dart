import 'modules.dart';

/// "Study more" pages for the basic mechanics lessons: a deeper, B.Tech-level explanation of each subtopic.
/// Keyed `'moduleId|section heading'`; the heading must match the lesson section exactly (checked by a test).
/// Formulas use the FormulaBox format: 'formula | symbol = meaning; symbol = meaning'.
const studyMoreBasics = <String, List<LessonSection>>{
  // =========================================================================================== 01 Force, mass, Newton
  'mb-01|What is a force?': [
    LessonSection('Scalars and vectors',
        'Every quantity in mechanics is one of two kinds.\n'
        'A scalar has only a size (magnitude) and a unit. Mass 20 kg, time 5 s, temperature 40 °C, energy 300 J. '
        'Scalars add like ordinary numbers: 40 kg + 30 kg is always 70 kg.\n'
        'A vector has a size and a direction. Force, velocity, acceleration and displacement are vectors. "50 N" alone is not enough; '
        'you must say "50 N to the right" or "50 N at 30° above the horizontal". On paper a vector is drawn as an arrow: '
        'its length shows the size and the arrow head shows the direction. In books it is printed in bold (F) or with an arrow over it.\n'
        '| Quantity | Scalar or vector | Example |\n'
        '| Mass | Scalar | 20 kg |\n'
        '| Time | Scalar | 5 s |\n'
        '| Distance | Scalar | 3 m travelled |\n'
        '| Speed | Scalar | 2 m/s |\n'
        '| Energy, work | Scalar | 300 J |\n'
        '| Displacement | Vector | 3 m to the left |\n'
        '| Velocity | Vector | 2 m/s upwards |\n'
        '| Acceleration | Vector | 9.81 m/s² downwards |\n'
        '| Force, weight | Vector | 196 N downwards |\n'
        '| Torque | Vector | 30 N·m clockwise |\n'
        'Distance and speed are scalars; displacement and velocity are the same ideas with a direction added. '
        'A conveyor that runs 5 m forward and 5 m back has travelled a distance of 10 m, but its displacement is 0.\n'
        'Because vectors have a direction, they do not add like numbers. Use the slider: 40 N and 30 N give 70 N only when they point the same way, '
        '50 N at right angles and 10 N when they are opposite.',
        diagram: 'vector:add',
        formulas: [
          'R = √(F₁² + F₂² + 2 × F₁ × F₂ × cos φ) | R = resultant of the two forces (N); F₁, F₂ = the two forces (N); φ (phi) = angle between them',
        ]),
    LessonSection('A force is a vector',
        'A force is fully described by three things: its size (magnitude, in N), its direction, and its point of application. '
        'The straight line through the point of application in the direction of the force is its line of action.\n'
        'Because a force has a direction, two forces cannot simply be added as numbers. A 3 N force and a 4 N force can give anything from 1 N '
        '(opposite directions) to 7 N (same direction). At right angles they give 5 N.\n'
        'In calculations we split every force into components along chosen axes, usually horizontal (x) and vertical (y).\n'
        'Example: a belt pulls a roller with 500 N at 30° above the horizontal. Fx = 500 × cos 30° = 433 N, Fy = 500 × sin 30° = 250 N.',
        formulas: [
          'Fx = F × cos θ | Fx = horizontal component (N); F = the force (N); θ (theta) = angle of the force from the horizontal',
          'Fy = F × sin θ | Fy = vertical component (N); F = the force (N); θ = angle from the horizontal',
        ],
        diagram: 'vector:components'),
    LessonSection('Adding forces: the resultant',
        'The resultant R is the single force that has the same effect as all the forces together. '
        'To find it, add all x-components, add all y-components, then combine them.\n'
        'Graphically the same result comes from the parallelogram law (two forces) or the force polygon (many forces drawn head to tail).\n'
        'Example: 300 N acting along x and 400 N acting along y. R = √(300² + 400²) = 500 N, at θ = tan⁻¹(400 ÷ 300) = 53.1° from x.',
        formulas: [
          'R = √((ΣFx)² + (ΣFy)²) | R = resultant force (N); ΣFx = sum of all x-components (N); ΣFy = sum of all y-components (N)',
          'θ = tan⁻¹(ΣFy ÷ ΣFx) | θ = direction of the resultant, measured from the x-axis',
        ],
        diagram: 'vector:add', caption: 'Change the two forces and their angle: the resultant is the diagonal.'),
    LessonSection('Kinds of forces in a machine',
        'Contact forces act where two parts touch: the normal reaction (always at right angles to the surface), friction (along the surface), '
        'the push of a cylinder rod, and tension in belts, ropes and chains (always pulling, along the belt).\n'
        'Body forces act on every particle of the part without contact: gravity (weight) and magnetic force.\n'
        'Spring forces grow with deflection (Hooke\'s law). A spring with rate 20 N/mm compressed by 15 mm pushes with 300 N.\n'
        'Point loads act at one spot (a bolt, a wheel); distributed loads are spread over a length or an area (a stack of sheets on a table, '
        'air pressure on a piston) and are given in N/m or N/m². For statics, a uniform distributed load can be replaced by one resultant at its centre.',
        formulas: [
          'F = k × x | F = spring force (N); k = spring rate (N/mm); x = compression or extension (mm)',
          'F(total) = w × L | F(total) = resultant of a uniform distributed load (N); w = load per metre (N/m); L = loaded length (m); It acts at the middle of L',
        ]),
    LessonSection('Line of action and moving a force',
        'For a rigid body, a force can be slid anywhere along its own line of action without changing its effect (the principle of transmissibility). '
        'Pushing a trolley from behind or pulling it from the front along the same line gives the same motion.\n'
        'Moving a force sideways is different: it is equal to the same force on the new line plus a couple (a turning moment) M = F × d, '
        'where d is the sideways distance. This is why a load that does not pass through the centre of a bolt group also twists the joint, '
        'and why a cylinder mounted off the centre of a slide makes it jam. Torque and moments are covered in detail in module 3.',
        formulas: ['M = F × d | M = the extra moment created by moving the force (N·m); F = force (N); d = sideways distance the force was moved (m)']),
    LessonSection('Rigid and deformable bodies',
        'In statics and dynamics (modules 1 to 5) we treat parts as rigid: they do not change shape, so only the forces and their lines of action matter.\n'
        'In reality every part deforms a little. When we need to know whether a part bends too much or breaks, we study it as a deformable body: '
        'stress, strain and stiffness (modules 6 and 7). Both views are used together in machine design: first find the forces with rigid-body statics, '
        'then check each part for stress and deflection.'),
  ],
  'mb-01|Units of mass and force': [
    LessonSection('SI base and derived units',
        'The SI system has seven base units; mechanics uses three of them: metre (m), kilogram (kg) and second (s).\n'
        'Every other mechanical unit is built from these: newton N = kg·m/s², pascal Pa = N/m², joule J = N·m, watt W = J/s.\n'
        'Prefixes scale a unit by powers of ten: k (kilo) = 10³, M (mega) = 10⁶, G (giga) = 10⁹, m (milli) = 10⁻³, µ (micro) = 10⁻⁶.\n'
        'Example: 1 MPa = 10⁶ Pa = 10⁶ N/m² = 1 N/mm², which is why stresses are usually given in N/mm² on drawings.',
        formulas: ['1 N = 1 kg·m/s² | N = newton; kg = kilogram; m = metre; s = second', '1 MPa = 1 N/mm² | MPa = megapascal; N/mm² = newton per square millimetre']),
    LessonSection('Mass and weight are different',
        'Mass is the amount of matter in a body and the measure of its inertia. It is a scalar, measured in kg, and it is the same everywhere.\n'
        'Weight is a force: the pull of gravity on that mass, W = m × g, measured in N. It depends on where the body is.\n'
        'A 10 kg part weighs 98.1 N on Earth and only 16.2 N on the Moon (g = 1.62 m/s²), but the force needed to accelerate it at 1 m/s² '
        'is 10 N in both places, because that depends on mass, not weight.\n'
        'A weighing scale actually measures force and converts it to kg using g = 9.81 m/s².'),
    LessonSection('Gravitational units: kgf and tonne-force',
        'Older catalogues and shop-floor talk often give forces in kgf ("kilo") or tf ("tonne"). 1 kgf is the weight of 1 kg: 9.81 N. 1 tf = 9.81 kN.\n'
        'Always convert to newtons before using a formula.\n'
        'Example: a hoist rated 2 t can lift a mass of 2000 kg; the force in its rope is 2000 × 9.81 = 19 620 N ≈ 19.6 kN (more while it accelerates upwards).\n'
        'Pressure is often given in kgf/cm²: 1 kgf/cm² = 0.0981 MPa ≈ 0.98 bar, so in practice 1 kgf/cm² ≈ 1 bar.',
        formulas: ['F(N) = F(kgf) × 9.81 | F(N) = force in newtons; F(kgf) = force in kilogram-force', '1 kgf/cm² ≈ 0.0981 MPa ≈ 1 bar']),
    LessonSection('Checking a formula with units',
        'Both sides of any correct equation must have the same units (dimensional homogeneity). Checking the units is the quickest way to catch a mistake.\n'
        'In dimensions, force is [M L T⁻²]: mass × length ÷ time².\n'
        'Example: is P = F × v right? N × m/s = (N·m)/s = J/s = W. Yes, it gives power.\n'
        'Example of a mistake: using mm in F = m × a. 10 kg × 2000 mm/s² would give 20 000, but the right answer is 10 × 2 m/s² = 20 N. '
        'Convert to base units (m, kg, s) first, or keep a consistent set such as N, mm and MPa.'),
    LessonSection('Common conversions',
        'You will meet imperial units in imported machines and American catalogues:\n'
        '| Imperial | Metric |\n'
        '| 1 inch | 25.4 mm |\n'
        '| 1 ft | 0.3048 m |\n'
        '| 1 lb (mass) | 0.4536 kg |\n'
        '| 1 lbf (force) | 4.448 N |\n'
        '| 1 psi | 6.895 kPa = 0.0689 bar |\n'
        '| 1 HP | 0.746 kW |\n'
        '| 1 lbf·ft (torque) | 1.356 N·m |\n'
        'Example: an air cylinder rated at 100 psi works at 100 × 0.0689 ≈ 6.9 bar.'),
  ],
  "mb-01|Newton's first law: inertia": [
    LessonSection('Statement and meaning',
        'A body stays at rest, or keeps moving at constant velocity in a straight line, unless an unbalanced external force acts on it.\n'
        'The law does two jobs. It defines force as the thing that changes motion, and it defines equilibrium: when the net force is zero, '
        'the body is either still (static equilibrium) or moving at constant velocity (dynamic equilibrium). A conveyor running at a steady speed '
        'is in equilibrium: the belt drive force exactly balances the friction and rolling resistance.\n'
        'The law holds in an inertial frame of reference: one that is not accelerating. The factory floor is close enough for all machine work.',
        formulas: ['ΣF = 0 ⇔ v = constant | ΣF = net external force (N); v = velocity (m/s); ⇔ = "if and only if"']),
    LessonSection('Inertia on a conveyor',
        'When a belt stops suddenly, a box on it wants to keep moving. Only friction between box and belt can slow it, and friction can give at most '
        'a = μ × g of deceleration. If the belt stops faster than that, the box slides.\n'
        'Example: μ = 0.3 gives at most 0.3 × 9.81 = 2.94 m/s². A belt at 1 m/s that stops in 0.1 s decelerates at 10 m/s², so the boxes slide. '
        'To keep them in place the stop must take at least 1 ÷ 2.94 = 0.34 s, or use a VFD ramp, cleats or side guides.',
        formulas: [
          'a(max) = μ × g | a(max) = largest acceleration friction alone can give the box (m/s²); μ = friction coefficient between box and belt; g = 9.81 m/s²',
          't(min) = v ÷ (μ × g) | t(min) = shortest stop time without sliding (s); v = belt speed (m/s)',
        ]),
    LessonSection("Inertia force: d'Alembert's principle",
        'Moving -m × a to the left side of Newton\'s second law gives ΣF − m × a = 0. The term −m × a can be treated as an extra force, the inertia force, '
        'acting opposite to the acceleration. Then a dynamics problem can be solved like a statics problem.\n'
        'Example: a gripper holds a 2 kg part on a carriage that accelerates at 5 m/s². The part "feels" an inertia force of 2 × 5 = 10 N backwards, '
        'so the gripper must hold at least 10 N along the motion, plus its weight of 19.6 N downwards. With rubber pads (μ = 0.5) on two fingers, '
        'the grip force needed is (10 + 19.6) ÷ (2 × 0.5) ≈ 30 N per finger before a safety factor.',
        formulas: ['F(inertia) = m × a | F(inertia) = inertia force, opposite to the acceleration (N); m = mass (kg); a = acceleration (m/s²)']),
    LessonSection('Momentum and impact',
        'Momentum is mass × velocity. The first law says momentum stays constant unless a force acts. Newton\'s second law can be written as '
        'force = rate of change of momentum, so the force needed to stop a body depends on how quickly it is stopped.\n'
        'Example: a 20 kg carriage at 1 m/s hits a hard stop and stops in 0.01 s: average force = 20 × 1 ÷ 0.01 = 2000 N. '
        'With a shock absorber that takes 0.1 s, the force drops to 200 N. That is why end stops have shock absorbers or cushioning.',
        formulas: [
          'p = m × v | p = momentum (kg·m/s); m = mass (kg); v = velocity (m/s)',
          'F(avg) = m × Δv ÷ Δt | F(avg) = average stopping force (N); Δv = change in velocity (m/s); Δt = time taken to stop (s)',
        ]),
  ],
  "mb-01|Newton's second law: F = m × a": [
    LessonSection('The general form',
        'Newton actually wrote that the net force equals the rate of change of momentum: F = d(m·v) ÷ dt. When the mass is constant (almost always in machines) '
        'this becomes F = m × a.\n'
        'It is a vector equation: the acceleration is in the direction of the net force. In practice we write it once for each axis.',
        formulas: [
          'F = d(m × v) ÷ dt | d( ) ÷ dt = rate of change with time; m = mass (kg); v = velocity (m/s)',
          'ΣFx = m × ax | ΣFx = sum of forces along x (N); ax = acceleration along x (m/s²)',
          'ΣFy = m × ay | ΣFy = sum of forces along y (N); ay = acceleration along y (m/s²)',
        ]),
    LessonSection('Solving a problem step by step',
        '1. Draw the free-body diagram of the moving part.\n'
        '2. Choose axes, one along the motion.\n'
        '3. Write ΣF = m × a for each axis.\n'
        '4. Add the extra relations you know: friction F = μ × N, a cable that does not stretch, a known acceleration.\n'
        '5. Solve, and check the units.\n'
        'Example: a 50 kg carriage on linear guides (μ = 0.01) must accelerate at 2 m/s². Along the motion: F − μ × m × g = m × a, '
        'so F = 50 × 2 + 0.01 × 50 × 9.81 = 100 + 4.9 = 104.9 N. Most of the force goes into acceleration, not friction.'),
    LessonSection('Lifts, hoists and vertical axes',
        'For a load hanging on a rope or a vertical axis, the rope tension changes with acceleration.\n'
        'Accelerating upwards (or slowing down while going down): T = m × (g + a). Accelerating downwards (or slowing down while going up): T = m × (g − a).\n'
        'Example: a 200 kg lift accelerating at 0.5 m/s². Going up: T = 200 × 10.31 = 2062 N. Going down: T = 200 × 9.31 = 1862 N. '
        'Standing still or moving at constant speed: T = 1962 N.\n'
        'The motor and the rope must be sized for the largest value, and the brake for stopping the load while it moves down.',
        formulas: [
          'T(up) = m × (g + a) | T(up) = rope tension while accelerating upwards (N); m = mass (kg); g = 9.81 m/s²; a = acceleration (m/s²)',
          'T(down) = m × (g − a) | T(down) = rope tension while accelerating downwards (N)',
        ]),
    LessonSection('Connected bodies and counterweights',
        'When two masses are joined by a rope over a pulley, they share the same acceleration. Writing F = m × a for each and adding the equations gives '
        'the acceleration of the system.\n'
        'Example: a 100 kg vertical carriage balanced by an 80 kg counterweight. If released, a = (100 − 80) × 9.81 ÷ (100 + 80) = 1.09 m/s². '
        'The motor only has to hold the 20 kg difference (196 N) instead of the full 981 N, but it still has to accelerate all 180 kg.',
        formulas: ['a = (m₁ − m₂) × g ÷ (m₁ + m₂) | a = acceleration of both masses (m/s²); m₁ = heavier mass (kg); m₂ = lighter mass (kg); g = 9.81 m/s²; Friction and pulley inertia ignored']),
    LessonSection('Impulse',
        'Multiplying F = m × a by time gives the impulse–momentum equation: F × t = m × Δv. It is useful when a force acts for a short, known time.\n'
        'Example: a pusher must throw a 0.5 kg packet sideways at 2 m/s within 0.05 s: average force = 0.5 × 2 ÷ 0.05 = 20 N.',
        formulas: ['F × t = m × Δv | F = average force (N); t = time the force acts (s); m = mass (kg); Δv = change in velocity (m/s)']),
  ],
  "mb-01|Newton's third law: action and reaction": [
    LessonSection('Action–reaction pairs',
        'Forces always come in pairs: if body A pushes body B, then B pushes A with a force of the same size, on the same line, in the opposite direction.\n'
        'The two forces of a pair act on different bodies, so they never cancel each other out on one body.\n'
        'Do not confuse a third-law pair with balanced forces. A box resting on a table has two forces on it: its weight (Earth pulls the box) and the normal '
        'force (table pushes the box). They balance, but they are not a pair. The pair of the weight is the box pulling the Earth; the pair of the normal force '
        'is the box pushing on the table.'),
    LessonSection('Supports and their reactions',
        'Every support pushes back on the part with reaction forces. The kind of support decides which reactions it can give:\n'
        '- Roller or sliding support: one force, at right angles to the surface.\n'
        '- Pin or hinge: two forces (x and y), no moment.\n'
        '- Fixed support (welded or rigidly bolted): two forces and a moment.\n'
        'In 2D we have three equilibrium equations, so a body with three unknown reactions can be solved with statics alone (statically determinate). '
        'More supports than needed (statically indeterminate) make the forces depend on stiffness and fitting errors: that is how rigid parts end up fighting each other.'),
    LessonSection('Internal force loops in machines',
        'In a press, the ram pushes the tool down with, say, 100 kN. By the third law the tool pushes the ram up with 100 kN. The force travels through the ram, '
        'the frame columns and the bed, and back into the workpiece. It is an internal loop: the floor still only carries the weight of the press.\n'
        'Short, stiff force loops give an accurate machine; a long loop (C-frame) opens up under load. This is a main idea in machine design.'),
    LessonSection('Reaction on mountings',
        'Every actuator pushes back on whatever holds it. A pneumatic cylinder that pushes a part with 1200 N pulls on its mounting bolts with 1200 N. '
        'A motor that delivers 50 N·m to a shaft applies 50 N·m in the opposite direction to its base: the torque arm or base bolts must carry it.\n'
        'Example: a gearmotor giving 180 N·m held by a torque arm with its bolt 0.15 m from the shaft centre: force on the bolt = 180 ÷ 0.15 = 1200 N.',
        formulas: ['F(arm) = T ÷ r | F(arm) = force on the torque-arm bolt (N); T = output torque (N·m); r = distance from shaft centre to the bolt (m)']),
  ],
  'mb-01|Weight': [
    LessonSection('Where g comes from',
        'Every two masses attract each other (Newton\'s law of gravitation). For a body on the Earth\'s surface this pull per kilogram is g = G × M ÷ R², '
        'about 9.81 m/s². It varies slightly, from 9.78 m/s² at the equator to 9.83 m/s² at the poles, and drops with height. Engineering uses 9.81 m/s² '
        '(sometimes 10 m/s² for a quick estimate).',
        formulas: [
          'F = G × m₁ × m₂ ÷ r² | F = attraction between two masses (N); G = 6.674 × 10⁻¹¹ N·m²/kg² (gravitational constant); m₁, m₂ = the masses (kg); r = distance between their centres (m)',
          'g = G × M ÷ R² | M = mass of the Earth (5.97 × 10²⁴ kg); R = radius of the Earth (6.37 × 10⁶ m)',
        ]),
    LessonSection('Centre of gravity',
        'The weight of a body acts at one point: its centre of gravity (CG). For a symmetric part of uniform material it is at the centre. '
        'For an assembly, take the weighted average of the CG positions of its parts.\n'
        'Example: a 40 kg motor at x = 0.2 m and a 60 kg gearbox at x = 0.7 m on the same base: x̄ = (40 × 0.2 + 60 × 0.7) ÷ 100 = 0.5 m. '
        'Lifting points should be placed so the CG lies between them.',
        formulas: ['x̄ = Σ(m × x) ÷ Σm | x̄ = position of the centre of gravity (m); m = mass of each part (kg); x = position of the CG of each part (m)']),
    LessonSection('Tipping and stability',
        'A free-standing machine tips over when the moment of a side force about the edge of its base is larger than the moment of its own weight about the same edge.\n'
        'Example: a 300 kg panel, base depth 0.6 m, so the CG is 0.3 m from the front edge. Someone pulls a door handle horizontally at 1.5 m height. '
        'It starts to tip when F × 1.5 > 300 × 9.81 × 0.3, that is F > 589 N. A tall, narrow machine also tips when it is accelerated on a trolley. '
        'Fix tall cabinets to the floor or wall.',
        formulas: ['F × h > W × b | F = side force (N); h = height of the side force (m); W = weight (N); b = horizontal distance from the CG to the tipping edge (m)']),
    LessonSection('Weight on a slope',
        'On an incline at angle θ the weight splits into a component along the slope, m × g × sin θ, which tries to slide the body down, and a component into the '
        'slope, m × g × cos θ, which presses it onto the surface and sets the friction. This is the basis of inclined conveyors and chutes (module 8).\n'
        'Example: 50 kg on a 15° incline: along the slope 50 × 9.81 × 0.259 = 127 N; into the slope 50 × 9.81 × 0.966 = 474 N.',
        formulas: [
          'F(along) = m × g × sin θ | F(along) = component of the weight along the slope (N); θ = slope angle',
          'N = m × g × cos θ | N = component pressing into the slope (N)',
        ]),
  ],
  'mb-01|Free-body diagram': [
    LessonSection('How to draw a correct free-body diagram',
        '1. Choose the body and draw it alone, cut free from everything it touches.\n'
        '2. Draw its weight at the centre of gravity, pointing down.\n'
        '3. At every point where it touched something, draw the force that thing applies: normal forces at right angles to the contact surface, '
        'friction along the surface against the (possible) sliding, cable and belt forces along the cable and pulling away from the body, '
        'and the reactions of each support (roller, pin or fixed).\n'
        '4. Add applied forces and moments (cylinder push, motor torque).\n'
        '5. Mark known values and give each unknown a symbol. If you do not know the direction of a reaction, guess; a negative answer means it points the other way.\n'
        'Show only forces acting on the body, never the forces the body applies to others.'),
    LessonSection('Equations of equilibrium',
        'For a body at rest (or at constant velocity) in a plane, three independent equations hold: the forces along x add to zero, the forces along y add to zero, '
        'and the moments about any point add to zero. So we can find at most three unknowns.\n'
        'Tip: take moments about the point where most of the unknown forces act. Their moments are zero there, so the equation gives one unknown directly.',
        formulas: [
          'ΣFx = 0 | ΣFx = sum of all horizontal forces (N)',
          'ΣFy = 0 | ΣFy = sum of all vertical forces (N)',
          'ΣM = 0 | ΣM = sum of moments about any one point (N·m); clockwise and anticlockwise taken with opposite signs',
        ]),
    LessonSection('Worked example: beam on two supports',
        'A 2 m beam rests on a pin at A (left end) and a roller at B (right end). A 1000 N load hangs 0.5 m from A. Ignore the beam weight.\n'
        'Moments about A: R(B) × 2 − 1000 × 0.5 = 0, so R(B) = 250 N.\n'
        'Vertical forces: R(A) + R(B) − 1000 = 0, so R(A) = 750 N.\n'
        'Check with moments about B: R(A) × 2 − 1000 × 1.5 = 1500 − 1500 = 0. Correct.\n'
        'The support nearer the load always carries more of it.',
        formulas: [
          'R(B) = F × a ÷ L | R(B) = reaction at the far support (N); F = load (N); a = distance of the load from support A (m); L = distance between the supports (m)',
          'R(A) = F − R(B) | R(A) = reaction at support A (N)',
        ]),
    LessonSection('Common mistakes',
        '- Forgetting the weight of the part itself.\n'
        '- Mixing kg and N: a mass of 50 kg is a force of 490.5 N.\n'
        '- Drawing friction in the direction of motion instead of against it.\n'
        '- Drawing a cable force pushing: cables and belts can only pull.\n'
        '- Showing a force that the body applies to something else.\n'
        '- More unknowns than equations: the problem is statically indeterminate and needs the stiffness of the parts (strength of materials) to solve.'),
  ],
  // =========================================================================================== 02 Speed, velocity, acceleration
  'mb-02|Speed and velocity': [
    LessonSection('Distance and displacement',
        'Distance is the total length of the path travelled; it is a scalar and never negative. Displacement is the straight-line change of position, '
        'with a direction; it is a vector.\n'
        'Speed is distance per time (a scalar). Velocity is displacement per time (a vector).\n'
        'Example: a pick-and-place axis moves 300 mm forward and 300 mm back in 2 s. Distance = 600 mm, average speed = 0.3 m/s. '
        'Displacement = 0, so the average velocity over the full cycle is 0.'),
    LessonSection('Average and instantaneous velocity',
        'Average velocity is the displacement divided by the time taken. Instantaneous velocity is the velocity at one moment: the limit of '
        'Δs ÷ Δt as Δt becomes very small, written ds ÷ dt (the derivative of position with time).\n'
        'On a position–time graph, the instantaneous velocity is the slope of the curve at that point. A straight line means constant velocity; '
        'a curve that gets steeper means the body is speeding up.\n'
        'An encoder on a servo axis measures position many thousand times a second; the drive gets the velocity by taking the difference between readings.',
        formulas: [
          'v(avg) = Δs ÷ Δt | v(avg) = average velocity (m/s); Δs = displacement (m); Δt = time taken (s)',
          'v = ds ÷ dt | v = instantaneous velocity (m/s); ds ÷ dt = rate of change of position with time',
        ]),
    LessonSection('Relative velocity',
        'Velocity always depends on what you measure it against. The velocity of A relative to B is A\'s velocity minus B\'s velocity.\n'
        'Example: a product moves from a conveyor at 0.5 m/s onto one at 0.6 m/s. Relative to the second belt it is moving backwards at 0.1 m/s until friction '
        'speeds it up, so it slips and may turn. Transfer conveyors are therefore run at the same speed, or the second one slightly faster to open gaps on purpose.\n'
        'The same idea is used in flying shears and labelers: the tool must match the speed of the moving material so their relative velocity is zero while they touch.',
        formulas: ['v(A rel B) = v(A) − v(B) | v(A rel B) = velocity of A as seen from B (m/s); v(A), v(B) = velocities of A and B measured from the ground (m/s)']),
  ],
  'mb-02|Acceleration': [
    LessonSection('Acceleration as a rate of change',
        'Acceleration is how fast the velocity changes: a = dv ÷ dt, the slope of the velocity–time graph. A negative value (deceleration) means slowing down '
        'when moving in the positive direction.\n'
        'Typical values: belt conveyors 0.3–2 m/s²; pneumatic cylinders up to 10–20 m/s² near the end of stroke; servo pick-and-place 10–30 m/s²; '
        'industrial robots up to 50 m/s² at the tool.\n'
        'Acceleration is often given in g: 1 g = 9.81 m/s². A gantry running at 2 g accelerates at 19.6 m/s², so a 1 kg part on it needs about 20 N just to keep up.',
        formulas: ['a = dv ÷ dt | a = acceleration (m/s²); dv ÷ dt = rate of change of velocity with time', '1 g = 9.81 m/s² | g = acceleration due to gravity, used as a unit'],
        diagram: 'formula:v = u + a × t', caption: 'Watch the speed grow by a every second.'),
    LessonSection('Jerk',
        'Jerk is the rate of change of acceleration: j = da ÷ dt, in m/s³. With a simple trapezoidal profile the acceleration jumps from 0 to its full value in an instant, '
        'so the jerk is in theory infinite. In a real machine that sudden change excites vibration in belts, frames and tall loads, and liquids slosh.\n'
        'S-curve profiles ramp the acceleration up and down over a short time, which limits the jerk. Example: reaching 5 m/s² over 0.05 s gives a jerk of 100 m/s³.',
        formulas: ['j = da ÷ dt | j = jerk (m/s³); da ÷ dt = rate of change of acceleration with time']),
    LessonSection('Acceleration needs force',
        'From F = m × a, every acceleration costs force, and through the drive, torque and current. Doubling the acceleration doubles the force needed to accelerate the load. '
        'Deceleration needs the same force in the other direction: the drive must brake the load and get rid of its energy (into a braking resistor or back into the supply).\n'
        'Example: a 30 kg slide at 10 m/s² needs 300 N for the acceleration alone, ten times more than the 30 N needed at 1 m/s².'),
  ],
  'mb-02|Distance while speeding up': [
    LessonSection('The equations of uniformly accelerated motion',
        'When the acceleration a is constant, four equations link the start speed u, end speed v, time t and distance s. Pick the one that contains the three values '
        'you know and the one you want.',
        formulas: [
          'v = u + a × t | v = final speed (m/s); u = initial speed (m/s); a = acceleration (m/s²); t = time (s)',
          's = u × t + ½ × a × t² | s = distance (m); u = initial speed (m/s); a = acceleration (m/s²); t = time (s)',
          'v² = u² + 2 × a × s | v = final speed (m/s); u = initial speed (m/s); a = acceleration (m/s²); s = distance (m)',
          's = (u + v) ÷ 2 × t | s = distance (m); (u + v) ÷ 2 = average speed (m/s); t = time (s)',
        ],
        diagram: 'formula:s = u × t + ½ × a × t²', caption: 'The marks get further apart: it covers more ground each second.'),
    LessonSection('Distance is the area under the velocity–time graph',
        'Because velocity is distance per time, the distance travelled equals the area under the velocity–time graph. For a body starting from rest with constant acceleration '
        'the graph is a straight sloping line, so the area is a triangle: ½ × base × height = ½ × t × (a × t) = ½ × a × t². '
        'This is where the formula comes from, and the same idea gives the distance for any motion profile: just add up the areas.'),
    LessonSection('Worked example: stopping distance',
        'A carriage runs at 1.5 m/s and its brake decelerates it at 3 m/s².\n'
        'Braking distance s = v² ÷ (2 × a) = 1.5² ÷ 6 = 0.375 m. Braking time t = v ÷ a = 0.5 s.\n'
        'Before the brake even starts, the controller needs time to react: sensor, PLC scan and valve or drive delay, say 30 ms. In that time the carriage still travels '
        '1.5 × 0.03 = 0.045 m.\n'
        'So the slow-down sensor must be at least 0.375 + 0.045 = 0.42 m before the end stop, plus a margin.',
        formulas: [
          's(brake) = v² ÷ (2 × a) | s(brake) = braking distance (m); v = speed when braking starts (m/s); a = deceleration (m/s²)',
          's(react) = v × t(react) | s(react) = distance travelled before braking begins (m); t(react) = reaction time of sensor, PLC and actuator (s)',
        ]),
    LessonSection('Free fall',
        'A part dropped in a chute or off the end of a conveyor falls with acceleration g (ignoring air resistance). From rest: s = ½ × g × t² and v = √(2 × g × h).\n'
        'Example: a part dropped 0.5 m into a bin hits it at √(2 × 9.81 × 0.5) = 3.13 m/s after 0.32 s. Reducing the drop height to 0.1 m reduces the impact speed to 1.4 m/s, '
        'which is why drop heights onto conveyors are kept small for fragile products.',
        formulas: ['v = √(2 × g × h) | v = speed after falling (m/s); g = 9.81 m/s²; h = height of the fall (m)', 't = √(2 × h ÷ g) | t = time to fall (s); h = height (m)']),
  ],
  'mb-02|Rotation: rpm and angular velocity': [
    LessonSection('Angle in radians',
        'For calculations, angles are measured in radians: the arc length divided by the radius. One full turn is 2π rad (360°); 1 rad ≈ 57.3°.\n'
        'Using radians makes the link between rotation and straight motion simple: a point at radius r that turns through angle θ moves along an arc of length r × θ.',
        formulas: ['s = r × θ | s = arc length (m); r = radius (m); θ = angle turned (rad)', '1 rev = 2π rad = 360° | rev = one full revolution; rad = radian'],
        diagram: 'formula:ω = 2π × n ÷ 60', caption: 'Change the rpm and see ω in rad/s.'),
    LessonSection('Angular velocity and angular acceleration',
        'Angular velocity ω is the angle turned per second (rad/s); angular acceleration α is how fast ω changes (rad/s²). '
        'The equations of rotation have the same form as those for straight motion, with θ for s, ω for v and α for a.\n'
        'Example: a spindle goes from rest to 3000 rpm (314 rad/s) in 2 s. α = 314 ÷ 2 = 157 rad/s²; it turns θ = ½ × 157 × 2² = 314 rad = 50 revolutions while speeding up.',
        formulas: [
          'ω = ω₀ + α × t | ω = final angular velocity (rad/s); ω₀ = initial angular velocity (rad/s); α = angular acceleration (rad/s²); t = time (s)',
          'θ = ω₀ × t + ½ × α × t² | θ = angle turned (rad)',
        ]),
    LessonSection('From rotation to surface speed',
        'A point at radius r on a turning part moves at v = ω × r along its path. Its tangential acceleration is α × r. A belt that does not slip on a pulley '
        'moves at the surface speed of the pulley.\n'
        'For belt drives, both pulleys have the same belt speed, so n₁ × D₁ = n₂ × D₂. For gears, the pitch-circle speeds are equal, so n₁ × z₁ = n₂ × z₂.\n'
        'Example: a motor at 1440 rpm with a 100 mm pulley driving a 250 mm pulley: n₂ = 1440 × 100 ÷ 250 = 576 rpm.',
        formulas: [
          'v = ω × r | v = surface speed (m/s); ω = angular velocity (rad/s); r = radius (m)',
          'a(t) = α × r | a(t) = tangential acceleration at radius r (m/s²); α = angular acceleration (rad/s²)',
          'n₂ = n₁ × D₁ ÷ D₂ | n₁, n₂ = speeds of driving and driven pulley (rpm); D₁, D₂ = their diameters (mm)',
          'n₂ = n₁ × z₁ ÷ z₂ | z₁, z₂ = number of teeth on the driving and driven gear',
        ]),
    LessonSection('Centripetal acceleration and unbalance',
        'Even at constant rpm, a point on a rotating part accelerates, because its direction keeps changing. This centripetal acceleration points to the centre: '
        'a = ω² × r. The force needed to keep a mass on its circle is F = m × ω² × r.\n'
        'Example: a 2 kg arm whose CG is 0.3 m from the axis turns at 300 rpm (31.4 rad/s): a = 31.4² × 0.3 = 296 m/s², F = 592 N, rotating with the arm.\n'
        'If a rotor\'s mass is not centred (unbalance), this force shakes the bearings once per revolution, and it grows with the square of the speed. '
        'That is why fans, pulleys and spindles are balanced.',
        formulas: [
          'a(c) = ω² × r = v² ÷ r | a(c) = centripetal acceleration (m/s²); ω = angular velocity (rad/s); r = radius (m); v = speed on the circle (m/s)',
          'F = m × ω² × r | F = centripetal force (N); m = mass (kg)',
        ]),
  ],
  'mb-02|The trapezoidal motion profile': [
    LessonSection('The three phases',
        'Phase 1: accelerate at a for time t(a) up to v(max). Phase 2: cruise at v(max) for time t(c). Phase 3: decelerate for time t(d) to a stop.\n'
        'The distance is the area of the trapezoid. With equal ramps (t(a) = t(d)), the two triangles together equal one rectangle of width t(a), '
        'so s = v(max) × (t − t(a)), where t is the total move time.',
        formulas: [
          's = v(max) × (t − t(a)) | s = move distance (m); v(max) = top speed (m/s); t = total move time (s); t(a) = time of one ramp (s); Equal acceleration and deceleration times',
          'a = v(max) ÷ t(a) | a = acceleration (m/s²)',
        ]),
    LessonSection('The triangular profile for short moves',
        'If the move is short, the axis never reaches top speed: it accelerates for half the distance and decelerates for the other half. '
        'The velocity graph is a triangle.\n'
        'With the same acceleration a up and down: peak speed v(p) = √(a × s) and move time t = 2 × √(s ÷ a).\n'
        'Example: a 50 mm move at 5 m/s²: v(p) = √(5 × 0.05) = 0.5 m/s; t = 2 × √(0.05 ÷ 5) = 0.2 s. To make short moves faster you need more acceleration, not more top speed.',
        formulas: [
          'v(p) = √(a × s) | v(p) = peak speed (m/s); a = acceleration and deceleration (m/s²); s = move distance (m)',
          't = 2 × √(s ÷ a) | t = move time (s)',
        ]),
    LessonSection('The one-third rule',
        'For a given distance and time, the trapezoid with one third of the time for each phase (accelerate, cruise, decelerate) needs the least motor power '
        'and gives a good balance between peak torque and top speed. Then v(max) = 1.5 × s ÷ t and a = 4.5 × s ÷ t².\n'
        'Example: 300 mm in 0.6 s: v(max) = 1.5 × 0.3 ÷ 0.6 = 0.75 m/s; a = 4.5 × 0.3 ÷ 0.36 = 3.75 m/s².',
        formulas: [
          'v(max) = 1.5 × s ÷ t | v(max) = top speed (m/s); s = move distance (m); t = total move time (s); Ramps each take t ÷ 3',
          'a = 4.5 × s ÷ t² | a = acceleration (m/s²)',
        ]),
    LessonSection('S-curve profiles',
        'An S-curve profile rounds the corners of the trapezoid: the acceleration rises and falls smoothly instead of jumping. '
        'The move takes slightly longer for the same peak acceleration, but vibration, settling time and wear drop a lot. '
        'Use it for tall or flexible loads, liquids in open containers and long belt axes. Most servo drives and PLC motion blocks have a jerk or S-curve setting.'),
  ],
  'mb-02|From rotation to a straight line': [
    LessonSection('Ball screws',
        'A ball screw moves the nut by one lead per revolution: v = lead × n. The lead also sets the resolution: an encoder with 10 000 counts per revolution on a 10 mm lead '
        'gives 10 ÷ 10 000 = 0.001 mm (1 µm) per count.\n'
        'A small lead gives high force and fine resolution but low speed; a large lead gives speed. The top speed is limited by the critical speed of the screw '
        '(it starts to whip like a skipping rope) and by the ball speed in the nut.',
        formulas: [
          'v = lead × n ÷ 60 | v = nut speed (mm/s); lead = travel per revolution (mm); n = screw speed (rpm)',
          'Resolution = lead ÷ counts | Resolution = smallest step (mm); counts = encoder counts per revolution',
        ],
        diagram: 'formula:v = lead × n ÷ 60', caption: 'One turn of the screw moves the nut by one lead.'),
    LessonSection('Belts and rack-and-pinion',
        'A toothed belt or a rack moves by one pulley (or pinion) pitch circumference per revolution: π × D.\n'
        'Example: a timing pulley with 50 mm pitch diameter moves the belt 157 mm per turn; at 1000 rpm that is 2.6 m/s.\n'
        'Belts are light and fast for long strokes but stretch, so they are less stiff and less precise than screws. Rack-and-pinion drives suit very long axes '
        '(several metres) because the rack can be joined in sections.',
        formulas: ['v = π × D × n ÷ 60 | v = linear speed (mm/s); D = pitch diameter of the pulley or pinion (mm); n = speed (rpm)', 'Travel per rev = π × D | D = pitch diameter (mm)']),
    LessonSection('Choosing a linear drive',
        '- Ball screw: high force, high precision and stiffness; strokes up to about 1–1.5 m; speed limited by critical speed.\n'
        '- Toothed belt: high speed and long strokes, low cost and weight; lower stiffness and precision.\n'
        '- Rack-and-pinion: very long strokes, high force; backlash needs care.\n'
        '- Pneumatic cylinder: cheap, fast, two end positions only; force depends on air pressure.\n'
        '- Linear motor: highest speed and precision, no mechanical transmission; expensive and needs cooling and a brake on vertical axes.'),
  ],
  'mb-02|Why it matters': [
    LessonSection('From the motion profile to motor torque',
        'The motion profile sets the acceleration; Newton\'s second law turns it into force; the transmission turns force into motor torque.\n'
        'For a ball screw: T = F × lead ÷ (2π × η).\n'
        'Example: a 50 kg table accelerated at 2 m/s² needs 100 N. With a 10 mm lead and 90 % efficiency: T = 100 × 0.01 ÷ (2π × 0.9) = 0.18 N·m, '
        'plus the torque to spin up the screw and motor rotor themselves (module 4) and the friction torque.',
        formulas: ['T = F × lead ÷ (2π × η) | T = motor torque (N·m); F = axial force on the nut (N); lead = travel per revolution (m); η = screw efficiency (0 to 1)']),
    LessonSection('Cycle time and output',
        'The output of a machine is set by its cycle time: parts per hour = 3600 ÷ cycle time in seconds. A 4 s cycle gives 900 parts per hour.\n'
        'Shortening moves means higher acceleration, so more torque, bigger motors and stiffer frames. Often the cheapest gain is to overlap motions '
        '(start the next move while the previous one finishes) or to remove waiting time for sensors and valves.',
        formulas: ['Output = 3600 ÷ t(cycle) | Output = parts per hour; t(cycle) = cycle time (s)']),
  ],
  // =========================================================================================== 03 Torque and moments
  'mb-03|What is torque?': [
    LessonSection('Only the perpendicular part of the force turns',
        'If the force is not at right angles to the arm, only its component at right angles to the arm creates torque. '
        'In general T = r × F × sin θ, where θ is the angle between the arm and the force.\n'
        'Example: 100 N on a 0.3 m spanner, but pulled at 60° to the spanner: T = 0.3 × 100 × sin 60° = 26 N·m instead of 30 N·m.\n'
        'A force whose line passes through the axis (θ = 0°) creates no torque at all, however large it is.',
        formulas: ['T = r × F × sin θ | T = torque (N·m); r = arm length from the axis to the point where the force acts (m); F = force (N); θ = angle between the arm and the force'],
        diagram: 'formula:T = F × r', caption: 'Change the push and the arm length and watch the torque.'),
    LessonSection('Moment arm: the perpendicular distance',
        'The same result is easier to find with the moment arm d: the shortest (perpendicular) distance from the axis to the line of action of the force. Then T = F × d.\n'
        'Torque is a vector along the axis of rotation. Its direction follows the right-hand rule: curl the fingers in the direction of turning, the thumb points along the torque. '
        'In 2D problems we simply call one direction positive (usually anticlockwise) and the other negative.',
        formulas: ['T = F × d | T = torque (N·m); F = force (N); d = perpendicular distance from the axis to the line of action (m)']),
    LessonSection('Couples',
        'A couple is two equal, opposite, parallel forces that do not act on the same line, such as two hands on a steering wheel or a tap handle. '
        'The forces cancel, so there is no push in any direction, only pure turning. The moment of a couple is M = F × d, where d is the distance between the forces, '
        'and it is the same about every point.\n'
        'A motor shaft delivers a pure couple to a coupling; a pulley delivers a couple plus a sideways belt pull, which loads the bearings.',
        formulas: ['M = F × d | M = moment of the couple (N·m); F = one of the two forces (N); d = distance between their lines of action (m)']),
    LessonSection('Torque and energy have the same unit',
        'Torque and work are both force × distance, so both come out in N·m, but they are different things. Torque is a twisting effect; '
        'work is energy transferred when something moves. To avoid confusion, torque is written in N·m and energy in J.\n'
        'When a torque turns a shaft through an angle θ (in radians), it does work W = T × θ.\n'
        'Example: 30 N·m turning a shaft 2 revolutions (4π rad) does 30 × 12.57 = 377 J of work.',
        formulas: ['W = T × θ | W = work done (J); T = torque (N·m); θ = angle turned (rad); 1 revolution = 2π rad']),
  ],
  'mb-03|Same torque, less force': [
    LessonSection('Levers and mechanical advantage',
        'A lever trades force for distance. The mechanical advantage is the load force divided by the effort force, which (ignoring friction) equals '
        'the effort arm divided by the load arm.\n'
        'Class 1 (pivot between effort and load): crowbar, see-saw. Class 2 (load between pivot and effort): wheelbarrow, bottle opener. '
        'Class 3 (effort between pivot and load): tweezers, many cylinder-driven clamps; they lose force but gain stroke and speed.\n'
        'Example: a clamp arm with the cylinder 50 mm from the pivot and the clamping point 150 mm from it gives MA = 50 ÷ 150 = 0.33: a 600 N cylinder clamps with only 200 N.',
        formulas: ['MA = F(load) ÷ F(effort) = d(effort) ÷ d(load) | MA = mechanical advantage (no unit); d(effort) = distance from the pivot to the effort (m); d(load) = distance from the pivot to the load (m)']),
    LessonSection('Work is conserved',
        'A lever does not create energy. With a longer arm the hand moves further for the same nut rotation, so the work done by the hand equals the work done on the nut '
        '(less friction losses). Force down means distance up.\n'
        'This is the same rule behind gearboxes, pulleys, screws and hydraulic presses.',
        formulas: ['F₁ × s₁ = F₂ × s₂ | F₁, F₂ = effort and load force (N); s₁, s₂ = distances they move (m); Ideal, no friction']),
    LessonSection('Bolt tightening torque',
        'The torque on a bolt creates its preload (clamping force). A simple and widely used estimate is T = K × F × d.\n'
        'About 85–90 % of the tightening torque is used up by friction in the threads and under the head; only 10–15 % actually stretches the bolt. '
        'That is why lubrication changes the result so much, and why critical joints use a torque wrench and the maker\'s table.\n'
        'Example: an M10 class 8.8 bolt with a target preload of 25 kN, dry steel (K = 0.2): T = 0.2 × 25 000 × 0.010 = 50 N·m.',
        formulas: ['T = K × F × d | T = tightening torque (N·m); K = nut factor: about 0.2 dry steel, 0.15 lightly oiled; F = target preload (N); d = nominal bolt diameter (m)']),
  ],
  'mb-03|Moments and balance': [
    LessonSection("Varignon's theorem",
        'The moment of a force about a point equals the sum of the moments of its components. So for a sloping force you can split it into x and y parts and '
        'take the moment of each with its own simple arm.\n'
        'Example: a 500 N force at 30° acts at a point 0.4 m right of and 0.2 m above the pivot. Fx = 433 N, Fy = 250 N. '
        'M = Fy × 0.4 − Fx × 0.2 = 100 − 86.6 = 13.4 N·m (anticlockwise).',
        formulas: ['M = Fy × x − Fx × y | M = moment about the origin (N·m, anticlockwise positive); Fx, Fy = force components (N); x, y = position of the point where the force acts (m)']),
    LessonSection('Beam with several loads',
        'Take moments about one support to find the other reaction, then use the vertical force balance for the first.\n'
        'Example: a 3 m beam on supports A and B carries 2 kN at 1 m and 1 kN at 2.5 m from A. Moments about A: R(B) × 3 = 2 × 1 + 1 × 2.5, so R(B) = 1.5 kN. '
        'Vertical balance: R(A) = 3 − 1.5 = 1.5 kN.',
        formulas: ['R(B) = Σ(F × a) ÷ L | R(B) = reaction at B (N); F = each load (N); a = its distance from A (m); L = span between the supports (m)']),
    LessonSection('Bending moment inside a beam',
        'Cut the beam at any section: the internal bending moment there equals the sum of the moments of all forces on one side of the cut. '
        'It is largest where the beam is most likely to bend or break.\n'
        'For a simply supported beam: a central point load gives M(max) = F × L ÷ 4 at the middle; a uniform load gives M(max) = w × L² ÷ 8.\n'
        'Example: a 2 m beam with 1000 N in the middle: M(max) = 1000 × 2 ÷ 4 = 500 N·m. The bending stress then follows from σ = M ÷ Z (module 6).',
        formulas: [
          'M(max) = F × L ÷ 4 | M(max) = largest bending moment (N·m); F = central point load (N); L = span (m)',
          'M(max) = w × L² ÷ 8 | w = uniform load per metre (N/m); L = span (m)',
        ]),
    LessonSection('Cantilevers and overhanging loads',
        'A cantilever is fixed at one end only, like a bracket on a wall or a sensor arm. The fixed end must carry the load and a moment M = F × L.\n'
        'Example: a 200 N load at 0.8 m from the wall gives 160 N·m at the wall. If the bracket has two bolts 0.1 m above the bottom edge (the pivot when it tries to tip), '
        'the bolts carry about 160 ÷ 0.1 = 1600 N in tension, eight times the load. That is why brackets need deep bases and well spaced bolts.',
        formulas: ['M = F × L | M = moment at the fixed end (N·m); F = load (N); L = overhang (m)', 'F(bolt) ≈ M ÷ h | F(bolt) = tension in the bolts (N); h = distance from the tipping edge to the bolts (m)']),
  ],
  'mb-03|Motor torque from power and speed': [
    LessonSection('Where 9550 comes from',
        'Rotational power is torque × angular velocity: P = T × ω. With ω = 2π × n ÷ 60 and P in kW (× 1000):\n'
        'P × 1000 = T × 2π × n ÷ 60, so T = 60 000 × P ÷ (2π × n) = 9549 × P ÷ n, rounded to 9550.\n'
        'The same equation in other units: T (N·m) = 7121 × P (HP) ÷ n (rpm).',
        formulas: ['P = T × ω | P = power (W); T = torque (N·m); ω = angular velocity (rad/s)', 'T = 9550 × P ÷ n | T = torque (N·m); P = power (kW); n = speed (rpm)'],
        diagram: 'formula:T = 9550 × P ÷ n', caption: 'Same power at lower speed gives more torque.'),
    LessonSection('Torque–speed curve of an induction motor',
        'An induction motor does not give the same torque at every speed. Typical values for a standard IE2/IE3 motor started direct-on-line:\n'
        '- Starting (locked-rotor) torque: 1.6–2.5 × rated torque.\n'
        '- Pull-up torque: the dip during acceleration, still above rated.\n'
        '- Breakdown (pull-out) torque: 2–3 × rated, just below synchronous speed.\n'
        '- Rated torque at rated speed, a little below synchronous speed (slip 2–5 %).\n'
        'Example: a 1.5 kW 4-pole motor at 1440 rpm: rated torque 9.95 N·m; with a starting ratio of 2.2 it starts with about 22 N·m.',
        formulas: ['n(s) = 120 × f ÷ p | n(s) = synchronous speed (rpm); f = supply frequency (Hz); p = number of poles', 's = (n(s) − n) ÷ n(s) | s = slip; n = actual speed (rpm)']),
    LessonSection('Torque and speed with a VFD',
        'With a VFD the motor can give about its rated torque from low speed up to the base frequency (50 Hz): the constant-torque range. '
        'Above 50 Hz the voltage cannot rise further, so the torque falls roughly as 50 ÷ f while power stays about constant (field weakening).\n'
        'A self-cooled motor also loses cooling at low speed, so long running at full torque below about 20–25 Hz may need derating or a separate fan.'),
    LessonSection('Kinds of load torque',
        '- Constant torque: conveyors, hoists, positive-displacement pumps, extruders. Torque stays the same at every speed; power rises with speed.\n'
        '- Variable (quadratic) torque: fans and centrifugal pumps. T rises with n², so power rises with n³. Halving the speed cuts the power to one eighth, '
        'which is why VFDs save so much energy on fans and pumps.\n'
        '- Constant power: winders and machine-tool spindles. Torque falls as speed rises.',
        formulas: ['T ∝ n², P ∝ n³ | ∝ = "is proportional to"; T = torque; P = power; n = speed; For fans and centrifugal pumps']),
  ],
  'mb-03|Torque through a gearbox': [
    LessonSection('Gear ratio from the teeth',
        'For one gear pair, the ratio is the number of teeth on the driven gear divided by the teeth on the driving gear. '
        'For several stages, multiply the ratios.\n'
        'Typical ranges: one helical stage up to about 6:1, two stages up to 30:1, three stages up to 200:1; one worm stage 5:1 to 100:1; one planetary stage 3:1 to 10:1.\n'
        'Example: stages of 4:1 and 5:1 give 20:1.',
        formulas: ['i = z₂ ÷ z₁ = n₁ ÷ n₂ | i = ratio; z₁, z₂ = teeth on the driving and driven gear; n₁, n₂ = their speeds (rpm)', 'i(total) = i₁ × i₂ × i₃ | i₁, i₂, i₃ = ratios of each stage'],
        diagram: 'formula:i = z₂ ÷ z₁', caption: 'The big gear turns slower and gives more torque.'),
    LessonSection('Efficiency and worm gears',
        'Helical and bevel gear stages are very efficient: about 97–98 % each. Worm gears slide instead of rolling, so their efficiency depends on the ratio '
        'and lead angle: about 85–90 % at 10:1 but only 50–70 % at 50:1 or more, and it is lower at start-up.\n'
        'A high-ratio worm can be self-locking (the load cannot turn it back), but this is not reliable under vibration and must never replace a brake on a hoist.'),
    LessonSection('Service factor',
        'A catalogue rated torque assumes a smooth load for about 8 hours a day. Real loads have shocks and longer running hours, so the required torque is multiplied '
        'by a service factor before choosing the gearbox.\n'
        'Typical values: 1.0 for a uniform load 8 h/day; 1.25–1.5 for moderate shocks or 16–24 h/day; 1.75–2 for heavy shocks such as crushers.\n'
        'Example: a conveyor needs 180 N·m and runs 16 h/day with light shocks (SF 1.4): choose a gearbox rated at least 180 × 1.4 = 252 N·m.',
        formulas: ['T(catalogue) ≥ T(load) × SF | T(catalogue) = rated output torque of the gearbox (N·m); T(load) = torque the machine needs (N·m); SF = service factor']),
    LessonSection('Overhung load on the output shaft',
        'A sprocket, pulley or pinion on the output shaft pulls it sideways. This overhung (radial) load must stay below the catalogue value, or the output bearing and shaft fail early.\n'
        'F(r) = 2 × T ÷ D × k, where k depends on the drive element: about 1.15 for a spur gear, 1.25 for a chain sprocket (1.4 below 17 teeth), 1.5 for a toothed belt, 1.75 for a narrow V-belt and 2.5 for a flat belt '
        '(which needs high tension). Mount the element as close to the gearbox as possible.\n'
        'Example: 180 N·m through a 100 mm chain sprocket: F(r) = 2 × 180 ÷ 0.1 × 1.25 = 4500 N.',
        formulas: ['F(r) = 2 × T ÷ D × k | F(r) = overhung load (N); T = output torque (N·m); D = pitch diameter of the sprocket or pulley (m); k = drive factor (1.0 chain … 2.5 V-belt)']),
  ],
  'mb-03|Torque on a pulley or roller': [
    LessonSection('Belt tensions and the effective pull',
        'A driving pulley has a tight side (tension F₁) and a slack side (F₂). Only their difference turns the pulley: the effective pull F(e) = F₁ − F₂, '
        'and the torque is T = F(e) × D ÷ 2.\n'
        'How large the ratio F₁ ÷ F₂ can be before the belt slips is set by friction and the wrap angle (the capstan equation): F₁ ÷ F₂ = e^(μ × θ).\n'
        'Example: μ = 0.35 with a 180° wrap (π rad): F₁ ÷ F₂ = e^(1.1) = 3.0. For an effective pull of 600 N: F₂ = 300 N and F₁ = 900 N.',
        formulas: [
          'T = (F₁ − F₂) × D ÷ 2 | T = torque on the pulley (N·m); F₁ = tight-side tension (N); F₂ = slack-side tension (N); D = pulley diameter (m)',
          'F₁ ÷ F₂ = e^(μ × θ) | e = 2.718 (base of natural logarithms); μ = friction coefficient between belt and pulley; θ = wrap angle (rad)',
        ]),
    LessonSection('Worked example: conveyor drive',
        'A belt conveyor carries 200 kg on a slider bed (μ = 0.3) at 0.5 m/s. Drive pulley Ø100 mm, motor 1440 rpm, gearbox efficiency 0.9.\n'
        '1. Effective pull: F = 0.3 × 200 × 9.81 = 589 N.\n'
        '2. Pulley torque: T = 589 × 0.05 = 29.4 N·m.\n'
        '3. Pulley speed: n = 0.5 × 60 ÷ (π × 0.1) = 95.5 rpm, so the ratio is 1440 ÷ 95.5 ≈ 15.\n'
        '4. Motor torque: 29.4 ÷ (15 × 0.9) = 2.18 N·m.\n'
        '5. Power: P = F × v ÷ η = 589 × 0.5 ÷ 0.9 = 327 W. Adding margin and the belt and roller losses, choose a 0.55 kW motor.',
        formulas: ['n(pulley) = v × 60 ÷ (π × D) | n(pulley) = pulley speed (rpm); v = belt speed (m/s); D = pulley diameter (m)']),
    LessonSection('Stopping a belt from slipping',
        'If the effective pull needs a higher F₁ ÷ F₂ than friction allows, the belt slips on the drive pulley. Three ways to fix it, straight from the capstan equation:\n'
        '- More wrap angle: add a snub roller so the belt wraps 210–240° instead of 180°.\n'
        '- More friction: rubber lagging on the drive pulley raises μ from about 0.25 to 0.35–0.4.\n'
        '- More tension: a take-up raises F₂ (and so F₁), but this also loads the bearings and the belt more.'),
  ],
  // =========================================================================================== 04 Moment of inertia
  'mb-04|What is moment of inertia?': [
    LessonSection('Where J = Σ m r² comes from',
        'Think of a rotating body as many small masses m, each at a distance r from the axis. When the body turns with angular acceleration α, '
        'each small mass moves on a circle with tangential acceleration a = r × α. By Newton\'s second law it needs a force F = m × r × α, '
        'and that force has a moment about the axis T = F × r = m × r² × α.\n'
        'Adding up all the small masses: T = (Σ m × r²) × α. The bracket is the moment of inertia J. For a continuous body the sum becomes an integral, J = ∫ r² dm.\n'
        'Because r is squared, the mass near the rim does almost all the work: a ring of mass at twice the radius counts four times as much.',
        formulas: [
          'J = Σ m × r² | J = moment of inertia (kg·m²); m = each small piece of mass (kg); r = its distance from the axis (m)',
          'T = J × α | T = torque (N·m); α = angular acceleration (rad/s²); Rotational form of Newton\'s second law',
        ],
        diagram: 'formula:J = m × r²', caption: 'Move the mass further out: J grows with the square of the radius.'),
    LessonSection('Linear and rotary motion side by side',
        'Every straight-line formula has a rotary twin. Learn one set and you know the other:\n'
        '- mass m ↔ moment of inertia J\n'
        '- force F ↔ torque T\n'
        '- distance s ↔ angle θ (rad)\n'
        '- speed v ↔ angular velocity ω (rad/s)\n'
        '- acceleration a ↔ angular acceleration α (rad/s²)\n'
        '- F = m × a ↔ T = J × α\n'
        '- kinetic energy ½ m v² ↔ ½ J ω²\n'
        '- momentum m × v ↔ angular momentum J × ω\n'
        'Converting speed: ω = 2π × n ÷ 60, so 1500 rpm = 157 rad/s.',
        formulas: ['ω = 2π × n ÷ 60 | ω = angular velocity (rad/s); n = speed (rpm)'],
        diagram: 'formula:J = m × r²', caption: 'Move the masses out and the same torque spins it up more slowly.'),
    LessonSection('Radius of gyration and GD²',
        'The radius of gyration k is the radius at which the whole mass, put in a thin ring, would give the same inertia: J = m × k². '
        'For a solid disc k = r ÷ √2 ≈ 0.71 r; for a thin ring k = r.\n'
        'Older motor and flywheel catalogues give the "flywheel effect" GD² in kgf·m² (G = weight, D = 2k). Convert it with J = GD² ÷ 4 (in kg·m²).\n'
        'Example: a catalogue lists GD² = 0.02 kgf·m² → J = 0.02 ÷ 4 = 0.005 kg·m².',
        formulas: [
          'J = m × k² | k = radius of gyration (m); m = mass (kg)',
          'J = GD² ÷ 4 | J = moment of inertia (kg·m²); GD² = flywheel effect from old catalogues (kgf·m²)',
        ]),
  ],
  'mb-04|Formulas for common shapes': [
    LessonSection('More shapes',
        'The common cases, each about the axis through its centre of mass:\n'
        '- Solid cylinder or disc about its own axis: ½ m r²\n'
        '- Hollow cylinder: ½ m (r(out)² + r(in)²)\n'
        '- Thin ring: m r²\n'
        '- Slender rod of length L, about its middle: m L² ÷ 12; about one end: m L² ÷ 3\n'
        '- Rectangular block a × b, about an axis through the centre at right angles to the a × b face: m (a² + b²) ÷ 12\n'
        '- Solid sphere: ⅖ m r²',
        formulas: [
          'J(rod, centre) = m × L² ÷ 12 | m = mass (kg); L = length of the rod (m)',
          'J(block) = m × (a² + b²) ÷ 12 | m = mass (kg); a, b = side lengths of the face at right angles to the axis (m)',
        ]),
    LessonSection('Parallel axis theorem',
        'If a part does not turn about its own centre, add m × d², where d is the distance from its centre of mass to the real axis. '
        'This is the case for a gripper on the end of a swing arm, or for workpieces sitting on a rotary table.\n'
        'Example: four 2 kg fixtures (each 0.1 × 0.1 m) on an index table, with their centres 0.3 m from the table axis. '
        'Own inertia of each: 2 × (0.1² + 0.1²) ÷ 12 = 0.0033 kg·m². Offset part: 2 × 0.3² = 0.18 kg·m². '
        'Total for four: 4 × (0.0033 + 0.18) ≈ 0.73 kg·m². The offset term is 98 % of it, so the distance matters far more than the shape.',
        formulas: ['J = J(c) + m × d² | J = inertia about the real axis (kg·m²); J(c) = inertia about the part\'s own centre (kg·m²); m = mass (kg); d = distance between the two axes (m)']),
    LessonSection('Why diameter matters so much: J grows with r⁴',
        'For a solid steel roller the mass itself grows with r²: m = ρ × π × r² × L. Put that into J = ½ m r² and you get J = ½ × ρ × π × L × r⁴.\n'
        'So doubling the diameter of a roller makes it 16 times harder to spin up. A hollow tube with the same outside diameter keeps most of the stiffness '
        'but removes the mass near the centre.\n'
        'Example: steel (ρ = 7850 kg/m³), r = 0.05 m, L = 0.5 m → m = 30.8 kg, J = 0.0385 kg·m². With r = 0.1 m: J = 0.62 kg·m², 16 times more.',
        formulas: [
          'J(solid roller) = ½ × ρ × π × L × r⁴ | ρ (rho) = density (kg/m³), steel 7850, aluminium 2700; L = length (m); r = radius (m)',
        ]),
    LessonSection('Composite parts: add and subtract',
        'Inertias about the same axis simply add. A pulley = hub + web + rim, each worked out on its own. A hole or a pocket is a negative mass: '
        'subtract its inertia (using the parallel axis theorem if it is off-centre).\n'
        'In practice CAD gives the exact value: in SolidWorks, Evaluate → Mass Properties lists the moments of inertia about the centre of mass and about the output coordinate system. '
        'Set the right material first, or the number is meaningless.'),
  ],
  'mb-04|Torque to spin up': [
    LessonSection('The motion profile',
        'Most axes move with a trapezoidal speed profile: speed up in time t(a), run at constant speed, slow down in time t(d), then wait.\n'
        'During speed-up: α = ω ÷ t(a). A shorter t(a) means a bigger α, so a bigger torque, even if the top speed is the same.\n'
        'An S-curve profile rounds the corners of the trapezoid. It lowers the jerk (rate of change of acceleration), so the machine vibrates less, '
        'but the peak acceleration is higher for the same move time.',
        formulas: ['α = ω ÷ t(a) | α = angular acceleration (rad/s²); ω = top speed (rad/s); t(a) = acceleration time (s)']),
    LessonSection('Total motor torque in each phase',
        'The motor must accelerate everything that turns, including its own rotor, and also overcome the load torque (friction, gravity, process force):\n'
        '- Speeding up: T = J(total) × α + T(load)\n'
        '- Constant speed: T = T(load)\n'
        '- Slowing down: T = J(total) × α − T(load) (friction helps to stop)\n'
        'J(total) = J(motor) + J(gearbox) + J(load seen by motor). Forgetting the rotor inertia is a common mistake with small loads.\n'
        'Example: J(total) = 0.002 kg·m², 3000 rpm (314 rad/s) reached in 0.1 s → α = 3140 rad/s², J × α = 6.28 N·m. With T(load) = 1 N·m: '
        'speeding up 7.28 N·m, running 1 N·m, slowing down 5.28 N·m.',
        formulas: [
          'T(accel) = J(total) × α + T(load) | J(total) = motor + gearbox + load inertia at the motor (kg·m²); T(load) = friction and load torque (N·m)',
          'T(decel) = J(total) × α − T(load) | Friction helps to stop the axis',
        ]),
    LessonSection('Peak and RMS torque',
        'A servo is checked twice. The peak torque (usually during speed-up) must be below the motor\'s maximum torque. '
        'The heating depends on the root-mean-square (RMS) torque over the whole cycle, which must be below the rated (continuous) torque.\n'
        'Example cycle with the numbers above: 0.1 s at 7.28 N·m, 0.3 s at 1 N·m, 0.1 s at 5.28 N·m, 0.5 s stopped. '
        'Σ T² t = 5.30 + 0.30 + 2.79 = 8.39; total time 1.0 s → T(rms) = √8.39 ≈ 2.9 N·m. So a motor with about 3.2 N·m rated and over 7.3 N·m peak would do.',
        formulas: ['T(rms) = √(Σ T² × t ÷ Σ t) | T(rms) = RMS torque (N·m); T = torque in each phase (N·m); t = time of each phase (s), stops included']),
    LessonSection('Energy when stopping',
        'A spinning load stores kinetic energy E = ½ J ω². To stop, that energy must go somewhere: into a mechanical brake as heat, or back into the drive. '
        'If the drive cannot store it, its DC voltage rises and it trips on overvoltage; a braking resistor turns the energy into heat.\n'
        'Example: J = 0.002 kg·m² at 314 rad/s → E = ½ × 0.002 × 314² ≈ 99 J per stop. At one stop per second, the resistor must handle about 100 W on average (less the losses in the motor).',
        formulas: ['E = ½ × J × ω² | E = stored energy (J); J = moment of inertia (kg·m²); ω = speed (rad/s)']),
  ],
  'mb-04|Load inertia through a gearbox': [
    LessonSection('Why the ratio is squared',
        'Use energy. The load spins at ω(load) = ω(motor) ÷ i. Its kinetic energy is ½ × J(load) × ω(load)² = ½ × (J(load) ÷ i²) × ω(motor)². '
        'So, seen from the motor shaft, the load behaves like an inertia J(load) ÷ i².\n'
        'The same result comes from torque: the gearbox divides the speed by i (so α at the load is α(motor) ÷ i) and multiplies the torque by i. '
        'The motor torque needed is J(load) × α(motor) ÷ i ÷ i = J(load) ÷ i² × α(motor).',
        formulas: [
          'J(seen by motor) = J(load) ÷ i² | i = gear ratio = motor speed ÷ load speed',
          'T(motor) = T(load) ÷ (i × η) | T(load) = torque at the load shaft (N·m); η = gearbox efficiency',
        ]),
    LessonSection('Do not forget the gearbox itself',
        'The gearbox has its own inertia, given in the catalogue as a value already referred to the input (motor) shaft. Add it directly.\n'
        'With several stages, each rotating part is divided by the square of the total ratio between it and the motor. '
        'A gear on an intermediate shaft after a 3:1 first stage counts with 1 ÷ 9 of its inertia.\n'
        'Example: turntable J(load) = 0.5 kg·m², 20:1 gearbox (J = 0.00008 kg·m² at the input), motor rotor 0.0003 kg·m². '
        'At the motor: 0.5 ÷ 400 + 0.00008 + 0.0003 = 0.00125 + 0.00038 = 0.00163 kg·m².',
        formulas: ['J(total at motor) = J(motor) + J(gearbox) + J(load) ÷ i² | J(gearbox) = from the catalogue, referred to the input (kg·m²)']),
    LessonSection('The best ratio for fast moves',
        'For a load that is mostly inertia, the load acceleration is α(load) = T(motor) × i ÷ (J(motor) × i² + J(load)). '
        'A small i gives little torque multiplication; a large i makes the motor spin very fast and wastes torque on its own rotor. '
        'The maximum is at i = √(J(load) ÷ J(motor)), which makes the load inertia at the motor equal to the rotor inertia (inertia matching).\n'
        'Example: J(load) = 0.05 kg·m², J(motor) = 0.0005 kg·m² → i(opt) = √100 = 10.\n'
        'In practice the maximum motor speed often limits the ratio before the optimum is reached, and the curve is flat near the optimum, '
        'so anything from about half to twice i(opt) is fine.',
        formulas: ['i(opt) = √(J(load) ÷ J(motor)) | i(opt) = ratio that gives the fastest acceleration of the load; J(load) = load inertia (kg·m²); J(motor) = rotor inertia (kg·m²)']),
  ],
  'mb-04|Linear loads: conveyors and screws': [
    LessonSection('Where m × r² comes from',
        'Again use energy. A mass m moving at speed v has energy ½ m v². On a pulley or pinion of radius r, v = ω × r, so the energy is ½ × (m × r²) × ω². '
        'The equivalent inertia at the pulley shaft is m × r².\n'
        'On a ball screw the nut moves one lead per turn, so v = ω × lead ÷ 2π, and the equivalent inertia is m × (lead ÷ 2π)². '
        'The screw acts like a "pulley" of radius lead ÷ 2π: for a 10 mm lead that is only 1.6 mm, which is why screws reflect so little inertia.',
        formulas: [
          'J = m × r² | m = moving mass (kg); r = pulley or pinion pitch radius (m); Belt, rack and pinion',
          'J = m × (lead ÷ 2π)² | lead = travel per screw turn (m); Ball screw',
        ]),
    LessonSection('Belt conveyor: add up every moving part',
        'For a conveyor count:\n'
        '- the belt mass plus the load on it (moving in a straight line): (m(belt) + m(load)) × r²\n'
        '- the drive pulley and every idler pulley (rotating). An idler of radius r(i) turns faster than the drive pulley, so its inertia is multiplied by (r ÷ r(i))²\n'
        '- then the gearbox and the motor rotor\n'
        'Example: belt 8 kg, load 20 kg, drive pulley r = 0.05 m → 28 × 0.05² = 0.07 kg·m². Two pulleys of 0.004 kg·m² each (same size) → total 0.078 kg·m². '
        'Through a 20:1 gearbox: 0.078 ÷ 400 = 0.000195 kg·m² at the motor.'),
    LessonSection('Ball screw: the screw shaft counts too',
        'The screw itself is a long steel cylinder: J = π × ρ × L × d⁴ ÷ 32 (the solid roller formula written with the diameter). Because of d⁴ it grows fast with diameter.\n'
        'Example: a 16 mm steel screw 500 mm long → J = π × 7850 × 0.5 × 0.016⁴ ÷ 32 ≈ 0.000025 kg·m². '
        'The 50 kg table on a 10 mm lead adds 0.000127 kg·m², so the screw is about a fifth of the load here: not negligible. Add the coupling inertia too.',
        formulas: ['J(screw) = π × ρ × L × d⁴ ÷ 32 | ρ = density (kg/m³); L = screw length (m); d = screw diameter (m)']),
    LessonSection('Screw torque and thrust',
        'A screw turns torque into thrust. Ignoring inertia, the torque to push a force F is T = F × lead ÷ (2π × η); η is about 0.9 for a ball screw and 0.3–0.5 for a sliding lead screw.\n'
        'Example: 500 N thrust, 10 mm lead, η = 0.9 → T = 500 × 0.01 ÷ (6.28 × 0.9) ≈ 0.88 N·m.\n'
        'Choosing the lead is a trade-off: a bigger lead gives more speed for the same rpm but needs more torque and reflects more inertia; '
        'a smaller lead gives more thrust and resolution but needs a higher screw speed, which is limited by the critical speed of the screw.',
        formulas: ['T = F × lead ÷ (2π × η) | T = screw torque (N·m); F = axial force (N); lead = travel per turn (m); η = screw efficiency']),
  ],
  'mb-04|Inertia ratio for servos': [
    LessonSection('Why the ratio matters: the two-mass system',
        'The motor and the load are never joined rigidly. Couplings, belts, gear teeth and the screw itself act as springs. '
        'So the axis is really two masses (J(motor) and J(load)) joined by a spring of torsional stiffness K, and it has a resonance frequency:\n'
        'f = (1 ÷ 2π) × √(K × (J(motor) + J(load)) ÷ (J(motor) × J(load))).\n'
        'The servo measures the motor, not the load. When the load is much heavier than the rotor, the motor can turn back and forth on the spring while the load lags behind. '
        'The drive must then use lower gains, so it reacts more slowly, and moves overshoot and ring.',
        formulas: ['f = (1 ÷ 2π) × √(K × (J(m) + J(L)) ÷ (J(m) × J(L))) | f = resonance frequency (Hz); K = torsional stiffness of the coupling or belt (N·m/rad); J(m) = motor inertia (kg·m²); J(L) = load inertia at the motor (kg·m²)']),
    LessonSection('Typical limits',
        'The limits depend on the drive maker and on how stiff the mechanics are. As a guide:\n'
        '- Fast, precise moves (pick-and-place, indexing): ratio 1 to 5\n'
        '- General servo axes: up to about 10\n'
        '- Slow axes with very stiff mechanics and a modern drive with auto-tuning: up to 30 or more\n'
        '- Stepper motors: often 1 to 10; a high ratio makes them more likely to miss steps\n'
        'Always check the limit given in the motor catalogue.'),
    LessonSection('How to lower the ratio',
        '- Add or raise a gear ratio: the reflected inertia drops with i².\n'
        '- Make rotating parts lighter: aluminium or hollow pulleys and rollers, smaller pulley diameters (remember J grows with r⁴ for solid rollers).\n'
        '- Use a smaller screw lead (less reflected inertia) if the screw speed allows it.\n'
        '- Choose a "medium" or "high inertia" motor series, which has a heavier rotor for the same torque.\n'
        '- Make the mechanics stiffer (rigid couplings, wider belts, short screws): this raises the resonance frequency, so a higher ratio becomes acceptable.\n'
        'Example: the conveyor above has 0.000195 kg·m² at the motor. With a motor rotor of 0.00003 kg·m² the ratio is 6.5: fine for a general axis, too high for very fast indexing.',
        formulas: ['Ratio = J(load at motor) ÷ J(motor) | J(load at motor) = everything except the motor, after the gearbox (kg·m²); J(motor) = rotor inertia (kg·m²)']),
  ],
  // =========================================================================================== 05 Work, energy and power
  'mb-05|Work': [
    LessonSection('Force at an angle',
        'Only the part of the force that points along the movement does work. If the force makes an angle θ with the direction of motion, '
        'the useful part is F × cos θ.\n'
        'Example: a trolley is pulled 10 m with a rope force of 100 N at 30° above the floor. W = 100 × 10 × cos 30° = 100 × 10 × 0.866 ≈ 866 J. '
        'The vertical part of the rope force (F × sin θ) does no work; it only lifts the trolley a little off its wheels.\n'
        'At θ = 90° (carrying a box level across a room) the work done on the box is zero. '
        'When the force points against the motion (θ = 180°) the work is negative: friction and brakes do negative work and take energy out.',
        formulas: ['W = F × s × cos θ | W = work (J); F = force (N); s = distance moved (m); θ (theta) = angle between the force and the motion'],
        diagram: 'formula:W = F × s', caption: 'Work grows while the force moves the block.'),
    LessonSection('Work of a varying force',
        'When the force changes along the way, work is the area under the force–distance graph. For a spring the force grows in a straight line '
        'from 0 to k × x, so the area is a triangle: W = ½ × k × x².\n'
        'Example: a spring with k = 10 N/mm (10 000 N/m) compressed by 20 mm (0.02 m): W = ½ × 10 000 × 0.02² = 2 J. '
        'Compressing it to 40 mm takes 8 J, four times as much, because x is squared.\n'
        'This is the energy a return spring or a spring buffer stores and gives back.',
        formulas: [
          'W = ½ × k × x² | W = work stored in the spring (J); k = spring rate (N/m); x = compression or stretch (m)',
        ]),
    LessonSection('Work of a torque',
        'A torque that turns something through an angle also does work. The rotary twin of W = F × s is W = T × θ, with the angle in radians '
        '(one full turn = 2π rad ≈ 6.28 rad).\n'
        'Example: a screw jack handle turned with 20 N·m for 10 full turns: θ = 10 × 2π ≈ 62.8 rad, W = 20 × 62.8 ≈ 1257 J.\n'
        'If the jack lifts 1000 kg by 0.1 m, the useful work is 1000 × 9.81 × 0.1 ≈ 981 J, so its efficiency is 981 ÷ 1257 ≈ 0.78.',
        formulas: ['W = T × θ | W = work (J); T = torque (N·m); θ = angle turned (rad); One turn is 2π rad']),
  ],
  'mb-05|Energy: moving and raised': [
    LessonSection('The work–energy theorem',
        'The net work done on a body equals the change in its kinetic energy. This one rule lets you find stopping forces without knowing the time.\n'
        'Example: a 200 kg carriage moving at 1.5 m/s hits a shock absorber with 50 mm stroke. '
        'E = ½ × 200 × 1.5² = 225 J. Average stopping force = 225 ÷ 0.05 = 4500 N. '
        'With a rubber stop that squeezes only 5 mm, the force would be 45 000 N: ten times higher. A longer stroke always means a gentler stop.',
        formulas: [
          'F × s = ½ × m × v² − ½ × m × u² | F = net force (N); s = distance (m); m = mass (kg); u = speed at the start (m/s); v = speed at the end (m/s)',
          'F(average) = E ÷ s | F(average) = average stopping force (N); E = energy to absorb (J); s = stopping distance or stroke (m)',
        ],
        diagram: 'formula:E(kinetic) = ½ × m × v²', caption: 'Twice the speed gives four times the energy.'),
    LessonSection('Conservation of energy',
        'Energy is never lost, only changed from one form into another. A falling part turns potential energy into kinetic energy; '
        'friction turns kinetic energy into heat.\n'
        'Example: a part slips off a fixture and falls 0.5 m. m × g × h = ½ × m × v², so v = √(2 × 9.81 × 0.5) ≈ 3.1 m/s, whatever its mass. '
        'That is why guards and catch trays matter even for small drops.\n'
        'A pendulum, a spring buffer and a flywheel all store energy and give it back. Losses (friction, heat, noise) are the only reason they do not run for ever.',
        formulas: ['v = √(2 × g × h) | v = speed after falling (m/s); g = 9.81 m/s²; h = height of the fall (m)']),
    LessonSection('Sizing a shock absorber',
        'Industrial shock absorbers are chosen by the energy per stroke and the energy per hour (heat).\n'
        'Energy per stroke = kinetic energy + work done by any drive force that keeps pushing during the stroke.\n'
        'Example: a 50 kg slide at 1 m/s, still pushed by a cylinder with 500 N, absorber stroke 20 mm:\n'
        '| Part | Energy |\n'
        '| Kinetic: ½ × 50 × 1² | 25 J |\n'
        '| Drive: 500 × 0.02 | 10 J |\n'
        '| Total per stroke | 35 J |\n'
        '| At 600 strokes per hour | 21 000 J/h |\n'
        'Pick an absorber whose catalogue limits are above both numbers, with some margin.',
        formulas: [
          'E(stroke) = ½ × m × v² + F(drive) × s | E(stroke) = energy per stroke (J); m = moving mass (kg); v = impact speed (m/s); F(drive) = force still pushing (N); s = absorber stroke (m)',
          'E(hour) = E(stroke) × n | E(hour) = energy per hour (J/h); n = strokes per hour',
        ]),
  ],
  'mb-05|Power': [
    LessonSection('Where P = T × n ÷ 9550 comes from',
        'For rotation, power is torque × angular velocity: P = T × ω. Put ω = 2π × n ÷ 60 and divide by 1000 to get kW:\n'
        'P = T × 2π × n ÷ 60 000 = T × n ÷ 9549 ≈ T × n ÷ 9550.\n'
        'Turned round, it gives the torque a motor delivers: T = 9550 × P ÷ n.\n'
        'Example: a 1.5 kW motor at 1440 rpm gives T = 9550 × 1.5 ÷ 1440 ≈ 9.9 N·m. Through a 20:1 gearbox (η 0.9) the output is 72 rpm and about 9.9 × 20 × 0.9 ≈ 179 N·m. '
        'Same power, much more torque, much less speed.',
        formulas: ['T = 9550 × P ÷ n | T = torque (N·m); P = power (kW); n = speed (rpm)'],
        diagram: 'formula:P = W ÷ t', caption: 'The same work done faster needs more power.'),
    LessonSection('Peak power while accelerating',
        'A moving axis needs most power at the end of the acceleration, when both force and speed are high.\n'
        'Example: a 100 kg carriage, friction 50 N, accelerating at 2 m/s² up to 1 m/s:\n'
        '| Phase | Force | Power at the load |\n'
        '| Accelerating, at top speed | 50 + 100 × 2 = 250 N | 250 × 1 = 250 W |\n'
        '| Constant speed | 50 N | 50 W |\n'
        '| Stopped | 0 N | 0 W |\n'
        'The motor must cover the 250 W peak (servo motors can give about three times their rated torque for short times), '
        'but heating depends on the average, which is much lower.',
        formulas: ['P(peak) = (F(friction) + m × a) × v | P(peak) = highest power (W); F(friction) = friction and other steady forces (N); m = mass (kg); a = acceleration (m/s²); v = top speed (m/s)']),
    LessonSection('Power units and energy cost',
        '| Unit | In kW |\n'
        '| 1 W | 0.001 kW |\n'
        '| 1 HP (imperial) | 0.746 kW |\n'
        '| 1 PS (metric horsepower) | 0.735 kW |\n'
        '| 1 kW | 1.34 HP |\n'
        'Electricity is billed in kWh: one kilowatt running for one hour, 3.6 MJ.\n'
        'Example: a 0.75 kW motor (motor efficiency 0.8) runs 8 hours a day. Input power = 0.75 ÷ 0.8 ≈ 0.94 kW; energy = 0.94 × 8 = 7.5 kWh per day. '
        'At an assumed ₹8 per kWh that is ₹60 a day. The motor rating is the output at the shaft; the meter counts the input.',
        formulas: ['E = P × t | E = energy used (kWh); P = input power (kW); t = running time (h); 1 kWh is 3.6 MJ']),
  ],
  'mb-05|Efficiency': [
    LessonSection('Where the lost power goes',
        'Every watt that does not come out as useful work becomes heat in the drive. P(loss) = P(in) × (1 − η).\n'
        'Example: 1 kW into a worm gearbox with η = 0.6 → 400 W of heat, like a small room heater bolted to the machine. '
        'The same 1 kW through a helical gearbox at 0.95 makes only 50 W of heat.\n'
        'That is why worm gearboxes have a thermal rating as well as a torque rating, and why they run hot on continuous duty.',
        formulas: ['P(loss) = P(in) × (1 − η) | P(loss) = power turned into heat (W); P(in) = input power (W); η = efficiency']),
    LessonSection('An efficiency chain',
        'In a drive the efficiencies multiply, so a few good-looking stages add up to a real loss.\n'
        '| Stage | η | Running total |\n'
        '| Motor | 0.85 | 0.85 |\n'
        '| Helical gearbox | 0.95 | 0.81 |\n'
        '| Timing belt | 0.95 | 0.77 |\n'
        '| Ball screw | 0.90 | 0.69 |\n'
        'Only about 69 % of the electrical power reaches the load; 31 % is heat. Every stage you can leave out saves power and cost.'),
    LessonSection('Back-driving and self-locking',
        'Efficiency also decides whether the load can drive the motor backwards.\n'
        '- High efficiency (ball screw about 0.9, helical gears): the load can turn the screw backwards. A vertical axis will fall when power is off, so it needs a motor brake.\n'
        '- Low efficiency, below about 0.5 (sliding lead screw, many worm gears): the drive is usually self-locking and holds the load by friction. '
        'Do not rely on it alone for safety: vibration can make a self-locking drive creep.\n'
        'The price of self-locking is wasted power: more than half the input becomes heat.'),
  ],
  'mb-05|Choosing motor power': [
    LessonSection('Worked example: a belt conveyor',
        'Data: 100 kg of product on the belt, belt sliding on a steel bed with μ = 0.3, belt speed 0.5 m/s, drive roller Ø100 mm, gearbox η = 0.9, 4-pole motor at 1440 rpm.\n'
        '1. Pull force: F = μ × m × g = 0.3 × 100 × 9.81 ≈ 294 N.\n'
        '2. Power at the belt: P = F × v = 294 × 0.5 ≈ 147 W.\n'
        '3. Roller speed: n = v × 60 ÷ (π × D) = 0.5 × 60 ÷ (π × 0.1) ≈ 95.5 rpm. Roller torque: T = F × D ÷ 2 = 294 × 0.05 ≈ 14.7 N·m.\n'
        '4. Motor power: 147 ÷ 0.9 ≈ 163 W; with a margin of 1.3 → 212 W → choose 0.25 kW.\n'
        '5. Gear ratio: 1440 ÷ 95.5 ≈ 15 → 15:1 gearbox.\n'
        '6. Check: motor torque 9550 × 0.25 ÷ 1440 ≈ 1.66 N·m; at the roller 1.66 × 15 × 0.9 ≈ 22.4 N·m, more than the 14.7 N·m needed. ✓',
        formulas: ['n = v × 60 ÷ (π × D) | n = roller speed (rpm); v = belt speed (m/s); D = roller diameter (m)']),
    LessonSection('Standard sizes and service factors',
        'Induction motors come in standard IEC power steps (kW): 0.18, 0.25, 0.37, 0.55, 0.75, 1.1, 1.5, 2.2, 3, 4, 5.5, 7.5. Always pick the next step up.\n'
        'Gearboxes are chosen with a service factor for the type of load and the hours per day:\n'
        '| Load type | Example | Service factor |\n'
        '| Uniform | Belt conveyor, light packing | 1.0–1.25 |\n'
        '| Moderate shock | Loaded conveyor starts, mixers | 1.25–1.5 |\n'
        '| Heavy shock | Crushers, presses, punching | 1.75–2.0 |\n'
        'Add more for 16–24 hours a day or many starts per hour. Required gearbox rating = output torque × service factor.'),
    LessonSection('Duty cycle and RMS torque',
        'A motor heats up according to the average of its torque squared, not the peak. For servo axes with a repeated cycle, work out the RMS (root mean square) torque.\n'
        'Example cycle: 0.2 s accelerating at 3 N·m, 0.6 s running at 0.5 N·m, 0.2 s braking at 2 N·m, 1 s standing still.\n'
        'Sum of T² × t = 9 × 0.2 + 0.25 × 0.6 + 4 × 0.2 = 2.75; total time 2 s; T(rms) = √(2.75 ÷ 2) ≈ 1.17 N·m.\n'
        'Choose a motor with rated torque above 1.17 N·m and peak torque above 3 N·m. Sizing on the 3 N·m peak alone would give a motor almost three times too big.',
        formulas: ['T(rms) = √((T₁² × t₁ + T₂² × t₂ + T₃² × t₃) ÷ t(cycle)) | T(rms) = RMS torque (N·m); T₁, T₂, T₃ = torque in each part of the cycle (N·m); t₁, t₂, t₃ = time of each part (s); t(cycle) = whole cycle time, rest included (s)']),
  ],
  // =========================================================================================== 06 Stress, strain and pressure
  'mb-06|Stress': [
    LessonSection('Stress concentration at holes and notches',
        'σ = F ÷ A gives the average (nominal) stress. Next to a hole, a groove or a sharp corner the stress lines crowd together and the real peak is much higher. '
        'The stress concentration factor Kt tells you how much.\n'
        'Example: a 50 × 5 mm flat bar with a Ø10 hole carries 10 kN. Net area = (50 − 10) × 5 = 200 mm²; nominal σ = 10 000 ÷ 200 = 50 MPa. '
        'For this hole size Kt is about 2.5, so the edge of the hole sees about 125 MPa.\n'
        'Typical Kt values: small round hole in a wide plate about 3; shaft shoulder with a sharp corner 2–3; with a generous fillet radius 1.3–1.7.\n'
        'For a static load on ductile steel the peak yields a little and spreads out, so Kt matters less. Under repeated (fatigue) loading it decides the life: '
        'most fatigue cracks start at a hole, a keyway or a sharp corner.',
        formulas: ['σ(max) = Kt × σ(nominal) | σ(max) = peak stress at the notch (MPa); Kt = stress concentration factor (no unit); σ(nominal) = F ÷ net area (MPa)'],
        diagram: 'formula:σ = F ÷ A', caption: 'Change the force and the area; the colour shows how hard the steel works.'),
    LessonSection('Bolt stress areas',
        'A bolt does not break across its full diameter but across the threaded part. Catalogues give the tensile stress area A(s) to use in σ = F ÷ A(s).\n'
        '| Thread | Stress area A(s) (mm²) | Load at 8.8 yield (640 MPa up to M16, 660 above) |\n'
        '| M6 | 20.1 | 12.9 kN |\n'
        '| M8 | 36.6 | 23.4 kN |\n'
        '| M10 | 58.0 | 37.1 kN |\n'
        '| M12 | 84.3 | 54.0 kN |\n'
        '| M16 | 157 | 100 kN |\n'
        '| M20 | 245 | 162 kN |\n'
        'Real bolts are tightened to about 70 % of these yield loads; the working load must stay well below that.'),
  ],
  'mb-06|Tension, compression and shear': [
    LessonSection('Pin joints: shear and bearing',
        'A pin through a clevis can fail in two ways: it shears across, or it crushes the hole wall (bearing stress). Check both.\n'
        'Example: Ø10 pin in double shear, 10 kN load, plate thickness 8 mm.\n'
        'Shear: A = π × 10² ÷ 4 = 78.5 mm²; τ = 10 000 ÷ (2 × 78.5) ≈ 64 MPa.\n'
        'Bearing on the 8 mm plate: σ = 10 000 ÷ (10 × 8) = 125 MPa.\n'
        'For steel the shear yield strength is about 0.58 × the tensile yield strength, so a pin of 350 MPa yield can take about 200 MPa in shear before yielding.',
        formulas: [
          'σ(bearing) = F ÷ (d × t) | σ(bearing) = crushing stress on the hole wall (MPa); F = force (N); d = pin diameter (mm); t = plate thickness (mm)',
          'τ(yield) ≈ 0.58 × Re | τ(yield) = shear yield strength (MPa); Re = tensile yield strength (MPa); For ductile steel',
        ]),
    LessonSection('Punching force',
        'Punching a hole in sheet is pure shear: the cut face is the hole perimeter times the sheet thickness.\n'
        'Example: a Ø20 hole in 3 mm mild steel, shear strength about 350 MPa (roughly 0.8 × Rm). '
        'F = π × 20 × 3 × 350 ≈ 66 000 N ≈ 66 kN, about 6.7 tonnes. That tells you the press size before you design the tool.',
        formulas: ['F = π × d × t × τ(shear) | F = punching force (N); d = hole diameter (mm); t = sheet thickness (mm); τ(shear) = shear strength of the sheet (MPa)']),
    LessonSection('Long parts in compression: buckling',
        'A short block in compression crushes. A long, thin rod buckles sideways at a much lower load, without the material reaching its yield stress. '
        'The Euler formula gives the buckling load for a rod pinned at both ends.\n'
        'Example: a Ø10 steel rod, 500 mm long. I = π × 10⁴ ÷ 64 ≈ 491 mm⁴. '
        'F(cr) = π² × 210 000 × 491 ÷ 500² ≈ 4070 N. Crushing it would need 78.5 × 235 ≈ 18 400 N, so buckling comes first by far.\n'
        'If one end is fixed and the other free (like a flag pole), use 2 × L instead of L: the buckling load drops to a quarter. '
        'Check buckling on cylinder piston rods with long strokes, push rods and thin columns.',
        formulas: ['F(cr) = π² × E × I ÷ L² | F(cr) = buckling load (N); E = Young\'s modulus (MPa); I = second moment of area (mm⁴); L = length between pins (mm)']),
  ],
  'mb-06|Strain': [
    LessonSection('Poisson\'s ratio',
        'When a bar is stretched it also gets thinner. The ratio of sideways strain to lengthwise strain is Poisson\'s ratio ν (nu): about 0.3 for steel and 0.33 for aluminium.\n'
        'Example: a Ø20 steel bar stretched to ε = 0.0005. Sideways strain = 0.3 × 0.0005 = 0.00015, so the diameter shrinks by 20 × 0.00015 = 0.003 mm.\n'
        'Small, but it is why a press-fitted pin gets slightly tighter when compressed and looser when pulled.',
        formulas: ['ε(side) = −ν × ε | ε(side) = sideways strain; ν (nu) = Poisson\'s ratio (steel 0.3); ε = lengthwise strain'],
        diagram: 'formula:ε = ΔL ÷ L', caption: 'Strain is stretch per unit length.'),
    LessonSection('Thermal strain and thermal stress',
        'Heat makes a part grow: ε = α × ΔT. If the part is free, it just grows. If it is held between rigid stops, the growth is blocked and turns into stress.\n'
        'Example: a steel bar fixed at both ends warms by 30 °C. σ = 210 000 × 12 × 10⁻⁶ × 30 ≈ 76 MPa of compression, whatever its length. '
        'That is why long frames, rails and pipes get expansion gaps or one floating end.',
        formulas: ['σ = E × α × ΔT | σ = thermal stress when growth is blocked (MPa); E = Young\'s modulus (MPa); α = expansion coefficient (per °C); ΔT = temperature change (°C)']),
  ],
  "mb-06|Stiffness: Young's modulus": [
    LessonSection('Stiffness of a bar',
        'Rearranging ΔL = F × L ÷ (A × E) gives the axial stiffness of a bar, k = A × E ÷ L: the force for each millimetre of stretch.\n'
        'Example: a Ø20 steel bar 1 m long: A = 314 mm², k = 314 × 210 000 ÷ 1000 ≈ 66 000 N/mm. A 10 kN load stretches it only 0.15 mm.\n'
        'Stiffness grows with area and E, and falls with length. Halve the length and the stiffness doubles.',
        formulas: ['k = A × E ÷ L | k = axial stiffness (N/mm); A = cross-section area (mm²); E = Young\'s modulus (MPa); L = length (mm)']),
    LessonSection('Steel or aluminium for stiffness?',
        'Aluminium has a third of the stiffness of steel but also a third of the density. Stiffness per kilogram is almost the same:\n'
        '| Material | E (MPa) | Density (g/cm³) | E ÷ density |\n'
        '| Steel | 210 000 | 7.85 | about 26 800 |\n'
        '| Aluminium | 70 000 | 2.7 | about 25 900 |\n'
        'So an aluminium frame can match a steel one for the same weight, but it must be three times larger in section. '
        'Aluminium extrusions win where shape is free and weight matters; steel wins where space is tight.\n'
        'The shear modulus, used for twisting, is G = E ÷ (2 × (1 + ν)): about 81 000 MPa for steel.',
        formulas: ['G = E ÷ (2 × (1 + ν)) | G = shear modulus (MPa); E = Young\'s modulus (MPa); ν = Poisson\'s ratio']),
  ],
  'mb-06|Pressure': [
    LessonSection('Pressure units',
        '| Unit | Equals |\n'
        '| 1 bar | 100 kPa = 0.1 MPa |\n'
        '| 1 bar | 14.5 psi |\n'
        '| 1 bar | 1.02 kgf/cm² |\n'
        '| 1 psi | 6.9 kPa |\n'
        '| 1 atm | 1.013 bar |\n'
        '| 1 MPa | 10 bar = 1 N/mm² |\n'
        'Gauges show gauge pressure, measured above the air around us. Absolute pressure adds the atmosphere: p(abs) = p(gauge) + 1.013 bar. '
        'Vacuum is a negative gauge pressure; about −1 bar (exactly −1.013 bar at sea level) is the best possible, a perfect vacuum.',
        formulas: ['p(abs) = p(gauge) + 1.013 | p(abs) = absolute pressure (bar); p(gauge) = pressure shown on the gauge (bar)'],
        diagram: 'formula:p = F ÷ A', caption: 'The same force on a smaller piston gives more pressure.'),
    LessonSection('Vacuum cups',
        'A vacuum cup holds by the pressure difference between the air outside and the vacuum inside: F = Δp × A.\n'
        'Example: a Ø40 cup at −0.6 bar (0.06 MPa): A = 1257 mm², F = 0.06 × 1257 ≈ 75 N. '
        'With a safety factor of 2 for a horizontal lift it holds about 37 N, a 3.8 kg part. For vertical lifting (part hanging on the cup face) use a factor of 4 or more.\n'
        'Doubling the cup diameter gives four times the force.',
        formulas: ['F = Δp × A ÷ SF | F = safe holding force (N); Δp = vacuum level (MPa; 0.6 bar is 0.06 MPa); A = cup area (mm²); SF = safety factor, 2 horizontal, 4 vertical']),
    LessonSection('Thin-walled tanks and pipes',
        'Pressure inside a tank pushes the wall outward. In a thin cylinder the wall stress around the circumference (hoop stress) is twice the stress along the length.\n'
        'Example: an air receiver Ø300 mm, 3 mm wall, 10 bar (1 MPa): σ(hoop) = 1 × 300 ÷ (2 × 3) = 50 MPa; σ(long) = 25 MPa. '
        'That is why pipes split lengthwise when they burst. Real pressure vessels are designed to a code with weld factors and corrosion allowance.',
        formulas: [
          'σ(hoop) = p × D ÷ (2 × t) | σ(hoop) = stress around the wall (MPa); p = pressure (MPa); D = diameter (mm); t = wall thickness (mm)',
          'σ(long) = p × D ÷ (4 × t) | σ(long) = stress along the length (MPa); Half the hoop stress',
        ]),
  ],
  "mb-06|Pascal's law": [
    LessonSection('No free lunch: force × distance',
        'A hydraulic jack multiplies force, but not work. The oil pushed out by the small piston fills the big cylinder, so the big piston moves much less.\n'
        'Example: Ø10 and Ø40 pistons, area ratio 16. 100 N on the small piston gives 1600 N. '
        'A 16 mm stroke of the small piston lifts the big piston only 1 mm. Work in = 100 × 16 = 1600 N·mm; work out = 1600 × 1 = 1600 N·mm.',
        formulas: ['s₂ = s₁ × A₁ ÷ A₂ | s₁ = stroke of the small piston (mm); s₂ = movement of the big piston (mm); A₁, A₂ = piston areas']),
    LessonSection('Hydraulic cylinder: force, speed and power',
        'Force comes from pressure, speed comes from flow.\n'
        'Example: a Ø63 bore at 100 bar (10 MPa) with a pump of 10 L/min.\n'
        'Area = π × 63² ÷ 4 ≈ 3117 mm²; force = 10 × 3117 ≈ 31 kN.\n'
        'Flow = 10 L/min = 166 667 mm³/s; speed = 166 667 ÷ 3117 ≈ 53 mm/s.\n'
        'Hydraulic power = 100 × 10 ÷ 600 ≈ 1.7 kW (before pump and motor losses).',
        formulas: [
          'v = Q ÷ A | v = piston speed (mm/s); Q = oil flow (mm³/s; 1 L/min is 16 667 mm³/s); A = piston area (mm²)',
          'P = p × Q ÷ 600 | P = hydraulic power (kW); p = pressure (bar); Q = flow (L/min)',
        ]),
  ],
  'mb-06|Pneumatic cylinder force': [
    LessonSection('Return stroke and choosing the bore',
        'On the return stroke the rod takes up part of the piston area: F = p × π × (D² − d²) ÷ 4.\n'
        'Example: Ø50 bore, Ø20 rod, 6 bar: A = π × (2500 − 400) ÷ 4 ≈ 1649 mm², F = 0.6 × 1649 ≈ 990 N (push was 1178 N).\n'
        'Choosing the bore: decide the load ratio (the share of the theoretical force you will use, 0.5 for a moving load, up to 0.7 for slow clamping), '
        'then D = √(4 × F ÷ (π × p × load ratio)).\n'
        'Example: 500 N load, 5 bar at the machine, load ratio 0.5: D = √(4 × 500 ÷ (π × 0.5 × 0.5)) ≈ 50.5 mm. '
        'Standard bores are 12, 16, 20, 25, 32, 40, 50, 63, 80, 100 mm. Ø50 gives a ratio of 0.51, just acceptable; choose Ø63 if the load may grow.',
        formulas: [
          'F = p × π × (D² − d²) ÷ 4 | F = pull force on the return stroke (N); p = pressure (MPa); D = bore (mm); d = rod diameter (mm)',
          'D = √(4 × F ÷ (π × p × load ratio)) | D = bore needed (mm); F = load (N); p = pressure (MPa); load ratio = share of theoretical force used, 0.5 to 0.7',
        ],
        diagram: 'formula:F = p × π × D² ÷ 4', caption: 'Change the air pressure and the bore.'),
    LessonSection('Air consumption',
        'Compressed air costs money. Each stroke fills the cylinder with air at working pressure; in free (atmospheric) air that volume is (p + 1.013) ÷ 1.013 times bigger.\n'
        'Example: Ø50 bore, 100 mm stroke, 6 bar: volume = 1963 × 100 = 196 300 mm³ = 0.196 L; free air = 0.196 × 7.0 ÷ 1.013 ≈ 1.36 L per stroke. '
        'Out and back is about 2.7 L; at 10 cycles a minute the cylinder uses about 27 L/min of free air. Add the tubing volume and leaks when sizing the compressor.',
        formulas: ['V(free) = A × s × (p + 1.013) ÷ 1.013 | V(free) = free air per stroke (mm³); A = piston area (mm²); s = stroke (mm); p = gauge pressure (bar)']),
  ],
  'mb-06|Factor of safety': [
    LessonSection('Why we need a factor of safety',
        'A factor of safety covers everything we do not know exactly:\n'
        '- the load (shocks, misuse, jams)\n'
        '- the material (strength varies from batch to batch)\n'
        '- the dimensions (tolerances, corrosion, wear)\n'
        '- the calculation (simplified models, stress concentrations)\n'
        '- the consequences (a failure that can hurt someone needs more)\n'
        '| Situation | Typical FoS on yield |\n'
        '| Well-known static load, good material data | 1.5–2 |\n'
        '| Normal machine parts | 2–3 |\n'
        '| Shock loads or uncertain loads | 3–4 |\n'
        '| Lifting equipment, risk to people | 4–6 or as the standard says |'),
    LessonSection('Worked example: sizing a pin',
        'A clevis pin in double shear carries 20 kN. Pin steel yield Re = 350 MPa, FoS = 3.\n'
        '1. Shear yield ≈ 0.58 × 350 ≈ 203 MPa.\n'
        '2. Allowed shear τ = 203 ÷ 3 ≈ 68 MPa.\n'
        '3. Area per cut face = 20 000 ÷ (2 × 68) ≈ 147 mm² → d = √(4 × 147 ÷ π) ≈ 13.7 mm → choose a standard Ø16 pin.\n'
        '4. Check bearing in a 10 mm plate: 20 000 ÷ (16 × 10) = 125 MPa, below 235 ÷ 1.5 ≈ 157 MPa for S235. ✓\n'
        'For repeated loads, also check fatigue: steel endurance is about 0.5 × Rm, and less at notches.',
        formulas: ['d = √(4 × A ÷ π) | d = diameter needed (mm); A = area needed (mm²)']),
  ],
  // =========================================================================================== 07 Material properties
  'mb-07|The tensile test': [
    LessonSection('The test bar and the machine',
        'Test bars are made to a standard (IS 1608 / ISO 6892-1) so results from different labs can be compared. '
        'A round bar has a proportional gauge length L₀ = 5.65 × √A₀, which for a round bar is 5 × d₀: a Ø10 bar has a 50 mm gauge length.\n'
        'The universal testing machine (UTM) pulls the bar at a slow, fixed rate. An extensometer clipped on the gauge length measures the stretch accurately in the elastic range.\n'
        'Example: a Ø10 bar (A₀ = 78.5 mm²) yields at 18.8 kN and breaks after a peak of 33 kN. Re = 18 800 ÷ 78.5 ≈ 240 MPa; Rm = 33 000 ÷ 78.5 ≈ 420 MPa: typical mild steel.',
        formulas: ['L₀ = 5.65 × √A₀ | L₀ = gauge length (mm); A₀ = original area (mm²); For a round bar this is 5 × d₀']),
    LessonSection('Engineering and true stress',
        'The usual curve divides by the original area A₀ (engineering stress). But the bar gets thinner as it stretches, so the real stress on the shrinking area (true stress) is higher, '
        'and it keeps rising right up to fracture even when the engineering curve falls after necking.\n'
        'Before necking: σ(true) = σ × (1 + ε). Example: at σ = 400 MPa and ε = 0.15, σ(true) = 400 × 1.15 = 460 MPa.\n'
        'Design always uses the engineering values from the standard; true stress matters in forming and crash simulation.',
        formulas: ['σ(true) = σ × (1 + ε) | σ(true) = true stress (MPa); σ = engineering stress (MPa); ε = engineering strain; Valid only before necking']),
  ],
  'mb-07|Reading the stress–strain curve': [
    LessonSection('Areas under the curve',
        'The area under the stress–strain curve is energy per unit volume (MPa × strain = MJ/m³).\n'
        '- Area under the elastic part, up to yield: resilience, the energy the material can store and give back like a spring. U(r) = Re² ÷ (2 × E).\n'
        '- Area under the whole curve, up to fracture: toughness, the energy it absorbs before breaking.\n'
        'Example: spring steel with Re = 1200 MPa stores 1200² ÷ (2 × 210 000) ≈ 3.4 MJ/m³; mild steel with Re = 240 MPa only 0.14 MJ/m³. '
        'That is why springs are made of high-strength steel, not mild steel.',
        formulas: ['U(r) = Re² ÷ (2 × E) | U(r) = modulus of resilience (MJ/m³); Re = yield strength (MPa); E = Young\'s modulus (MPa)'],
        diagram: 'formula:σ = E × ε', caption: 'In the straight (elastic) part, stress = E × strain.'),
    LessonSection('Unloading and springback',
        'If you unload a bar after it has yielded, it does not go back along the curve. It comes back along a line parallel to O–A, '
        'recovering only the elastic part of the strain; the rest is permanent set.\n'
        'This is springback in sheet-metal bending: the elastic part of the bend springs back when the tool opens, so the punch must overbend. '
        'High-strength steel and aluminium (high Re ÷ E) spring back more than mild steel.\n'
        'If the bar is loaded again, it stays elastic up to the stress it reached before: it has been strain-hardened. Cold-drawn bar is stronger than hot-rolled for this reason.',
        formulas: ['ε(elastic) = σ ÷ E | ε(elastic) = strain that springs back on unloading; σ = stress reached (MPa); E = Young\'s modulus (MPa)']),
  ],
  "mb-07|Young's modulus (E): stiffness": [
    LessonSection('What changes E and what does not',
        'E depends on the atomic bonds of the base metal, so it hardly changes with alloying or heat treatment.\n'
        'All steels, from S235 to hardened tool steel, have E ≈ 200 000–210 000 MPa. '
        'A stronger steel will carry more load before it yields, but it bends exactly as much under the same load.\n'
        'So if a part bends too much, a stronger grade of the same metal does not help. You need more section (a deeper beam, a bigger diameter), '
        'a shorter span, or a stiffer material.\n'
        'E drops slowly with temperature: about 5 % lower for steel at 200 °C. Plastics are very different: E is low and falls quickly with heat and with time under load (creep).'),
  ],
  'mb-07|Yield strength (Re, Rp0.2)': [
    LessonSection('Common steel grades',
        '| Grade (IS / EN) | Typical use | Re (MPa) | Rm (MPa) |\n'
        '| IS 2062 E250 / S235–S275 | Frames, plates, brackets | 235–250 | 360–510 |\n'
        '| EN8 / C45, normalised (as supplied) | Shafts, pins | about 300 | about 600 |\n'
        '| EN8 / C45, hardened and tempered | Stronger shafts, pins | about 430 | about 700 |\n'
        '| EN19 / 42CrMo4 | Highly loaded shafts, gears (hardened and tempered) | 650–900 | 900–1100 |\n'
        '| SS304 | Food and wet areas | about 210 | about 520 |\n'
        '| Al 6061-T6 | Light brackets, plates | about 275 | about 310 |\n'
        'Values depend on size and condition; always use the figures on the mill test certificate or the standard for your size.\n'
        'Note SS304: very corrosion resistant, but its yield strength is lower than mild steel.'),
    LessonSection('Bolt property classes',
        'Bolt grade numbers carry their strength. For class 8.8: the first number × 100 = Rm (800 MPa); the two numbers multiplied × 10 = Re (8 × 8 × 10 = 640 MPa).\n'
        '| Class | Rm (MPa) | Re (MPa) |\n'
        '| 4.6 | 400 | 240 |\n'
        '| 8.8 | 800 | 640 |\n'
        '| 10.9 | 1000 | 900 |\n'
        '| 12.9 | 1200 | 1080 |\n'
        'Stainless bolts are marked A2-70 or A4-80: the number is Rm ÷ 10, so A2-70 has Rm = 700 MPa.',
        formulas: ['Re = a × b × 10 | Re = yield strength (MPa); a, b = the two numbers of the class, as in 8.8']),
  ],
  'mb-07|Ultimate tensile strength (Rm, UTS)': [
    LessonSection('Yield ratio',
        'The ratio Re ÷ Rm shows how much reserve a material has between first yielding and breaking.\n'
        '- Mild steel: 240 ÷ 420 ≈ 0.57. Plenty of reserve: an overloaded part bends a lot before it breaks.\n'
        '- Hardened and tempered alloy steel: 0.8–0.9. Little reserve: it carries more, but breaks soon after yielding.\n'
        'For structures that must warn before failing (lifting, guarding, crash), a lower yield ratio and good elongation are safer.',
        formulas: ['Yield ratio = Re ÷ Rm | Re = yield strength (MPa); Rm = tensile strength (MPa)']),
  ],
  'mb-07|Ductility: elongation and reduction of area': [
    LessonSection('Worked example from a test',
        'A Ø10 bar with L₀ = 50 mm is broken. The two halves are fitted together: final gauge length L(u) = 64 mm; smallest diameter at the neck 6 mm.\n'
        'A % = (64 − 50) ÷ 50 × 100 = 28 %.\n'
        'A₀ = 78.5 mm², A(u) = π × 6² ÷ 4 ≈ 28.3 mm²; Z % = (78.5 − 28.3) ÷ 78.5 × 100 ≈ 64 %.\n'
        'Both numbers say this is a very ductile mild steel. Ductility is what lets sheet be bent, rivets be closed and bolts stretch without snapping.\n'
        'Rule of thumb for bending: the tighter the bend radius, the more elongation the outer fibre needs. Brittle or very hard sheet cracks on the outside of the bend.'),
  ],
  'mb-07|Ductile and brittle materials': [
    LessonSection('Why brittle parts fail at notches',
        'In a ductile part a stress peak at a hole yields a little and spreads the load to the material next to it. A brittle material cannot yield, '
        'so the peak stays and a crack starts there. The full stress concentration factor Kt acts on brittle parts even under static load.\n'
        'Practical rules for cast iron, hardened steel and glass:\n'
        '- generous fillet radii, no sharp inside corners\n'
        '- keep them in compression where possible: grey cast iron is about 3–4 times stronger in compression than in tension\n'
        '- avoid impact and point loads; use washers and flat seats\n'
        '- higher safety factors, based on Rm'),
    LessonSection('Temperature changes the behaviour',
        'Many ordinary steels become brittle when cold. Below the ductile-to-brittle transition temperature, often between −20 °C and +20 °C for plain carbon steels, '
        'the impact energy drops sharply and the steel can crack like glass.\n'
        'Steel grades for cold or impact service are impact tested: for example S275JR is tested at +20 °C, S275J0 at 0 °C, S275J2 at −20 °C.\n'
        'Aluminium, copper and austenitic stainless steel (SS304, SS316) have no such transition and stay tough in the cold.'),
  ],
  'mb-07|Toughness': [
    LessonSection('The Charpy impact test',
        'A small notched bar (10 × 10 × 55 mm, with a 2 mm V-notch) is hit by a swinging pendulum. The energy it absorbs in breaking, in joules, is its impact toughness.\n'
        'The pendulum starts at height h₁ and swings through to h₂; the energy used is m × g × (h₁ − h₂).\n'
        '| Material | Typical Charpy energy |\n'
        '| Structural steel J0 / J2 grade | 27 J or more at its test temperature |\n'
        '| Tough alloy steel (quenched and tempered) | 50–100 J |\n'
        '| Grey cast iron | a few joules |\n'
        'Strength and toughness are different things: hardened tool steel is very strong but has low toughness; mild steel is weaker but very tough.',
        formulas: ['E = m × g × (h₁ − h₂) | E = impact energy absorbed (J); m = pendulum mass (kg); h₁ = start height (m); h₂ = height after the break (m)']),
  ],
  'mb-07|Hardness': [
    LessonSection('Hardness scales compared',
        'Each test uses a different indenter and load, so the numbers are on different scales. Approximate equivalents for steel:\n'
        '| Brinell HB | Vickers HV | Rockwell HRC | Rm approx. (MPa) | Example |\n'
        '| 120 | 125 | – | 400 | Mild steel |\n'
        '| 200 | 210 | – (about 93 HRB) | 660 | EN8 normalised |\n'
        '| 300 | 315 | about 32 | 1000 | EN19 hardened and tempered |\n'
        '| – | 650 | about 58 | – | Induction-hardened shaft |\n'
        '| – | 750 | about 62 | – | Bearing steel, guide rails |\n'
        'HRC is used above about 20 HRC; softer materials use HB or HRB. Above about 650 HBW (450 HB with the old steel ball) the Brinell ball itself deforms, so very hard steel is measured in HRC or HV.'),
    LessonSection('Hardening and tempering',
        'Steel with enough carbon (above about 0.3 %) can be hardened: heated to about 820–860 °C, then quenched in oil or water. The result is very hard but brittle.\n'
        'Tempering (reheating to 150–650 °C) trades some hardness back for toughness. Low tempering (about 180 °C) keeps 58–62 HRC for wear parts; '
        'high tempering (about 550–650 °C) gives tough shafts at 25–35 HRC.\n'
        'Case hardening (carburising, induction or nitriding) gives a hard, wear-resistant skin on a tough core: the best of both for gears, pins and shafts.\n'
        'Mild steel (about 0.2 % carbon) cannot be through-hardened; it must be carburised first.'),
  ],
  'mb-07|Other properties to check': [
    LessonSection('Fatigue: the S–N curve',
        'Parts under repeated loading (shafts turning, frames vibrating, cylinders cycling) fail at stresses far below Rm. '
        'A fatigue test plots stress against the number of cycles to failure (S–N or Wöhler curve).\n'
        'Steel has an endurance limit: below about 0.5 × Rm (polished test bar, reversed bending) it lasts for ever, in practice more than 10 million cycles. '
        'Aluminium has no endurance limit; it always fails in the end, so it is designed for a finite life.\n'
        'The real limit of a part is lower than the test-bar value: rough surface, large size, notches and corrosion all reduce it, often to 0.2–0.3 × Rm.\n'
        'Example: a shaft turning at 1000 rpm sees 1000 × 60 × 8 = 480 000 cycles in one 8-hour shift: millions within weeks.',
        formulas: ['σ(e) ≈ 0.5 × Rm | σ(e) = endurance limit of a polished steel test bar (MPa); Rm = tensile strength (MPa); Real parts are lower']),
    LessonSection('Worked example: thermal growth of an aluminium beam',
        'A 2 m aluminium profile carries a linear guide bolted to a steel base. The workshop warms from 20 °C to 35 °C.\n'
        'Aluminium: ΔL = 23 × 10⁻⁶ × 2000 × 15 ≈ 0.69 mm. Steel: ΔL = 12 × 10⁻⁶ × 2000 × 15 = 0.36 mm.\n'
        'The difference of about 0.33 mm must go somewhere: bolts slip, the guide bends or the profile bows. '
        'Fix one end and let the other slide in slotted holes, or use the same material for long parts that are bolted together.'),
  ],
  // =========================================================================================== 08 Friction and lubrication
  'mb-08|Friction force': [
    LessonSection('Why area does not matter',
        'Even a ground surface is rough under a microscope. Two parts touch only at the tips of their high spots (asperities), and the real contact area is a tiny fraction of what you see. '
        'Press harder and the tips flatten, so the real contact area grows in proportion to the normal force. Friction comes from these tips sticking and shearing, '
        'so it grows with N and not with the size of the face.\n'
        'This is Amontons\' law, and it is why a wide and a narrow block of the same weight need the same push. '
        'It breaks down for very soft materials (rubber, tyres), where more area does give more grip.',
        diagram: 'formula:F = μ × N', caption: 'Push harder until the push beats μ × N and the block slides.'),
    LessonSection('Friction that does useful work: clamped joints',
        'In a bolted joint, the bolts do not carry sideways loads by shear; the clamp force creates friction between the plates and that friction carries the load.\n'
        'Example: two M10 class 8.8 bolts each tightened to about 26 kN, μ = 0.2 between clean steel plates, one interface. '
        'Slip load = 0.2 × 26 × 2 = 10.4 kN. Use a safety factor of 1.5–2 on slip, so about 5–7 kN working load.\n'
        'Oily or painted faces lower μ and the joint slips sooner. Never trust a joint that depends on friction without a calculation.',
        formulas: ['F(slip) = μ × F(clamp) × n × i | F(slip) = sideways load the joint carries before slipping (N); μ = friction between the plates; F(clamp) = clamp force of one bolt (N); n = number of bolts; i = number of friction faces']),
    LessonSection('Belt friction around a pulley',
        'A belt or rope wrapped around a drum can take far more pull on one side than the other. The ratio grows exponentially with the wrap angle (Euler–Eytelwein).\n'
        'Example: a flat belt with μ = 0.3 and 180° wrap (θ = π rad): e^(0.3 × π) ≈ 2.57. With 100 N on the slack side, the tight side can take 257 N, '
        'so the drum can drive with up to 157 N before the belt slips.\n'
        'More wrap (snub pulleys), more tension or a rubber-lagged drum all raise the driving force of a conveyor.',
        formulas: ['F₁ = F₂ × e^(μ × θ) | F₁ = tight-side tension (N); F₂ = slack-side tension (N); μ = friction coefficient; θ = wrap angle (rad); e ≈ 2.718']),
  ],
  'mb-08|Static and moving friction': [
    LessonSection('Breakaway force',
        'A pusher or cylinder must first overcome static friction, which is higher than the moving friction it will see afterwards.\n'
        'Example: a 30 kg part on a steel table, μs = 0.25, μk = 0.2. Breakaway = 0.25 × 30 × 9.81 ≈ 74 N; while sliding, 0.2 × 30 × 9.81 ≈ 59 N. '
        'Size the actuator for the 74 N plus the force to accelerate the part, and then add the load ratio.\n'
        'Parts that stand still for a long time (over a weekend, in a humid shop) can need even more to break away.'),
    LessonSection('Stick-slip and how to stop it',
        'Stick-slip happens when μs is clearly bigger than μk and the drive is springy. The drive winds up until it beats static friction; '
        'the part jumps forward, friction drops, the part overshoots and sticks again. The result is jerky motion, chatter and poor positioning at slow speeds.\n'
        'Cures:\n'
        '- rolling elements (linear guides, ball screws), where μs and μk are almost equal\n'
        '- PTFE-based or slideway-oil surfaces, which have low and nearly equal μs and μk\n'
        '- a stiffer drive: shorter belts, rigid couplings, bigger screw diameter\n'
        '- avoiding very slow speeds on plain slides'),
    LessonSection('Friction angle and self-locking',
        'The friction angle φ is the slope at which a part just starts to slide: tan φ = μ. A wedge, taper or screw with a smaller angle than φ is self-locking: '
        'it stays put under load without any brake.\n'
        'Example: μ = 0.15 → φ = arctan 0.15 ≈ 8.5°. A Morse taper (about 1.5°) holds a drill chuck by friction alone; '
        'a metric thread (lead angle about 2–3°) stays tight; a ball screw (μ about 0.005) does not lock and will back-drive.',
        formulas: ['φ = arctan μ | φ (phi) = friction angle; μ = coefficient of friction; Self-locking when the wedge angle is less than φ']),
  ],
  'mb-08|Typical coefficients': [
    LessonSection('More values and rolling resistance',
        '| Surfaces | μ |\n'
        '| Brake lining on cast iron | 0.35–0.45 |\n'
        '| Rubber on dry concrete | 0.6–0.8 |\n'
        '| Steel on ice | about 0.03 |\n'
        '| Nylon (PA) on steel | 0.15–0.3 |\n'
        '| UHMW-PE wear strip on steel | 0.1–0.2 |\n'
        '| Bronze bush, greased | 0.05–0.1 |\n'
        'Wheels and castors have rolling resistance instead: F = C(rr) × N. Typical C(rr): steel wheel on steel rail 0.001–0.002; '
        'nylon or polyurethane castor on smooth concrete about 0.01–0.02; rubber tyre on concrete about 0.015.\n'
        'Example: a 500 kg trolley on polyurethane castors with C(rr) = 0.02 needs about 0.02 × 500 × 9.81 ≈ 98 N to keep it rolling, '
        'and more to start it. Values change a lot with floor condition, so test where it matters.',
        formulas: ['F = C(rr) × N | F = rolling resistance (N); C(rr) = rolling resistance coefficient; N = load on the wheels (N)']),
  ],
  'mb-08|Friction on a slope': [
    LessonSection('Pushing up and holding back',
        'To push a part up a slope you must beat the slope part of the weight and friction; to hold it from sliding down, friction helps you.\n'
        'Example: 20 kg block, 30° slope, μ = 0.3. m × g = 196 N; sin 30° = 0.5; cos 30° = 0.866.\n'
        'Push up: 196 × (0.5 + 0.3 × 0.866) ≈ 149 N.\n'
        'Hold back: 196 × (0.5 − 0.3 × 0.866) ≈ 47 N.\n'
        'If the bracket gives a negative number, the block stays by itself (tan θ is less than μ).',
        formulas: [
          'F(up) = m × g × (sin θ + μ × cos θ) | F(up) = force along the slope to push the part up (N); m = mass (kg); θ = slope angle; μ = coefficient of friction',
          'F(hold) = m × g × (sin θ − μ × cos θ) | F(hold) = force needed to stop the part sliding down (N)',
        ]),
    LessonSection('Chutes and inclined conveyors',
        'A gravity chute must be steeper than the friction angle, with margin for dirty or sticky parts. For μ = 0.3, φ ≈ 17°; design the chute at 20–25°.\n'
        'An inclined belt conveyor works the other way round: the product must not slide back on the belt, so the incline must stay below the friction angle of product on belt. '
        'With a rubber belt and cartons (μ about 0.5, φ about 27°), plain belts are usually limited to about 18–20°. Steeper inclines need a rough-top or cleated belt.\n'
        'The motor must also lift the load: add m × g × sin θ to the friction force when sizing the drive.'),
  ],
  'mb-08|Sliding vs rolling': [
    LessonSection('Compare the drive force',
        'A 100 kg carriage moving at 0.5 m/s on three kinds of guide:\n'
        '| Guide | μ | Friction force | Power |\n'
        '| Plain bronze bush | 0.15 | 147 N | 74 W |\n'
        '| PTFE slide | 0.08 | 78 N | 39 W |\n'
        '| Linear guide (rolling) | 0.003 | 2.9 N | 1.5 W |\n'
        'The rolling guide needs about 50 times less force than the bronze bush. The motor, gearbox and belt can all be smaller, and the motion is smoother.'),
    LessonSection('Bearing friction torque',
        'The friction torque of a rolling bearing can be estimated from a friction coefficient referred to the bore: T = μ × F × d ÷ 2.\n'
        'Example: a 6205 deep-groove ball bearing (d = 25 mm) with a 2000 N radial load, μ about 0.0015: '
        'T = 0.0015 × 2000 × 0.0125 ≈ 0.04 N·m.\n'
        'A plain bronze bush of the same bore with μ = 0.1: T = 0.1 × 2000 × 0.0125 = 2.5 N·m, more than 60 times higher and turned into heat.\n'
        'Seals add friction too: a contact-sealed (2RS) bearing has noticeably more drag than a shielded (ZZ) one at high speed.',
        formulas: ['T = μ × F × d ÷ 2 | T = friction torque (N·m); μ = bearing friction coefficient (ball bearing about 0.0015); F = bearing load (N); d = bore diameter (m)']),
  ],
  'mb-08|Lubrication': [
    LessonSection('Three lubrication regimes',
        'How well a lubricant works depends on speed, load and oil thickness (viscosity). This is shown by the Stribeck curve:\n'
        '| Regime | What happens | Typical μ |\n'
        '| Boundary | Surfaces touch; only a thin chemical layer helps (slow speed, heavy load, starting) | 0.05–0.15 |\n'
        '| Mixed | Partly separated by oil, high spots still touch | 0.01–0.05 |\n'
        '| Full film (hydrodynamic) | A complete oil film carries the load; no metal contact | 0.001–0.005 |\n'
        'Starting and stopping are in the boundary regime, so most wear happens then. Slow, heavily loaded slides never reach a full film and need extreme-pressure (EP) additives.'),
    LessonSection('Choosing oil and grease',
        'Oil is graded by viscosity at 40 °C (ISO VG number, in mm²/s): VG 32–46 for hydraulics and light spindles, VG 68 for slideways, VG 220–320 for enclosed gearboxes.\n'
        'Grease is oil held in a soap thickener and graded by stiffness (NLGI number). NLGI 2 lithium or lithium-complex grease is the general choice for bearings and linear guides; '
        'NLGI 00–0 (semi-fluid) suits centralised lubrication systems.\n'
        'Good practice:\n'
        '- fill a bearing only 30–50 % of its free space; too much grease churns and overheats\n'
        '- do not mix greases with different thickeners\n'
        '- use food-grade (NSF H1) lubricants where they may touch food\n'
        '- follow the bearing or guide maker\'s interval; shorten it for dust, heat or water'),
  ],
  // =========================================================================================== eb-01 Voltage, current and resistance
  'eb-01|Voltage (V, volts)': [
    LessonSection('Voltage is energy per charge',
        'Voltage (potential difference) is the energy each coulomb of charge gains or gives up between two points: 1 V = 1 joule per coulomb.\n'
        'Example: when 1 C of charge passes through a 24 V coil, it gives 24 J of energy to the coil. A voltage is always measured between two points; '
        '"the voltage of a wire" really means its voltage against neutral, 0 V or earth.\n'
        'A voltage drop is the voltage lost across a part: a lamp, a resistor or a long cable.',
        formulas: ['V = W ÷ Q | V = voltage (V); W = energy (J); Q = charge (C, coulomb)']),
    LessonSection('Voltage bands',
        'IEC standards sort voltages into bands, and the rules for wiring, distance and protection depend on the band:\n'
        '| Band | AC | DC | Examples |\n'
        '| Extra-low voltage (ELV) | up to 50 V | up to 120 V | 24 V DC control, 12 V lighting |\n'
        '| Low voltage (LV) | up to 1000 V | up to 1500 V | 230 V sockets, 415 V motors |\n'
        '| High voltage (HV) | above 1000 V | above 1500 V | 11 kV and 33 kV distribution lines |\n'
        'Machine control circuits use ELV (24 V DC) so that touching a control wire is not dangerous.'),
  ],
  'eb-01|Current (I, amperes)': [
    LessonSection('Charge, current and time',
        'Current is charge per second: I = Q ÷ t. A 2 A current moves 2 coulombs every second; in one hour that is 7200 C. '
        'Battery capacity in ampere-hours (Ah) is the same idea: a 7 Ah battery can give 7 A for 1 hour or 0.7 A for 10 hours (roughly).\n'
        'The electrons themselves drift slowly, a fraction of a millimetre per second, but the push travels along the wire at nearly the speed of light, '
        'so a lamp lights the moment you switch on.',
        formulas: ['Q = I × t | Q = charge (C or A·s); I = current (A); t = time (s)']),
    LessonSection('What current does to the body',
        'It is current, not voltage, that harms people. Typical effects of AC (50 Hz) through the body:\n'
        '| Current | Effect |\n'
        '| about 1 mA | Just felt as a tingle |\n'
        '| about 10 mA | Muscles cramp; you may not be able to let go |\n'
        '| 30 mA | Breathing can be affected: the RCCB trip level |\n'
        '| 50–100 mA | Danger of heart fibrillation |\n'
        'Body resistance with wet skin can be as low as about 1000 Ω. At 230 V that allows about 230 mA, far into the danger zone. '
        'That is why 30 mA RCCBs and 24 V control circuits are used.'),
  ],
  'eb-01|Resistance (R, ohms Ω)': [
    LessonSection('Resistance of a wire',
        'Resistance grows with length and falls with cross-section: R = ρ × L ÷ A. The resistivity ρ (rho) of copper is about 0.0175 Ω·mm²/m; aluminium 0.028.\n'
        'Example: 100 m of 1.5 mm² copper: R = 0.0175 × 100 ÷ 1.5 ≈ 1.17 Ω. A circuit needs a go and a return wire, so the loop is about 2.3 Ω. '
        'At 5 A that loses 2.3 × 5 ≈ 11.7 V: almost half of a 24 V supply. Long 24 V runs need thicker cable.',
        formulas: ['R = ρ × L ÷ A | R = resistance (Ω); ρ (rho) = resistivity (Ω·mm²/m; copper 0.0175); L = length (m); A = cross-section (mm²)']),
    LessonSection('Resistance changes with temperature',
        'Metal resistance rises with temperature by about 0.4 % per °C for copper (α ≈ 0.0039 per °C).\n'
        'Example: a coil reads 480 Ω at 20 °C. Hot, at 70 °C: R = 480 × (1 + 0.0039 × 50) ≈ 574 Ω. So a hot coil draws less current, and a cold lamp filament, '
        'with a very low resistance, takes a big inrush current at switch-on.\n'
        'Motor makers use this to measure how hot a winding gets: resistance hot vs cold gives the average winding temperature.',
        formulas: ['R(t) = R₀ × (1 + α × ΔT) | R(t) = hot resistance (Ω); R₀ = resistance at the start temperature (Ω); α (alpha) = temperature coefficient (copper 0.0039 per °C); ΔT = temperature rise (°C)']),
  ],
  'eb-01|Conductors and insulators': [
    LessonSection('Cable sizes and colours in panels',
        'Typical copper wire sizes in a machine panel (check the maker\'s current table and the voltage drop):\n'
        '| Size (mm²) | Typical use |\n'
        '| 0.5–0.75 | Sensor and signal wiring, PLC inputs |\n'
        '| 1.0 | Control wiring, relay and contactor coils |\n'
        '| 1.5 | Lighting, small motors, 24 V supply distribution |\n'
        '| 2.5 | Sockets, motors up to a few kW |\n'
        '| 4–6 | Larger motors and feeders |\n'
        'IEC 60204-1 recommends wire colours: black for power, red for AC control, dark blue for DC control, light blue for neutral, '
        'orange for circuits still live when the main switch is off, green-yellow only for protective earth.'),
    LessonSection('Copper or aluminium?',
        'Aluminium has about 1.6 times the resistivity of copper, so it needs a bigger cross-section for the same current, '
        'but it is cheaper and much lighter. Large feeder cables and busbars are often aluminium; panel wiring is copper.\n'
        'Aluminium creeps under screw pressure and forms an oxide layer, so it needs the right lugs and torque. '
        'Never join copper and aluminium directly: use bimetallic lugs, or the joint corrodes and heats up.'),
  ],
  'eb-01|Putting them together': [
    LessonSection('The water analogy',
        '| Electricity | Water in a pipe |\n'
        '| Voltage (V) | Pressure difference |\n'
        '| Current (A) | Flow rate (litres per second) |\n'
        '| Resistance (Ω) | Narrow pipe, valve |\n'
        '| Power (W) | Pressure × flow |\n'
        '| Fuse or MCB | Pressure relief valve |\n'
        'The analogy has limits: a pipe can leak, but current only flows in a closed loop. Open the switch and the current stops everywhere in the loop at once.'),
  ],
  // =========================================================================================== eb-02 Ohm's law and power
  "eb-02|Ohm's law": [
    LessonSection('Worked example: voltage drop to a valve',
        'A 24 V DC solenoid valve draws 0.5 A and sits 60 m from the panel, wired with 0.75 mm² cable.\n'
        '1. Loop length: 2 × 60 = 120 m.\n'
        '2. Resistance: R = 0.0175 × 120 ÷ 0.75 = 2.8 Ω.\n'
        '3. Voltage drop: V = I × R = 0.5 × 2.8 = 1.4 V.\n'
        '4. Voltage at the valve: 24 − 1.4 = 22.6 V. Most 24 V devices accept −10 % (21.6 V), so this works; with 0.5 mm² cable it would be 21.9 V, too close.\n'
        'Always check the voltage at the far end, under load.',
        formulas: ['V(drop) = I × 2 × L × ρ ÷ A | V(drop) = voltage lost in the cable (V); I = current (A); L = one-way length (m); ρ = 0.0175 for copper; A = wire size (mm²)']),
    LessonSection('When Ohm\'s law does not hold',
        'Ohm\'s law is exact for resistors and wires at a fixed temperature. Other parts are not "ohmic":\n'
        '- a lamp filament: its resistance is many times higher when hot than cold\n'
        '- a diode or LED: almost no current until about 0.7 V (or 2–3 V for an LED), then a lot\n'
        '- a motor: its current depends on the load, not only on the winding resistance\n'
        'So a coil resistance measured with a meter tells you the DC current, but an AC coil draws much less than V ÷ R, because of its inductance.'),
  ],
  'eb-02|Power (P, watts)': [
    LessonSection('Why loose terminals burn',
        'Power lost in a resistance grows with the square of the current: P = I² × R.\n'
        'Example: a loose terminal with 0.05 Ω contact resistance carrying 20 A: P = 20² × 0.05 = 20 W, concentrated in one screw. '
        'It heats, oxidises, the resistance rises further and it can melt the terminal block. Tighten terminals to the specified torque and check them with a thermal camera.'),
    LessonSection('Choosing a resistor\'s power rating',
        'A resistor must handle the heat P = I² × R, with a margin of about 2×.\n'
        'Example: an LED on 24 V with a 2.2 kΩ resistor: I ≈ (24 − 2) ÷ 2200 = 0.01 A. P = 0.01² × 2200 = 0.22 W, so a 0.25 W resistor would run hot: choose 0.5 W.\n'
        'The three forms of the power formula give the same answer; pick the one that uses the values you know.',
        formulas: ['P = I² × R = V² ÷ R | P = power (W); I = current (A); R = resistance (Ω); V = voltage across the part (V)']),
  ],
  'eb-02|Energy (kWh)': [
    LessonSection('Estimating the electricity bill',
        '1 kWh = 1000 W for 1 hour = 3.6 MJ.\n'
        'Example: a machine draws an average of 3 kW for 16 hours a day, 26 days a month: E = 3 × 16 × 26 = 1248 kWh. '
        'At an assumed ₹9 per unit that is about ₹11 200 a month.\n'
        'Small loads add up: a 24 V supply feeding 2 A (48 W) day and night uses 48 × 8760 ÷ 1000 ≈ 420 kWh a year. '
        'Switching off idle conveyors and using efficient motors saves real money.',
        formulas: ['E = P × t | E = energy (kWh); P = power (kW); t = time (h)']),
  ],
  'eb-02|Three-phase power': [
    LessonSection('Real, reactive and apparent power',
        'Motors also draw current to build their magnetic field. That current does no useful work but still flows in the cables.\n'
        '- Apparent power S (kVA): what the cables and transformer must carry, S = √3 × V × I.\n'
        '- Real power P (kW): what does useful work, P = S × PF.\n'
        '- Reactive power Q (kVAr): the magnetising part, Q = √(S² − P²).\n'
        'Example: 415 V, 10 A, PF 0.85. S = 1.732 × 415 × 10 ≈ 7.19 kVA; P ≈ 6.11 kW; Q = √(7.19² − 6.11²) ≈ 3.8 kVAr.\n'
        'Factories add power factor correction capacitors to supply the reactive power locally and avoid penalties on the bill.',
        formulas: [
          'S = √3 × V × I | S = apparent power (VA); V = line voltage (V); I = line current (A)',
          'Q = √(S² − P²) | Q = reactive power (VAr); S = apparent power (VA); P = real power (W)',
        ]),
    LessonSection('Current from a motor rating',
        'A motor rating plate gives output power at the shaft. Input power is larger by the efficiency η.\n'
        'Example: 2.2 kW motor, 415 V, PF 0.80, η 0.82: I = 2200 ÷ (1.732 × 415 × 0.80 × 0.82) ≈ 4.7 A. '
        'Rule of thumb for 415 V motors: about 2 A per kW for medium motors, more for small ones.',
        formulas: ['I = P ÷ (√3 × V × PF × η) | I = line current (A); P = shaft power (W); V = line voltage (V); PF = power factor; η = motor efficiency']),
  ],
  // =========================================================================================== eb-03 Series and parallel
  'eb-03|Series': [
    LessonSection('The voltage divider',
        'In series the supply voltage splits in proportion to the resistances. This is used to scale a voltage down for a measurement input.\n'
        'Example: 24 V across 10 kΩ and 4.7 kΩ in series: V₂ = 24 × 4.7 ÷ 14.7 ≈ 7.7 V across the 4.7 kΩ.\n'
        'Do not use a divider to power a load: as soon as the load draws current, the voltage collapses. Use a regulator or a proper supply.',
        formulas: ['V₂ = V × R₂ ÷ (R₁ + R₂) | V₂ = voltage across R₂ (V); V = supply voltage (V); R₁, R₂ = the two resistances (Ω)']),
    LessonSection('Series loads in practice',
        'Two identical 24 V lamps in series on 48 V each get 24 V. If the lamps are different, the one with higher resistance gets more voltage and may burn out, '
        'so never series loads of different ratings.\n'
        'In a safety chain (E-stops, door switches) every contact adds a little resistance. Ten contacts with 0.1 Ω each add only 1 Ω, '
        'which is fine; but a dirty or burnt contact can add enough to make the safety relay drop out at random.'),
  ],
  'eb-03|Parallel': [
    LessonSection('Two resistors in parallel',
        'For two resistors there is a shortcut: R = R₁ × R₂ ÷ (R₁ + R₂). Two equal resistors give half the value.\n'
        'Example: two 480 Ω relay coils in parallel: 480 × 480 ÷ 960 = 240 Ω; at 24 V they draw 0.1 A together, 0.05 A each.\n'
        'The total resistance of a parallel group is always smaller than the smallest branch.',
        formulas: ['R = R₁ × R₂ ÷ (R₁ + R₂) | R = total resistance (Ω); R₁, R₂ = the two branches (Ω)']),
    LessonSection('Adding up the load on a supply',
        'Every PLC output, coil and sensor is in parallel on the 24 V supply, so their currents simply add.\n'
        '| Load | Number | Current each | Total |\n'
        '| Relay coils | 8 | 0.05 A | 0.40 A |\n'
        '| Solenoid valves (2.5 W) | 6 | 0.10 A | 0.60 A |\n'
        '| Sensors | 20 | 0.025 A | 0.50 A |\n'
        '| Sum | | | 1.50 A |\n'
        'Add the PLC and HMI, then the margin, to size the supply (see DC and AC).'),
  ],
  'eb-03|In control circuits': [
    LessonSection('AND, OR and NOT with contacts',
        '| Logic | Wiring | Example |\n'
        '| AND | Contacts in series | Guard closed AND air pressure OK AND start |\n'
        '| OR | Contacts in parallel | Start button OR self-holding contact |\n'
        '| NOT | NC contact | Motor runs when NOT stopped |\n'
        'The same logic is drawn in a PLC ladder diagram: series contacts on a rung are AND, parallel branches are OR.'),
    LessonSection('Why STOP is an NC contact',
        'A STOP button is wired with a normally closed contact in series with the coil. Pressing it breaks the circuit.\n'
        'This is fail-safe: if the wire breaks or a terminal comes loose, the circuit opens and the machine stops, exactly as if STOP had been pressed. '
        'With an NO contact a broken wire would make the STOP button do nothing, and nobody would know until it was needed.\n'
        'START is NO in parallel with the self-holding contact: a broken START wire only means the machine cannot start, which is safe.'),
  ],
  // =========================================================================================== eb-04 DC and AC
  'eb-04|Frequency': [
    LessonSection('Period, frequency and the sine wave',
        'The time of one full cycle is the period T = 1 ÷ f. At 50 Hz, T = 20 ms; each half cycle is 10 ms.\n'
        'The mains voltage follows a sine wave: v = V(peak) × sin(2π × f × t). The term 2π × f = 314 rad/s at 50 Hz.\n'
        'Relays and contactors on AC hum at 100 Hz because the magnetic pull rises and falls twice per cycle; their shading ring reduces this.',
        formulas: ['T = 1 ÷ f | T = period (s); f = frequency (Hz)']),
    LessonSection('Frequency sets motor speed',
        'An induction motor\'s magnetic field turns at the synchronous speed n(s) = 120 × f ÷ p, where p is the number of poles.\n'
        '| Poles | n(s) at 50 Hz | n(s) at 60 Hz | Typical rated speed at 50 Hz |\n'
        '| 2 | 3000 rpm | 3600 rpm | about 2850 rpm |\n'
        '| 4 | 1500 rpm | 1800 rpm | about 1440 rpm |\n'
        '| 6 | 1000 rpm | 1200 rpm | about 960 rpm |\n'
        '| 8 | 750 rpm | 900 rpm | about 720 rpm |\n'
        'The rotor turns a little slower than the field (slip). A machine imported from the USA runs 20 % faster on 60 Hz than here.',
        formulas: ['n(s) = 120 × f ÷ p | n(s) = synchronous speed (rpm); f = frequency (Hz); p = number of poles']),
  ],
  'eb-04|RMS value': [
    LessonSection('Peak, RMS and peak-to-peak',
        'For a sine wave, V(peak) = √2 × V(rms) and peak-to-peak = 2 × V(peak).\n'
        '| Supply | RMS | Peak | Peak-to-peak |\n'
        '| Single-phase | 230 V | 325 V | 650 V |\n'
        '| Line to line | 415 V | 587 V | 1174 V |\n'
        'Insulation and components must withstand the peak, not the RMS value. A VFD rectifies 415 V AC to a DC bus of about 1.35 × 415 ≈ 560 V.',
        formulas: ['V(peak) = √2 × V(rms) | V(peak) = highest value of the wave (V); V(rms) = effective value (V)']),
    LessonSection('True-RMS meters',
        'Cheap meters measure the average of the wave and scale it as if it were a perfect sine. That is fine on clean mains, '
        'but wrong on distorted waves: VFD outputs, SMPS input currents, LED lighting. The error can be 30 % or more.\n'
        'For panels with drives and power supplies, use a true-RMS meter, usually marked "TRMS".'),
  ],
  'eb-04|Why both': [
    LessonSection('Why the grid uses high voltage',
        'The power lost in a line is I² × R. For the same power, a higher voltage needs less current, and the loss falls with the square.\n'
        'Example: 10 kW through a line of 1 Ω.\n'
        '| Voltage | Current | Line loss |\n'
        '| 230 V | 43.5 A | about 1890 W |\n'
        '| 11 kV | 0.91 A | about 0.8 W |\n'
        'Transformers change AC voltage easily, with an efficiency above 95 %. DC cannot be transformed this simply, so the grid is AC.',
        formulas: ['V₁ ÷ V₂ = N₁ ÷ N₂ | V₁, V₂ = primary and secondary voltage (V); N₁, N₂ = number of turns on each winding; For a transformer']),
  ],
  'eb-04|Making DC from AC': [
    LessonSection('Bridge rectifier and smoothing capacitor',
        'A bridge of four diodes flips the negative half-waves up, giving pulses at 100 Hz (twice the mains frequency). '
        'Without smoothing the average is about 0.9 × V(rms). A capacitor charges to the peak and fills the gaps between pulses.\n'
        'Example: a 24 V AC transformer: peak = 1.41 × 24 ≈ 33.9 V; minus two diode drops (2 × 0.7) ≈ 32.5 V DC with no load. '
        'With a 1 A load and a 4700 µF capacitor, the ripple is ΔV = 1 ÷ (100 × 0.0047) ≈ 2.1 V.\n'
        'An unregulated supply like this changes with load and mains voltage; a regulated SMPS holds 24 V steady.',
        formulas: ['ΔV = I ÷ (f × C) | ΔV = ripple voltage (V); I = load current (A); f = ripple frequency (100 Hz for a bridge on 50 Hz); C = capacitance (F)']),
  ],
  'eb-04|The 24 V DC control supply': [
    LessonSection('Worked example: sizing the supply',
        '| Load | Current |\n'
        '| PLC CPU and I/O modules | 0.5 A |\n'
        '| 20 sensors × 25 mA | 0.5 A |\n'
        '| 6 valve coils × 0.1 A | 0.6 A |\n'
        '| 4 relays × 0.05 A | 0.2 A |\n'
        '| HMI | 0.5 A |\n'
        '| Total | 2.3 A |\n'
        'With 30 % margin: 2.3 × 1.3 ≈ 3 A, so choose a 5 A supply (common sizes 2.5, 5, 10, 20 A). The spare capacity also covers coil inrush.\n'
        'PLC inputs accept roughly 20.4–28.8 V (IEC 61131-2), so check the far end of long runs.'),
    LessonSection('Good practice',
        '- Protect each branch (PLC, outputs, field sensors) with its own MCB or electronic circuit breaker, so a short in the field does not stop the PLC.\n'
        '- Connect 0 V to PE at one point (PELV), so an earth fault on the 24 V side is noticed instead of floating.\n'
        '- For critical machines, use two supplies with a redundancy module, or a DC UPS to ride through power cuts.\n'
        '- Mount supplies with free space above and below; heat shortens their life.'),
  ],
  // =========================================================================================== eb-05 Single-phase and three-phase
  'eb-05|Voltages in India': [
    LessonSection('Where the √3 comes from',
        'The three phase voltages are equal in size and 120° apart. The voltage between two phases is the difference of two such arrows, '
        'and geometry gives a length of √3 ≈ 1.732 times one phase voltage.\n'
        '230 V × 1.732 ≈ 398 V, written 400 V; the older 240 V × 1.732 ≈ 415 V. Both names describe the same Indian supply within its tolerance.\n'
        'Measured on a panel: L1–N, L2–N, L3–N about 230–240 V; L1–L2, L2–L3, L3–L1 about 400–415 V; N–PE close to 0 V.',
        formulas: ['V(line) = √3 × V(phase) | V(line) = voltage between two phases (V); V(phase) = voltage from a phase to neutral (V)']),
    LessonSection('Earthing systems',
        'How the neutral and earth are connected at the supply decides how earth faults are cleared:\n'
        '| System | Neutral and earth | Fault cleared by |\n'
        '| TN-S | Separate N and PE all the way from the transformer | MCB or fuse (large fault current) |\n'
        '| TN-C-S | Combined PEN in the supply, split into N and PE at the building | MCB or fuse |\n'
        '| TT | Consumer has its own earth electrode | RCCB (fault current is small) |\n'
        'Once N and PE have been split, they must never be joined again downstream.'),
  ],
  'eb-05|Why motors like 3-phase': [
    LessonSection('Slip',
        'The rotor of an induction motor must turn a little slower than the rotating field, or no current would be induced and there would be no torque. '
        'The difference, as a fraction of the synchronous speed, is the slip.\n'
        'Example: a 4-pole motor (1500 rpm synchronous) running at 1440 rpm: s = (1500 − 1440) ÷ 1500 = 0.04 = 4 %. '
        'More load → more slip → more current. Small motors have 4–6 % slip at full load, large motors 1–2 %.',
        formulas: ['s = (n(s) − n) ÷ n(s) | s = slip (no unit, often in %); n(s) = synchronous speed (rpm); n = actual rotor speed (rpm)']),
    LessonSection('Smooth power and single-phasing',
        'Single-phase power pulses 100 times a second; the three phases together give a constant total power, so a 3-phase motor runs smoother and is smaller for the same output. '
        'A single-phase motor needs a capacitor or a start winding to make a rotating field at all.\n'
        'If one phase is lost (a blown fuse, a loose terminal) while a 3-phase motor is running, it keeps turning on two phases but draws much more current and overheats: single-phasing. '
        'A stopped motor will not start on two phases; it just hums. Overload relays with phase-loss sensitivity and MPCBs trip on it.'),
  ],
  'eb-05|Balanced loads': [
    LessonSection('Neutral current with unbalanced phases',
        'The neutral carries the phasor sum of the three phase currents. When they are equal and 120° apart, they cancel.\n'
        'Example (resistive loads): L1 = 10 A, L2 = 10 A, L3 = 4 A. The sum is not 24 A or 0 A but about 6 A in the neutral.\n'
        'A simple rule for resistive loads: the neutral current is roughly the difference between the largest and smallest phase current when the other two are equal.\n'
        'Beware of many SMPS, LED drivers and computers: their third-harmonic currents add up in the neutral instead of cancelling, '
        'and the neutral can carry more current than any phase. Do not reduce the neutral size in such panels.'),
  ],
  'eb-05|Changing speed with a VFD': [
    LessonSection('Constant V/f and the two speed ranges',
        'Below 50 Hz the VFD keeps voltage ÷ frequency constant: 415 ÷ 50 ≈ 8.3 V per Hz, so at 25 Hz the motor gets about 207 V. '
        'The magnetic flux stays the same and the motor can give its full rated torque.\n'
        'Above 50 Hz the voltage cannot rise further. The flux weakens, and torque falls as 50 ÷ f: the motor gives constant power instead.\n'
        'Example: 2.2 kW, 1440 rpm, 14.6 N·m motor.\n'
        '| Frequency | Speed | Torque available | Power |\n'
        '| 25 Hz | about 720 rpm | 14.6 N·m | 1.1 kW |\n'
        '| 50 Hz | 1440 rpm | 14.6 N·m | 2.2 kW |\n'
        '| 75 Hz | about 2160 rpm | 9.7 N·m | 2.2 kW |\n'
        'At low speed the motor\'s own fan also turns slowly, so long running below about 20–25 Hz at full torque needs a separate cooling fan.',
        formulas: ['T(above 50 Hz) = T(rated) × 50 ÷ f | T = torque available (N·m); T(rated) = rated torque (N·m); f = output frequency (Hz)']),
  ],
  // =========================================================================================== eb-06 Basic components
  'eb-06|Resistor': [
    LessonSection('Colour code and standard values',
        'Each colour is a digit: black 0, brown 1, red 2, orange 3, yellow 4, green 5, blue 6, violet 7, grey 8, white 9. '
        'On a 4-band resistor: digit, digit, multiplier (number of zeros), tolerance (gold ±5 %, silver ±10 %).\n'
        'Example: red, red, red, gold = 2, 2, ×100 = 2200 Ω = 2.2 kΩ ±5 %.\n'
        'Resistors come only in standard steps. The E12 series in each decade: 10, 12, 15, 18, 22, 27, 33, 39, 47, 56, 68, 82. '
        'If you calculate 2000 Ω, choose 2.2 kΩ (less current) or 1.8 kΩ (more).'),
    LessonSection('Sizing an LED resistor',
        'The resistor takes the voltage the LED does not need: R = (V − V(LED)) ÷ I.\n'
        'Example: a red LED (about 2 V) at 10 mA on 24 V: R = (24 − 2) ÷ 0.01 = 2200 Ω; power 0.22 W → use a 0.5 W resistor.\n'
        'Panel indicator lamps with built-in LEDs already contain the resistor; just choose the right voltage version.',
        formulas: ['R = (V − V(LED)) ÷ I | R = series resistor (Ω); V = supply voltage (V); V(LED) = LED forward voltage (red about 2 V, white or blue about 3 V); I = LED current (A)']),
  ],
  'eb-06|Capacitor': [
    LessonSection('Charge, energy and time constant',
        'A capacitor stores charge Q = C × V and energy E = ½ × C × V².\n'
        'Charging through a resistor is not instant: after one time constant τ = R × C it reaches 63 % of the supply voltage, and after 5 τ it is practically full. '
        'Discharging follows the same curve.\n'
        'Example: 100 µF through 10 kΩ: τ = 10 000 × 0.0001 = 1 s; full after about 5 s. This is how simple RC delays and input filters work.',
        formulas: [
          'E = ½ × C × V² | E = stored energy (J); C = capacitance (F); V = voltage (V)',
          'τ = R × C | τ (tau) = time constant (s); R = resistance (Ω); C = capacitance (F)',
        ]),
    LessonSection('Danger: capacitors stay charged',
        'The DC bus capacitors inside a VFD or a servo drive hold hundreds of volts after the power is switched off. '
        'Their warning label says how long to wait (often 5–15 minutes). Always measure the DC bus with a meter before touching anything inside.\n'
        'Electrolytic capacitors have a polarity and a voltage rating. Fitted the wrong way round or over-voltaged, they can burst. '
        'They also age: dried-out capacitors are the most common reason an old power supply fails.'),
  ],
  'eb-06|Inductor / coil': [
    LessonSection('Why switching off a coil makes a spike',
        'A coil resists any change in current: V = L × ΔI ÷ Δt. Switching it off tries to stop the current almost instantly, so Δt is tiny and V becomes huge.\n'
        'Example: a 1 H coil carrying 0.1 A, interrupted in 10 µs: V = 1 × 0.1 ÷ 0.00001 = 10 000 V in theory. In practice an arc or a failing transistor limits it, '
        'but it is enough to burn PLC transistor outputs and relay contacts and to cause electrical noise.\n'
        'The coil had stored E = ½ × L × I² = 5 mJ; the suppressor gives that energy a safe path.',
        formulas: ['V = L × ΔI ÷ Δt | V = induced voltage (V); L = inductance (H, henry); ΔI = change in current (A); Δt = time of the change (s)']),
    LessonSection('Choosing a coil suppressor',
        '| Suppressor | Supply | Effect |\n'
        '| Diode (freewheel) | DC only | Best clamping, but the relay releases slowly |\n'
        '| Diode + Zener | DC only | Good clamping, faster release |\n'
        '| Varistor (VDR) | AC or DC | Clamps at a set voltage, fast release |\n'
        '| RC snubber | AC (also DC) | Damps the spike, little effect on release time |\n'
        'Many contactors have plug-in suppressor modules. Fit them on every coil switched by a PLC output or near electronics.'),
  ],
  'eb-06|Diode': [
    LessonSection('Forward voltage and ratings',
        'A diode conducts once the forward voltage is reached:\n'
        '| Type | Forward voltage |\n'
        '| Silicon diode | about 0.7 V |\n'
        '| Schottky diode | about 0.3–0.5 V |\n'
        '| Red LED | about 2 V |\n'
        '| White or blue LED | about 3 V |\n'
        'Two ratings matter: the maximum forward current I(F), and the maximum reverse voltage V(RRM) it can block. '
        'A 1N4007, a common silicon diode, handles 1 A and 1000 V.\n'
        'A series diode for reverse-polarity protection costs about 0.7 V and gets warm: at 2 A it dissipates about 1.4 W.'),
    LessonSection('Fitting a freewheel diode',
        'Across a DC coil the diode goes in reverse: cathode (the band) to the + side, anode to the 0 V side. In normal operation it blocks; '
        'when the coil is switched off, the coil current circulates through the diode and dies away.\n'
        'Fitted the wrong way round, the diode short-circuits the supply as soon as the output switches on, and the fuse or output blows. Check the band before powering up.'),
  ],
  'eb-06|Transistor': [
    LessonSection('PNP and NPN sensors',
        'A transistor output switches one side of the load:\n'
        '| Sensor output | Switches | PLC input type | Common in |\n'
        '| PNP (sourcing) | +24 V to the input | Sinking input, common to 0 V | India, Europe |\n'
        '| NPN (sinking) | 0 V to the input | Sourcing input, common to +24 V | Japan, Asia |\n'
        'Standard 3-wire colours: brown +24 V, blue 0 V, black output. Mixing a PNP sensor with an input that expects NPN gives a sensor LED that lights but a PLC that sees nothing.'),
    LessonSection('Transistor outputs',
        'A transistor is either fully on (saturated, small voltage drop) or fully off when used as a switch. PLC transistor outputs are usually rated about 0.5 A per point, '
        'with a total limit per group. They switch fast and never wear out, unlike relay outputs, but they only switch DC and are easily destroyed by a short circuit or a coil spike.\n'
        'For loads above the rating, drive an interface relay. MOSFETs, a type of transistor controlled by voltage, are used for larger DC currents.'),
  ],
  // =========================================================================================== eb-07 Earthing and safety
  'eb-07|Protective earth (PE)': [
    LessonSection('Fault loop and trip time',
        'When a live wire touches an earthed frame, the fault current flows round the loop: supply transformer, phase conductor, fault, PE conductor, back to the transformer. '
        'It is limited by the loop impedance Z(s): I(fault) = U₀ ÷ Z(s).\n'
        'Example: Z(s) = 1.0 Ω on 230 V gives 230 A. A C16 MCB trips magnetically (instantly) between 5 and 10 × 16 A = 80–160 A, so it clears the fault in milliseconds.\n'
        'For the MCB to trip in time, Z(s) must be below about 230 ÷ 160 ≈ 1.4 Ω. Electricians measure it with a loop tester. '
        'Final circuits up to 32 A must disconnect within 0.4 s (IEC 60364).',
        formulas: ['I(fault) = U₀ ÷ Z(s) | I(fault) = earth fault current (A); U₀ = phase-to-earth voltage (V); Z(s) = earth fault loop impedance (Ω)']),
    LessonSection('MCB trip curves',
        '| Curve | Instant trip at | Use |\n'
        '| B | 3–5 × In | Lighting, sockets, long cables |\n'
        '| C | 5–10 × In | General loads, small motors, control transformers |\n'
        '| D | 10–20 × In | Large inrush: transformers, big motors |\n'
        'A D-curve MCB needs a much lower loop impedance to trip on an earth fault. Choose the lowest curve that does not trip on inrush.'),
  ],
  'eb-07|Insulation': [
    LessonSection('Doing an insulation test',
        '1. Isolate and lock off; prove dead.\n'
        '2. Disconnect electronics (VFDs, PLCs, SMPS, surge protectors): the 500 V test can destroy them.\n'
        '3. Test each conductor to PE, and between conductors, at 500 V DC for about 1 minute.\n'
        '4. Discharge the cable after the test; it stores charge like a capacitor.\n'
        'For circuits up to 500 V, at least 1 MΩ is required (IEC 60364-6). New motors and cables usually read hundreds of MΩ; '
        'a falling trend over the years warns of damp or damaged insulation before it fails.'),
    LessonSection('IP ratings',
        'IP = Ingress Protection. The first digit is protection against solids, the second against water:\n'
        '| Code | Meaning | Typical use |\n'
        '| IP20 | Finger-safe, no water protection | Terminals and devices inside a panel |\n'
        '| IP54 | Dust-protected, splashing water | Panels in a normal workshop |\n'
        '| IP65 | Dust-tight, water jets | Sensors, panels in wash-down areas |\n'
        '| IP67 | Dust-tight, short immersion to 1 m | Field sensors, connectors |\n'
        'A panel is only as good as its worst opening: cable glands, fans and door seals must match the rating.'),
  ],
  'eb-07|Shock protection': [
    LessonSection('RCCB types and ratings',
        'An RCCB compares the current going out on the live conductors with the current coming back on neutral. If more than its rating (30 mA) is missing, it must be leaking somewhere, '
        'possibly through a person, and it trips.\n'
        '| Type | Detects | Use |\n'
        '| AC | Sine-wave leakage only | Simple resistive loads |\n'
        '| A | Also pulsing DC leakage | Most electronics, single-phase drives |\n'
        '| B | Also smooth DC leakage | 3-phase VFDs, EV chargers |\n'
        '30 mA is for protecting people; 100–300 mA types protect against fire. Press the test button regularly (monthly is often recommended); an RCCB that never trips is a broken RCCB.\n'
        'An RCCB does not protect against touching L and N at the same time: no current is missing, so it cannot see it.'),
  ],
  'eb-07|Lock-out, tag-out (LOTO)': [
    LessonSection('The LOTO steps',
        '1. Prepare: know every energy source of the machine.\n'
        '2. Tell everyone affected.\n'
        '3. Stop the machine normally.\n'
        '4. Isolate every source: main switch, air valve, hydraulic supply.\n'
        '5. Fit your personal lock and tag to each isolator; keep the key.\n'
        '6. Release stored energy (see below).\n'
        '7. Verify: test the tester on a known live source, test for dead, then test the tester again (live–dead–live). Try the START button.\n'
        '8. Do the work. 9. Remove tools, refit guards, tell people, and only then remove your own lock.'),
    LessonSection('Stored energy',
        'Switching off the main isolator is not enough. Check for:\n'
        '| Energy | Example | Make safe by |\n'
        '| Electrical | VFD and servo capacitors | Wait the time on the label, measure |\n'
        '| Pneumatic | Air left in cylinders and tanks | Exhaust valve, check the gauge reads 0 |\n'
        '| Hydraulic | Accumulators, trapped oil | Bleed down to 0 bar |\n'
        '| Gravity | Raised loads, vertical axes | Lower or block mechanically |\n'
        '| Springs | Return springs, clamps | Release or block |\n'
        '| Motion | Flywheels, coasting rollers | Wait for full stop |'),
  ],
  // =========================================================================================== eb-08 Multimeter
  'eb-08|Voltage': [
    LessonSection('Measurement categories (CAT)',
        'The CAT rating says how big a voltage surge the meter can survive without exploding in your hand:\n'
        '| Category | Where | Example |\n'
        '| CAT II | Plug-in equipment | Appliances, tools at the socket |\n'
        '| CAT III | Fixed installation | Distribution boards, machine panels, motors |\n'
        '| CAT IV | Origin of the supply | Main incoming cable, energy meter |\n'
        'For panel work use at least CAT III 600 V, with fused test leads and finger guards.'),
    LessonSection('Ghost voltages',
        'A digital meter has a very high input resistance (about 10 MΩ). On a disconnected wire running next to live cables it can read tens of volts picked up by capacitive coupling, '
        'even though the wire cannot deliver any real current.\n'
        'Use the meter\'s LoZ (low impedance) mode or a two-pole voltage tester for proving dead: they load the wire and the ghost voltage disappears.\n'
        'For a 24 V problem, measure at the device under load, not only at the supply terminals.'),
  ],
  'eb-08|Resistance and continuity': [
    LessonSection('Checking coils and motor windings',
        'You can work out what a coil should read: R = V² ÷ P. A 24 V DC relay coil of 1 W should read about 576 Ω. '
        'Much lower means shorted turns; OL (open) means a broken winding.\n'
        'For a 3-phase motor, disconnect it and measure U1–U2, V1–V2, W1–W2. The three windings should read the same within a few percent; '
        'a small motor reads a few ohms, a large one well under 1 Ω (use a low-ohm meter).\n'
        'Remember: AC coils read a low DC resistance because their current is limited by inductance in service.',
        formulas: ['R = V² ÷ P | R = expected coil resistance (Ω); V = rated coil voltage (V, DC); P = coil power (W)']),
  ],
  'eb-08|Current': [
    LessonSection('Reading motor currents',
        'Clamp each phase in turn and compare with the rating plate. A healthy motor at full load draws close to its rated current, with all three phases nearly equal.\n'
        'Example: rated 4.7 A; readings 4.2, 4.6 and 4.0 A. Average 4.27 A; largest deviation 0.33 A; imbalance = 0.33 ÷ 4.27 ≈ 7.8 %. '
        'Above about 10 % look for a bad contact, a weak supply phase or a winding fault.\n'
        'Current well above the rating means overload or a mechanical problem; much lower than usual can mean a slipping belt or a broken coupling.',
        formulas: ['Imbalance % = max deviation ÷ average × 100 | max deviation = largest difference from the average (A); average = mean of the three phase currents (A)']),
    LessonSection('Safe current measurement',
        '- Never put the probes across a supply with the lead in the A socket: the meter is a short circuit in that mode. Good meters have a high-energy fuse for this; replace it only with the same type.\n'
        '- A clamp meter for DC (Hall effect type) is needed for 24 V DC and battery currents; AC-only clamps read nothing on DC.\n'
        '- A 4–20 mA sensor loop can be measured in series, or without opening it using a milliamp clamp.'),
  ],
  // =========================================================================================== el-01 What is industrial automation?
  'el-01|Why automate': [
    LessonSection('Payback: does it pay?',
        'Automation is usually justified by the payback time: cost ÷ yearly saving.\n'
        'Example with assumed figures: an automatic loading station costs ₹12 lakh. It removes one operator on each of two shifts (2 × ₹20 000 a month = ₹4.8 lakh a year) '
        'and cuts scrap by ₹2.4 lakh a year. The saving is ₹7.2 lakh a year, so the payback is 12 ÷ 7.2 ≈ 1.7 years. Extra output, if it can be sold, shortens it further.\n'
        'Many factories approve projects that pay back in 1–3 years. Do not forget running costs: maintenance, spares, energy and programming changes.',
        formulas: ['Payback = cost ÷ yearly saving | Payback = time to earn back the investment (years); cost = total project cost (₹); yearly saving = money saved each year (₹)']),
    LessonSection('OEE: measuring a machine',
        'Overall Equipment Effectiveness combines the three ways a machine loses output:\n'
        '| Factor | Question | Example |\n'
        '| Availability | Was it running when planned? | 0.90 (breakdowns, changeovers) |\n'
        '| Performance | Did it run at full speed? | 0.95 (small stops, slow cycles) |\n'
        '| Quality | Were the parts good? | 0.99 (scrap, rework) |\n'
        'OEE = 0.90 × 0.95 × 0.99 ≈ 0.85, often called world class. Many manual lines run at 50–60 %. Automation projects should say which factor they improve.',
        formulas: ['OEE = availability × performance × quality | OEE = overall equipment effectiveness (0 to 1); each factor is between 0 and 1']),
  ],
  'el-01|The three layers': [
    LessonSection('Digital and analog signals',
        'Sensors send two kinds of signals:\n'
        '- Digital (on/off): a proximity sensor, limit switch or push button gives 24 V or 0 V.\n'
        '- Analog (a value): a pressure or temperature transmitter gives a current of 4–20 mA (or a voltage of 0–10 V) in proportion to the measured value.\n'
        '4 mA, not 0 mA, means the bottom of the range, so a broken wire (0 mA) can be told apart from a real zero.\n'
        'Example: a 0–10 bar transmitter sending 12 mA: p = 0 + (12 − 4) ÷ 16 × 10 = 5 bar.',
        formulas: ['Value = min + (I − 4) ÷ 16 × (max − min) | Value = measured value; I = signal current (mA); min, max = the range of the transmitter']),
    LessonSection('Open and closed loop',
        'Open loop: the controller gives a command and trusts it was done. A conveyor runs for 5 s and assumes the box arrived.\n'
        'Closed loop: a sensor measures the result and the controller corrects the error. A temperature controller switches the heater until the thermocouple reads the set point; '
        'a servo drive corrects its position from the encoder thousands of times a second.\n'
        'Above the machine are more layers: HMI and SCADA (operators watch and command), MES (production tracking) and ERP (orders, stock). '
        'Data flows up, orders flow down.'),
  ],
  'el-01|Where we start': [
    LessonSection('Relay logic and PLC compared',
        '| | Relay-contactor control | PLC |\n'
        '| Logic | Wires between contacts | Program in memory |\n'
        '| Change the sequence | Rewire the panel | Edit the program |\n'
        '| Timers and counters | One relay each | Hundreds, almost free |\n'
        '| Fault finding | Meter and drawing | Online view of every signal |\n'
        '| Good for | Very simple machines, safety circuits | Anything with a sequence |\n'
        'Even with a PLC, the motor power circuit, the contactors and the emergency stop chain are still built with the same devices. '
        'That is why this course starts with them.'),
  ],
  // =========================================================================================== el-02 The control cabinet
  'el-02|Power and protection': [
    LessonSection('Device letters on drawings',
        'Every device has a letter code that matches its label in the panel (based on IEC 81346; older drawings use slightly different letters):\n'
        '| Letter | Device |\n'
        '| Q | Main switch, MPCB, contactor (switches power) |\n'
        '| F | Fuse, MCB, overload relay (protects) |\n'
        '| K | Relay, contactor (older drawings), timer |\n'
        '| S | Push button, selector switch |\n'
        '| P or H | Pilot lamp |\n'
        '| T | Transformer, power supply |\n'
        '| M | Motor |\n'
        '| X | Terminal strip |\n'
        'So "Q1" is usually the main isolator and "K1" the first contactor.'),
    LessonSection('Breaking capacity and fuse types',
        'A breaker must be able to interrupt the largest current that can flow at its position: its breaking capacity (Icu or Icn, in kA) must be above the prospective short-circuit current. '
        'Typical MCBs are 6 or 10 kA; near a big transformer, the fault level can be far higher.\n'
        'Fuse types by letters:\n'
        '| Type | Protects |\n'
        '| gG | Cables and general loads (full range) |\n'
        '| aM | Motor circuits: short circuit only, with a separate overload relay |\n'
        '| gR / aR | Semiconductors: VFD and soft starter inputs (very fast) |'),
  ],
  'el-02|Control devices': [
    LessonSection('Timer relays',
        '| Function | What it does | Typical use |\n'
        '| On-delay | Contact changes a set time after the coil is energised | Star-delta changeover, delayed start |\n'
        '| Off-delay | Contact changes back a set time after the coil is switched off | Fan run-on after a heater stops |\n'
        '| Interval | Contact is on for a set time after start | Lubrication pulse |\n'
        '| Flasher | Contact switches on and off repeatedly | Warning lamp |\n'
        'Multi-function timers have all of these, chosen with a selector on the front.'),
    LessonSection('Colours of buttons and lamps',
        'IEC 60204-1 gives colours so every operator understands a panel at once:\n'
        '| Colour | Push button | Lamp |\n'
        '| Red | Emergency stop (on a yellow background) | Emergency, danger |\n'
        '| Yellow | Abnormal condition, intervene | Abnormal, warning |\n'
        '| Blue | Mandatory action, such as reset | Action required |\n'
        '| Green | Start allowed (white preferred) | Normal |\n'
        '| White, grey, black | Start (white), stop (black) | Neutral information |\n'
        'Never use red for START.'),
  ],
  'el-02|Wiring and layout': [
    LessonSection('Heat inside the panel',
        'Every device turns some power into heat: drives about 2–3 % of their power, supplies 10–15 %, contactors a few watts. '
        'A closed steel panel loses heat through its surface: ΔT ≈ P ÷ (k × A), with k ≈ 5.5 W/m²·K for painted sheet steel.\n'
        'Example: 300 W of losses, 3 m² of free surface: ΔT = 300 ÷ (5.5 × 3) ≈ 18 K. On a 40 °C day the inside reaches 58 °C, too hot for most drives and PLCs (often 40–55 °C maximum).\n'
        'A filter fan moves heat out: for a 10 K rise, airflow ≈ 3.1 × 300 ÷ 10 ≈ 93 m³/h. In dusty or hot places use a panel air conditioner.',
        formulas: [
          'ΔT = P ÷ (k × A) | ΔT = temperature rise inside (K); P = heat losses (W); k = heat transfer (about 5.5 W/m²·K for painted steel); A = free surface area (m²)',
          'V = 3.1 × P ÷ ΔT | V = fan airflow needed (m³/h); P = heat losses (W); ΔT = allowed temperature rise (K)',
        ]),
    LessonSection('Good panel practice',
        '- Leave about 20–30 % spare space on rails and in ducts for changes.\n'
        '- Fill ducts only to about 70 %; overfilled ducts trap heat and cannot be closed.\n'
        '- Separate power cables (motor, VFD output) from signal cables; cross them at right angles; use shielded cable for VFD motors and analog signals.\n'
        '- Every wire has a ferrule at both ends with its number; use bootlace ferrules on stranded wire.\n'
        '- Keep an up-to-date drawing in the door pocket.'),
  ],
  'el-02|Control voltage': [
    LessonSection('Sizing a control transformer',
        'A contactor coil on AC draws a large inrush (pull-in) power for a few cycles, often 6–10 times its holding power.\n'
        'Size the transformer for the holding power of everything that can be on together, plus the inrush of the largest coil that can pull in at the same time.\n'
        'Example: five contactors at 10 VA holding each; the biggest pulls in at 80 VA. Need ≈ 4 × 10 + 80 = 120 VA → choose 160 VA (standard sizes 63, 100, 160, 250 VA).\n'
        'An undersized transformer makes contactors chatter or not pull in when several start together.'),
    LessonSection('Earth one side of the control circuit',
        'One side of the control circuit (0 V or the transformer neutral) is connected to PE, and every coil is wired with one end to this earthed side.\n'
        'Then an earth fault anywhere in the control wiring trips the protection instead of energising a coil. With a floating control circuit, '
        'two earth faults could start a motor by themselves. IEC 60204-1 requires either an earthed control circuit or an insulation monitor.'),
  ],
  // =========================================================================================== el-03 Contactors
  'el-03|Coil': [
    LessonSection('Pull-in, holding and drop-out',
        'An AC coil takes a big current to pull the armature in (the air gap is large) and much less to hold it.\n'
        'Example: a 230 V AC coil with 70 VA inrush and 8 VA holding: 70 ÷ 230 ≈ 0.30 A for a few cycles, then 8 ÷ 230 ≈ 0.035 A.\n'
        'Coils pull in reliably from about 85 % of the rated voltage and drop out when the voltage falls well below that. '
        'A long thin control cable or a weak supply can stop a coil pulling in; it then hums, gets hot and burns.\n'
        'DC coils have no inrush effect from the gap, so they are bigger or use an electronic economy circuit.'),
  ],
  'el-03|Main contacts': [
    LessonSection('Utilisation categories',
        'A contactor\'s current rating depends on what it switches:\n'
        '| Category | Load | Duty |\n'
        '| AC-1 | Resistive, heaters | Easy: current is the same at make and break |\n'
        '| AC-3 | Squirrel-cage motors | Start, then switch off while running |\n'
        '| AC-4 | Motors inched or plugged | Switching off during start: hardest duty |\n'
        'Example: a small contactor may be rated AC-3 9 A (4 kW at 400 V) but AC-1 25 A. Use the AC-3 rating for motors, and derate heavily for inching.\n'
        'Electrical life is typically around a million AC-3 operations; mechanical life about ten million.'),
  ],
  'el-03|Auxiliary contacts': [
    LessonSection('The full numbering system',
        'The second digit gives the function:\n'
        '| Second digits | Function |\n'
        '| 1-2 | NC contact |\n'
        '| 3-4 | NO contact |\n'
        '| 5-6 | NC with a special function (timer, overload) |\n'
        '| 7-8 | NO with a special function |\n'
        'So: 13-14 first NO, 21-22 second (NC), 31-32 third (NC), 43-44 fourth (NO). Overload relay: 95-96 NC, 97-98 NO. '
        'On a timer, 55-56 is a delayed NC and 67-68 a delayed NO.'),
    LessonSection('Mirror and linked contacts',
        'In safety circuits it matters that an NC auxiliary contact can never be closed while a main contact is welded shut. '
        'Contactors with mirror contacts (IEC 60947-4-1) guarantee this, and safety relays use them to check that the contactor really dropped out.\n'
        'Safety relays with force-guided (linked) contacts do the same: NO and NC can never both be closed.'),
  ],
  'el-03|NO and NC': [
    LessonSection('Step by step: the self-holding circuit',
        'Wiring: STOP (NC) in series → START (NO) in parallel with K1 13-14 → coil K1 A1-A2.\n'
        '1. Press START: current flows through STOP and START to the coil. K1 pulls in.\n'
        '2. K1 13-14 closes in parallel with START.\n'
        '3. Release START: the coil stays on through 13-14. This is the latch.\n'
        '4. Press STOP: the circuit opens, the coil drops out, 13-14 opens. Releasing STOP does not restart the motor.\n'
        'After a power cut the latch is lost, so the machine does not restart by itself: no-volt protection.'),
    LessonSection('Interlocking forward and reverse',
        'A reversing starter has two contactors, K1 (forward) and K2 (reverse), which swap two phases. If both closed together, they would short-circuit two phases.\n'
        'An NC contact of K2 is wired in series with the coil of K1, and an NC contact of K1 in series with K2. Whichever pulls in first locks out the other. '
        'Reversing contactor sets also add a mechanical interlock between them, so the protection does not depend on wiring alone.'),
  ],
  // =========================================================================================== el-04 Motor protection
  'el-04|Short circuit': [
    LessonSection('How big is a short circuit?',
        'The short-circuit current is set by the transformer and cables. At the transformer terminals: I(sc) ≈ I(rated) ÷ uk, where uk is its impedance voltage (often 4–6 %).\n'
        'Example: 500 kVA, 415 V, uk = 5 %: I(rated) = 500 000 ÷ (1.732 × 415) ≈ 696 A; I(sc) ≈ 696 ÷ 0.05 ≈ 13.9 kA. '
        'Cables reduce it further down the line, but a panel near the transformer may see 10 kA or more.\n'
        'Every breaker and fuse there must be able to break that current, or it can explode instead of clearing the fault.',
        formulas: ['I(sc) = I(rated) ÷ uk | I(sc) = short-circuit current at the transformer (A); I(rated) = transformer rated current (A); uk = impedance voltage (as a fraction, 0.05 for 5 %)']),
    LessonSection('Type 1 and type 2 coordination',
        'After a short circuit, what state is the starter allowed to be in?\n'
        '- Type 1: nobody is hurt, but the contactor and overload relay may be damaged and need replacing.\n'
        '- Type 2: no damage except lightly welded contacts that can be separated; the starter can be used again.\n'
        'Makers publish tested combinations (breaker + contactor + overload) for type 2. Use them on important machines to restart quickly after a fault.'),
  ],
  'el-04|Overload': [
    LessonSection('Trip classes',
        'An overload relay trips with a delay that depends on how big the overload is. The trip class tells how long it may take to trip at 7.2 × the set current (a stalled motor):\n'
        '| Class | Trips within | Use |\n'
        '| 10 | 10 s | Normal starts: pumps, fans, conveyors |\n'
        '| 20 | 20 s | Heavy starts: loaded conveyors, mixers |\n'
        '| 30 | 30 s | Very heavy starts: crushers, large fans |\n'
        'By the standard, the relay must not trip at 1.05 × the setting (within 2 hours) and must trip at 1.2 ×. Small overloads take minutes; that is intended.'),
    LessonSection('Why heat kills motors',
        'Winding insulation has a temperature class: class B 130 °C, class F 155 °C, class H 180 °C. '
        'A common rule (from Arrhenius) is that every 10 °C above the rated temperature roughly halves the insulation life.\n'
        'A motor running 10 % overloaded may not trip anything for hours, but it gets hotter and wears out early. '
        'Thermistors (PTC sensors) in the windings measure the real temperature and protect even when the cause is a blocked fan or a hot room, which a current-based relay cannot see.'),
  ],
  'el-04|MPCB': [
    LessonSection('Setting an MPCB',
        'Choose an MPCB whose adjustable range covers the motor rated current, and set the dial to the current on the rating plate, not higher.\n'
        'Example: a 2.2 kW motor rated 4.7 A at 415 V: choose the 4–6.3 A size and set 4.7 A. The magnetic trip is fixed, typically about 13 × the top of the range.\n'
        'Setting it higher "because it keeps tripping" removes the protection. Find out why it trips: a mechanical jam, a bad bearing, a lost phase, low voltage or too many starts.'),
  ],
  'el-04|Overload relay': [
    LessonSection('Setting for star-delta starters',
        'In a star-delta starter the overload relay is usually placed in the motor lines after the main contactor, where it carries the phase (winding) current, '
        'which is the line current ÷ √3.\n'
        'Example: a 22 kW motor with 42 A rated line current: set the relay to 42 ÷ 1.732 ≈ 24.2 A.\n'
        'If the relay is placed in the supply line instead, set it to the full 42 A. Check the drawing before setting it.',
        formulas: ['I(set) = I(rated) ÷ √3 | I(set) = overload setting in the winding circuit (A); I(rated) = motor rated line current (A)']),
    LessonSection('Manual or automatic reset',
        'After tripping, an overload relay can reset by hand (press the blue button) or by itself when it cools down.\n'
        'Use manual reset wherever an automatic restart could surprise someone: conveyors, machines with 2-wire control. Automatic reset is only for things like remote pumps with their own safety logic.\n'
        'Electronic overload relays add phase-loss, phase-imbalance and earth-fault detection and can report the motor current to the PLC.'),
  ],
  // =========================================================================================== el-05 Induction motor
  'el-05|How it turns': [
    LessonSection('The torque–speed curve',
        'An induction motor\'s torque changes a lot as it speeds up:\n'
        '| Point | Typical torque | Speed |\n'
        '| Starting (locked rotor) | 150–250 % of rated | 0 |\n'
        '| Pull-up (lowest during start) | somewhat below starting | about one-third of speed |\n'
        '| Breakdown (maximum) | 200–300 % of rated | about 80–90 % of synchronous |\n'
        '| Rated | 100 % | rated speed, 3–5 % slip |\n'
        '| No load | almost 0 | very close to synchronous |\n'
        'Between breakdown and synchronous speed the curve is steep: the speed drops only a little as the load rises. That is why induction motors keep a nearly constant speed.'),
  ],
  'el-05|Reading the rating plate': [
    LessonSection('Duty types and conditions',
        'The duty type says how the rated power may be used:\n'
        '| Duty | Meaning |\n'
        '| S1 | Continuous: runs at rated load for as long as needed |\n'
        '| S2 (e.g. 30 min) | Short time: rated load for 30 min, then cools fully |\n'
        '| S3 (e.g. 40 %) | Intermittent: on 40 % of each cycle, off the rest, no big start heating |\n'
        'Ratings are for up to 40 °C ambient and 1000 m altitude. Hotter rooms or higher sites need a derated (larger) motor.\n'
        'Insulation class F with "class B rise" means the motor runs cooler than its insulation allows: extra life and some overload reserve.'),
  ],
  'el-05|Star or delta?': [
    LessonSection('Same power, different currents',
        'Star or delta, the winding sees the same voltage when connected correctly, so the power is the same. Only the line current differs by √3.\n'
        'Example: a 2.2 kW motor marked 230/400 V, 8.1/4.7 A. On 400 V in star it draws 4.7 A; on a 230 V 3-phase supply in delta it draws 4.7 × 1.732 ≈ 8.1 A.\n'
        'Wrong connection:\n'
        '- Delta on 400 V (for a 230/400 V motor): each winding gets 400 V instead of 230 V; it overheats and burns within minutes.\n'
        '- Star on 230 V: each winding gets only 133 V; torque drops to about a third and the motor stalls under load.'),
  ],
  'el-05|Terminal box': [
    LessonSection('Rotation and extra terminals',
        'Swapping any two supply phases reverses the motor. Always check rotation by jogging the motor before coupling it to a pump, gearbox or screw: '
        'many pumps and some gearboxes are damaged by running backwards.\n'
        'Other terminals you may find:\n'
        '- Thermistor (PTC) leads, often marked TP1-TP2: connect to a thermistor relay, never to the supply.\n'
        '- Brake supply terminals on brake motors.\n'
        '- Anti-condensation heater leads, used when the motor stands idle in damp places.'),
  ],
  'el-05|Speed and torque with a VFD': [
    LessonSection('Stopping fast: braking energy',
        'When a VFD slows a heavy load quickly, the motor works as a generator and pushes energy back into the drive. The DC bus voltage rises and the drive trips on over-voltage, '
        'unless the energy goes into a braking resistor or back to the mains.\n'
        'Example: a flywheel with J = 0.5 kg·m² at 1440 rpm (151 rad/s): E = ½ × 0.5 × 151² ≈ 5.7 kJ. Stopping it in 2 s means about 2.8 kW on average into the braking resistor.\n'
        'Choose the resistor for the peak power and for the average power over the whole cycle.',
        formulas: ['P(brake) = ½ × J × ω² ÷ t | P(brake) = average braking power (W); J = inertia (kg·m²); ω = speed (rad/s); t = stopping time (s)']),
    LessonSection('Cables and motors on a VFD',
        'A VFD output is a train of fast voltage pulses, not a smooth sine. Practical rules:\n'
        '- Use shielded motor cable, earthed at both ends with 360° glands.\n'
        '- Long cables (often above 50–100 m) need an output choke or dv/dt filter.\n'
        '- Never put a contactor between the drive and the motor that can open while running.\n'
        '- Old motors with weak insulation may fail on a VFD; inverter-duty motors are built for it.'),
  ],
  'el-05|Motor torque from the rating plate': [
    LessonSection('How long will it take to start?',
        'The motor accelerates with the difference between its torque and the load torque: t = J × ω ÷ (T(motor) − T(load)).\n'
        'Example: total inertia at the motor 0.05 kg·m², average DOL starting torque about 2 × 14.6 ≈ 29 N·m, load torque 10 N·m, speed 1440 rpm (151 rad/s): '
        't = 0.05 × 151 ÷ (29 − 10) ≈ 0.4 s.\n'
        'Long starts (several seconds) heat the motor and may trip a class 10 overload: use a class 20 relay or a softer start.',
        formulas: ['t = J × ω ÷ (T(motor) − T(load)) | t = start time (s); J = total inertia at the motor shaft (kg·m²); ω = final speed (rad/s); T(motor) = average motor torque during start (N·m); T(load) = load torque (N·m)']),
  ],
  // =========================================================================================== el-06 DOL starting
  'el-06|Power circuit': [
    LessonSection('Worked example: a 2.2 kW DOL starter',
        '| Item | Choice | Reason |\n'
        '| Motor | 2.2 kW, 415 V, 4.7 A | From the rating plate |\n'
        '| MPCB Q1 | 4.5–6.3 A range, set 4.7 A | Covers the rated current |\n'
        '| Contactor K1 | AC-3 9 A, coil 24 V DC | AC-3 rating above 4.7 A |\n'
        '| Cable | 3 × 1.5 mm² + PE | Carries well over 6.3 A, low voltage drop |\n'
        '| Control | STOP (NC), START (NO), K1 13-14 latch | Self-holding circuit |\n'
        'If the MPCB has the overload trip built in, a separate overload relay F2 is not needed.'),
  ],
  'el-06|Starting current': [
    LessonSection('Voltage dip at start',
        'A rough estimate of the voltage dip: starting kVA ÷ short-circuit kVA of the supply.\n'
        'Example: 7.5 kW motor, 14 A rated, 7 × at start = 98 A → starting kVA = 1.732 × 415 × 98 ≈ 70 kVA. '
        'On a 250 kVA transformer with uk 5 % (short-circuit power 250 ÷ 0.05 = 5000 kVA): dip ≈ 70 ÷ 5000 ≈ 1.4 %, no problem.\n'
        'A 30 kW motor (about 56 A, 392 A at start, about 280 kVA) would dip about 5.6 % plus the cable drop: lights flicker and other contactors may drop out. Use a reduced-voltage start.',
        formulas: ['ΔV % ≈ S(start) ÷ S(sc) × 100 | S(start) = starting kVA of the motor; S(sc) = short-circuit power of the supply (kVA); Rough estimate, cables add more']),
    LessonSection('Starting methods compared',
        '| Method | Starting current | Starting torque | Notes |\n'
        '| DOL | 6–8 × rated | Full (150–250 %) | Simplest, cheapest |\n'
        '| Star-delta | about 1/3 of DOL | about 1/3 of DOL | Light starts only; current peak at changeover |\n'
        '| Soft starter | 2–4 × rated (set) | Reduced, as voltage squared | Smooth start and stop, no speed control |\n'
        '| VFD | about 1–1.5 × rated | Full, even at low speed | Speed control; highest cost |'),
  ],
  // =========================================================================================== md-01 Selecting the right material
  'md-01|Mild / structural steel': [
    LessonSection('What a grade name means',
        'Every material is ordered by a GRADE: a short name fixed by a standard, so that every supplier delivers the same thing. '
        'A standard is a published rule book; in India it is the BIS (IS numbers), in Europe EN, internationally ISO.\n'
        '- IS 2062 E250: Indian standard 2062 (structural steel), grade E250, which means a yield strength of 250 MPa.\n'
        '- EN8, EN19: old British names still used in every Indian shop for shaft steels. EN8 is the same as C45 (0.45 % carbon).\n'
        '- S235, S355: the European names for structural steel, again by yield strength.\n'
        'On a drawing the material is written with its grade, for example "IS 2062 E250, 6 mm plate". The tables below give the common grades.'),
    LessonSection('Grades and weldability',
        '| Grade | Re (MPa) | Typical use |\n'
        '| IS 2062 E250 (S235/S275) | 250 | Frames, plates, brackets: weld freely |\n'
        '| IS 2062 E350 (S355) | 350 | Lighter, stronger frames |\n'
        '| EN1A (free cutting) | about 250 | Small turned parts: machines easily, poor to weld |\n'
        '| EN8 (C45) | about 300 as supplied, about 430 hardened and tempered | Shafts, pins, gears: can be hardened |\n'
        '| EN19 (42CrMo4) | 650–900 | Highly loaded shafts, supplied hardened and tempered |\n'
        'Weldability falls as carbon and alloy content rise. The carbon equivalent CE estimates it: below about 0.40–0.42 (E250) welds without preheat; '
        'EN8 (CE about 0.5) needs preheat and slow cooling or it cracks next to the weld.',
        formulas: ['CE = C + Mn ÷ 6 + (Cr + Mo + V) ÷ 5 + (Ni + Cu) ÷ 15 | CE = carbon equivalent (%); C, Mn, Cr, Mo, V, Ni, Cu = content of each element (%); Below about 0.4 welds easily']),
    LessonSection('Protecting steel from rust',
        '| Finish | Protection | Notes |\n'
        '| Primer + paint | Fair | Cheap; touch up after damage |\n'
        '| Powder coating | Good | Tough, even; needs oven; masks threads and fits |\n'
        '| Zinc plating (blue or yellow passivate) | Fair indoors | Thin; good for small parts and fasteners |\n'
        '| Hot-dip galvanising | Very good outdoors | Thick zinc; can distort thin sheet; threads need re-tapping |\n'
        '| Chemical black (blackodising) + oil | Low | Looks good, almost no thickness: for precision parts |\n'
        'Choose by environment: indoor dry, indoor humid, outdoor, wash-down. Stainless or aluminium may be cheaper over the machine\'s life than repainting steel.'),
  ],
  'md-01|Stainless steel': [
    LessonSection('Which stainless?',
        '| Grade | Type | Magnetic? | Use |\n'
        '| 304 / 304L | Austenitic, 18 % Cr, 8 % Ni | No | General: food, pharma, wet areas; L for welded parts |\n'
        '| 316 / 316L | Austenitic + 2–3 % Mo | No | Salt, chlorides, chemicals, sea air |\n'
        '| 410 / 420 | Martensitic | Yes | Can be hardened: knives, pump shafts, wear parts |\n'
        '| 430 | Ferritic | Yes | Cheaper sheet for covers indoors |\n'
        'Austenitic grades work-harden when cut: use sharp tools, steady feed, and never let the tool rub. '
        'They also expand about 40 % more than mild steel with heat, so welds distort more.'),
    LessonSection('Keeping stainless stainless',
        '- Iron particles from steel brushes, grinding discs or shared racks stick to stainless and rust, leaving brown spots. Use separate tools for stainless.\n'
        '- After welding, the heat tint must be removed by pickling paste and the surface passivated, or it corrodes at the weld.\n'
        '- Galling: SS bolts in SS threads can seize while tightening. Use anti-seize, a different grade for nut and bolt, or slower tightening.\n'
        '- Stainless in contact with aluminium in wet conditions corrodes the aluminium (galvanic corrosion): insulate them.'),
  ],
  'md-01|Aluminium': [
    LessonSection('Alloy series and tempers',
        '| Series | Example | Use |\n'
        '| 1xxx | 1050 | Nearly pure: soft, conductive, formable |\n'
        '| 5xxx | 5052, 5083 | Sheet that bends well; marine; not heat-treatable |\n'
        '| 6xxx | 6061, 6082, 6063 | Machined plates and extrusions; weldable |\n'
        '| 7xxx | 7075 | Very strong (about steel strength), poor to weld |\n'
        'The temper after the number matters as much: O = annealed (soft), H32 = strain-hardened (sheet), T6 = solution-treated and aged (strongest for 6xxx).\n'
        'Bending tip: 6061-T6 cracks on tight bends. For bent sheet parts use 5052-H32.'),
    LessonSection('Designing with aluminium',
        '- Stiffness: for the same deflection in bending, an aluminium plate must be about 1.44 × thicker than steel (because E is one third and stiffness grows with t³). '
        'It still weighs only about half as much.\n'
        '- Threads: aluminium threads strip easily. Use an engagement length of at least 2 × d, or thread inserts (helicoils) where screws are taken out often.\n'
        '- Welding cuts the strength of 6xxx-T6 near the weld by about 30–50 %.\n'
        '- Anodising gives a hard, corrosion-resistant surface; hard anodising is wear-resistant enough for light sliding.',
        formulas: ['t(Al) ≈ 1.44 × t(steel) | t(Al) = aluminium thickness for the same bending stiffness (mm); t(steel) = steel thickness (mm); 1.44 is the cube root of 3, the ratio of the two E values']),
  ],
  'md-01|Engineering plastics': [
    LessonSection('Plastics compared',
        '| Plastic | Strong points | Watch out |\n'
        '| POM (acetal) | Stiff, low friction, accurate machining | Poor glue and UV |\n'
        '| PA6 (nylon) | Tough, cheap rollers and wear parts | Absorbs water (2–3 %) and grows |\n'
        '| UHMW-PE | Very low wear, slides well, food grade | Soft, creeps, cannot be glued |\n'
        '| PTFE | Lowest friction, chemicals, heat | Very soft, creeps a lot |\n'
        '| PC (polycarbonate) | Very impact resistant: machine guards | Scratches |\n'
        '| PMMA (acrylic) | Clear, cheap, polishes well | Brittle: cracks on impact |\n'
        '| PEEK | Strong up to 250 °C, chemicals | Very expensive |\n'
        'For safety guards use polycarbonate, not acrylic: acrylic shatters when hit.'),
    LessonSection('Thermal expansion and creep',
        'Plastics expand about 5–10 times more than steel. POM: α ≈ 110 × 10⁻⁶ per °C.\n'
        'Example: a 500 mm POM wear strip warming by 20 °C grows 110 × 10⁻⁶ × 500 × 20 ≈ 1.1 mm. Fix it at one point and use slotted holes elsewhere, or it buckles.\n'
        'Under constant load plastics slowly keep deforming (creep), so a plastic part loaded to half its yield strength may sag over months. '
        'Design plastic parts for low steady stress and check the maker\'s long-term data.'),
  ],
  'md-01|Other': [
    LessonSection('Checking a bronze bush',
        'Plain bushes are checked with the PV value: bearing pressure × sliding speed.\n'
        'p = F ÷ (d × L); v = π × d × n ÷ 60 000.\n'
        'Example: Ø20 shaft, bush 20 mm long, 1000 N load, 100 rpm: p = 1000 ÷ (20 × 20) = 2.5 MPa; v = π × 20 × 100 ÷ 60 000 ≈ 0.10 m/s; PV ≈ 0.26 MPa·m/s. '
        'Sintered (oil-impregnated) bronze bushes typically allow PV up to about 1.5–1.8 MPa·m/s, so this is fine. Check the maker\'s p, v and PV limits separately.',
        formulas: [
          'p = F ÷ (d × L) | p = bearing pressure (MPa); F = radial load (N); d = shaft diameter (mm); L = bush length (mm)',
          'v = π × d × n ÷ 60 000 | v = sliding speed (m/s); d = shaft diameter (mm); n = speed (rpm)',
        ]),
    LessonSection('Cast iron and tool steels',
        'Grey cast iron (IS 210 FG 260: Rm about 260 MPa) is used for machine bases and housings: it damps vibration, machines well and is stable, but is brittle in tension.\n'
        'Tool steels for wear parts:\n'
        '| Steel | Hardness after hardening | Use |\n'
        '| D2 | 58–62 HRC | Punches, dies, wear plates |\n'
        '| EN31 (100Cr6) | about 60 HRC | Bearing races, guide pins, rollers |\n'
        '| EN24 (34CrNiMo6) | about 25–32 HRC as supplied (EN24T); 50+ HRC if hardened | Tough, highly loaded shafts and gears |\n'
        'Machine them soft, then harden, then grind the precise faces.'),
  ],
  'md-01|Comparing the numbers': [
    LessonSection('A selection procedure',
        '1. List what the part must do: loads, stiffness, environment (wet, food, outdoor), temperature, wear, weight, quantity.\n'
        '2. Screen out materials that cannot do it: not food-safe, too weak, wrong temperature.\n'
        '3. Rank the rest by the property that limits the design: stiffness per weight, strength per cost, wear.\n'
        '4. Check how it will be made: machined, bent, welded, cast.\n'
        '5. Pick the cheapest that passes, including finishing cost.\n'
        'Example: a light bracket limited by deflection. Steel 3 mm, or aluminium 1.44 × 3 ≈ 4.3 mm for the same stiffness: '
        'the aluminium weighs 1.44 × 2.7 ÷ 7.85 ≈ 0.5 times as much.'),
  ],
  // =========================================================================================== md-02 Fabrication
  'md-02|Sheet metal bending': [
    LessonSection('Die width, radius and press force',
        'In air bending the sheet is pressed into a V-die. The usual die opening is V ≈ 8 × t, and the inside radius that results is about V ÷ 6 (≈ 1.3 × t).\n'
        'Press force per metre of bend: F ≈ 1.42 × Rm × t² × L ÷ V.\n'
        'Example: 2 mm mild steel (Rm 450 MPa), V = 16 mm, 1 m long: F ≈ 1.42 × 450 × 4 × 1000 ÷ 16 ≈ 160 kN, about 16 tonnes. A 3 mm sheet on V = 24 needs about 24 tonnes per metre.\n'
        'Minimum flange length is about 0.7 × V, so a narrower die allows shorter flanges but needs more force.',
        formulas: ['F = 1.42 × Rm × t² × L ÷ V | F = press force (N); Rm = tensile strength (MPa); t = thickness (mm); L = bend length (mm); V = die opening (mm)']),
    LessonSection('K-factor and springback',
        'The K-factor tells where the neutral line sits in the bend (K × t from the inside). Typical values:\n'
        '| Inside radius ÷ thickness | K |\n'
        '| below 1 | about 0.33 |\n'
        '| 1 to 3 | about 0.40 |\n'
        '| above 3 | about 0.45–0.5 |\n'
        'Springback: the sheet opens up a little after bending, more for stainless, high-strength steel and aluminium. '
        'The press brake operator overbends to compensate; give the angle tolerance (for example ±1°) on the drawing.'),
  ],
  'md-02|Welding': [
    LessonSection('Strength of a fillet weld',
        'A fillet weld fails across its throat, the shortest line through the weld: a = 0.707 × leg size.\n'
        'Example: a 5 mm fillet, 100 mm long: a ≈ 3.5 mm; with an allowable shear stress of about 100 MPa for mild steel welds, F = 100 × 3.5 × 100 = 35 kN.\n'
        'Rule of thumb: fillet leg ≈ 0.7 × the thinner plate thickness for full strength. Bigger welds than needed only add heat and distortion.',
        formulas: ['F = τ × 0.707 × s × L | F = load the weld can carry (N); τ = allowable shear stress in the weld (MPa); s = fillet leg size (mm); L = weld length (mm)']),
    LessonSection('Controlling distortion',
        'Weld metal shrinks as it cools and pulls the parts out of shape. To reduce it:\n'
        '- use the smallest weld that does the job, and stitch (intermittent) welds where full length is not needed\n'
        '- tack the whole frame first, in a jig\n'
        '- weld symmetrically, alternating sides\n'
        '- preset parts slightly the opposite way\n'
        '- machine mounting faces and bores after welding, and stress-relieve large precision frames before machining'),
    LessonSection('Welding processes and their numbers',
          'On drawings and in weld procedures each process has a number (ISO 4063):\n'
          '| Number | Process | Heat input | Notes |\n'
          '| 111 | Stick / MMA | Medium | Works outdoors and in wind; slag must be chipped off |\n'
          '| 131 | MIG (inert gas, for aluminium) | Medium | Argon gas |\n'
          '| 135 | MAG (active gas, for steel) | Medium | Ar + CO₂ gas; the usual frame process |\n'
          '| 141 | TIG | Low, very controllable | Stainless, aluminium, thin sheet, root runs |\n'
          '| 21 | Spot (resistance) | Very local | Overlapping sheet only |\n'
          'Common defects to look for: porosity (gas holes, from draughts or dirty metal), undercut (a groove melted into the plate edge), lack of fusion (weld metal lying on cold metal), cracks, and spatter. Most come from wrong current, wrong speed or dirty joints.'),
    LessonSection('Showing the weld on a drawing',
        'The welder does not guess which joints to weld: the drawing shows every weld with a WELD SYMBOL. '
        'An arrow points to the joint; on the horizontal reference line are the weld type (a triangle = fillet), its size (for example a5 = 5 mm throat) and its length.\n'
        'Read it in this order: arrow (where) → symbol (which weld) → side of the line (which side of the joint) → number before (size) → number after (length) → tail (process, for example 135 = MAG).\n'
        'Tap Next to read one part at a time. The full table of symbol parts is in the "Drawing callouts" section.',
        diagram: 'weld-symbol',
        caption: 'Tap Next to read the symbol one part at a time.'),
  ],
  'md-02|Structural sections': [
    LessonSection('Why tubes beat solid bars',
        'Bending stiffness depends on I, which grows with material far from the centre.\n'
        '| Section 40 × 40 | I (mm⁴) | Mass (kg/m) |\n'
        '| Solid square bar | 213 000 | 12.6 |\n'
        '| SHS tube 40 × 40 × 3 | about 102 000 | about 3.4 |\n'
        'The tube has half the stiffness for a quarter of the weight and cost.\n'
        'Cantilever deflection: δ = F × L³ ÷ (3 × E × I). With 500 N at 500 mm on the tube: δ = 500 × 500³ ÷ (3 × 210 000 × 102 000) ≈ 0.97 mm.',
        formulas: ['δ = F × L³ ÷ (3 × E × I) | δ = tip deflection of a cantilever (mm); F = load at the tip (N); L = length (mm); E = Young\'s modulus (MPa); I = second moment of area (mm⁴)']),
    LessonSection('Aluminium profile frames',
        'Extruded profiles (40 × 40, 45 × 45, slot 8 or 10) are joined with brackets, T-nuts and end connectors. No welding, no painting, and easy to change later.\n'
        '- A profile is less stiff than a steel tube of the same size (E is a third). Use bigger profiles or add diagonals for stiff frames.\n'
        '- Corner brackets alone allow some flex; gussets and diagonal braces make a frame rigid.\n'
        '- Order profiles cut to length and tapped from the supplier: it saves workshop time and gives square ends.'),
    LessonSection('Aluminium profiles: series, sizes and MISUMI part numbers',
          'MISUMI aluminium frames (HFS series, alloy A6N01SS-T5, clear anodised) are named by SERIES and SIZE. The series sets the slot width, and so the T-nuts, brackets and screws that fit:\n'
          '| Series | Slot width | Screw | Common sizes | Example part number |\n'
          '| 5 series | 6 mm | M5 | 20 × 20, 20 × 40 | HFS5-2020 |\n'
          '| 6 series | 8 mm | M6 | 30 × 30, 30 × 60 | HFS6-3030 |\n'
          '| 8 series | 10 mm | M8 | 40 × 40, 40 × 80, 80 × 80 | HFS8-4040 |\n'
          'How to order: part number + length in mm, for example HFS5-2020-800 = 5 series 20 × 20, 800 mm long. HFS5-2020 is cut to any length from 50 to 4000 mm in 0.5 mm steps. A B in the name (for example HFSB8-4040) means black anodised. Always confirm the exact code and length range on in.misumi-ec.com before ordering.\n'
          'Choosing a size: 20 series for light covers and sensor brackets, 30 series for guards and light fixtures, 40 series (8 series) for machine frames and conveyor stands. Use one series across a machine so the same T-nuts and brackets fit everywhere.'),
  ],
  'md-02|Drawing callouts': [
    LessonSection('What a weld symbol is',
          'A weld symbol is a short code that tells the welder where to weld, which weld, how big and how long, without any words. It always has an arrow pointing to the joint and a horizontal reference line; everything else is written on that line.\n'
          'Read it in this order: arrow (where) → symbol shape (which weld) → above or below the line (which side) → number before (size) → number after (length). The table below lists each part.',
          diagram: 'weld-symbol',
          caption: 'Tap Next to read the symbol one part at a time.'),
    LessonSection('Reading weld symbols',
        '| Part of the symbol | Meaning |\n'
        '| Triangle | Fillet weld |\n'
        '| AWS: symbol below the reference line | Weld on the arrow side (above the line = other side) |\n'
        '| ISO 2553: symbol on the solid line | Weld on the arrow side (on the dashed line = other side) |\n'
        '| Number before the triangle | Size: a = throat, z = leg (ISO) |\n'
        '| Number after the triangle | Weld length; 3 × 50 (100) means three 50 mm welds at 100 mm pitch |\n'
        '| Circle at the bend of the arrow | Weld all round |\n'
        '| Flag | Weld on site |\n'
        'ISO drawings also show a dashed identification line. Check which standard the drawing follows before reading the side.'),
  ],
  'md-02|Flat pattern (bend allowance)': [
    LessonSection('What a flat pattern is',
          'A FLAT PATTERN is the bent part unfolded back into the flat shape that is cut from the sheet. It is drawn with the outline (to be cut) and dashed BEND LINES (to be bent, not cut).\n'
          'It is shorter than the sum of the outside sizes, because the outside of each bend stretches. The worked example below shows how much shorter, step by step.',
          diagram: 'flat-pattern',
          caption: 'The U-channel of the example, folding and unfolding.'),
    LessonSection('Worked example: a U-channel',
        'A 2 mm channel with inside radius 2 mm, outside dimensions 30 × 50 × 30, two 90° bends, K = 0.4.\n'
        '1. Bend allowance: BA = π × (2 + 0.4 × 2) × 90 ÷ 180 ≈ 4.40 mm.\n'
        '2. Bend deduction: BD = 2 × (R + t) × tan 45° − BA = 2 × 4 × 1 − 4.40 = 3.60 mm.\n'
        '3. Flat length = sum of outside dimensions − BD × number of bends = 30 + 50 + 30 − 2 × 3.60 = 102.8 mm.\n'
        'If the shop\'s test bends show a different BD, use their value: their tooling decides.',
        formulas: ['BD = 2 × (R + t) × tan(θ ÷ 2) − BA | BD = bend deduction (mm); R = inside radius (mm); t = thickness (mm); θ = bend angle; BA = bend allowance (mm)']),
  ],
  'md-02|Profile cutting before bending': [
    LessonSection('Details that make bending easy',
        '- Holes too close to a bend stretch into ovals. Keep them at least 2–3 × t plus the radius from the bend line, or cut them after bending.\n'
        '- Add bend reliefs (small slots about t wide) where a bend ends at an edge, so the corner does not tear.\n'
        '- Micro-joints (small tabs) hold parts in the sheet during cutting; tell the vendor if the edge must be clean.\n'
        '- Some shops etch the bend line lightly with the laser to help the operator; agree this with them.'),
  ],
  // =========================================================================================== md-03 Machining
  'md-03|Turning (lathe / CNC turning)': [
    LessonSection('Cutting speed, spindle speed and time',
        'The tool needs a certain surface speed v(c) for each material; the spindle speed follows from the diameter: n = 1000 × v(c) ÷ (π × D).\n'
        'Typical cutting speeds with carbide inserts:\n'
        '| Material | v(c) (m/min) |\n'
        '| Mild steel | 150–250 |\n'
        '| Stainless steel | 100–150 |\n'
        '| Aluminium | 300–600 or more |\n'
        '| Cast iron | 100–200 |\n'
        'Example: Ø50 mild steel at 150 m/min: n = 1000 × 150 ÷ (π × 50) ≈ 955 rpm. Turning 100 mm long at 0.2 mm/rev takes 100 ÷ (0.2 × 955) ≈ 0.52 min per pass.',
        formulas: [
          'n = 1000 × v(c) ÷ (π × D) | n = spindle speed (rpm); v(c) = cutting speed (m/min); D = workpiece diameter (mm)',
          't = L ÷ (f × n) | t = cutting time (min); L = length to cut (mm); f = feed (mm/rev); n = spindle speed (rpm)',
        ]),
  ],
  'md-03|Milling (VMC / HMC)': [
    LessonSection('Feed rate for milling',
        'For a milling cutter the table feed is v(f) = f(z) × z × n, where f(z) is the chip load per tooth.\n'
        'Example: Ø10 carbide end mill, 3 flutes, aluminium at 200 m/min: n = 1000 × 200 ÷ (π × 10) ≈ 6370 rpm; with f(z) = 0.05 mm: v(f) = 0.05 × 3 × 6370 ≈ 955 mm/min.\n'
        'Design tips that cut machining cost:\n'
        '- use the largest corner radius you can, so a big, stiff cutter can be used\n'
        '- keep all features reachable from one or two sides: every extra setup adds cost and error\n'
        '- give pockets and slots standard cutter widths (6, 8, 10, 12 mm)',
        formulas: ['v(f) = f(z) × z × n | v(f) = table feed (mm/min); f(z) = feed per tooth (mm); z = number of teeth; n = spindle speed (rpm)']),
    LessonSection('Types of end mill',
        'An end mill is a milling cutter that cuts with its side and its end. Here are the seven types you will meet in every tool room. '
        'Choose the type from the shape you need to cut.',
        diagram: 'endmill-gallery',
        caption: 'Every common cutter in one picture.'),
    LessonSection('Choosing an end mill',
        'Use this table to pick the cutter.\n'
        '| Type | Shape of the tip | Used for |\n'
        '| Flat (square) | Flat end, sharp corners | Slots, pockets, shoulders with a flat floor |\n'
        '| Ball nose | Half ball | 3D curved surfaces (moulds, dies), round-bottom grooves |\n'
        '| Bull nose (corner radius) | Flat end, rounded corners | Stronger corners, longer life; small radius between wall and floor |\n'
        '| Roughing (corn-cob) | Wavy edges | Removing a lot of metal fast; rough finish |\n'
        '| Chamfer mill | V (usually 90°) | Edge chamfers, deburring, spot holes |\n'
        '| T-slot cutter | Wide head on a thin neck | Undercut of T-slots, after a normal slot |\n'
        '| Face mill | Large body with inserts | Big flat faces in one pass |\n'
        'Number of flutes (cutting edges): 2 or 3 flutes for aluminium (big spaces so the soft chips get out), 4 or more for steel (stronger cutter, finer finish).\n'
        'Material: HSS (high speed steel) is cheap and tough, for low speeds and small shops; solid carbide runs 3–5 times faster and is the normal choice on a CNC; large cutters use replaceable carbide inserts.\n'
        'Tap Next in the drawing to see each cutter and the shape it leaves.',
        diagram: 'endmill-types',
        caption: 'Left: the cutter. Right: the shape it cuts, seen in section.'),
  ],
  'md-03|Drilling, reaming, tapping': [
    LessonSection('What a tap drill hole is',
        'A screw thread inside a part (an internal thread) is made in two steps. First a plain hole is drilled: the TAP DRILL HOLE. Then a TAP, a hardened screw-shaped cutter, is turned into it and cuts the thread grooves into its wall.\n'
        'So the tap drill is smaller than the thread size. Its diameter becomes the inside (minor) diameter of the thread; the tap cuts out to the outside (major) diameter.\n'
        'Rule: tap drill ≈ thread size − pitch. M8 × 1.25 → 8 − 1.25 = 6.75 → use a Ø6.8 drill. This leaves about 75 % of a full thread depth, which is almost as strong as 100 % but much easier to tap; a smaller drill makes the tap break.\n'
        'Tap Next in the drawing to make the hole step by step.',
        formulas: ['Tap drill = d − P | d = thread size (mm); P = pitch (mm); For a form (roll) tap: about d − 0.5 × P'],
        diagram: 'tapping',
        caption: 'An M8 × 1.25 blind tapped hole in section.'),
    LessonSection('Ways to tap a hole',
        '| Method | How | When |\n'
        '| Hand taps (set of 3) | Taper tap starts, plug tap continues, bottoming tap finishes to the bottom of a blind hole | Repairs, few holes, assembly |\n'
        '| Spiral point (gun) tap | Pushes chips forward | Through holes on a machine |\n'
        '| Spiral flute tap | Lifts chips up and out | Blind holes on a machine |\n'
        '| Form (roll) tap | Presses the thread, no chips; hole about d − 0.5 × P | Aluminium, mild steel, stainless; strong threads |\n'
        '| Tapping attachment on a drill | Reverses by itself at depth | Drilling machines |\n'
        '| Rigid tapping on CNC (G84) | Spindle and feed are locked together: feed = rpm × pitch | VMC / HMC, fast and accurate |\n'
        '| Thread milling | A small cutter moves in a helix | Big or hard threads; one cutter for many sizes; no broken taps |\n'
        'On a CNC with rigid tapping the feed must be exactly speed × pitch, for example 500 rpm × 1.25 = 625 mm/min for M8.',
        formulas: ['F = n × P | F = tapping feed (mm/min); n = spindle speed (rpm); P = pitch (mm)']),
    LessonSection('Rules for good tapped holes',
        '- Thread length: about 1 to 1.5 × d in steel and cast iron, 2 × d in aluminium. More thread does not add strength; the first few turns carry most of the load.\n'
        '- Blind holes: drill deeper than the thread, by about 3 to 4 pitches plus the drill point, so the tap has room and the chips have somewhere to go.\n'
        '- Chamfer the hole entry (90° countersink, a little bigger than d): the tap starts straight and there is no raised burr.\n'
        '- Use cutting oil or tapping paste (except cast iron, which is tapped dry) and break the chip by turning back now and then when hand tapping.\n'
        '- Tap before hardening. A hardened part cannot be tapped; use thread milling or put the thread in a soft insert.\n'
        '- On the drawing write the thread, its depth and the drill depth, for example: M8 × 1.25 - 6H, thread depth 16, tap drill Ø6.8, drill depth 21.'),
    LessonSection('Tap drills, clearance holes and counterbores',
        '| Thread | Tap drill | Clearance hole (medium) | Counterbore for socket head |\n'
        '| M1 × 0.25 | 0.75 | 1.2 | – |\n'
        '| M1.2 × 0.25 | 0.95 | 1.4 | – |\n'
        '| M1.6 × 0.35 | 1.25 | 1.8 | Ø3.5 × 1.8 deep |\n'
        '| M2 × 0.4 | 1.6 | 2.4 | Ø4.4 × 2.3 deep |\n'
        '| M2.5 × 0.45 | 2.05 | 2.9 | Ø5.5 × 2.8 deep |\n'
        '| M3 × 0.5 | 2.5 | 3.4 | Ø6.5 × 3.3 deep |\n'
        '| M4 × 0.7 | 3.3 | 4.5 | Ø8 × 4.4 deep |\n'
        '| M5 × 0.8 | 4.2 | 5.5 | Ø9.5 × 5.4 deep |\n'
        '| M6 × 1 | 5.0 | 6.6 | Ø11 × 6.5 deep |\n'
        '| M8 × 1.25 | 6.8 | 9.0 | Ø14 × 8.6 deep |\n'
        '| M10 × 1.5 | 8.5 | 11.0 | Ø17.5 × 10.8 deep |\n'
        '| M12 × 1.75 | 10.2 | 13.5 | Ø20 × 13 deep |\n'
        '| M14 × 2 | 12.0 | 15.5 | Ø23 × 15 deep |\n'
        '| M16 × 2 | 14.0 | 17.5 | Ø26 × 17.5 deep |\n'
        '| M18 × 2.5 | 15.5 | 20.0 | Ø29 × 19.5 deep |\n'
        '| M20 × 2.5 | 17.5 | 22.0 | Ø32 × 21.5 deep |\n'
        'All sizes in mm, coarse (standard) pitch, ISO metric threads. M1 and M1.2 have no standard socket-head screw, so no counterbore is given.\n'
        'Tap drill ≈ thread diameter − pitch.\n'
        'Example: an M8 × 1.25 thread. Tap drill = 8 − 1.25 = 6.75 mm, so use the nearest standard drill, 6.8 mm. '
        'The clearance hole for an M8 bolt is 9 mm, and a socket-head screw sits in a Ø14 counterbore 8.6 mm deep.\n'
        'For a reamed H7 hole, drill about 0.2–0.3 mm undersize first. In aluminium, use thread depth of 2 × d.',
        formulas: ['Tap drill = d − P | d = thread size (mm); P = pitch (mm)']),
  ],
  'md-03|Grinding': [
    LessonSection('Which process for which tolerance?',
        'Each process reaches a certain accuracy economically (ISO IT grades: smaller is tighter):\n'
        '| Process | Typical IT grade | Example on Ø25 |\n'
        '| Drilling | IT11–IT12 | ±0.07 mm |\n'
        '| Milling | IT8–IT10 | 0.03–0.08 mm band |\n'
        '| Turning | IT7–IT9 | 0.02–0.05 mm band |\n'
        '| Reaming | IT7 | 0.021 mm band (H7) |\n'
        '| Grinding | IT5–IT6 | 0.009–0.013 mm band |\n'
        'Leave 0.2–0.3 mm on diameter for grinding after heat treatment. Every step to a tighter grade costs more; specify grinding only on faces that need it.'),
  ],
  'md-03|Surface finish': [
    LessonSection('Where Ra comes from',
        'A turning tool with nose radius r leaves small ridges, spaced by the feed f. Their height is about f² ÷ (8 × r), and Ra ≈ f² ÷ (32 × r).\n'
        'Example: f = 0.2 mm/rev, r = 0.8 mm: Ra ≈ 0.04 ÷ 25.6 ≈ 0.0016 mm = 1.6 µm. Halving the feed gives a four times better finish.\n'
        '| Ra (µm) | Old N grade | Typical surface |\n'
        '| 6.3 | N9 | Rough machining |\n'
        '| 3.2 | N8 | Normal machining |\n'
        '| 1.6 | N7 | Fits, seal faces |\n'
        '| 0.8 | N6 | Bearing seats, sliding faces |\n'
        '| 0.4 | N5 | Ground precision faces |',
        formulas: ['Ra ≈ f² ÷ (32 × r) | Ra = average roughness (mm); f = feed (mm/rev); r = tool nose radius (mm)']),
    LessonSection('The surface finish symbol on a drawing',
        'On a drawing, surface finish is shown with a tick-shaped symbol (ISO 1302, now ISO 21920). Its tip touches the surface, or an extension line from it.\n'
        '- Basic tick (√): any process may be used.\n'
        '- Tick with a bar across the top: material must be removed, so the face must be machined. This is the one you will use most.\n'
        '- Tick with a circle inside: material must not be removed; leave the face as cast, forged or rolled.\n'
        'The requirement is written on the long arm, for example Ra 1.6: the average roughness must be no more than 1.6 µm. '
        'Old drawings write only the number (1.6) inside the tick, or an N grade (N7).\n'
        'Rule of thumb: put a symbol only on faces that need it, and write the most common finish once near the title block, for example "Ra 3.2 unless stated".',
        diagram: 'surface-symbol', caption: 'Pick the type of symbol and move the Ra slider.'),
  ],
  // =========================================================================================== md-04 Laser, plasma and waterjet
  'md-04|Fibre laser': [
    LessonSection('Assist gas and edge quality',
        'A gas jet blows the molten metal out of the cut. The gas changes the edge:\n'
        '| Gas | Used for | Edge |\n'
        '| Oxygen | Mild steel, especially thick | Fast, but a thin oxide layer that can flake under powder coat |\n'
        '| Nitrogen | Stainless steel, aluminium, MS for painting | Bright, oxide-free; uses much more gas |\n'
        '| Compressed air | Thin sheet, low cost | Slightly oxidised; cheapest |\n'
        'If parts are to be powder coated or welded, ask for nitrogen-cut edges or have the oxide removed.'),
    LessonSection('Designing for the laser',
        '- Smallest hole about equal to the thickness (smaller holes may come out tapered or not cut through).\n'
        '- The laser follows the outline at the centre of the kerf; the machine software compensates for kerf width, so draw the finished size.\n'
        '- Very sharp inside corners overheat; a small radius (0.5 mm) gives a cleaner part.\n'
        '- Laser-cut holes are good for clearance bolts; for H7 fits or threads, cut undersize and ream or tap.'),
  ],
  'md-04|Plasma': [
    LessonSection('Working with plasma-cut parts',
        '- Holes: keep the diameter at least about 1.5 × the plate thickness; smaller holes come out tapered and out of round. Drill accurate bolt holes afterwards.\n'
        '- Bevel: the edge is a few degrees off square, usually worse on one side of the cut. Leave machining allowance (about 2–3 mm) on faces that must be accurate.\n'
        '- Edge hardness: air plasma can leave a hard, nitrided edge layer that causes porosity in welds and wears drills; grind it off on weld preparations.\n'
        '- High-definition (HD) plasma narrows the gap to laser quality on thicker plate at a lower cost.'),
  ],
  'md-04|Waterjet': [
    LessonSection('How the waterjet cuts',
        'A pump raises water to about 4000 bar and forces it through a 0.3 mm jewel orifice at nearly three times the speed of sound. '
        'For metals and stone, garnet sand is drawn into the jet in a mixing tube; for rubber, foam, gaskets and food, pure water alone cuts.\n'
        '- The jet spreads, so the cut is wider at the bottom: a slight taper unless the machine has a taper-compensating head.\n'
        '- Thin sheets can be stacked and cut together to save time.\n'
        '- No heat means no hardening and no distortion: the choice for hardened tool steel, titanium and parts that must stay flat.'),
  ],
  'md-04|How cutting is priced': [
    LessonSection('Nesting: how many parts per sheet?',
        'Material is often the largest cost, so the vendor nests parts as tightly as possible on a standard sheet (for example 2500 × 1250 mm).\n'
        'Example: 300 × 200 mm plates with 10 mm gaps.\n'
        '| Orientation | Fit | Parts | Utilisation |\n'
        '| Long side along the sheet | 8 × 5 | 40 | about 77 % |\n'
        '| Turned 90° | 11 × 4 | 44 | about 84 % |\n'
        'Utilisation = parts × part area ÷ sheet area = 44 × 0.06 ÷ 3.125 ≈ 0.84. Choosing part sizes that divide the sheet well, and letting the vendor rotate parts, saves material.',
        formulas: ['Utilisation = n × A(part) ÷ A(sheet) | n = number of parts on the sheet; A(part) = area of one part (m²); A(sheet) = sheet area (m²)']),
  ],
  'md-04|DXF rules': [
    LessonSection('Common DXF mistakes',
        '| Mistake | What happens |\n'
        '| Open contour (gap between lines) | The machine cannot follow it; part rejected or cut wrongly |\n'
        '| Duplicate overlapping lines | Cut twice: burnt edge, extra cost |\n'
        '| Splines | Some machines cannot read them; convert to arcs and polylines |\n'
        '| Drawn in inches or at the wrong scale | Part comes out 25.4 times too big or small |\n'
        '| Text or dimensions on the cut layer | They are cut into the part |\n'
        'Send one DXF per part, named with the part number, thickness, material and quantity, for example "BRK-012_3mm_MS_x20.dxf".'),
  ],
  // =========================================================================================== md-05 Engineering drawings
  'md-05|Orthographic projection': [
    LessonSection('How to read a three-view drawing',
        '1. Find the front view: usually the one with the most detail, top left.\n'
        '2. Every feature lines up between views: the top view shares widths with the front view, the side view shares heights.\n'
        '3. A line in one view can be an edge, a face seen edge-on, or the outline of a curved surface. Check it in the other views.\n'
        '4. Hidden (dashed) lines show holes and pockets you cannot see from that side.\n'
        'Memory aid: in first-angle projection the object sits between you and the paper, so each view lands on the far side. In third-angle the paper is between you and the object, so each view sits on the side it is seen from.'),
  ],
  'md-05|Other views': [
    LessonSection('How a section view is made',
          '1. A cutting plane is drawn on another view as a thick-ended chain line, with arrows and letters (A–A) showing which way you look.\n'
          '2. Imagine the part cut along that plane and the near half removed.\n'
          '3. Draw what remains. Every surface the cut passed through is hatched with thin 45° lines; holes and empty spaces are left blank.\n'
          '4. Label it SECTION A–A.',
          diagram: 'section-view',
          caption: 'Switch between the outside view and section A–A.'),
    LessonSection('Section views and what is not hatched',
        '| Section type | Use |\n'
        '| Full section | Cut right through: shows the inside of the whole part |\n'
        '| Half section | Symmetric parts: half outside view, half section |\n'
        '| Offset section | The cutting line steps to pass through several features |\n'
        '| Broken-out section | Small local cut to show one hole or pocket |\n'
        '| Revolved / removed section | Shape of a rib, arm or shaft at one place |\n'
        'By convention, shafts, pins, bolts, nuts, keys, balls and thin ribs cut along their length are NOT hatched: it would only confuse. '
        'Adjacent parts are hatched at different angles or spacings.'),
  ],
  'md-05|Title block': [
    LessonSection('General tolerances: ISO 2768',
        'Dimensions without their own tolerance take the general tolerance given in the title block. ISO 2768 for linear sizes:\n'
        '| Size range (mm) | f (fine) | m (medium) | c (coarse) |\n'
        '| 0.5–3 | ±0.05 | ±0.1 | ±0.2 |\n'
        '| over 3–6 | ±0.05 | ±0.1 | ±0.3 |\n'
        '| over 6–30 | ±0.1 | ±0.2 | ±0.5 |\n'
        '| over 30–120 | ±0.15 | ±0.3 | ±0.8 |\n'
        '| over 120–400 | ±0.2 | ±0.5 | ±1.2 |\n'
        '| over 400–1000 | ±0.3 | ±0.8 | ±2 |\n'
        'Example: a 50 mm length on an ISO 2768-m drawing may be 49.7–50.3 mm. Only put a tolerance on a dimension when it must be tighter (or can be looser) than this.'),
    LessonSection('Revisions',
        'Every change to a released drawing gets a new revision letter (A, B, C…) and a line in the revision table: what changed, why, who and when. '
        'Mark the changed area with the revision letter in a triangle.\n'
        'The part number stays the same if old and new parts are interchangeable; if they are not, the part needs a new number. '
        'Otherwise old and new parts get mixed in stores and assembly.'),
  ],
  'md-05|Line types': [
    LessonSection('More line types',
        '| Line | Meaning |\n'
        '| Thick long-dash dot | Surface with a special requirement (hardening, coating area) |\n'
        '| Thin long-dash double-dot (phantom) | Adjacent parts, extreme positions of moving parts |\n'
        '| Thin freehand or zigzag | Break lines, the edge of a broken-out section |\n'
        '| Thick chain at the ends, thin between | Cutting plane line for a section |\n'
        'Thick and thin lines are drawn in a 2 : 1 ratio, for example 0.5 and 0.25 mm (ISO 128).'),
  ],
  'md-05|Third-angle projection': [
    LessonSection('Working with US drawings',
        'Drawings from US customers often use third-angle projection, inch units and ASME Y14.5 rules.\n'
        '- 1 inch = 25.4 mm exactly. 0.250 in = 6.35 mm.\n'
        '- A tolerance of ±.005 in = ±0.127 mm; ±.010 in = ±0.254 mm.\n'
        '- Decimal places often set the tolerance: a title block may say .XX = ±.01 in and .XXX = ±.005 in.\n'
        '- Threads are given as UNC/UNF, such as 1/4-20 UNC (1/4 inch diameter, 20 threads per inch). Do not replace them with metric threads without approval.'),
  ],
  // =========================================================================================== md-06 Dimensions, tolerances and fits
  'md-06|Dimensioning rules': [
    LessonSection('Tolerance stack-up',
        'When several dimensions add up to one gap, their tolerances add up too.\n'
        'Example: three parts of 20 ± 0.1 mm stacked in a 60.5 ± 0.1 mm housing. Nominal gap = 60.5 − 60 = 0.5 mm.\n'
        'Worst case: tolerances add, ±(0.1 + 0.1 + 0.1 + 0.1) = ±0.4, so the gap is 0.1 to 0.9 mm.\n'
        'Statistical (RSS): it is unlikely all parts are at their limits together, √(4 × 0.1²) = ±0.2, so the gap is usually 0.3 to 0.7 mm.\n'
        'Use worst case for small quantities and safety-critical fits; RSS for large production runs where a few rejects are acceptable.',
        formulas: [
          'T(worst) = T₁ + T₂ + T₃ + … | T(worst) = worst-case tolerance of the result; T₁, T₂, T₃ = tolerance of each dimension in the chain',
          'T(rss) = √(T₁² + T₂² + T₃² + …) | T(rss) = statistical tolerance of the result',
        ]),
    LessonSection('Chain or baseline?',
        'Chain dimensioning (each hole from the previous one) adds up errors along the chain: the last hole can be off by the sum of all tolerances.\n'
        'Baseline dimensioning (every hole from one datum edge) keeps each hole within its own tolerance of the datum. '
        'Use baseline from the faces that locate the part in the assembly, and chain only where the distance between two features is what matters (for example two holes for one bracket).'),
  ],
  'md-06|ISO 286 fits': [
    LessonSection('Limits for Ø20 (over 18 to 30 mm)',
        '| Tolerance | Upper (mm) | Lower (mm) |\n'
        '| Hole H7 | +0.021 | 0 |\n'
        '| Shaft f7 | −0.020 | −0.041 |\n'
        '| Shaft g6 | −0.007 | −0.020 |\n'
        '| Shaft h6 | 0 | −0.013 |\n'
        '| Shaft k6 | +0.015 | +0.002 |\n'
        '| Shaft n6 | +0.028 | +0.015 |\n'
        '| Shaft p6 | +0.035 | +0.022 |\n'
        'Resulting fits with H7 (negative = interference):\n'
        '| Fit | Range (mm) | Type |\n'
        '| H7/g6 | +0.007 to +0.041 | Sliding clearance |\n'
        '| H7/h6 | 0 to +0.034 | Close clearance |\n'
        '| H7/k6 | −0.015 to +0.019 | Transition |\n'
        '| H7/n6 | −0.028 to +0.006 | Transition, mostly tight |\n'
        '| H7/p6 | −0.035 to −0.001 | Interference |'),
    LessonSection('Hole basis or shaft basis?',
        'Hole basis (H holes) is standard because holes are made with fixed-size reamers and gauges; shafts are easy to turn or grind to any size.\n'
        'Shaft basis (h shafts) is used when one bought shaft passes through several parts with different fits, for example precision linear shafts ground to h6 or g6. '
        'Then the holes get the different letters (F7 for sliding, H7 for close, M7 for tight).'),
  ],
  'md-06|Worked example': [
    LessonSection('IT grades and gauges',
        'The number in H7 is the IT grade: the width of the tolerance band. For sizes over 18 to 30 mm:\n'
        '| Grade | IT5 | IT6 | IT7 | IT8 | IT9 | IT10 | IT11 |\n'
        '| Band (µm) | 9 | 13 | 21 | 33 | 52 | 84 | 130 |\n'
        'Each grade is about 1.6 times wider than the one before.\n'
        'Workshops check an H7 hole with a plug gauge: the GO end (Ø20.000) must enter, the NO-GO end (Ø20.021) must not. '
        'Shafts are checked the same way with snap gauges or a micrometer.'),
  ],
  'md-06|Bearings': [
    LessonSection('Choosing bearing fits',
        '| Situation | Shaft | Housing |\n'
        '| Rotating shaft, normal load (most machines) | k5 or k6 | H7 |\n'
        '| Rotating shaft, light load or easy assembly | j6 | H7 |\n'
        '| Rotating shaft, heavy or shock load | m6 | H7 or J7 |\n'
        '| Rotating housing (idler pulley on fixed pin) | g6 or h6 | N7 or P7 |\n'
        'The floating bearing of a shaft needs a fit that lets its outer ring slide (H7) to allow thermal growth.\n'
        'An interference fit squeezes the bearing\'s internal clearance. With tight fits or hot running, choose bearings with C3 (larger) clearance.\n'
        'Shoulder fillet radius must be smaller than the bearing chamfer, or the bearing will not sit flat.'),
    LessonSection('Fitting by heating',
        'Instead of pressing, heat the bearing (or hub) so it slides on freely. The diameter grows by α × d × ΔT.\n'
        'Example: a Ø40 bearing with up to 0.03 mm interference plus 0.02 mm for easy sliding: ΔT = 0.05 ÷ (12 × 10⁻⁶ × 40) ≈ 104 °C above room temperature. '
        'Bearings must not be heated above about 120 °C, so use an induction heater with a temperature probe, never a flame.',
        formulas: ['ΔT = (δ + c) ÷ (α × d) | ΔT = temperature rise needed (°C); δ = interference (mm); c = extra clearance for assembly (mm); α = expansion coefficient (steel 12 × 10⁻⁶ per °C); d = bore diameter (mm)']),
  ],
  'md-06|Transition fits': [
    LessonSection('Dowel pins',
        'Dowel pins locate two parts precisely and take side loads, while bolts provide the clamping.\n'
        '- Press the dowel into one part (pin m6 in a reamed H7 hole: interference).\n'
        '- Give it a sliding fit in the other part, so the two can be separated and put back in exactly the same place.\n'
        '- Use two dowels as far apart as possible. To avoid over-constraint, one round hole and one slot (or a diamond pin) is best.\n'
        '- Ream both parts together, clamped, after alignment, if the pattern is not CNC-machined in both.'),
  ],
  // =========================================================================================== md-08 Surface and heat treatment
  'md-08|For steel parts': [
    LessonSection('Coatings add thickness',
        'Every coating adds to the size, on every surface. A diameter grows by twice the thickness.\n'
        '| Coating | Thickness | Hardness | Notes |\n'
        '| Zinc plating | 8–12 µm | soft | Threads may need to be cut oversize or masked |\n'
        '| Electroless nickel | 5–25 µm | about 500 HV, up to about 900 HV after baking | Very even, even in bores |\n'
        '| Hard chrome | 20–50 µm, ground after | 800–1000 HV | Piston rods, rollers |\n'
        '| Powder coating | 60–100 µm | | Mask fits, threads and earth points |\n'
        'Example: a Ø20 g6 pin, zinc plated 10 µm, grows 20 µm and may no longer fit its H7 hole. Machine to allow for it, or mask the fit area.\n'
        'High-strength steel (above about 1000 MPa, bolts 10.9 and 12.9) can be made brittle by hydrogen from electroplating; it must be baked after plating.'),
  ],
  'md-08|For aluminium': [
    LessonSection('How much does anodising grow?',
        'An anodised layer grows about half outward and half into the metal.\n'
        '| Type | Layer | Growth per surface | Effect on a bore |\n'
        '| Normal (MIL-A-8625 Type II) | 10–25 µm | about 5–12 µm | Diameter shrinks 10–25 µm |\n'
        '| Hard (Type III) | 25–50 µm | about 12–25 µm | Diameter shrinks 25–50 µm |\n'
        'So a Ø10 H7 bore (band 15 µm) can go undersize after hard anodising. Machine it oversize, or mask it.\n'
        'The layer is an electrical insulator: mask earthing points, or use chromate conversion coating (alodine) where conductivity is needed.'),
  ],
  'md-08|Heat treatment': [
    LessonSection('Choosing a hardening process',
        '| Process | Steel | Surface hardness | Hard depth | Distortion |\n'
        '| Through hardening and tempering | EN19, EN24, EN31 | 28–60 HRC (by temper) | Whole section | High |\n'
        '| Induction hardening | EN8, EN9, EN19 | 50–58 HRC | 1–3 mm | Medium, local |\n'
        '| Case carburising | EN353, 20MnCr5 | 58–62 HRC | 0.5–1.5 mm | Medium to high |\n'
        '| Nitriding | EN19, EN41B | very hard skin | 0.1–0.5 mm | Very low |\n'
        'On the drawing write the process, hardness range, case depth and the area (a thick chain line), for example "Induction harden 50–55 HRC, case depth 1.5–2 mm".'),
    LessonSection('Design rules for hardened parts',
        '- Leave grinding allowance (about 0.2–0.3 mm on diameter) on precise faces; they distort in hardening.\n'
        '- Avoid sharp corners and sudden section changes: they crack in quenching. Use fillets and even wall thickness.\n'
        '- Drill and tap holes before hardening; hardened steel cannot be tapped.\n'
        '- Specify only the hardness you need: harder is more brittle and more expensive.'),
  ],
  // =========================================================================================== md-09 Design for manufacture
  'md-09|Use standard parts first': [
    LessonSection('Working with configurable catalogues',
        'Many catalogue parts are configurable: you choose the size, length, end machining (tapped, stepped, flats) and finish, and the part number encodes those choices.\n'
        '- Do the calculation first (load, life, deflection), then pick the catalogue size.\n'
        '- Build the part number in the supplier\'s online configurator and download the CAD model from there. Never type a part number from memory.\n'
        '- Check the lead time and price at the same time; a standard size usually ships in days, a special in weeks.\n'
        '- Design your custom plates around the bought part\'s mounting holes, not the other way round.'),
  ],
  'md-09|Fewer parts (DFMA)': [
    LessonSection('Measuring assembly efficiency',
        'The Boothroyd–Dewhurst DFA index compares the real assembly time with an ideal of about 3 seconds per necessary part.\n'
        'Example: a bracket assembly has 12 parts and takes 120 s; the functional test says only 4 parts are essential. '
        'DFA index = 3 × 4 ÷ 120 = 0.10 (10 %). After a redesign to 6 parts assembled in 50 s: 3 × 4 ÷ 50 = 0.24 (24 %).\n'
        'Every fastener removed saves its purchase, stocking, handling and the time to fit it.',
        formulas: ['DFA index = 3 × N(min) ÷ t(total) | N(min) = theoretical minimum number of parts; t(total) = total assembly time (s); 3 s is the ideal time per part']),
  ],
  'md-09|Easy to make': [
    LessonSection('Use stock sizes',
        'Material that must be cut from a bigger size costs more and takes longer.\n'
        '- Sheet and plate thicknesses (mm): 0.8, 1, 1.2, 1.5, 2, 2.5, 3, 4, 5, 6, 8, 10, 12, 16, 20, 25.\n'
        '- Round bar: whole millimetres up to about 20, then steps of 5 mm.\n'
        '- Flat bar, tube and angle: check the supplier\'s list before drawing.\n'
        'If a plate must be machined on all sides, start from a size 2–3 mm larger; if a surface can stay as rolled, leave it and save the machining.'),
    LessonSection('Poka-yoke: impossible to assemble wrongly',
        'Poka-yoke (Japanese, "avoiding mistakes", said po-ka yo-ke) means designing a part, fixture or process so that a mistake cannot be made, or is caught at once. '
        'It comes from the Toyota Production System (Shigeo Shingo, 1960s). The idea: people will always make some mistakes; good design does not depend on them being careful.\n'
        'There are two levels:\n'
        '- PREVENTION (best): the wrong way is physically impossible. A plate with an offset pin cannot go on the fixture upside down; a USB plug fits only one way.\n'
        '- DETECTION: the mistake can happen, but a sensor or check finds it at once and stops the machine or warns the operator before the bad part moves on.\n'
        'Tap Next in the drawing to see both on a fixture.',
        diagram: 'poka-yoke',
        caption: 'Left: loaded the right way. Right: turned round.'),
    LessonSection('Three kinds of poka-yoke check',
        '| Kind | What it checks | Example |\n'
        '| Contact (shape) | The shape, size or position of the part | Offset locating pin; a sensor that feels the chamfered corner; a gauge the part must pass through |\n'
        '| Fixed value (count) | That the right number of things was done | Tray with exactly 6 pockets for 6 screws; a counter on the nut runner; an empty tray means all fitted |\n'
        '| Motion step (sequence) | That the steps were done in the right order | The press will not start until the clamp sensor is ON; light curtains on a pick-to-light rack |'),
    LessonSection('Poka-yoke in machine design',
        '- Make parts symmetric so either way round is right, or clearly asymmetric so the wrong way will not fit.\n'
        '- Use different hole patterns or one offset locating pin so a plate cannot be fitted upside down or turned round.\n'
        '- Avoid two almost identical parts (left and right brackets 2 mm different). Combine them into one part, or make the difference big and visible (colour, a notch, a part number stamped on).\n'
        '- Use different connectors for different signals (different pin counts or keyed plugs), so cables cannot be swapped. Use different hose sizes or coupling types for air and oil.\n'
        '- Put sensors in fixtures to check that the part is present and seated before the cycle starts.\n'
        '- Use one screw size across an assembly where you can, so no wrong screw can be picked.\n'
        'Good poka-yoke is cheap, simple and checks 100 % of parts, every time. A question to ask in every design review: "How could someone assemble this wrongly, and how do I make that impossible?"'),
  ],
  'md-09|Easy to assemble and service': [
    LessonSection('A service checklist',
        '- Can every wear part (belt, bearing, seal, wear strip) be changed without removing the parts around it? An endless belt must be able to slide on from one side.\n'
        '- Is there room for a spanner or socket? Leave about 1.5–2 × the socket diameter of clear space around bolt heads.\n'
        '- Are adjustment points (belt tension, sensor brackets) reachable with the guards in place or with one cover removed?\n'
        '- Do parts locate themselves on assembly (dowels, spigots, steps), so they go back in the same place after service?\n'
        '- Are grease points, filters and sight glasses on the operator side?\n'
        'Mean time to repair (MTTR) is part of the design: a 10-minute belt change instead of 2 hours pays back on every breakdown.'),
  ],
  // =========================================================================================== md-07 GD&T part 1
  'md-07|The building blocks of GD&T': [
    LessonSection('Features of size and plain features',
          'GD&T separates two kinds of feature:\n'
          '- A plain feature has no size of its own: a flat face, a curved outer surface. Flatness or profile can control it.\n'
          '- A feature of size has a size that can be measured between opposite points: a hole, a pin, a slot, a tab. It has an axis or a centre plane, so position, perpendicularity with Ø, and the (M) modifier apply to it.\n'
          'Rule #1 (ASME): for a feature of size, the size limits also limit its form. A Ø10.0–10.1 pin at its biggest size (10.1) must be perfectly straight; only as it gets thinner may it bend. ISO uses the independency principle instead, unless the drawing says otherwise (the envelope symbol (E)).'),
  ],
  'md-07|Why ± dimensions are not enough': [
    LessonSection('Rule #1 and the independency principle',
        'The two standards treat size and form differently by default:\n'
        '- ASME Y14.5, Rule #1 (envelope principle): the size limits also control form. A Ø10 h7 pin at its largest size (MMC) must be perfectly straight and round; '
        'only as it gets smaller may it bend or go oval.\n'
        '- ISO 8015 (independency principle): size and form are independent. A pin within its size can still be bent, unless the drawing adds Ⓔ (envelope) after the size or a form tolerance.\n'
        'Indian and European drawings normally follow ISO. So for a shaft that must slide in a hole, write Ø10 h7 Ⓔ or add a straightness or cylindricity tolerance.'),
    LessonSection('General geometric tolerances',
        'Just as ISO 2768-1 gives general size tolerances (f, m, c, v), ISO 2768-2 gives general geometric tolerances in classes H, K and L for straightness, flatness, perpendicularity, symmetry and runout.\n'
        'A title block note "ISO 2768-mK" means medium size tolerances and class K geometric tolerances for every feature that has no tolerance of its own. '
        'Only add GD&T frames where the function needs more than that.'),
  ],
  'md-07|Datums A, B, C — the 3-2-1 rule': [
    LessonSection('Datum feature and datum simulator',
        'The datum feature is the real, slightly imperfect surface on the part. The datum is the perfect plane or axis it defines. '
        'In inspection the datum is simulated by precise equipment: a surface plate for a plane, a gauge pin or an expanding mandrel for a hole, a V-block or chuck for a shaft.\n'
        'So "datum A" on a slightly convex base means: the plane the part rocks on when placed on a surface plate, touching its three highest points.'),
    LessonSection('Choosing datums and datum targets',
        '- Pick the faces that locate the part in the assembly: the face it is bolted on (A), the edge or hole that positions it (B, C).\n'
        '- They must be accessible and stable enough to clamp and measure on.\n'
        '- For rough parts (castings, forgings, weldments) the whole face is too uneven. Datum targets fix it at points or small areas, '
        'drawn as a circle split in two with a letter and number (A1, A2, A3). The first machining fixture uses exactly these points.'),
  ],
  'md-07|Reading the feature control frame': [
    LessonSection('More symbols around the frame',
        '| Mark | Meaning |\n'
        '| 4X before the frame | Applies to four identical features |\n'
        '| Boxed dimension (basic) | Exact theoretical value, no ± tolerance |\n'
        '| Ⓜ after the tolerance | At maximum material condition: bonus tolerance |\n'
        '| Ⓛ | At least material condition |\n'
        '| Ⓟ | Projected tolerance zone (for tapped and press-fit holes) |\n'
        '| Circle on the leader bend | All around the profile |\n'
        '| Two frames stacked | Composite tolerance: a pattern located loosely, its holes to each other tightly |\n'
        'Read a frame aloud: "The axis of this hole must be within a Ø0.1 cylinder at maximum material, at its true position from datums A, B and C."'),
  ],
  'md-07|Straightness (form)': [
    LessonSection('Surface and axis straightness',
        'Without Ø, straightness applies to each line on the surface: a band two lines t apart. With Ø, it applies to the axis: a Ø t cylinder.\n'
        'Example: a Ø10 guide rod, 500 mm long, straightness Ø0.05. Checked by rolling it on a surface plate with a dial indicator, or by rotating it between centres: '
        'the indicator movement is twice the bend, so the reading must stay within 0.1 mm.\n'
        'Ground precision shafts from catalogues often state straightness per 100 mm length; check it against the tolerance you need over the full length.'),
  ],
  'md-07|Flatness (form)': [
    LessonSection('What flatness to expect',
        'Approximate flatness from each process (depends on size, material and stress):\n'
        '| Surface | Typical flatness |\n'
        '| Laser-cut plate as supplied | 0.5–2 mm per metre |\n'
        '| Milled face | 0.02–0.05 mm over 300 mm |\n'
        '| Surface ground | 0.005–0.01 mm |\n'
        '| Lapped | below 0.001 mm |\n'
        'Measuring: support the part on three adjustable jacks on a surface plate, level it, and sweep a dial indicator over the face. Flatness = highest − lowest reading.\n'
        'Do not specify 0.01 on a welded frame without machining; a stress-relieved, milled face is needed.'),
  ],
  'md-07|Circularity / roundness (form)': [
    LessonSection('Lobing: the trap of the micrometer',
        'A part ground without centres (centreless grinding) can come out with three lobes, like a rounded triangle. Its diameter measured with a micrometer is the same in every direction, '
        'yet it is not round: a bearing on it runs rough.\n'
        'A 2-point micrometer cannot see odd numbers of lobes. A V-block with a dial shows them (a 60° V-block shows 3 lobes most clearly), '
        'and a roundness tester with a rotating spindle measures circularity directly.\n'
        'The tolerance zone is on radius: circularity 0.005 means two circles 0.005 mm apart in radius.'),
  ],
  'md-07|Cylindricity (form)': [
    LessonSection('Bearing seats',
        'A bearing ring is thin; it takes the shape of the shaft or housing it is fitted on. An oval or tapered seat distorts the ring and shortens its life.\n'
        'Bearing makers give recommended form tolerances for seats. For normal-precision bearings a typical shaft seat cylindricity is about half the IT5 band: around 5 µm on a Ø40 k6 seat.\n'
        'Cylindricity is one of the hardest tolerances to measure (it needs a roundness machine with a vertical axis). In practice, total runout to the shaft axis is often specified instead, as it is easier to check.'),
  ],
  'md-07|Perpendicularity (orientation)': [
    LessonSection('Small angle, large error',
        'Perpendicularity is given as a distance over the length of the feature, not as an angle.\n'
        'Example: a motor bracket face 100 mm tall with perpendicularity 0.05 to its base. The angle error is up to 0.05 ÷ 100 = 0.0005 rad (0.03°). '
        'At a pulley 300 mm from the base that becomes 300 × 0.0005 = 0.15 mm of misalignment: enough to make a belt track off.\n'
        'Measuring: datum A on a surface plate, a dial on a height stand sweeping up the face against a precision square.',
        formulas: ['e = t × L ÷ h | e = offset at distance L (mm); t = perpendicularity tolerance (mm); h = height of the toleranced face (mm); L = distance to the point of interest (mm)']),
  ],
  'md-07|Parallelism (orientation)': [
    LessonSection('Measuring parallelism',
        'Place datum face A on a surface plate and sweep a dial indicator over the toleranced face. The total movement is the parallelism error; it includes the flatness of that face.\n'
        'Typical use: two linear guide rails. Their mounting faces must be parallel to the base and to each other, or the carriages bind as they travel. '
        'Each guide maker gives an allowable parallelism between rails for each preload class; specify the mounting faces tighter than that.\n'
        'Parallelism tolerance must be smaller than the size tolerance between the faces, or it adds nothing.'),
  ],
  'md-07|Angularity (orientation)': [
    LessonSection('Angularity versus ± degrees',
        'A ± angle tolerance gives a fan-shaped zone: the further from the corner, the bigger the allowed error.\n'
        'Example: a 50 mm long inclined face toleranced at ±0.5°. At its far end the face may be off by 50 × tan 0.5° ≈ 0.44 mm.\n'
        'An angularity tolerance of 0.1 to datum A, with a basic angle, gives a band of constant 0.1 mm width along the whole face, '
        'much tighter at the far end and easier to check with a sine bar and dial.'),
  ],
  // =========================================================================================== md-10 GD&T part 2
  'md-10|Position (location)': [
    LessonSection('Position tolerance for bolted parts',
        'Clearance holes for bolts give room for position error. For hole size H and fastener size F (both at MMC):\n'
        '- Floating fastener (bolt and nut through clearance holes in both parts): each part may use T = H − F.\n'
        '- Fixed fastener (screw into a tapped hole in one part): T = (H − F) ÷ 2, shared between the two parts.\n'
        'Example: M8 screws, Ø9 clearance holes. Floating: Ø1.0 position on each part. Fixed (tapped plate): Ø0.5 on each part.\n'
        'For tapped holes add a projected tolerance zone Ⓟ equal to the thickness of the mating part, because a tilted thread tilts the screw above the surface.',
        formulas: [
          'T = H − F | T = position tolerance per part, floating fastener (mm); H = hole size at MMC (mm); F = fastener size (mm)',
          'T = (H − F) ÷ 2 | T = position tolerance per part, fixed fastener (mm)',
        ]),
  ],
  'md-10|Why a round zone is better': [
    LessonSection('How actual position is calculated',
        'A CMM measures how far the hole axis is from true position in X and Y. Because the zone is round, the result is a diameter: position = 2 × √(Δx² + Δy²).\n'
        '| Δx (mm) | Δy (mm) | Position (Ø) | Square ±0.05 | Round Ø0.141 |\n'
        '| 0.03 | 0.04 | 0.10 | Pass | Pass |\n'
        '| 0.06 | 0.02 | 0.126 | Fail | Pass |\n'
        '| 0.05 | 0.05 | 0.141 | Pass (corner) | Pass (edge) |\n'
        'The second hole fits the mating bolt just as well as the first, but the square zone rejects it.',
        formulas: ['Position = 2 × √(Δx² + Δy²) | Position = diameter of the zone the axis is in (mm); Δx, Δy = offset from true position in X and Y (mm)']),
  ],
  'md-10|Concentricity (location)': [
    LessonSection('Concentricity or runout?',
        'Concentricity controls the median points (the centres of opposite surface points), so it is about balance, not about how the surface looks to a dial. '
        'It needs many points and a CMM to check.\n'
        'Runout puts the part on its datum axis and reads the surface with a dial: it catches offset and out-of-round together, is quick to measure in the workshop, '
        'and is what matters for things that spin. That is why designers now use runout (for rotating parts) or position with Ø (for fits) instead.'),
  ],
  'md-10|Symmetry (location)': [
    LessonSection('Keyways',
        'A keyway that is off-centre makes the key take the torque on one corner and can make the hub sit eccentric.\n'
        'Typical callout: the keyway width with its tolerance (for example 8 JS9 in the hub), plus position or symmetry 0.03 to datum A, the bore axis. '
        'With position and no Ø, the zone is two parallel planes 0.03 apart centred on the bore axis.\n'
        'Measuring: a key-shaped gauge block in the slot and a dial on both sides, with the part rotated 180° on a mandrel.'),
  ],
  'md-10|Profile of a line': [
    LessonSection('Bilateral and unilateral zones',
        'By default a profile zone is centred on the true shape: profile 0.2 means ±0.1.\n'
        'For a surface that may only grow in one direction (material to be machined off later, or a seal groove that must not get smaller), '
        'the zone can be put all to one side: Ⓤ in ASME, or "UZ" with an offset in ISO.\n'
        'A circle at the bend of the leader means "all around" the outline in that view; a double arrow between two letters (X ↔ Y) means between those points only.'),
  ],
  'md-10|Profile of a surface': [
    LessonSection('Profile on sheet-metal and laser-cut parts',
        'Instead of a ± on every outline dimension, sheet-metal drawings often use basic dimensions for the whole shape and one note: "profile 0.5 A B C all around". '
        'The part is placed on its datums and compared with the CAD model, often by a scanner or optical comparator.\n'
        'Without datums, profile controls only the shape (form). With datum A only, it adds orientation. With A, B and C it also fixes the location.\n'
        'Holes on the same part usually get a separate, tighter position tolerance.'),
  ],
  'md-10|Circular runout': [
    LessonSection('Runout and eccentricity',
        'If a round surface is perfectly round but its centre is offset by e from the datum axis, the dial swings from +e to −e: the reading (FIM) is 2 × e.\n'
        'Example: a pulley bore machined 0.025 mm off-centre gives 0.05 mm runout on its rim. A belt or a gear on it pulses once per turn and makes noise and vibration.\n'
        'Typical runout values: general pulleys and sprockets 0.05–0.1 mm; gear seats and bearing journals 0.01–0.02 mm.',
        formulas: ['FIM = 2 × e | FIM = full indicator movement (mm); e = eccentricity of the surface from the datum axis (mm)']),
  ],
  'md-10|Total runout': [
    LessonSection('Total runout on faces',
        'Total runout can also be put on a flat face square to the axis, like a shoulder or a flange. The indicator moves across the face while the part turns.\n'
        'It then controls both the flatness of the face and its perpendicularity to the axis. A bearing shoulder with too much runout tilts the bearing; a flange face with runout makes a coupling wobble.\n'
        'On a cylinder, total runout controls roundness, straightness, taper and coaxiality together: the simplest single callout for a bearing journal.'),
  ],
  'md-10|MMC, LMC and bonus tolerance': [
    LessonSection('Bonus for pins, and why LMC exists',
        'For an external feature (a pin) MMC is the largest size, so the bonus grows as the pin gets smaller.\n'
        'Example: pin Ø9.8–10.0 with position Ø0.1 Ⓜ:\n'
        '| Actual pin size | Bonus | Position allowed |\n'
        '| 10.0 (MMC) | 0 | Ø0.1 |\n'
        '| 9.9 | 0.1 | Ø0.2 |\n'
        '| 9.8 (LMC) | 0.2 | Ø0.3 |\n'
        'LMC Ⓛ is used where the minimum wall thickness matters, not the fit: a hole near an edge, or a bore in a thin boss. '
        'There the worst case is the largest hole, so the bonus is given as the hole gets smaller.',
        formulas: ['Allowed = T + bonus | Allowed = position tolerance for this part (mm); T = value in the frame (mm); bonus = difference between the actual size and the MMC size (mm)']),
  ],
  'md-10|Virtual condition and go gauges': [
    LessonSection('Making sure parts always assemble',
        'Virtual condition is the worst-case boundary a feature can take: for a hole, MMC − position tolerance; for a pin, MMC + position tolerance.\n'
        'For any hole and pin to assemble, the hole\'s virtual condition must be at least as large as the pin\'s.\n'
        'Example: holes Ø10.0–10.4 with position Ø0.1 Ⓜ → virtual condition Ø9.9. Pins Ø9.7–9.8 with position Ø0.1 Ⓜ → virtual condition 9.8 + 0.1 = Ø9.9. '
        'They will always fit, at any combination of sizes and positions, and both can be checked with simple fixed gauges.',
        formulas: [
          'VC(hole) = MMC − T | VC = virtual condition (mm); MMC = smallest hole size (mm); T = position tolerance (mm)',
          'VC(pin) = MMC + T | MMC = largest pin size (mm); T = position tolerance (mm)',
        ]),
  ],
};
