import 'modules.dart';

/// "Study more" pages for the electrical sections added in the December 2026 rewrite.
/// Keyed 'moduleId|Section heading', like study_more_basics.dart.
const studyMoreElec = <String, List<LessonSection>>{
  // =========================================================================================== eb-01
  'eb-01|Resistance changes with temperature': [
    LessonSection('Using it to measure temperature',
        'Because metal resistance follows temperature so closely, it is used to measure temperature. A PT100 is a platinum wire of exactly 100 Ω at 0 °C that rises about 0.385 Ω per °C.\n'
        'Example: a PT100 reads 119.4 Ω → about (119.4 − 100) ÷ 0.385 ≈ 50 °C.\n'
        'Motor makers use the same idea to find the winding temperature: measure the cold and the hot resistance and work out the rise.',
        formulas: ['t ≈ (R − 100) ÷ 0.385 | t = temperature of a PT100 (°C); R = measured resistance (Ω); good to about 1 °C up to 100 °C'],
        diagram: 'rtd',
        caption: 'Heat the PT100 and watch its resistance rise.'),
  ],
  'eb-01|Typical values in a panel': [
    LessonSection('Spotting a wrong reading',
        'When a measurement is far from the usual value, suspect the measurement first, then the device:\n'
        '| You read | Usual | Likely cause |\n'
        '| 0 mA from a sensor | 10–30 mA | No supply, broken wire, wrong terminal |\n'
        '| 200 V on a 230 V circuit | 220–240 V | Loose neutral or a long, thin cable |\n'
        '| 2× rated current on a motor | 0.7–1 × | Jam, phase loss, wrong connection (star/delta) |\n'
        '| 0 Ω across a coil | Tens to hundreds of Ω | Shorted coil, or a parallel path still connected |'),
  ],
  // =========================================================================================== eb-02
  'eb-02|Power factor': [
    LessonSection('Why the board charges for a poor power factor',
        'The cables and the transformer must carry the apparent power S, but the meter counts real power P. A plant with PF 0.7 makes the supply carry 43 % more current than it needs.\n'
        'So electricity boards bill in kVAh or charge a penalty below a set power factor (often 0.9). Capacitor banks near the motors supply the magnetising current locally and raise the PF.\n'
        'Example: 100 kW at PF 0.75 → 133 kVA. Raised to 0.95 → 105 kVA: about 21 % less current in every cable.',
        formulas: ['Q(C) = P × (tan φ₁ − tan φ₂) | Q(C) = capacitor kVAr needed; P = real power (kW); φ₁ = angle now, cos φ₁ = PF now; φ₂ = angle wanted, cos φ₂ = PF wanted']),
  ],
  'eb-02|Heat in cables and terminals': [
    LessonSection('Thermal imaging and torque',
        'A thermal camera shows hot joints while the panel is running: a terminal 10 °C or more hotter than its neighbours with the same current needs attention.\n'
        'Prevention is simple: tighten to the torque printed on the device (often 1.2–2.5 N·m for small terminals), use ferrules on stranded wire, '
        'and never put two wires of different sizes under one screw unless the terminal is made for it.'),
  ],
  'eb-02|Worked example: a heater': [
    LessonSection('Same heater on the wrong voltage',
        'A heater is a fixed resistance, so its power goes with the square of the voltage.\n'
        'Example: the 26.5 Ω, 2 kW heater wired by mistake across 415 V: P = 415² ÷ 26.5 ≈ 6.5 kW, more than three times its rating. It burns out in seconds.\n'
        'On 200 V instead of 230 V: P = 200² ÷ 26.5 ≈ 1.5 kW, about 24 % less heat.',
        formulas: ['P = V² ÷ R | P = power (W); V = voltage across the heater (V); R = heater resistance (Ω)']),
  ],
  // =========================================================================================== eb-03
  "eb-03|Kirchhoff's two rules": [
    LessonSection('Using the rules to find a fault',
        'The current rule tells you where to clamp. If the 24 V supply gives 3.0 A and the three branch fuses carry 0.8, 0.7 and 0.5 A, '
        '1.0 A is going somewhere it should not: an earth leak or a fourth branch nobody drew.\n'
        'The voltage rule tells you where the volts are lost. If a contactor coil gets only 18 V from a 24 V supply, '
        'the missing 6 V is dropped across something in the loop: a long thin wire, a dirty contact or a loose terminal. Measure across each part in turn.'),
  ],
  'eb-03|Voltage divider': [
    LessonSection('The potentiometer',
        'A potentiometer is a resistor with a sliding contact: a voltage divider you can turn. Wired across 0–10 V, its slider gives any voltage from 0 to 10 V.\n'
        'That is the simplest way to set a VFD\'s speed from the panel door: 0 V = 0 Hz, 10 V = 50 Hz. Use a 1–10 kΩ pot and screened cable.',
        formulas: ['V(out) = V(in) × R₂ ÷ (R₁ + R₂) | R₂ = part of the pot below the slider (Ω); R₁ = part above it (Ω)']),
  ],
  'eb-03|Worked example: pilot lamps': [
    LessonSection('LED lamps in series by mistake',
        'Modern pilot lamps are LEDs with built-in electronics. Wired in series they do not just glow dimly: often they do not light at all, '
        'because each needs most of the rated voltage before its electronics start. If a whole row of lamps is dark, check how they are wired before replacing them.'),
  ],
  // =========================================================================================== eb-04
  'eb-04|AC and DC side by side in a panel': [
    LessonSection('Keeping them apart',
        'Run 24 V DC and 230/415 V AC wiring in separate ducts or with a barrier, use different wire colours (often dark blue for DC control, red for AC control), '
        'and use different terminal colours or a clear gap on the terminal strip.\n'
        'A 230 V wire touching the 24 V DC circuit can destroy every PLC input on it, and puts mains voltage on buttons people touch.'),
  ],
  // =========================================================================================== eb-05
  'eb-05|Three-phase current': [
    LessonSection('Quick rule of thumb',
        'For 415 V induction motors of a few kW, the current is roughly 2 A per kW (a bit more for small motors, a bit less for big ones). '
        '7.5 kW → about 14–15 A; 15 kW → about 28 A. Always use the plate for settings; the rule is for checking.',
        formulas: ['I ≈ 2 × P | I = motor current at 415 V (A); P = motor power (kW); rough check only']),
  ],
  'eb-05|Star and delta connection': [
    LessonSection('Same motor, two supplies',
        'A motor plate marked 230/400 V has windings made for 230 V. On a 400–415 V supply, connect it in star so each winding gets about 230–240 V. '
        'On a 230 V three-phase supply (found on some ships and abroad), connect it in delta.\n'
        'Connecting a 230/400 V motor in delta on 415 V puts 415 V on each winding: it draws a huge current and burns out quickly.'),
  ],
  'eb-05|Losing a phase': [
    LessonSection('Finding a lost phase',
        'Symptoms: the motor hums and will not start, or runs hot and noisy and the overload trips.\n'
        'Measure the three line voltages at the motor terminals while it is trying to start: one low reading points to the lost phase. '
        'Then work back towards the supply (contactor, MPCB, fuses) until the voltage is normal again: the fault is between the last good and the first bad point.'),
  ],
  // =========================================================================================== eb-06
  'eb-06|Relay output or transistor output?': [
    LessonSection('PNP and NPN outputs',
        'A transistor output either switches the +24 V to the load (PNP, "sourcing") or switches the 0 V side (NPN, "sinking"). '
        'In India and Europe PNP is the usual choice: the load is connected between the output and 0 V.\n'
        'Sensors follow the same rule: a PNP sensor needs a PLC input that sinks current (most European PLC inputs). Mixing them up means the input never sees the signal.'),
  ],
  // =========================================================================================== eb-07
  'eb-07|How current hurts the body': [
    LessonSection('Why the path matters',
        'Current from hand to hand or hand to foot crosses the chest and the heart; that is the most dangerous path. '
        'Wet skin, sweat and a metal floor lower the body resistance, so the same voltage drives more current.\n'
        'That is why 24 V DC is used for anything people touch, and why one hand is kept away from the panel when measuring.'),
  ],
  'eb-07|Fast disconnection: the fault loop': [
    LessonSection('Measuring the loop',
        'A loop tester measures Z(s) between phase and earth at a socket or a motor terminal box. Compare it with the maximum for the breaker:\n'
        '| Breaker | Instant trip at | Max Z(s) at 230 V |\n'
        '| B16 | 5 × In = 80 A | about 2.9 Ω |\n'
        '| C16 | 10 × In = 160 A | about 1.44 Ω |\n'
        '| C32 | 10 × In = 320 A | about 0.72 Ω |\n'
        'If the loop is too high (long cables, poor earth), use a smaller breaker, a bigger cable, or an RCCB.',
        formulas: ['Z(s) ≤ V ÷ I(a) | Z(s) = earth fault loop impedance (Ω); V = 230 V; I(a) = instant-trip current of the breaker (A)']),
  ],
  'eb-07|IP ratings': [
    LessonSection('Choosing the IP for a panel',
        'Higher IP is not always better: a tightly sealed IP65 panel cannot breathe, so it needs an air conditioner or heat exchanger instead of a filter fan.\n'
        '| Place | Panel IP |\n'
        '| Clean electrical room | IP31–IP42 |\n'
        '| Workshop floor | IP54 |\n'
        '| Dusty plant, outdoors under a roof | IP55–IP65 |\n'
        '| Wash-down (food, pharma) | IP65–IP66, stainless |'),
  ],
  // =========================================================================================== eb-08
  'eb-08|Checking motor windings': [
    LessonSection('Reading the results',
        '| Reading | Meaning |\n'
        '| Three equal winding resistances, high insulation | Winding healthy: look elsewhere (supply, mechanics) |\n'
        '| One winding lower than the others | Shorted turns: rewind or replace |\n'
        '| One winding OL | Broken winding or a burnt terminal |\n'
        '| Insulation below 1 MΩ | Damp or damaged: dry it out (heater or low current) and test again; if still low, rewind |\n'
        'Small motors have winding resistances of a few ohms, so use the meter\'s lowest range and subtract the probe resistance.'),
  ],
  'eb-08|Meter safety categories (CAT)': [
    LessonSection('Why the number after CAT matters',
        'A CAT III 600 V meter is built to survive a spike of 6 kV; CAT III 1000 V and CAT IV 600 V survive 8 kV. '
        'On a 415 V system the phase-to-earth voltage is 240 V, so CAT III 600 V is enough inside a machine panel; at the incoming supply use CAT IV.'),
  ],
  // =========================================================================================== el-01
  'el-01|Signals between the layers': [
    LessonSection('Wiring a 4–20 mA transmitter',
        'Most transmitters are "2-wire": the same two wires carry the 24 V supply and the signal. The current set by the transmitter flows from the supply, through it, into the analog input.\n'
        'Use screened twisted-pair cable, earth the screen at one end only (the panel), and keep it away from motor cables. '
        'A 4–20 mA loop can be hundreds of metres long because a current is not changed by the cable resistance.',
        formulas: ['PV = min + (I − 4) × (max − min) ÷ 16 | PV = process value; I = signal current (mA); min, max = range at 4 and 20 mA']),
  ],
  'el-01|Open loop and closed loop': [
    LessonSection('The PID controller',
        'Most closed loops use a PID controller: it compares the set point with the measured value and changes the output in proportion to the error (P), '
        'its build-up over time (I), and how fast it is changing (D).\n'
        'Example: a pump VFD keeps 4 bar. The pressure drops to 3.6 bar as taps open; the controller speeds the pump up until it is back at 4 bar. PID loops live in PLCs, VFDs and temperature controllers.'),
  ],
  'el-01|Who does what': [
    LessonSection('An I/O list',
        'Before drawing a panel, list every signal. This list sizes the PLC and the terminals:\n'
        '| Tag | Description | Type |\n'
        '| S1 | Start button | DI 24 V |\n'
        '| B1 | Tank low level | DI 24 V |\n'
        '| B2 | Tank pressure 0–10 bar | AI 4–20 mA |\n'
        '| K1 | Pump contactor | DO 24 V |\n'
        '| H1 | Pump running lamp | DO 24 V |\n'
        'DI = digital input, DO = digital output, AI = analog input. Add about 20 % spare I/O.'),
  ],
  // =========================================================================================== el-02
  'el-02|Device letters on drawings': [
    LessonSection('Reading a cross-reference',
        'Big drawings have many pages. Under each coil, a small table lists where its contacts are used, for example "13-14 / 5.3" means the NO contact 13-14 is on page 5, column 3. '
        'Next to each contact, the page and column of its coil are written. Follow these references instead of hunting through the whole drawing.'),
  ],
  'el-02|Heat inside the panel': [
    LessonSection('Sizing a filter fan',
        'If the walls cannot carry the heat away, a filter fan blows room air through. Air flow needed:\n'
        'Example: 400 W to remove, 10 °C allowed rise → V = 3.1 × 400 ÷ 10 = 124 m³/h. Choose a fan of about 150–200 m³/h (filters reduce the flow), blowing in low and out high.',
        formulas: ['V = 3.1 × P ÷ ΔT | V = air flow needed (m³/h); P = heat to remove (W); ΔT = allowed rise above the room (°C); 3.1 is for air at sea level']),
  ],
  // =========================================================================================== el-03
  'el-03|Utilisation categories': [
    LessonSection('Why AC-3 is lower than AC-1',
        'A heater draws its rated current when switched on and off: easy for the contacts. A motor draws 6–8 × at start, and the arc when breaking a running motor is harder too. '
        'The contactor is rated lower in AC-3 so the contacts still last about a million operations. In AC-4 duty (inching, plugging) contact life falls sharply, so size the contactor up or use a drive.'),
  ],
  'el-03|Choosing a contactor': [
    LessonSection('Worked example: a 15 kW pump, DOL',
        'Plate: 15 kW, 415 V, about 28 A.\n'
        '1. AC-3 at 415 V ≥ 28 A → 32 A contactor.\n'
        '2. Coil 24 V DC from the panel supply (check the PLC output can drive it, or use an interface relay).\n'
        '3. Auxiliary contacts: 1 NO (self-holding), 1 NO (run signal to the PLC), 1 NC (spare or interlock).\n'
        '4. Add a clip-on suppressor for the coil.'),
  ],
  'el-03|Coil suppression': [
    LessonSection('What the spike does',
        'A 24 V DC coil switched off without suppression can produce several hundred volts for a moment. '
        'It can break down a PLC transistor output, cause wrong input readings, and spark at the switching contact until it is pitted. '
        'Many PLC transistor outputs have some protection built in, but makers still recommend a diode or varistor at the coil.'),
  ],
  // =========================================================================================== el-04
  'el-04|The setting current': [
    LessonSection('Motors that never run at full load',
        'Some people set the overload to the measured running current, which is often less than the plate current. That gives better protection, '
        'but the motor may trip when the load rises for a moment. The standard practice is the plate current; for a motor with a service factor above 1 follow the maker\'s instruction.'),
  ],
  'el-04|Trip classes': [
    LessonSection('Checking the starting time',
        'Clamp one phase and time the start: the current stays high and then drops to the running value. That time must be well inside the trip class.\n'
        'Example: a fan reaches speed in 12 s. Class 10 allows at most 10 s at 7.2 × the setting, so it may trip. Choose class 20, or start it with a soft starter.'),
  ],
  'el-04|Breaking capacity': [
    LessonSection('Icu and Ics',
        'Icu is the highest fault current a breaker can break once; afterwards it may need replacing. Ics is the current it can break and still work normally, given as a % of Icu.\n'
        'For main and important feeders choose a breaker whose Ics is above the fault level. Small MCBs give one figure in A, for example 6000 A or 10 000 A.'),
  ],
  // =========================================================================================== el-05
  'el-05|Efficiency classes': [
    LessonSection('Where the losses go',
        'A motor loses energy as heat in the stator copper (I² × R), the rotor bars, the iron core and the fan and bearings. '
        'IE3 motors use more copper, better steel and a smaller fan, so they run cooler as well as cheaper.\n'
        'Note: IE3 motors often run a little faster (less slip). On a fan or pump this raises the load slightly, eating part of the saving.'),
  ],
  // =========================================================================================== el-06
  'el-06|Control circuit': [
    LessonSection('Adding lamps and a PLC signal',
        'Green "running" lamp H1: from the supply through a spare K1 NO contact (for example 43-44) to H1. '
        'Red "tripped" lamp H2: through the overload\'s NO contact 97-98 to H2.\n'
        'For a PLC: wire a K1 NO contact to a PLC input as "running feedback" and 97-98 to another input as "tripped". '
        'The PLC can then tell "I asked it to run and it is running" apart from "I asked and it did not start".'),
  ],
  'el-06|Fail-safe wiring': [
    LessonSection('Wire break and earth fault',
        'Two faults to think about: a broken wire, and a control wire touching earth.\n'
        'With an earthed 0 V side (common practice for 24 V DC and 230 V AC control), a wire touching earth on the + side blows the control fuse and the motor stops: safe. '
        'If the coil side were earthed instead, an earth fault could bridge the STOP button and the motor would not stop. That is why the coil is connected directly to the earthed 0 V side.'),
  ],
  'el-06|Electricity board limits': [
    LessonSection('Soft starter or VFD?',
        '| Need | Choose |\n'
        '| Only a gentler start, fixed speed | Soft starter (cheaper, smaller) |\n'
        '| Speed control, or very gentle start of a loaded machine | VFD |\n'
        '| Simple pump or fan, 415 V Δ motor, low cost | Star-delta |\n'
        'A soft starter ramps the voltage up over a few seconds; starting current is typically 2–4 × FLC depending on the setting and the load.'),
  ],
  // =========================================================================================== el-07
  'el-07|How a motor reverses': [
    LessonSection('Which two phases?',
        'Any two will do. Swapping L1 and L3 and leaving L2 on the same terminal is the convention, because it keeps the middle wire in the middle '
        'on both contactors and makes the crossing easy to see on the drawing and in the panel.'),
  ],
  'el-07|Power circuit': [
    LessonSection('Wiring the crossover',
        'Ready-made reversing kits include the two links between the contactors with the L1/L3 crossover already formed. '
        'If you wire it yourself, use the same wire size as the motor feed, and check with a continuity tester that K2 really swaps the outer phases before the first power-on.'),
  ],
  'el-07|Electrical interlock': [
    LessonSection('Why the NC contact, not the coil',
        'The interlock uses a contact of the other contactor, so it reflects the contactor\'s real position. If K1 is welded closed even with its coil off, '
        'its NC contact (mechanically linked to the main contacts) stays open and K2 still cannot close. '
        'Auxiliary contacts that are "mirror contacts" (IEC 60947-4-1 annex F) guarantee this link.'),
  ],
  'el-07|Push-button interlock': [
    LessonSection('Reading a double push button',
        'A double button has an NO and an NC contact moved by the same push. On drawings the two are joined by a dashed line. '
        'Typical numbering: 13-14 (NO) and 21-22 (NC). When pressed, the NC opens a moment before the NO closes, so the other contactor drops out before this one is told to start.'),
  ],
  'el-07|Mechanical interlock': [
    LessonSection('Spacing and mounting',
        'The mechanical interlock clips between two contactors of the same size and family mounted side by side. '
        'Mixing makes or sizes, or leaving a gap, means the interlock does not fit or does not work. Buy the reversing kit, or the interlock made for that contactor.'),
  ],
  'el-07|End limit switches': [
    LessonSection('Positive opening',
        'Limit switches used for safety should have positively driven (forced) NC contacts, marked with an arrow in a circle. '
        'The actuator mechanically forces the contact open even if it is welded. Add an overtravel switch beyond each end limit, wired to stop everything, in case the first one fails.'),
  ],
  'el-07|Reversing a running motor': [
    LessonSection('Adding a reversal delay',
        'Add an off-delay timer (or a timer contact) so a new direction can only start some seconds after the motor has been switched off. '
        'Set it to the coasting time of the machine, often 2–5 s for small conveyors. A VFD does the same thing with a controlled ramp down and up.'),
  ],
  // =========================================================================================== el-08
  'el-08|On-delay': [
    LessonSection('Building a start warning',
        'START energises an auxiliary relay that holds itself (self-holding), a horn and an on-delay timer KT set to 5 s. KT\'s NO contact 15-18 then energises the conveyor contactor, '
        'and an NC contact of the conveyor contactor switches the horn off. STOP drops everything at once.'),
  ],
  'el-08|Off-delay': [
    LessonSection('Off-delay without a supply',
        'Some off-delay timers must keep their supply on A1-A2 and are started by a separate input. Others ("true off-delay") store enough energy to time out after the supply is removed, '
        'usually for up to a few minutes. Read the datasheet: wiring a timer that needs a constant supply as if it did not means it never times out.'),
  ],
  'el-08|Terminal numbers': [
    LessonSection('Instantaneous and delayed contacts',
        'Some timers have one delayed contact and one instantaneous contact that changes as soon as the coil is energised. '
        'On the drawing, delayed contacts carry a small arc (like a parachute) on the moving part: the direction of the arc shows whether the delay is on closing or opening.'),
  ],
  'el-08|Reading a timing diagram': [
    LessonSection('Drawing your own',
        'Before wiring a sequence, draw a timing diagram: one line for each button, timer and contactor, with time running to the right. '
        'Mark every moment something changes and check that no two things that must never be on together overlap. It is quicker to find a mistake on paper than in the panel.'),
  ],
  'el-08|Other timer functions': [
    LessonSection('Flasher example',
        'A warning lamp must flash 1 s on, 1 s off while a fault is active. Set a cyclic timer to t1 = 1 s, t2 = 1 s, start it with the fault contact, and switch the lamp with its 15-18 contact. '
        'Many PLCs and lamps now have built-in flashing, but the timer relay is still common in relay panels.'),
  ],
  'el-08|How an electronic timer counts': [
    LessonSection('Accuracy and repeatability',
        'A datasheet gives two numbers: setting accuracy (how close the dial mark is to the real time, often ±5 % of full scale) and repeatability (how much it varies run to run, often ±0.5 %). '
        'For a precise time, set it with a stopwatch rather than by the dial mark.'),
  ],
  // =========================================================================================== el-09
  'el-09|Why reduce the starting current': [
    LessonSection('How much the voltage dips',
        'The dip depends on the starting current and the supply impedance. Rough guide: a DOL start of a motor around 10 % of the transformer rating can dip the voltage by several percent, '
        'enough to make lights flicker and weak contactor coils drop out. On a generator the dip is bigger still.'),
  ],
  'el-09|Which motors can be started star-delta': [
    LessonSection('Reading the terminal box',
        'Six terminals, U1 V1 W1 on one row and W2 U2 V2 on the other, with links that can be removed. For star-delta all links are removed and six cables run to the starter. '
        'Some small motors have only three terminals (star point made inside): they cannot be started star-delta.'),
  ],
  'el-09|Current and torque at one third': [
    LessonSection('Will it start?',
        'Check that one third of the DOL starting torque is above the load torque at every speed during the start. '
        'Example: motor rated 100 N·m, DOL starting torque 2.2 × = 220 N·m, so about 73 N·m in star. A centrifugal pump needs little torque at low speed: fine. '
        'A conveyor needing 90 N·m to break away will not start in star.',
        formulas: ['T(star) = T(delta) ÷ 3 | T(star) = starting torque in star (N·m); T(delta) = DOL starting torque from the catalogue (N·m)']),
  ],
  'el-09|Power circuit': [
    LessonSection('Getting the delta right',
        'The delta must give the same direction of rotation as the star, or the motor tries to reverse at the change-over with a huge current. '
        'With K1 feeding L1-L2-L3 to U1-V1-W1, K3 must feed L1-L2-L3 to W2-U2-V2. Check it against the maker\'s drawing; any other order is wrong.'),
  ],
  'el-09|Control circuit': [
    LessonSection('Order of switching',
        'Good designs switch K2 (star) on first and K1 (main) just after, so K1 makes the motor current and K2 closes with no load. '
        'At the change-over K2 opens, the dead time passes, then K3 closes. With a standard on-delay timer, the K3 coil line also has a K2 NC contact so delta cannot close while star is still on.'),
  ],
  'el-09|Overload setting': [
    LessonSection('Overload in the supply line instead',
        'Some designs put the overload in the supply line before K1, where it carries the full line current. Then set it to the full FLC, not FLC ÷ √3. '
        'Always check where F2 is on the drawing before setting it.'),
  ],
  'el-09|Contactor sizes': [
    LessonSection('Why 0.58',
        '0.58 is 1 ÷ √3. In delta the current in each winding, and in K1 and K3 which feed the windings, is the line current ÷ √3. '
        'The star contactor only carries one third for a few seconds, so it can be smaller still; makers\' tables often give a star contactor one size below the others.'),
  ],
  'el-09|Timer setting and change-over': [
    LessonSection('Setting the time by measuring',
        'Clamp one phase and press START. The current is high at first, then falls as the motor speeds up. When it has settled (the motor is at star speed), note the time. '
        'Set the timer about 1 s longer. A change-over before the motor has settled gives a peak almost as big as DOL.'),
  ],
  'el-09|When not to use star-delta': [
    LessonSection('Open and closed transition',
        'Normal star-delta is "open transition": the motor is disconnected for a moment at the change-over, and the current peak when delta closes can be large. '
        '"Closed transition" starters add a fourth contactor and resistors to keep the motor connected through the change-over. Today a soft starter is usually the simpler answer.'),
  ],
  // =========================================================================================== el-10
  'el-10|Project 1: ventilation fan with run-on': [
    LessonSection('Parts list',
        '| Tag | Part | Rating |\n'
        '| Q1 | MPCB with auxiliary contact | 4.5–6.3 A |\n'
        '| K1 | Contactor | 9 A AC-3, 24 V DC coil |\n'
        '| K2 | Auxiliary relay (run command) | 24 V DC |\n'
        '| KT | Off-delay timer | 24 V, 0.1–10 min |\n'
        '| S0, S1 | STOP (red, NC), START (green, NO) | 22 mm |\n'
        '| H1, H2 | Lamps green (running), red (tripped) | 24 V LED |\n'
        '| T1 | 24 V DC power supply | 2.5 A |'),
  ],
  'el-10|Project 2: freight lift': [
    LessonSection('Safety chain',
        'Put everything that must allow movement in one series chain feeding both direction lines: E-stop, door switch, overload contact, slack-rope switch if fitted. '
        'Then each direction has only its own limit switch and its interlock. When the chain opens, everything stops, and nothing can restart until the chain is closed and a button is pressed again.'),
  ],
  'el-10|Project 3: pump with level control': [
    LessonSection('Level control with two floats',
        'Low float (B1) and high float (B2) in the tank. The pump starts when the level falls below B1 and runs until it reaches B2, then waits until it falls below B1 again. '
        'In relay logic: B1 (closed when low) starts a self-holding relay; B2 (opens when full) is in series and drops it. The gap between the floats stops the pump starting too often.'),
  ],
  'el-10|Testing before power-on': [
    LessonSection('A simple test record',
        '| Test | Expected | Result |\n'
        '| Insulation, power circuit to PE, 500 V DC | ≥ 1 MΩ | … MΩ |\n'
        '| START with motor supply off | K1 (+ K2) pull in | OK / not OK |\n'
        '| STOP, E-stop, overload trip | All drop out | |\n'
        '| Interlocks (reversing, star-delta) | Never both on | |\n'
        '| Direction of rotation | As marked | |\n'
        '| Running current, each phase | ≤ plate current, balanced | … A |'),
  ],
  'el-10|What to hand in for review': [
    LessonSection('Common review comments',
        'The same mistakes appear again and again: overload set to the wrong current (line vs winding), STOP wired NO, no interlock between two contactors, '
        'device tags on the drawing that do not match the panel, and no test record. Check your work against this list before handing it in.'),
  ],
};
