import 'modules.dart';

/// Electrical · Basics lessons (eb-01 … eb-08). The module list is in seed_courses.dart.
/// Section headings are keys for the "Study more" pages: rename one only together with its key.
/// Examples use 415 V between phases and 230 V phase to neutral (see eb-05 "Voltages in India").

const elBasicsLessons = <Lesson>[
  // ---------------------------------------------------------------- eb-01
  Lesson(
    moduleId: 'eb-01',
    title: 'Voltage, current and resistance',
    intro: 'Think of electricity like water in a pipe. Voltage is the push (pressure), current is how much flows, '
        'and resistance is how narrow the pipe is. Everything else in electrical engineering builds on these three.',
    diagram: 'ohm',
    diagramCaption: 'Move the sliders: more push (V) → more flow. Narrower pipe (R) → less flow.',
    sections: [
      LessonSection('Voltage (V, volts)',
          'The electrical "pressure" between two points. A battery cell gives 1.5 V, a control panel uses 24 V DC, '
          'Indian mains is 230 V AC between a phase and neutral and 415 V between two phases. No voltage difference: no current.\n'
          'A voltage is always measured between two points. "This wire is at 230 V" means 230 V against neutral or earth.',
          formulas: ['1 kV = 1000 V | kV = kilovolt; V = volt, the unit of voltage', '1 V = 1000 mV | mV = millivolt (a thousandth of a volt)']),
      LessonSection('Current (I, amperes)',
          'How much electric charge flows each second. 1 A = 1 coulomb per second. A small relay coil draws about 0.02–0.05 A; '
          'a 2.2 kW motor at 415 V about 4.7 A. Current only flows in a closed loop.\n'
          'Example: a sensor draws 20 mA = 0.02 A. Ten of them draw 0.2 A from the 24 V supply.',
          formulas: ['I = Q ÷ t | I = current (A, ampere); Q = electric charge (C, coulomb); t = time (s)', '1 A = 1000 mA | A = ampere; mA = milliampere (a thousandth of an ampere)']),
      LessonSection('Resistance (R, ohms Ω)',
          'How hard the material makes it for current to flow. Copper has very low resistance, rubber and PVC very high (insulators). '
          'Longer and thinner wires have more resistance.\n'
          'Example: 100 m of 2.5 mm² copper wire: R = 0.0175 × 100 ÷ 2.5 = 0.7 Ω. The same length of 1.5 mm² is 1.17 Ω.',
          formulas: ['R = ρ × L ÷ A | R = resistance of the wire (Ω, ohm); ρ (rho) = resistivity of the material (Ω·mm²/m): copper 0.0175 at 20 °C, aluminium 0.028; L = length of the wire (m); A = cross-section of the wire (mm²)'],
          diagram: 'formula:R = ρ × L ÷ A',
          caption: 'Make the wire longer or thinner and watch the resistance rise.'),
      LessonSection('Conductors and insulators', 'Conductors (copper, aluminium, steel) let current flow easily; insulators (PVC, rubber, glass, air) almost stop it. A cable is a conductor inside an insulator. Copper is used for panel wiring because it has low resistance and bends without breaking.'),
      LessonSection('Resistance changes with temperature',
          'The resistance of metals rises as they get hotter. Copper rises about 0.4 % for every °C.\n'
          'Example: a 24 V relay coil measures 480 Ω at 20 °C. After an hour switched on it is at 70 °C: '
          'R = 480 × (1 + 0.00393 × 50) ≈ 574 Ω. Its current falls from 50 mA to about 42 mA. '
          'That is why a coil is designed to still pull in when hot, and why a cold motor winding reads a little lower than a warm one.',
          formulas: ['R(t) = R(20) × (1 + α × (t − 20)) | R(t) = resistance at temperature t (Ω); R(20) = resistance at 20 °C (Ω); α (alpha) = temperature coefficient: copper 0.00393 per °C; t = temperature (°C)']),
      LessonSection('Typical values in a panel',
          'Knowing the usual size of each quantity helps you spot a wrong reading at once:\n'
          '| Item | Voltage | Current |\n'
          '| Proximity sensor | 24 V DC | 10–30 mA |\n'
          '| Interface relay coil | 24 V DC | 20–40 mA |\n'
          '| PLC digital input | 24 V DC | about 3–7 mA |\n'
          '| Pilot lamp (LED) | 24 V or 230 V | 10–20 mA |\n'
          '| 2.2 kW motor | 415 V AC | about 4.7 A |\n'
          '| 7.5 kW motor | 415 V AC | about 14 A |'),
      LessonSection('Putting them together', 'Once you know two of the three you can find the third: I = V ÷ R. 24 V across 1200 Ω gives 0.02 A (20 mA), the current a small indicator LED circuit uses. The next chapter (Ohm\'s law) does this properly.',
          formulas: ['I = V ÷ R | I = current (A); V = voltage (V); R = resistance (Ω)'],
          diagram: 'ohm', caption: 'Set 24 V and the highest resistance: the current is small. Lower the resistance and watch it rise.'),
    ],
    stepsTitle: 'Remember',
    steps: [
      'Voltage pushes, current flows, resistance resists.',
      'Current needs a complete loop: source → load → back to source.',
      'An open switch is a break in the loop: voltage is still there, but no current flows.',
      'Longer or thinner wire, or a hotter wire, means more resistance.',
    ],
    safety: 'It is current through the body that hurts. Even 30 mA across the chest can be fatal. Always treat circuits as live until you have tested them.',
    quiz: [
      QuizQuestion('In the water-pipe picture, voltage is like…', ['The amount of water flowing', 'The water pressure', 'The width of the pipe'], 1,
          'Voltage is the push or pressure. The flow is current, the narrowness is resistance.'),
      QuizQuestion('A switch is open. Is current flowing to the lamp?', ['Yes, a little', 'No, the loop is broken', 'Only if the voltage is high'], 1,
          'Current needs a closed loop. An open switch breaks it, even though voltage is still present at the switch.'),
      QuizQuestion('0.02 A is the same as…', ['2 mA', '20 mA', '200 mA'], 1, '1 A = 1000 mA, so 0.02 A × 1000 = 20 mA.'),
      QuizQuestion('Which 100 m copper wire has the higher resistance?', ['1.5 mm²', '4 mm²', 'They are the same'], 0,
          'R = ρ × L ÷ A: a smaller cross-section A gives a larger resistance.'),
    ],
  ),
  // ---------------------------------------------------------------- eb-02
  Lesson(
    moduleId: 'eb-02',
    title: "Ohm's law and electrical power",
    intro: "Ohm's law links the three basics: V = I × R. Power tells you how fast energy is used: P = V × I. "
        'With these two formulas you can size fuses, cables and power supplies, and work out an electricity bill.',
    diagram: 'power',
    diagramCaption: 'Power is voltage × current. More watts → more light and more heat.',
    sections: [
      LessonSection("Ohm's law", 'V = I × R, so I = V ÷ R and R = V ÷ I. Cover the one you want in the triangle V over I × R, and the other two show how to get it.\n'
          'Example: a 24 V coil with 480 Ω resistance draws I = 24 ÷ 480 = 0.05 A (50 mA).',
          formulas: ['V = I × R | V = voltage (V); I = current (A); R = resistance (Ω)', 'I = V ÷ R | I = current (A); V = voltage (V); R = resistance (Ω)', 'R = V ÷ I | R = resistance (Ω); V = voltage (V); I = current (A)'],
          diagram: 'formula:I = V ÷ R', caption: 'Try 24 V and 480 Ω → 0.05 A, just like the relay coil in the example.'),
      LessonSection('Power (P, watts)', 'Power is how fast electrical energy is turned into heat, light or motion.\n'
          'Example: a 24 V DC power supply giving 5 A delivers 24 × 5 = 120 W. A 230 V heater drawing 4.35 A uses about 1000 W (1 kW).',
          formulas: ['P = V × I | P = power (W, watt); V = voltage (V); I = current (A)', 'P = I² × R | P = power turned into heat (W); I = current (A); R = resistance (Ω)', 'P = V² ÷ R | P = power (W); V = voltage across the part (V); R = resistance (Ω)', '1 kW = 1000 W | kW = kilowatt'],
          diagram: 'formula:P = V × I', caption: 'Change volts and amps: the lamp gets brighter as the watts rise.'),
      LessonSection('Energy (kWh)', 'Energy = power × time. A 1 kW heater running for 3 hours uses 3 kWh: that is "3 units" on an electricity bill (1 unit = 1 kWh).\n'
          'Example: at ₹9 per unit those 3 hours cost 3 × 9 = ₹27.',
          formulas: ['E = P × t | E = energy (kWh, kilowatt-hour = 1 unit on the bill); P = power (kW); t = time (h, hours)'],
          diagram: 'formula:E = P × t', caption: 'The meter counts up kWh: double the power or the time and the units double.'),
      LessonSection('Three-phase power', 'For a balanced 3-phase load the power uses the line voltage, the line current and the power factor (PF).\n'
          'Example: 415 V, 10 A, PF 0.85 → P = 1.732 × 415 × 10 × 0.85 ≈ 6.1 kW.',
          formulas: ['P = √3 × V × I × PF | P = real power (W); √3 = 1.732; V = line voltage, phase to phase (V); I = line current (A); PF = power factor (cos φ), 0 to 1'],
          diagram: 'formula:P = √3 × V × I × PF', caption: 'Three wires share the load, so each carries less current for the same power.'),
      LessonSection('Power factor',
          'In AC circuits with motors and coils, part of the current only builds magnetic fields and does no useful work. '
          'The power factor says how much of the current really does work: 1.0 for a heater, about 0.8 for a loaded induction motor, much lower for a motor running empty.\n'
          'Apparent power S (kVA) is what the cables and transformer must carry. Real power P (kW) is what does the work.\n'
          'Example: a motor takes 10 A at 415 V: S = 1.732 × 415 × 10 = 7.2 kVA. With PF 0.85, P = 7.2 × 0.85 = 6.1 kW.',
          formulas: ['S = √3 × V × I | S = apparent power (VA; ÷ 1000 for kVA); V = line voltage (V); I = line current (A)', 'PF = P ÷ S | PF = power factor; P = real power (kW); S = apparent power (kVA)']),
      LessonSection('Heat in cables and terminals',
          'Every resistance that carries current gets warm: P = I² × R. The current is squared, so twice the current gives four times the heat.\n'
          'Example: a loose terminal with 0.05 Ω contact resistance carrying 20 A turns 20² × 0.05 = 20 W into heat in a space smaller than a fingertip. '
          'That is enough to burn the insulation. Tighten terminals to the torque on the device, and look for brown or melted plastic during checks.',
          formulas: ['P = I² × R | P = heat produced (W); I = current (A); R = resistance of the joint or cable (Ω)'],
          diagram: 'formula:P = I² × R', caption: 'Raise the current: the heat grows with its square.'),
      LessonSection('Worked example: a heater',
          'A 2 kW, 230 V heater runs 6 hours a day.\n'
          '1. Current: I = P ÷ V = 2000 ÷ 230 ≈ 8.7 A, so a 16 A circuit is fine.\n'
          '2. Resistance (hot): R = V² ÷ P = 230² ÷ 2000 ≈ 26.5 Ω.\n'
          '3. Energy: E = 2 kW × 6 h = 12 kWh (12 units) per day.\n'
          '4. Cost at ₹9 per unit: 12 × 9 = ₹108 per day.\n'
          'Answer: 8.7 A, 26.5 Ω, 12 units and ₹108 per day.'),
    ],
    stepsTitle: 'Sizing a 24 V power supply',
    steps: [
      'List every 24 V load and its current: PLC 0.3 A, 10 sensors × 0.02 A, 6 relay coils × 0.05 A, lamps 0.1 A.',
      'Add them: 0.3 + 0.2 + 0.3 + 0.1 = 0.9 A.',
      'Add 25–30 % margin: about 1.2 A → choose a 24 V, 2.5 A (60 W) supply to leave room for expansion.',
      'The calculator "24 V DC power supply sizing" does this for you.',
    ],
    quiz: [
      QuizQuestion('A 24 V relay coil draws 0.05 A. What is its resistance?', ['1.2 Ω', '480 Ω', '24 Ω'], 1, 'R = V ÷ I = 24 ÷ 0.05 = 480 Ω.'),
      QuizQuestion('How much power does a 230 V load drawing 2 A use?', ['115 W', '232 W', '460 W'], 2, 'P = V × I = 230 × 2 = 460 W.'),
      QuizQuestion('A 1.5 kW heater runs for 4 hours. How many units (kWh)?', ['1.5', '4', '6'], 2, 'E = P × t = 1.5 × 4 = 6 kWh = 6 units.'),
      QuizQuestion('A loose terminal of 0.05 Ω carries 20 A. How much heat?', ['1 W', '20 W', '400 W'], 1, 'P = I² × R = 400 × 0.05 = 20 W, enough to burn the insulation.'),
    ],
  ),
  // ---------------------------------------------------------------- eb-03
  Lesson(
    moduleId: 'eb-03',
    title: 'Series and parallel circuits',
    intro: 'Loads can be connected one after another (series) or side by side (parallel). '
        'Panels mostly use parallel for loads, and series for safety contacts like STOP buttons.',
    diagram: 'series-parallel',
    diagramCaption: 'Switch between series and parallel and see how the lamps share voltage.',
    sections: [
      LessonSection('Series', 'One path for current. The same current flows through every part; the voltages add up.\n'
          'If one part breaks, everything stops. That is why STOP buttons and E-stops are wired in series.\n'
          'Example: 100 Ω and 220 Ω in series on 24 V: R = 320 Ω, I = 24 ÷ 320 = 0.075 A.',
          formulas: ['R(total) = R₁ + R₂ | R(total) = total resistance (Ω); R₁, R₂ = the resistors in the chain (Ω); add as many as there are', 'V = V₁ + V₂ | V = supply voltage (V); V₁, V₂ = voltage across each part (V)'],
          diagram: 'series-parallel:series', caption: 'Series: remove one lamp and both go off.'),
      LessonSection('Parallel', 'Each load gets the full supply voltage; the currents add up.\n'
          'Every lamp, coil and socket in a building is in parallel, so one failure does not stop the others.\n'
          'Example: 100 Ω and 100 Ω in parallel = 50 Ω. 100 Ω and 220 Ω in parallel = 100 × 220 ÷ 320 ≈ 69 Ω: always less than the smallest one.',
          formulas: ['1 ÷ R(total) = 1 ÷ R₁ + 1 ÷ R₂ | R(total) = total resistance (Ω); R₁, R₂ = the parallel branches (Ω)', 'R(total) = R₁ × R₂ ÷ (R₁ + R₂) | The same rule for exactly two branches', 'I = I₁ + I₂ | I = total current from the supply (A); I₁, I₂ = current in each branch (A)'],
          diagram: 'formula:R(total) = R₁ × R₂ ÷ (R₁ + R₂)', caption: 'Each branch is another road for the current: the total resistance drops.'),
      LessonSection('In control circuits', 'Conditions that must ALL be true (AND): contacts in series. '
          'Any one of several conditions (OR): contacts in parallel, like START in parallel with the self-holding contact.', diagram: 'estop', caption: 'E-stop contacts are NC and in series: pressing any one breaks the chain.'),
      LessonSection('Kirchhoff\'s two rules',
          'Current rule: all the current flowing into a junction flows out again. Nothing is lost.\n'
          'Voltage rule: going round any closed loop, the voltage drops add up to the supply voltage.\n'
          'Example: a 24 V supply feeds three branches of 0.3 A, 0.2 A and 0.5 A. The supply wire carries 0.3 + 0.2 + 0.5 = 1.0 A, so the common 0 V wire also carries 1.0 A.',
          formulas: ['ΣI(in) = ΣI(out) | Σ (sigma) = "add up all of"; I = currents at one junction (A)', 'ΣV = 0 | V = voltages round one closed loop (V), sources counted plus and drops minus']),
      LessonSection('Voltage divider',
          'Two resistors in series split the voltage in the ratio of their values. This is how a sensor or a potentiometer makes a signal.\n'
          'Example: 24 V across R₁ = 3.9 kΩ and R₂ = 1 kΩ gives V(out) = 24 × 1 ÷ 4.9 ≈ 4.9 V.\n'
          'A divider is only for signals. It cannot power a load: the load current would change the voltage.',
          formulas: ['V(out) = V(in) × R₂ ÷ (R₁ + R₂) | V(out) = voltage across R₂ (V); V(in) = voltage across both (V); R₁ = top resistor (Ω); R₂ = bottom resistor (Ω)'],
          diagram: 'formula:V(out) = V(in) × R₂ ÷ (R₁ + R₂)', caption: 'Change the two resistors: the output is their share of the input.'),
      LessonSection('Worked example: pilot lamps',
          'Three 24 V, 2 W pilot lamps are wired in parallel on a 24 V supply.\n'
          'Each lamp: I = P ÷ V = 2 ÷ 24 ≈ 0.083 A. Total: 3 × 0.083 = 0.25 A.\n'
          'If they were wired in series by mistake, each would get only 8 V and glow dimly, and one failed lamp would turn off all three.\n'
          'Answer: parallel, 0.25 A in total.'),
    ],
    stepsTitle: 'Finding the total resistance',
    steps: [
      'Look for parts in plain series (one path): add them.',
      'Look for parts in plain parallel (same two end points): combine them with R₁ × R₂ ÷ (R₁ + R₂).',
      'Replace each group by its result and repeat until one resistance is left.',
      'Then I = V ÷ R(total) gives the supply current.',
    ],
    quiz: [
      QuizQuestion('Two 100 Ω resistors in series have a total of…', ['50 Ω', '100 Ω', '200 Ω'], 2, 'In series resistances add: 100 + 100 = 200 Ω.'),
      QuizQuestion('Two 100 Ω resistors in parallel have a total of…', ['50 Ω', '100 Ω', '200 Ω'], 0, 'R = 100 × 100 ÷ 200 = 50 Ω. Parallel is always less than the smallest branch.'),
      QuizQuestion('Why are E-stop contacts wired in series?', ['To use less wire', 'So any one of them opening stops the circuit', 'To double the voltage'], 1,
          'In series, any break stops the current: exactly what a safety chain needs.'),
      QuizQuestion('START and the self-holding contact are wired…', ['In series', 'In parallel', 'Across the coil'], 1, 'Either one closed keeps the coil on: that is an OR, so parallel.'),
    ],
  ),
  // ---------------------------------------------------------------- eb-04
  Lesson(
    moduleId: 'eb-04',
    title: 'DC and AC',
    intro: 'DC (direct current) always flows the same way: batteries, 24 V control supplies, PLC I/O. '
        'AC (alternating current) changes direction many times a second: the mains supply, motors, heaters.',
    diagram: 'ac-dc',
    diagramCaption: 'DC flows one way. AC swings back and forth 50 times every second in India.',
    sections: [
      LessonSection('Frequency', 'India and Europe use 50 Hz: 50 full cycles every second, so the current reverses 100 times a second. '
          'The USA uses 60 Hz. A motor\'s speed depends on this frequency, which is exactly what a VFD changes.\n'
          'Example: at 50 Hz one cycle takes 1 ÷ 50 = 0.02 s = 20 ms.',
          formulas: ['f = 1 ÷ T | f = frequency (Hz, cycles per second); T = time of one cycle, the period (s)'],
          diagram: 'formula:f = 1 ÷ T', caption: 'Change the period: shorter cycles mean a higher frequency.'),
      LessonSection('RMS value', 'The 230 V of the mains is the RMS ("effective") value. The peak is √2 × 230 ≈ 325 V. '
          'A 230 V AC supply heats a heater as much as 230 V DC would. Meters show RMS; insulation and surge parts must withstand the peak.',
          formulas: ['V(peak) = √2 × V(rms) | V(peak) = highest point of the wave (V); √2 = 1.414; V(rms) = the value a meter shows (V)'],
          diagram: 'formula:V(peak) = √2 × V(rms)', caption: 'The wave really reaches the peak; the meter shows the RMS line.'),
      LessonSection('Why both', 'AC is easy to transform up and down and to send far, so the grid uses AC. '
          'Electronics and PLCs need DC, so panels use a power supply (SMPS) to turn 230 V AC into 24 V DC.'),
      LessonSection('Making DC from AC', 'A rectifier made of diodes turns AC into bumpy DC; a capacitor smooths it. Switch-mode power supplies (SMPS) do this, then chop it at high frequency through a small transformer to get a steady 24 V DC for the PLC and sensors.', diagram: 'diode', caption: 'Pick one diode, a bridge, then add the capacitor to see the DC get smoother.'),
      LessonSection('The 24 V DC control supply', 'Every panel has one: 230 V AC in, 24 V DC out. It is sized from the total current of all PLC inputs, outputs, coils and sensors plus 25–30 % margin.', diagram: 'smps'),
      LessonSection('AC and DC side by side in a panel',
          '| Device | Supply |\n'
          '| Main incomer, motors, heaters | 415 V AC, 3-phase |\n'
          '| Sockets, lights, SMPS input | 230 V AC |\n'
          '| PLC, sensors, interface relays, HMI | 24 V DC |\n'
          '| Contactor coils | 24 V DC or 230 V AC (read the coil label) |\n'
          '| Inside a VFD (DC bus) | about 560–590 V DC from a 415 V supply |\n'
          'A VFD rectifies the mains to DC and makes new AC from it. Its DC bus = √2 × 415 ≈ 587 V. '
          'The capacitors stay charged after switch-off: wait the time printed on the drive (often 5–15 minutes) and measure before touching.',
          formulas: ['V(DC bus) ≈ √2 × V(line) | V(DC bus) = DC voltage inside a VFD (V); V(line) = supply line voltage (V)']),
    ],
    stepsTitle: 'Telling AC from DC on a meter',
    steps: [
      'Set the meter to V DC and measure. A steady reading with a sign (+ or −) means DC.',
      'Set it to V AC. Mains shows about 230 V (or 415 V between phases).',
      'If you are unsure what the circuit is, start on V AC at the highest range.',
    ],
    quiz: [
      QuizQuestion('Which is DC?', ['Mains socket', '24 V SMPS output', 'Motor supply from a contactor'], 1, 'The 24 V output of a power supply is steady DC.'),
      QuizQuestion('What is the peak voltage of 230 V AC mains?', ['230 V', 'About 325 V', '415 V'], 1, 'Peak = 230 × 1.414 ≈ 325 V.'),
      QuizQuestion('How long does one cycle take at 50 Hz?', ['2 ms', '20 ms', '50 ms'], 1, 'T = 1 ÷ f = 1 ÷ 50 = 0.02 s = 20 ms.'),
      QuizQuestion('Why must you wait before working inside a VFD that was just switched off?', ['The fan is still running', 'Its DC capacitors are still charged to hundreds of volts', 'The display must go dark'], 1,
          'The DC bus holds about 560–590 V for minutes. Wait the printed time and measure.'),
    ],
  ),
  // ---------------------------------------------------------------- eb-05
  Lesson(
    moduleId: 'eb-05',
    title: 'Single-phase and three-phase',
    intro: 'Homes use single-phase (one live wire + neutral). Factories use three-phase: three live wires whose waves are 120° apart. '
        'Together they deliver smooth power and create a rotating magnetic field that turns motors.',
    diagram: 'three-phase',
    diagramCaption: 'Three waves, each one-third of a turn (120°) behind the other.',
    sections: [
      LessonSection('Voltages in India', 'India\'s supply is 230/400 V (older name 240/415 V). You will still see 415 V on many motors and drawings, and this app uses 415 V in its examples: it is the same supply.\n'
          'Phase to neutral ≈ 230 V. Phase to phase = √3 × 230 ≈ 400 V.\n'
          'Colours (IEC): L1 brown, L2 black, L3 grey, N blue, PE green-yellow. Older Indian panels use R-Y-B for the phases and black for neutral.',
          formulas: ['V(line) = √3 × V(phase) | V(line) = voltage between two phases (V); √3 = 1.732; V(phase) = voltage between one phase and neutral (V)'],
          diagram: 'formula:V(line) = √3 × V(phase)', caption: 'Two phase arrows 120° apart: the gap between their tips is √3 times one arrow.'),
      LessonSection('Why motors like 3-phase', 'The three currents make a magnetic field that rotates on its own, so an induction motor starts without help. '
          'Swap any two phases and the field, and the motor, turns the other way.', diagram: 'three-phase', caption: 'The three waves peak one after another: that is what makes the field rotate.'),
      LessonSection('Three-phase current',
          'For the same power, three-phase needs much less current in each wire than single-phase, so cables are smaller.\n'
          'Example: a 7.5 kW motor, PF 0.85, efficiency 0.89, on 415 V: I = 7500 ÷ (1.732 × 415 × 0.85 × 0.89) ≈ 13.8 A.\n'
          'The same 7.5 kW from a single-phase 230 V supply would need about 43 A.',
          formulas: ['I = P ÷ (√3 × V × PF × η) | I = line current (A); P = motor shaft power (W); V = line voltage (V); PF = power factor; η (eta) = motor efficiency'],
          diagram: 'formula:I = P ÷ (√3 × V × PF × η)', caption: 'Change the motor size: this is the current to set the overload to.'),
      LessonSection('Star and delta connection',
          'The three windings of a motor (or a transformer) can be joined in two ways:\n'
          'Star (Y): one end of each winding joined in a star point. Each winding gets the phase voltage: 415 ÷ 1.732 ≈ 240 V.\n'
          'Delta (Δ): the windings joined end to end in a triangle. Each winding gets the full line voltage, 415 V, and the line current is √3 times the winding current.\n'
          'The motor lesson (Automation electrical, chapter 5) shows how to choose from the rating plate.',
          formulas: ['V(winding) = V(line) ÷ √3 | In star: voltage on each winding (V)', 'I(line) = √3 × I(winding) | In delta: current in the supply line (A) and in each winding (A)']),
      LessonSection('Balanced loads', 'When all three phases carry the same current, the neutral current is almost zero. '
          'Spread single-phase loads (lights, sockets, SMPS) across L1, L2 and L3.'),
      LessonSection('Losing a phase',
          'If one fuse blows or one wire comes loose, a stopped motor will only hum and not start. A running motor keeps turning on two phases, '
          'but the current in those two lines rises sharply and the windings overheat within minutes.\n'
          'That is why motor protection must trip on phase loss. Modern overload relays and MPCBs have phase-loss sensitivity built in.'),
      LessonSection('Changing speed with a VFD', 'A motor on the mains runs at one speed. A variable frequency drive (VFD) makes a new 3-phase supply with a different frequency, so the speed changes. '
          'Below 50 Hz the drive can still give full torque. But a self-cooled motor\'s own fan also slows down, so for long running below about 25 Hz at full torque the motor must be derated or given a separate fan.',
          diagram: 'vfd:torque', caption: 'Slide the frequency: full torque up to 50 Hz, falling torque above it.'),
    ],
    stepsTitle: 'Checking a 3-phase supply',
    steps: [
      'Measure L1–L2, L2–L3 and L3–L1: about 415 V each, within a few volts of each other.',
      'Measure each phase to N: about 230–240 V.',
      'Measure N–PE: close to 0 V. A few volts is normal; much more means a neutral problem.',
      'Check the rotation with a phase-sequence meter before connecting a pump or a compressor.',
    ],
    quiz: [
      QuizQuestion('How do you reverse a 3-phase induction motor?', ['Swap neutral and earth', 'Swap any two phases', 'Change the frequency'], 1,
          'Swapping two phases reverses the rotating field. This is what a reversing starter does.'),
      QuizQuestion('Line voltage in an Indian 3-phase supply is about…', ['230 V', '415 V', '690 V'], 1, 'Phase to phase is 400–415 V; phase to neutral 230 V.'),
      QuizQuestion('Phase to neutral is 230 V. Phase to phase is…', ['About 400 V', '460 V', '690 V'], 0, 'V(line) = 1.732 × 230 ≈ 400 V.'),
      QuizQuestion('A running motor loses one phase. What happens?', ['It stops at once', 'It keeps running but overheats', 'It runs faster'], 1,
          'It keeps turning on two phases with much higher current. The overload must trip it.'),
    ],
  ),
  // ---------------------------------------------------------------- eb-06
  Lesson(
    moduleId: 'eb-06',
    title: 'Basic components',
    intro: 'Five small parts appear in almost every circuit board and many panels. Knowing what each does helps you read any datasheet.',
    sections: [
      LessonSection('Resistor', 'Limits current and divides voltage. Marked in Ω with colour bands; its power rating (0.25 W, 0.5 W, 1 W) must be above I² × R.\n'
          'Example: an LED indicator on 24 V. The LED needs 10 mA and drops about 2 V. R = (24 − 2) ÷ 0.01 = 2200 Ω = 2.2 kΩ. '
          'Its heat: P = 0.01² × 2200 = 0.22 W, so use a 0.5 W resistor.',
          formulas: ['R = (V − V(LED)) ÷ I | R = series resistor (Ω); V = supply voltage (V); V(LED) = voltage across the LED, about 2 V (red) to 3 V (white, blue); I = LED current (A)', 'P = I² × R | P = heat in the resistor (W); choose a rating about twice this'],
          diagram: 'ohm', caption: 'Bigger resistance → less current for the same voltage.'),
      LessonSection('Capacitor', 'Stores charge like a tiny tank. Smooths DC in power supplies, filters noise, and (in motors) gives a phase shift to start single-phase motors. '
          'Rated in µF and in maximum voltage; electrolytic types have + and − legs.\n'
          'Charging through a resistor takes time: after one time constant τ it is 63 % full, after 5τ practically full.\n'
          'Example: 10 kΩ and 100 µF: τ = 10 000 × 0.0001 = 1 s, full after about 5 s.',
          formulas: ['τ = R × C | τ (tau) = time constant (s); R = resistance (Ω); C = capacitance (F, farad; 1 µF = 0.000001 F)'],
          diagram: 'formula:τ = R × C', caption: 'Watch the dot climb: 63 % after one τ, nearly full after five.'),
      LessonSection('Inductor / coil', 'Stores energy in a magnetic field and resists changes in current. Relay and contactor coils are inductors: '
          'when switched off they make a voltage spike, so DC coils get a freewheel diode and AC coils an RC suppressor.', diagram: 'coil-relay', caption: 'A relay coil is an inductor: current makes a magnet that pulls the contacts.'),
      LessonSection('Diode', 'A one-way valve for current. Used to rectify AC into DC, to protect against reverse polarity and as freewheel diodes across coils. '
          'An LED is a diode that gives light. A silicon diode drops about 0.7 V when it conducts.', diagram: 'diode', caption: 'A diode only lets current flow one way: four of them make a bridge rectifier.'),
      LessonSection('Transistor', 'A tiny electronic switch or amplifier. A small base/gate current switches a bigger current. '
          'PLC transistor outputs and NPN/PNP sensor outputs are transistors, which is where the names NPN and PNP come from.', diagram: 'transistor', caption: 'A tiny base current switches the bigger relay current: this is inside every PLC transistor output.'),
      LessonSection('Relay output or transistor output?',
          'PLC outputs and sensors come in both kinds. Choose by the load:\n'
          '| | Relay output | Transistor output |\n'
          '| Switches | AC or DC, up to about 2 A | DC only, usually 0.5 A |\n'
          '| Speed | Slow (about 10 ms), wears out | Fast, no wear |\n'
          '| Good for | Contactor coils, lamps, mixed voltages | Valves, pulses, interface relays |\n'
          'For a big or AC load from a transistor output, switch an interface relay and let its contact switch the load.'),
    ],
    stepsTitle: 'Reading a component quickly',
    steps: [
      'Find the value (Ω, µF, mH) and the rating (W, V, A) printed on the part or its datasheet.',
      'Check the polarity: electrolytic capacitors, diodes and LEDs only work one way round.',
      'Check that the rating has margin: about 2× the power for resistors, 1.5× the voltage for capacitors.',
    ],
    quiz: [
      QuizQuestion('Which part lets current flow only one way?', ['Capacitor', 'Diode', 'Resistor'], 1, 'A diode is a one-way valve for current.'),
      QuizQuestion('Why put a diode across a 24 V DC relay coil?', ['To make it switch faster', 'To absorb the voltage spike when it switches off', 'To reduce the coil current'], 1,
          'The coil is an inductor; the freewheel diode absorbs the spike and protects the PLC output.'),
      QuizQuestion('An LED on 24 V needs 10 mA and drops 2 V. The resistor is about…', ['220 Ω', '2.2 kΩ', '22 kΩ'], 1, 'R = (24 − 2) ÷ 0.01 = 2200 Ω.'),
      QuizQuestion('R = 10 kΩ, C = 100 µF. The time constant τ is…', ['0.1 s', '1 s', '10 s'], 1, 'τ = 10 000 × 0.0001 = 1 s.'),
    ],
  ),
  // ---------------------------------------------------------------- eb-07
  Lesson(
    moduleId: 'eb-07',
    title: 'Earthing and electrical safety',
    intro: 'Earthing gives fault current an easy path so protection trips fast, and keeps metal parts at a safe voltage. '
        'Good habits keep you alive: isolate, lock, test, then touch.',
    diagram: 'rccb',
    diagramCaption: 'An RCCB compares current out and back; leakage to earth trips it.',
    sections: [
      LessonSection('Protective earth (PE)', 'Every metal enclosure, door, motor frame and DIN rail is bonded to the earth bar with green-yellow wire. '
          'If a live wire touches the metal, a large fault current flows to earth and the MCB or fuse trips at once.', diagram: 'breaker', caption: 'A live wire touching an earthed frame is a short circuit: the breaker trips at once.'),
      LessonSection('How current hurts the body',
          'The body resists current, but not much: about 1000 Ω hand to hand on dry skin, less when wet. At 230 V that allows about 230 mA, far above the deadly level.\n'
          '| Current through the body (AC) | Effect (roughly) |\n'
          '| 1 mA | Just felt |\n'
          '| 10 mA | Muscles lock: you may not be able to let go |\n'
          '| 30 mA | Breathing difficult; the RCCB level |\n'
          '| 50 mA and more, for about 1 s | Heart can go into fibrillation |',
          formulas: ['I = V ÷ R | I = current through the body (A); V = touch voltage (V); R = body resistance, about 1000 Ω (less when wet)']),
      LessonSection('Fast disconnection: the fault loop',
          'When a live wire touches an earthed frame, the fault current is set by the impedance of the whole loop (transformer, phase wire, earth wire). '
          'It must be large enough to trip the breaker magnetically, within 0.4 s for final circuits up to 32 A.\n'
          'Example: a C16 MCB trips instantly at 5–10 × 16 = 80–160 A. So the loop impedance must be at most 230 ÷ 160 ≈ 1.44 Ω. '
          'A measured 1.0 Ω gives 230 A: trips at once.',
          formulas: ['I(fault) = V ÷ Z(s) | I(fault) = earth fault current (A); V = phase to earth voltage, 230 V; Z(s) = earth fault loop impedance (Ω)', 'Z(s) ≤ V ÷ I(a) | I(a) = current that trips the breaker instantly (A): 10 × In for a C curve MCB']),
      LessonSection('Insulation', 'Cable insulation, IP-rated enclosures, finger-safe terminals (IP20) and covers keep live parts out of reach.\n'
          'Check insulation resistance with an insulation tester (megger) at 500 V DC for 230/415 V circuits: at least 1 MΩ (IEC 60364-6). '
          'New installations usually read 100 MΩ or more, and a falling reading over the years is an early warning. Disconnect VFDs, PLCs and SMPS before testing.'),
      LessonSection('Shock protection', '30 mA RCCBs/RCBOs on sockets and portable equipment. Use 24 V DC (PELV) for control circuits people touch.', diagram: 'rccb', caption: 'Touch the live wire: the RCCB sees the current missing and trips. At 30 mA it must trip within 0.3 s, at 150 mA within 0.04 s.'),
      LessonSection('IP ratings',
          'IP = ingress protection. The first digit is solid objects and dust, the second water.\n'
          '| Code | Means | Typical use |\n'
          '| IP20 | Finger-safe, no water protection | Devices inside a closed panel |\n'
          '| IP54 | Dust-protected, splashes | Panels in a normal workshop |\n'
          '| IP55 | Dust-protected, water jets | Standard motors |\n'
          '| IP65 | Dust-tight, water jets | Sensors, outdoor boxes |\n'
          '| IP67 | Dust-tight, short immersion | Sensors in wash-down areas |'),
      LessonSection('Lock-out, tag-out (LOTO)', 'Isolation is only safe if nobody can switch the power back on. Each worker fits their own padlock and tag on the isolator, keeps the key, and removes only their own lock when they finish. Then test for dead: see the steps below.'),
    ],
    stepsTitle: 'Safe isolation (LOTO)',
    steps: [
      'Tell people, then switch off the main isolator.',
      'Lock it in the OFF position and hang your personal tag.',
      'Prove your voltage tester on a known live source.',
      'Test L–N, L–PE, N–PE (and all phases) on the circuit: no voltage.',
      'Prove the tester again. Only now start work.',
    ],
    safety: 'Never remove or bypass an earth connection to "stop an RCCB tripping". Find the leakage instead.',
    quiz: [
      QuizQuestion('What colour is the protective earth wire?', ['Blue', 'Green-yellow', 'Black'], 1, 'PE is always green-yellow.'),
      QuizQuestion('After locking off, what do you do before touching?', ['Start work', 'Test for no voltage with a proven tester', 'Remove the fuse'], 1,
          'Always prove dead with a tester that you have checked on a live source before and after.'),
      QuizQuestion('The lowest acceptable insulation resistance at 500 V DC is…', ['1 kΩ', '1 MΩ', '1 Ω'], 1, 'IEC 60364-6 asks for at least 1 MΩ on circuits up to 500 V.'),
      QuizQuestion('A C16 MCB must trip instantly on an earth fault. The loop impedance may be at most about…', ['0.14 Ω', '1.44 Ω', '14.4 Ω'], 1,
          '230 ÷ (10 × 16) ≈ 1.44 Ω.'),
    ],
  ),
  // ---------------------------------------------------------------- eb-08
  Lesson(
    moduleId: 'eb-08',
    title: 'Measuring with a multimeter',
    intro: 'A multimeter measures volts, amps, ohms and continuity. A clamp meter measures current without breaking the circuit. '
        'Measuring correctly is half of fault finding.',
    diagram: 'multimeter',
    diagramCaption: 'Pick a mode and see where the probes go.',
    sections: [
      LessonSection('Voltage', 'Set V AC or V DC, put the probes across (in parallel with) the part. Use a CAT III or CAT IV rated meter in panels.\n'
          'Example: a contactor will not pull in. Measure across its coil A1–A2 while START is pressed. 24 V there and no pull-in: the coil is faulty. 0 V: look upstream in the control circuit.', diagram: 'multimeter:volts'),
      LessonSection('Resistance and continuity', 'Only on a DEAD circuit. Continuity beeps for a closed contact or an unbroken wire. '
          'A healthy 24 V DC relay coil reads a few hundred ohms; open circuit (OL) means a broken coil.\n'
          'You can check a coil with Ohm\'s law: a 24 V DC coil rated 1 W should read about R = V² ÷ P = 576 Ω.',
          formulas: ['R = V² ÷ P | R = expected coil resistance (Ω); V = coil voltage (V); P = coil power from its label (W)'],
          diagram: 'multimeter:continuity', caption: 'Open and close the contact and listen for the beep.'),
      LessonSection('Current', 'With a multimeter the meter goes in series with the load: the circuit must be opened. '
          'Easier and safer: a clamp meter around ONE conductor (not the whole cable, or the currents cancel).', diagram: 'multimeter:clamp', caption: 'A clamp meter reads current without opening the circuit.'),
      LessonSection('Checking motor windings',
          'With the motor isolated and the links removed, measure U1–U2, V1–V2 and W1–W2. All three should be equal within about 5 %. '
          'A low one means shorted turns, OL means a broken winding.\n'
          'Then test insulation from each winding to the frame with a megger at 500 V DC: at least 1 MΩ, a healthy motor shows far more.'),
      LessonSection('Meter safety categories (CAT)',
          'A spike on the mains can make a cheap meter explode in your hand. The category tells you where a meter may be used:\n'
          '| Category | Where |\n'
          '| CAT II | Plug-in appliances, sockets |\n'
          '| CAT III | Distribution boards, machine panels, fixed motors |\n'
          '| CAT IV | Supply origin: incoming cable, energy meter, main switchboard |\n'
          'For panel work use at least CAT III 600 V. Check the probes have the same rating and finger guards.'),
    ],
    stepsTitle: 'Checking a motor that will not start',
    steps: [
      'Measure 415 V between all three phases at the MPCB input.',
      'Check the contactor coil voltage at A1–A2 when START is pressed.',
      'Isolate, then check motor winding resistance U1–V1, V1–W1, W1–U1: all three should be equal.',
      'Check insulation of each winding to earth with a megger.',
    ],
    safety: 'Never measure resistance or continuity on a live circuit, and never leave the meter on the amps range when measuring voltage.',
    quiz: [
      QuizQuestion('To measure motor current without disconnecting wires, use…', ['An ohmmeter', 'A clamp meter around one phase', 'The continuity buzzer'], 1,
          'Clamp around a single conductor.'),
      QuizQuestion('The three winding resistances of a motor read 4 Ω, 4 Ω and OL. The motor has…', ['A healthy winding', 'An open (broken) winding', 'An earth fault'], 1,
          'OL means open circuit: one winding is broken.'),
      QuizQuestion('A 24 V DC coil rated 1 W should read about…', ['24 Ω', '576 Ω', '5.76 kΩ'], 1, 'R = V² ÷ P = 576 ÷ 1 = 576 Ω.'),
      QuizQuestion('Which meter category is right for work in a machine panel?', ['CAT I', 'CAT II', 'CAT III'], 2, 'Distribution boards and machine panels need CAT III or better.'),
    ],
  ),
];
