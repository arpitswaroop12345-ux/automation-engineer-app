import 'modules.dart';

/// Automation electrical lessons (el-01 … el-10). The module list is in seed_content.dart.
/// Section headings are keys for the "Study more" pages: rename one only together with its key.

const autoLessons = <Lesson>[
  // ---------------------------------------------------------------- el-01
  Lesson(
    moduleId: 'el-01',
    title: 'What is industrial automation?',
    intro: 'Automation means a machine or process runs by itself: it measures what is happening, '
        'decides what to do, and acts, with people supervising instead of doing every step by hand.',
    sections: [
      LessonSection('Why automate',
          'Higher and steadier output, consistent quality, lower running cost, and fewer people exposed to heavy, '
          'repetitive or dangerous work.\n'
          'Example: a manual filling station fills 6 bottles a minute with ±10 g error. An automatic filler with a load cell fills 30 a minute with ±2 g.'),
      LessonSection('The three layers',
          'Sensing: limit switches, proximity sensors, pressure and temperature transmitters tell the system what is happening.\n'
          'Control: relay-contactor circuits or a PLC decide what to do.\n'
          'Actuation: motors, valves, cylinders and heaters do the work, switched by contactors or drives.', diagram: 'plc', caption: 'Hold START: the PLC reads inputs, runs the program and switches the motor.'),
      LessonSection('Signals between the layers',
          'Digital (on/off) signals: 24 V DC means ON, 0 V means OFF. Used for buttons, limit switches, proximity sensors, valves and contactor coils.\n'
          'Analog signals carry a value. The most common is 4–20 mA: 4 mA at the bottom of the range, 20 mA at the top. '
          '0 mA then means a broken wire, not a zero reading.\n'
          'Example: a 0–10 bar pressure transmitter at 6 bar sends I = 4 + 16 × 6 ÷ 10 = 13.6 mA.',
          formulas: ['I = 4 + 16 × (PV − min) ÷ (max − min) | I = signal current (mA); PV = process value, the measured value; min = value at 4 mA; max = value at 20 mA'],
          diagram: 'formula:I = 4 + 16 × (PV − min) ÷ (max − min)', caption: 'Move the pressure: the signal moves between 4 and 20 mA.'),
      LessonSection('Open loop and closed loop',
          'Open loop: the controller switches something on for a set time and does not check the result, like a washing machine timer.\n'
          'Closed loop: a sensor measures the result and the controller corrects it, like a tank filled until the level sensor says full, '
          'or a VFD speeding a pump up until the pressure is right. Closed loop copes with changes, open loop does not.'),
      LessonSection('Who does what',
          '| Layer | Device | Signal |\n'
          '| Sensing | Proximity sensor, limit switch | 24 V DC on/off |\n'
          '| Sensing | Pressure or temperature transmitter | 4–20 mA |\n'
          '| Control | PLC, relays, timers | 24 V DC inside the panel |\n'
          '| Actuation | Contactor + motor | Coil 24 V DC or 230 V AC; motor 415 V |\n'
          '| Actuation | Solenoid valve + cylinder | 24 V DC coil |\n'
          '| Actuation | VFD + motor | Start/stop 24 V; speed 0–10 V or 4–20 mA, or a fieldbus |'),
      LessonSection('Where we start',
          'Before PLCs, every engineer should understand classic relay-contactor control: push buttons, contactor coils, '
          'auxiliary contacts and protection. PLC programs copy exactly this logic.'),
    ],
    stepsTitle: 'A simple automatic loop',
    steps: [
      'A level sensor reports that a tank is low.',
      'The controller compares the level with the set point and decides to fill.',
      'It energises a contactor, the pump motor starts, and the sensor tells it when to stop.',
    ],
    quiz: [
      QuizQuestion('Which device decides what the machine should do?', ['Proximity sensor', 'PLC or relay control circuit', 'Motor'], 1,
          'Sensors measure and motors act; the controller (PLC or relay logic) makes the decision.'),
      QuizQuestion('A contactor in an automated system is mainly used to…', ['Measure motor speed', 'Switch power to a load such as a motor', 'Protect against short circuits'], 1,
          'A contactor is a remotely operated switch for power circuits.'),
      QuizQuestion('A 0–10 bar transmitter sends 12 mA. The pressure is…', ['4 bar', '5 bar', '6 bar'], 1, 'PV = (12 − 4) ÷ 16 × 10 = 5 bar.'),
      QuizQuestion('A 4–20 mA signal reads 0 mA. Most likely…', ['The pressure is zero', 'The wire is broken or the sensor has no supply', 'The pressure is at maximum'], 1,
          'A real zero is 4 mA. 0 mA means no signal at all.'),
    ],
  ),
  // ---------------------------------------------------------------- el-02
  Lesson(
    moduleId: 'el-02',
    title: 'The control cabinet and its devices',
    intro: 'A control cabinet holds the switchgear that powers, controls and protects the machine. Knowing every device by sight is the first practical skill.',
    diagram: 'breaker-motor',
    diagramCaption: 'An MPCB: slow thermal trip for overload, instant magnetic trip for short circuit.',
    sections: [
      LessonSection('Power and protection',
          'Main isolator (switch-disconnector), circuit breakers (MCB) for control circuits, motor protection circuit breakers (MPCB), '
          'overload relays and fuses.', diagram: 'breaker-motor', caption: 'An MPCB trips on overload (slowly) and on short circuit (instantly).'),
      LessonSection('Control devices',
          'Contactors and auxiliary relays switch loads and logic. Timer relays add delays. Push buttons, selector switches '
          'and pilot lamps on the door form the operator panel.', diagram: 'coil-contactor', caption: 'Energise the coil and the contacts close.'),
      LessonSection('Device letters on drawings',
          'Every device on a drawing has a letter and a number, and the same tag is stuck on the device in the panel. The letters most Indian drawings use:\n'
          '| Letter | Device |\n'
          '| Q | Isolator, MPCB, circuit breaker (switches power) |\n'
          '| F | Fuse, overload relay, MCB for control circuits (protects) |\n'
          '| K | Contactor, relay, timer |\n'
          '| S | Push button, selector switch, limit switch |\n'
          '| H | Pilot lamp, buzzer |\n'
          '| M | Motor |\n'
          '| T | Transformer, power supply |\n'
          '| A | PLC, module, drive |\n'
          '| X | Terminal strip |\n'
          'So "K1 13-14" means contact 13-14 on contactor K1. Newer drawings to IEC 81346-2 add a second letter (QA, KF, SF…), but the first letter means the same.'),
      LessonSection('Wiring and layout',
          'Devices sit on 35 mm DIN rail, wires run in ducts, and every field cable lands on numbered terminal blocks. '
          'Keep the power section and the control section apart, and label every wire to match the drawing.'),
      LessonSection('Control voltage',
          'Control circuits commonly use 24 V DC or 230 V AC from a control transformer or power supply, so the operator '
          'panel stays at a safer voltage than the motor circuit.\n'
          'Size the 24 V supply from all its loads plus a margin. Example: total 3.2 A × 1.3 = 4.2 A → choose a 5 A supply.',
          formulas: ['I(PSU) = ΣI(loads) × (1 + margin) | I(PSU) = supply current to choose (A); ΣI(loads) = all 24 V loads added (A); margin = 0.25 to 0.3'],
          diagram: 'smps', caption: 'The 24 V DC supply feeds the PLC, sensors and coils.'),
      LessonSection('Heat inside the panel',
          'Every device loses some power as heat: a contactor coil a few watts, a VFD about 3 % of its power, a 24 V supply about 10 % of its output. '
          'The heat must leave through the panel walls, or through a fan or air conditioner.\n'
          'Example: 150 W of losses in a painted steel panel with 2 m² of free surface: ΔT = 150 ÷ (5.5 × 2) ≈ 14 °C above the room. '
          'In a 40 °C shop that is 54 °C inside: too hot for most electronics (usually rated 40–50 °C), so add a filter fan.',
          formulas: ['ΔT = P ÷ (k × A) | ΔT = rise inside the panel above the room (°C); P = heat lost by all devices (W); k = heat-transfer factor, about 5.5 W/(m²·°C) for painted steel; A = free surface area of the panel (m²)']),
    ],
    stepsTitle: 'Tracing a motor feeder in the cabinet',
    steps: [
      'Power enters through the main isolator.',
      'Each motor gets its own MPCB (or fuses plus an overload relay).',
      'The contactor switches the motor; its coil is driven by the control circuit.',
      'Field cables leave from the terminal blocks to the motor.',
    ],
    safety: 'Lock off and tag the main isolator and prove the cabinet is dead before you work inside it.',
    quiz: [
      QuizQuestion('Field cables to motors and sensors should land on…', ['The contactor directly', 'Numbered terminal blocks', 'The DIN rail'], 1,
          'Terminal blocks give a clear, labelled hand-over point between the cabinet and the field.'),
      QuizQuestion('Why use 24 V DC for the control circuit?', ['It runs motors faster', 'It is safer for push buttons and the operator panel', 'Contactors need DC'], 1,
          'Low control voltage reduces the shock risk at the operator panel.'),
      QuizQuestion('On a drawing, "S3" is most likely…', ['A contactor', 'A push button or switch', 'A motor'], 1, 'S = manual control devices: buttons, selectors, limit switches.'),
      QuizQuestion('Panel losses 220 W, free surface 2 m², k = 5.5. The temperature rise is about…', ['5 °C', '20 °C', '40 °C'], 1, 'ΔT = 220 ÷ (5.5 × 2) = 20 °C.'),
    ],
  ),
  // ---------------------------------------------------------------- el-03
  Lesson(
    moduleId: 'el-03',
    title: 'Contactors: NO, NC and terminal numbers',
    intro: 'A contactor is an electromagnetic switch. When its coil is energised, the armature pulls in and all its contacts change state together.',
    diagram: 'coil-contactor',
    diagramCaption: 'Coil ON → the armature pulls in and all contacts change together.',
    sections: [
      LessonSection('Coil', 'Terminals A1 and A2. The coil voltage (for example 24 V DC or 230 V AC) is printed on the contactor and must match the control circuit.\n'
          'A coil that is too low a voltage will not pull in or will chatter; too high and it burns out.\n'
          'Example: a 24 V DC coil rated 4 W draws I = 4 ÷ 24 ≈ 0.17 A: too much for many PLC transistor outputs (0.5 A is fine, 0.1 A is not).',
          formulas: ['I(coil) = P(coil) ÷ V | I(coil) = coil current (A); P(coil) = coil power from the catalogue (W); V = coil voltage (V)'],
          diagram: 'coil-contactor', caption: 'Coil ON → the armature pulls in and all contacts change together.'),
      LessonSection('Main contacts',
          '1-2, 3-4, 5-6 (L1/T1, L2/T2, L3/T3). Heavy contacts that switch the motor current. Odd numbers are the supply side, even numbers the load side.'),
      LessonSection('Auxiliary contacts',
          'Light contacts for the control circuit. The second digit tells the type: x3-x4 is normally open (NO), x1-x2 is normally closed (NC). '
          'The first digit is the position number, for example 13-14 is the first NO contact and 21-22 the second, an NC.', diagram: 'coil-relay'),
      LessonSection('NO and NC', '"Normally" means with the coil not energised. NO closes when the coil pulls in; NC opens.'),
      LessonSection('Utilisation categories',
          'The current a contactor can switch depends on the load. The category is printed next to the rating:\n'
          '| Category | Load |\n'
          '| AC-1 | Heaters and other non-inductive loads |\n'
          '| AC-3 | Squirrel-cage motors: started, and switched off while running |\n'
          '| AC-4 | Inching, plugging and reversing while running (hardest duty) |\n'
          '| AC-15 / DC-13 | Coils switched by auxiliary contacts |\n'
          'A contactor rated 25 A AC-3 may carry 40 A or more in AC-1. For motors always read the AC-3 value at your voltage.'),
      LessonSection('Choosing a contactor',
          'Pick the AC-3 rating at 400/415 V at least equal to the motor full-load current. Common sizes are 9, 12, 18, 25, 32, 40, 50, 65, 80 and 95 A.\n'
          'Example: a 7.5 kW motor draws about 14 A → an 18 A AC-3 contactor.\n'
          'Then choose the coil voltage, and enough auxiliary contacts: one NO for self-holding, one NC for an interlock, plus any for lamps or PLC feedback.',
          formulas: ['I(AC-3) ≥ I(FL) | I(AC-3) = contactor rating for motor duty (A); I(FL) = motor full-load current from the plate (A)']),
      LessonSection('Coil suppression',
          'When a coil switches off, its magnetic energy makes a voltage spike of hundreds of volts. It wears the contact that switches the coil and disturbs electronics.\n'
          '| Coil | Suppressor | Note |\n'
          '| DC | Freewheel diode | Best spike killing, but the contactor drops out a little slower |\n'
          '| DC or AC | Varistor | Fast release, limits the spike to a safe level |\n'
          '| AC | RC element | Also cuts electrical noise |\n'
          'Most makers sell clip-on suppressors for their coils.'),
    ],
    stepsTitle: 'When the coil is energised',
    steps: [
      'Current flows A1 → A2 and the magnet pulls the armature in.',
      'Main contacts 1-2, 3-4, 5-6 close and the motor gets power.',
      'NO auxiliary contacts (13-14) close and NC contacts (21-22) open at the same moment.',
    ],
    quiz: [
      QuizQuestion('Contact 13-14 on a contactor is…', ['Normally closed auxiliary', 'Normally open auxiliary', 'A main power contact'], 1,
          'Ending in 3-4 means normally open; 13-14 is the first auxiliary position.'),
      QuizQuestion('Where is the coil connected?', ['A1 and A2', '1 and 2', '95 and 96'], 0, 'The coil is always A1-A2. 95-96 belongs to the overload relay.'),
      QuizQuestion('What does contact 21-22 do when the coil is energised?', ['Closes', 'Opens', 'Nothing'], 1, '21-22 is normally closed, so it opens when the contactor pulls in.'),
      QuizQuestion('For a motor, which contactor rating do you read?', ['AC-1', 'AC-3', 'The coil voltage'], 1, 'AC-3 is the duty for squirrel-cage motors.'),
    ],
  ),
  // ---------------------------------------------------------------- el-04
  Lesson(
    moduleId: 'el-04',
    title: 'Motor protection: MPCB and overload relay',
    intro: 'A motor needs protection from two different faults: a short circuit (huge current, instantly) and an overload (a bit too much current, for too long).',
    diagram: 'overload',
    diagramCaption: 'Raise the load above 100 %: the bimetal strips bend and open 95-96 after a delay.',
    sections: [
      LessonSection('Short circuit', 'Thousands of amps in milliseconds. A magnetic trip (in an MPCB or circuit breaker) or fuses must open the circuit instantly.', diagram: 'breaker-motor', caption: 'Press Short circuit: the magnetic trip opens instantly.'),
      LessonSection('Overload',
          'A jammed conveyor or a lost phase makes the motor draw, say, 120–150 % of rated current. Windings overheat slowly. '
          'A thermal trip, with a delay, disconnects it before the insulation is damaged.', diagram: 'overload', caption: 'Raise the load above 100 %: the bimetal strips bend and open 95-96 after a delay.'),
      LessonSection('MPCB',
          'A motor protection circuit breaker combines both: a magnetic short-circuit trip and an adjustable thermal overload trip, plus a manual isolating switch. '
          'With an MPCB you do not need a separate overload relay. Fit its auxiliary contact (for example 13-14 NO, or a trip-signal contact) so the control circuit knows when it has tripped.', diagram: 'breaker-motor'),
      LessonSection('Overload relay',
          'Mounted under the contactor. It measures the motor current; on overload its NC contact 95-96 opens the contactor coil circuit, '
          'and NO 97-98 can switch a fault lamp. It does not break the power itself, so it is always used with fuses or a short-circuit breaker in front.'),
      LessonSection('The setting current',
          'Set the dial to the full-load current (FLC) on the motor plate for your voltage and connection. If you only know the kW, work it out:\n'
          'Example: 5.5 kW, 415 V, PF 0.84, efficiency 0.88: I = 5500 ÷ (1.732 × 415 × 0.84 × 0.88) ≈ 10.4 A. Choose an MPCB with a 9–12.5 A range and set 10.4 A.',
          formulas: ['I = P ÷ (√3 × V × PF × η) | I = full-load current (A); P = rated shaft power (W); V = line voltage (V); PF = power factor; η (eta) = efficiency'],
          diagram: 'formula:I = P ÷ (√3 × V × PF × η)', caption: 'Change the motor: this is the current to set on the dial.'),
      LessonSection('Trip classes',
          'The trip class says how long the overload waits at 7.2 × the setting (a stalled motor) before it trips:\n'
          '| Class | Trips within | For |\n'
          '| 10A / 10 | 10 s | Normal starts: pumps, fans, conveyors |\n'
          '| 20 | 20 s | Heavy starts: big fans, mills |\n'
          '| 30 | 30 s | Very long starts |\n'
          'A motor that takes longer to start than its class allows will trip during every start. Choose the class from the starting time.'),
      LessonSection('Breaking capacity',
          'A breaker must be able to break the biggest short-circuit current possible where it is fitted, or it can explode. That value (Icu or Ics, in kA) is printed on it.\n'
          'Close to a transformer the fault current can be large. Example: 500 kVA, 415 V, 5 % impedance: full-load current = 500 000 ÷ (1.732 × 415) ≈ 696 A; '
          'short-circuit current ≈ 696 × 100 ÷ 5 ≈ 13.9 kA. Breakers in the main panel need at least 15 kA.',
          formulas: ['I(FL) = S ÷ (√3 × V) | I(FL) = transformer full-load current (A); S = transformer rating (VA); V = line voltage (V)', 'I(sc) = I(FL) × 100 ÷ Z% | I(sc) = short-circuit current at the transformer (A); Z% = transformer impedance from its plate (%)']),
    ],
    stepsTitle: 'Setting the protection',
    steps: [
      'Read the rated current (In) from the motor rating plate for your supply voltage.',
      'Set the MPCB or overload relay dial to that current, not higher.',
      'Wire the overload contact 95-96 (or the MPCB auxiliary contact) in series with the contactor coil.',
      'Check the breaking capacity is above the fault level at that panel.',
    ],
    safety: 'Never set the overload above the motor rated current to stop "nuisance trips". Find the cause instead.',
    quiz: [
      QuizQuestion('Which fault does the thermal (overload) trip protect against?', ['Short circuit', 'Too much current for too long', 'Over-voltage'], 1,
          'Thermal trips are slow on purpose; short circuits are handled by the magnetic trip.'),
      QuizQuestion('An overload relay stops the motor by…', ['Opening its own power contacts', 'Opening 95-96 in the coil circuit', 'Blowing a fuse'], 1,
          'The relay opens 95-96, the coil drops out, and the contactor disconnects the motor.'),
      QuizQuestion('The overload setting should be…', ['The motor rated current', 'Twice the rated current', 'The starting current'], 0, 'Set it to the rated current on the rating plate.'),
      QuizQuestion('A big fan takes 15 s to start. Which overload class?', ['Class 10', 'Class 20', 'Any class'], 1, 'Class 10 would trip within 10 s at starting current; class 20 allows up to 20 s.'),
    ],
  ),
  // ---------------------------------------------------------------- el-05
  Lesson(
    moduleId: 'el-05',
    title: 'Induction motor and the rating plate',
    intro: 'The three-phase asynchronous (induction) motor drives most of industry: pumps, fans, conveyors and compressors.',
    diagram: 'three-phase',
    diagramCaption: 'The three phases, 120° apart, make a field that rotates on its own.',
    sections: [
      LessonSection('How it turns',
          'Three-phase current in the stator makes a rotating magnetic field. It induces current in the rotor bars, and the rotor follows the field, '
          'slightly slower: the slip. A 4-pole motor on 50 Hz has a synchronous speed of 1500 rpm and runs at about 1440 rpm, a slip of 4 %.',
          formulas: ['n(s) = 120 × f ÷ p | n(s) = synchronous speed of the field (rpm); f = supply frequency (Hz); p = number of poles (2, 4, 6, 8)', 's = (n(s) − n) ÷ n(s) | s = slip (× 100 for %); n(s) = synchronous speed (rpm); n = actual rotor speed (rpm)'],
          diagram: 'formula:n(s) = 120 × f ÷ p', caption: 'Change the poles and the frequency: the field speed changes.'),
      LessonSection('Reading the rating plate',
          'Rated power (kW, shaft output), voltage for star and delta, rated current for each, speed (rpm), power factor (cos φ), '
          'efficiency class (IE2, IE3), frequency, duty (S1 = continuous), insulation class (F) and protection (IP55).\n'
          'Example plate: 2.2 kW, 415 V Δ, 4.7 A, 1440 rpm, cos φ 0.80, efficiency 84 % (IE2). Check: 2200 ÷ (1.732 × 415 × 0.80 × 0.84) ≈ 4.6 A, close to the plate.',
          formulas: ['I = P ÷ (√3 × V × PF × η) | I = rated current (A); P = rated power (W); V = line voltage (V); PF = power factor cos φ; η = efficiency']),
      LessonSection('Star or delta?',
          'A plate marked 230/400 V means: delta for a 230 V supply, star for 400 V. Each winding is designed for 230 V. '
          'A plate marked 400/690 V runs in delta on 400 V: the motors that can be started star-delta.\n'
          'Most Indian motors (IS 12615) show one voltage and one symbol, for example "415 V Δ" (or "415 V Y" on small sizes). Connect exactly as shown.'),
      LessonSection('Terminal box', 'U1-V1-W1 and W2-U2-V2. Star: link W2, U2, V2 together. Delta: three links, U1-W2, V1-U2, W1-V2.'),
      LessonSection('Speed and torque with a VFD', 'A VFD changes the frequency, and so the speed: n ≈ 1440 × f ÷ 50 for a 4-pole motor. Up to 50 Hz it keeps V ÷ f constant and the motor can give its full rated torque. '
          'Above 50 Hz the voltage is at its limit and torque falls about as 50 ÷ f. For heavy starts use sensorless vector mode (150–200 % starting torque).\n'
          'Cooling: a self-cooled motor\'s fan slows with the shaft, so for long running below about 25 Hz at full torque, derate the motor or fit a separate fan.',
          formulas: ['n ≈ n(rated) × f ÷ 50 | n = motor speed (rpm); n(rated) = plate speed at 50 Hz (rpm); f = output frequency of the drive (Hz)'],
          diagram: 'vfd:torque', caption: 'Slide the frequency and watch torque and power.'),
      LessonSection('Motor torque from the rating plate', 'A 2.2 kW motor at 1440 rpm: T = 9550 × 2.2 ÷ 1440 ≈ 14.6 N·m rated torque. Starting torque on DOL is about 2–3 × this.',
          formulas: ['T = 9550 × P ÷ n | T = rated torque (N·m); P = rated power (kW); n = rated speed (rpm)'],
          diagram: 'formula:T = 9550 × P ÷ n', caption: 'Same power at lower speed means more torque.'),
      LessonSection('Efficiency classes',
          'IE classes (IEC 60034-30-1) compare motor efficiency: IE1 standard, IE2 high, IE3 premium, IE4 super premium. '
          'A 4-pole 7.5 kW motor must be at least 88.7 % efficient for IE2 and 90.4 % for IE3.\n'
          'Example: running 16 h a day, 300 days a year (4800 h), the IE3 motor saves about 7.5 × (1 ÷ 0.887 − 1 ÷ 0.904) × 4800 ≈ 760 kWh a year, about ₹6 900 at ₹9 a unit.',
          formulas: ['P(in) = P(out) ÷ η | P(in) = electrical power drawn (kW); P(out) = shaft power (kW); η = efficiency']),
    ],
    stepsTitle: 'Choosing the connection',
    steps: [
      'Find your supply voltage between phases (in India, 415 V).',
      'If the plate shows one voltage and one symbol (for example 415 V Δ), connect exactly as shown.',
      'If it shows two: 230/400 V → star; 400/690 V → delta.',
      'Fit the links in the terminal box and set the overload to the current for that connection.',
    ],
    safety: 'Check the direction of rotation briefly before coupling the load. Swap any two phases to reverse it.',
    quiz: [
      QuizQuestion('A motor plate says 230/400 V. Your supply is 400 V. Connect it in…', ['Star', 'Delta'], 0, 'The higher voltage on the plate is the star connection.'),
      QuizQuestion('A 4-pole motor on 50 Hz runs at about…', ['3000 rpm', '1440 rpm', '960 rpm'], 1, 'Synchronous speed is 1500 rpm; slip brings it to about 1440 rpm.'),
      QuizQuestion('The kW on the rating plate is…', ['Electrical input power', 'Mechanical power at the shaft', 'Apparent power'], 1, 'Rated power is the shaft output.'),
      QuizQuestion('Synchronous speed of a 6-pole motor on 50 Hz?', ['750 rpm', '1000 rpm', '1500 rpm'], 1, 'n(s) = 120 × 50 ÷ 6 = 1000 rpm.'),
      QuizQuestion('The plate says only "415 V Δ". On a 415 V supply you connect…', ['Star', 'Delta', 'Either'], 1, 'Connect exactly as the plate shows.'),
    ],
  ),
  // ---------------------------------------------------------------- el-06
  Lesson(
    moduleId: 'el-06',
    title: 'Direct-on-Line starting',
    intro: 'The simplest starter: the contactor connects the motor straight to full supply voltage. Used for small motors, typically up to about 7.5 kW. '
        'Check your electricity board\'s rule: many allow DOL on a supply connection only up to about 5 HP (3.7 kW).',
    diagram: 'dol',
    diagramCaption: 'Control circuit. The self-holding branch is shown in amber.',
    sections: [
      LessonSection('Power circuit', 'L1-L2-L3 → short-circuit protection Q1 (fuses or a breaker) → contactor K1 main contacts → overload relay F2 → motor M.\n'
          'If Q1 is a full MPCB with its own thermal trip, leave out F2 and wire the MPCB\'s auxiliary contact into the coil circuit instead. Use one or the other, not both.'),
      LessonSection('Control circuit',
          'From the control supply: control fuse F1 → overload contact F2 95-96 → STOP S0 (NC) → START S1 (NO), with K1 13-14 in parallel → coil K1 A1-A2.\n'
          'Everything that must allow the motor to run is in series. The ways to start it (S1, or the hold contact) are in parallel.',
          diagram: 'starter:dol', caption: 'Press START, let go, then STOP. Try tripping the overload while it runs.'),
      LessonSection('Starting current', 'At start the motor draws 6–8 × its rated current for a few seconds, and gives full starting torque. '
          'Large motors need a softer start (star-delta, soft starter or VFD) so the supply voltage does not dip.\n'
          'Example: a 7.5 kW motor with FLC 13.8 A and a plate ratio IA/IN = 7 draws about 97 A while starting.',
          formulas: ['I(start) = k × I(n) | I(start) = starting current (A); k = IA/IN ratio from the plate, 6–8; I(n) = rated current (A)']),
      LessonSection('Fail-safe wiring',
          'STOP buttons are NC and START buttons are NO. If a STOP wire breaks, the circuit opens and the motor stops: the fault is safe. '
          'If STOP were NO, a broken wire would make it impossible to stop the machine.\n'
          'For the same reason the self-holding circuit drops out when the supply fails, and the motor does not restart by itself when power returns.'),
      LessonSection('Electricity board limits',
          'A big motor started DOL pulls the supply voltage down for a moment, which disturbs other consumers. '
          'Indian electricity boards therefore limit DOL starting on a supply connection, often to about 5 HP (3.7 kW); above that they ask for star-delta, a soft starter or a VFD. '
          'Inside a factory with its own transformer, much bigger motors are often started DOL. Check the rule that applies to your site.'),
    ],
    stepsTitle: 'How the circuit works',
    steps: [
      'Press S1 ON. Current flows to coil K1, and the main contacts start the motor.',
      'Auxiliary contact K1 13-14 closes in parallel with S1, so the coil stays on after you release the button.',
      'Pressing S0 OFF, or an overload trip opening F2 95-96, breaks the circuit and the motor stops.',
      'After a power cut the coil has dropped out, so the motor stays off until someone presses S1.',
    ],
    safety: 'Wire only with the power off. Use blue for N and green-yellow for PE.',
    quiz: [
      QuizQuestion('Why does the motor keep running after you release S1?', [
        'S1 latches mechanically in the pressed position',
        'The K1 13-14 contact bypasses S1 and holds the coil',
        'The overload relay keeps the coil energized',
      ], 1, 'That auxiliary contact is the self-holding (latching) contact.'),
      QuizQuestion('Which push button is wired normally closed?', ['S1 ON', 'S0 OFF'], 1, 'Stop buttons are NC, so a broken wire also stops the machine (fail-safe).'),
      QuizQuestion('A DOL start draws about…', ['The rated current', '6–8 × rated current', '1/3 of rated current'], 1, 'That high inrush is why big motors use reduced-voltage starting.'),
      QuizQuestion('Q1 is an MPCB with a thermal trip. Do you also need overload relay F2?', ['Yes, always', 'No, the MPCB already protects against overload', 'Only on 230 V'], 1,
          'Use the MPCB or fuses + overload relay. Put the MPCB auxiliary contact in the coil circuit.'),
    ],
  ),
  // ---------------------------------------------------------------- el-07
  Lesson(
    moduleId: 'el-07',
    title: 'Reversing starter with interlocks',
    intro: 'Conveyors, gates, hoists and mixers must run both ways. A reversing starter uses two contactors: one for forward, one for reverse. '
        'The hard part is making sure the two can never close together.',
    diagram: 'starter:reversing',
    diagramCaption: 'Press FORWARD, then try REVERSE without STOP: the interlock blocks it.',
    sections: [
      LessonSection('How a motor reverses',
          'Swap any two of the three phases and the rotating field turns the other way. A reversing starter swaps L1 and L3 and leaves L2 alone.\n'
          'K1 (forward): L1 → U, L2 → V, L3 → W. K2 (reverse): L1 → W, L2 → V, L3 → U.'),
      LessonSection('Power circuit',
          'Q1 → K1 and K2 side by side, with L1 and L3 crossed on K2 → overload F2 → motor. One set of short-circuit and overload protection serves both directions.\n'
          'If K1 and K2 closed together, L1 and L3 would be shorted through them: a big flash and welded contacts. Everything else in this lesson exists to stop that.'),
      LessonSection('Electrical interlock',
          'Put an NC auxiliary contact of each contactor in the coil line of the other: K2 21-22 in series with coil K1, and K1 21-22 in series with coil K2. '
          'While K1 is on, its NC contact is open and K2 cannot get current, whatever button is pressed.',
          diagram: 'starter:reversing', caption: 'Watch the NC contacts: the running contactor always opens the other one\'s line.'),
      LessonSection('Push-button interlock',
          'Use double push buttons: the NO part of FORWARD starts K1 and its NC part is in the K2 line (and the same for REVERSE). '
          'Pressing REVERSE then first drops K1 and then starts K2, without pressing STOP.\n'
          'Only use this if the machine can take a direct reversal; otherwise wire it so STOP must be pressed first.'),
      LessonSection('Mechanical interlock',
          'A lever or block clipped between two side-by-side contactors physically stops both armatures from closing at the same time, even if a contact welds or a coil is wrongly wired. '
          'Use the mechanical and the electrical interlock together: makers sell reversing contactor kits with both.'),
      LessonSection('End limit switches',
          'For gates, slides and hoists, an NC limit switch at each end is wired in series with the coil of the contactor that drives towards it. '
          'When the gate reaches the end, the switch opens and that direction stops, while the other direction still works so the gate can move back.'),
      LessonSection('Reversing a running motor',
          'Switching straight from forward to reverse (plugging) gives an even higher current than a normal start and a hard shock to the gearbox and coupling. '
          'Unless the machine is built for it, wait until the motor has stopped. A timer of a few seconds in each start line enforces this. '
          'For frequent reversing, contactors must be rated for AC-4 duty, or use a VFD.'),
    ],
    stepsTitle: 'Testing a reversing starter',
    steps: [
      'With the motor supply off and only the control supply on, press FORWARD: K1 pulls in.',
      'Press REVERSE: K2 must stay out. Press STOP, then REVERSE: K2 pulls in.',
      'Push each contactor in by hand with a tool (power off): the mechanical interlock must block the other.',
      'Switch on the motor supply and check that FORWARD really turns the machine forward. If not, swap two phases at the motor, not on the contactors.',
    ],
    safety: 'Never remove an interlock to "make it work". Two contactors closing together short-circuit two phases.',
    quiz: [
      QuizQuestion('Which phases does a reversing contactor usually swap?', ['L1 and L2 and L3 all', 'L1 and L3', 'N and PE'], 1, 'Swapping any two reverses the field; L1 and L3 is the usual choice.'),
      QuizQuestion('The electrical interlock uses…', ['An NO contact of each contactor in its own line', 'An NC contact of each contactor in the other\'s coil line', 'The overload contact'], 1,
          'K1 21-22 in the K2 line and K2 21-22 in the K1 line.'),
      QuizQuestion('Why add a mechanical interlock too?', ['It is cheaper', 'It still works if a contact welds or the wiring is wrong', 'To make the motor reverse faster'], 1,
          'It physically stops both contactors closing, whatever happens in the wiring.'),
      QuizQuestion('A gate reaches its OPEN limit switch. What happens?', ['Both directions stop', 'Opening stops; closing still works', 'The motor reverses by itself'], 1,
          'The limit switch is only in the coil line of the direction that drives towards it.'),
    ],
  ),
  // ---------------------------------------------------------------- el-08
  Lesson(
    moduleId: 'el-08',
    title: 'Timer relays: on-delay and off-delay',
    intro: 'A timer relay is a relay whose contacts change a set time after its input changes. With two kinds, on-delay and off-delay, '
        'you can build warnings, run-on, sequences and star-delta change-over.',
    diagram: 'timer',
    diagramCaption: 'Switch S1 on: the contact closes only after the set time.',
    sections: [
      LessonSection('On-delay',
          'The timer is switched on. It waits the set time t, then its contact changes. When it is switched off, the contact goes back at once and the time resets.\n'
          'Example: a conveyor horn. START energises the horn and an on-delay timer set to 5 s. After 5 s the timer starts the conveyor, so people have 5 s of warning.',
          diagram: 'timer', caption: 'On-delay: the lamp waits the set time, and resets at once when S1 opens.'),
      LessonSection('Off-delay',
          'The contact changes at once when the timer is started. When the start signal goes away, the contact holds for the set time t and then goes back.\n'
          'Example: a heater fan must run on for 2 minutes after the heater switches off, to carry the heat away. An off-delay timer set to 120 s keeps the fan contactor on.\n'
          'Most electronic off-delay timers stay powered on A1-A2 and are started by a separate control input (often marked B1 or Y1-Y2). Read the wiring diagram on the side of the timer.'),
      LessonSection('Terminal numbers',
          'A1-A2 is the supply. On most modular timer relays the delayed changeover contact is 15 (common), 16 (NC) and 18 (NO); a second one is 25-26-28.\n'
          'On timer blocks that clip onto a contactor, the function digits 5-6 (NC) and 7-8 (NO) mark delayed contacts, for example 55-56 and 67-68.'),
      LessonSection('Reading a timing diagram',
          'A timing diagram has one line per signal, with time running left to right: high = on, low = off. Read it from top to bottom at each moment.\n'
          'On-delay: input goes high → after t the output goes high → input goes low → output goes low at once.\n'
          'Off-delay: input goes high → output goes high at once → input goes low → after t the output goes low.'),
      LessonSection('Other timer functions',
          '| Function | What it does | Use |\n'
          '| Interval (pulse) | Contact on for time t, then off | Lubrication pulse, horn burst |\n'
          '| Flasher (cyclic) | On t1, off t2, repeating | Warning lamp, intermittent wiper |\n'
          '| Star-delta | Star contact for t, a 30–50 ms gap, then delta contact | Star-delta starters |\n'
          'Multi-function timers have a selector for all of these. Set the function and the time range before power-on.'),
      LessonSection('How an electronic timer counts',
          'Old analog timers charged a capacitor through a resistor and switched when the voltage reached a level, so the time was set by R × C. '
          'Modern timers count pulses from a crystal clock and are accurate to well under 1 %.',
          formulas: ['τ = R × C | τ (tau) = time constant (s); R = resistance (Ω); C = capacitance (F)'],
          diagram: 'formula:τ = R × C', caption: 'A bigger R or C charges more slowly: a longer time.'),
    ],
    stepsTitle: 'Setting up a timer relay',
    steps: [
      'Check the supply voltage on the label matches A1-A2 (many are 24–240 V AC/DC).',
      'Choose the function (on-delay, off-delay…) with the selector.',
      'Choose the time range (for example 1–10 s), then set the time with the fine dial.',
      'Test with the motor supply off: watch the timer LED and the contactor.',
    ],
    quiz: [
      QuizQuestion('An on-delay timer is switched off before the time is up. What happens?', ['The contact changes anyway', 'Nothing changes; the time resets', 'It pauses and continues next time'], 1,
          'On-delay timers reset at once when switched off.'),
      QuizQuestion('A fan must keep running 2 minutes after the heater stops. Use…', ['An on-delay timer', 'An off-delay timer', 'A flasher'], 1, 'Off-delay: the contact holds for the set time after the signal goes.'),
      QuizQuestion('On a modular timer relay, contact 15-18 is…', ['The delayed NO', 'The delayed NC', 'The supply'], 0, '15 common, 16 NC, 18 NO.'),
      QuizQuestion('Why does a star-delta timer leave a short gap between star and delta?', ['To save energy', 'So star and delta contactors never close together', 'To cool the motor'], 1,
          'Overlap would short-circuit the supply through the star point.'),
    ],
  ),
  // ---------------------------------------------------------------- el-09
  Lesson(
    moduleId: 'el-09',
    title: 'Star-delta starting',
    intro: 'A star-delta starter starts the motor in star, at reduced voltage, then switches to delta for normal running. '
        'Starting current and starting torque both drop to one third.',
    diagram: 'starter:star-delta',
    diagramCaption: 'Press START and watch star, the change-over and delta. Change the star time.',
    sections: [
      LessonSection('Why reduce the starting current',
          'A DOL start draws 6–8 × rated current. On a weak supply this makes the voltage dip, lights flicker and other contactors drop out, and the board may not allow it. '
          'Star-delta is the simplest and cheapest way to cut the starting current.'),
      LessonSection('Which motors can be started star-delta',
          'The motor must run in DELTA on your supply, and have all six winding ends (U1 V1 W1, U2 V2 W2) brought to the terminal box.\n'
          'On a 415 V supply that means a plate marked 415 V Δ, or 400/690 V. A 230/400 V motor runs in star on 415 V and cannot be started star-delta.'),
      LessonSection('Current and torque at one third',
          'In star each winding gets 415 ÷ 1.732 ≈ 240 V instead of 415 V. The winding current falls by √3, and the line current falls by another √3 because star has no delta multiplication: one third in total. '
          'Torque goes with the square of the voltage, so it is also one third.\n'
          'Example: a motor that would draw 300 A DOL draws about 100 A in star, and gives one third of its DOL starting torque.',
          formulas: ['I(star) = I(delta) ÷ 3 | I(star) = line current when starting in star (A); I(delta) = line current a DOL (delta) start would draw (A)', 'T(star) = T(delta) ÷ 3 | T(star) = starting torque in star (N·m); T(delta) = DOL starting torque (N·m)', 'V(winding) = V(line) ÷ √3 | Voltage on each winding in star (V)'],
          diagram: 'formula:I(star) = I(delta) ÷ 3', caption: 'Change the DOL current: star always takes one third.'),
      LessonSection('Power circuit',
          'Three contactors:\n'
          'K1 (main): L1, L2, L3 → overload F2 → U1, V1, W1.\n'
          'K3 (delta): L1 → W2, L2 → U2, L3 → V2, which completes the delta (U1-W2, V1-U2, W1-V2).\n'
          'K2 (star): joins U2, V2 and W2 together to make the star point.\n'
          'Starting: K1 + K2. Running: K1 + K3. K2 and K3 must never be on together.'),
      LessonSection('Control circuit',
          'START energises K1 (with its self-holding contact) and the timer KT. KT\'s delayed NC contact (15-16) feeds K2: star. '
          'When the time is up, 15-16 opens (K2 drops out) and 15-18 closes, feeding K3: delta.\n'
          'K2 and K3 each have the other\'s NC contact in their coil line (electrical interlock), and usually a mechanical interlock too. '
          'Dedicated star-delta timers have separate star and delta contacts (often 17-18 and 17-28) with a fixed 30–50 ms gap between them.',
          diagram: 'starter:star-delta', caption: 'Follow the three rungs: K1 main, K2 star through KT 15-16, K3 delta through KT 15-18.'),
      LessonSection('Overload setting',
          'F2 sits in the line to U1, V1, W1, so it carries the winding current, not the line current. Set it to the full-load current ÷ √3.\n'
          'Example: motor FLC 42 A → set F2 to 42 ÷ 1.732 ≈ 24.2 A.',
          formulas: ['I(OLR) = I(FL) ÷ √3 | I(OLR) = overload setting (A); I(FL) = motor full-load line current from the plate (A); √3 = 1.732']),
      LessonSection('Contactor sizes',
          'K1 and K3 carry the winding current while running: 0.58 × FLC. K2 only carries the star current for a few seconds: 0.33 × FLC.\n'
          'Example: FLC 42 A → K1 and K3 at least 24.4 A AC-3 (choose 25 A), K2 at least 14 A (choose 18 A).',
          formulas: ['I(K1) = I(K3) = 0.58 × I(FL) | I(K1), I(K3) = main and delta contactor AC-3 rating (A)', 'I(K2) = 0.33 × I(FL) | I(K2) = star contactor AC-3 rating (A)']),
      LessonSection('Timer setting and change-over',
          'Set the star time so the motor reaches about 90 % of its speed before delta: usually 5–10 s for pumps and fans. '
          'Too short and the change-over current is nearly a DOL start; too long and the motor labours in star.\n'
          'At the change-over the motor is briefly without supply, then gets full voltage: a current peak is normal. The 30–50 ms gap is what stops star and delta overlapping.'),
      LessonSection('When not to use star-delta',
          'With only one third of the torque, the motor may not even start a loaded conveyor, a crusher or a compressor without unloading. '
          'Star-delta suits pumps, fans and machines started empty. For loaded or high-inertia starts use a soft starter or a VFD.'),
    ],
    stepsTitle: 'Commissioning a star-delta starter',
    steps: [
      'Check the plate: delta on your supply, six terminals, no links in the terminal box.',
      'Set F2 to FLC ÷ √3 and the timer to about 6 s.',
      'With the motor supply off, press START: K1 + K2 pull in, after the time K2 drops and K3 pulls in.',
      'Run the motor and clamp the current: it should fall to near FLC in delta. If the motor turns the other way after the change-over, the delta wiring is wrong.',
    ],
    safety: 'Six cables run to the motor. Before touching the motor terminals, switch off and lock the isolator: pressing STOP is not isolation.',
    quiz: [
      QuizQuestion('Starting current in star compared with DOL is…', ['The same', 'One half', 'One third'], 2, 'Both the winding voltage and the delta multiplication are lost: 1/√3 × 1/√3 = 1/3.'),
      QuizQuestion('Motor FLC is 42 A. The overload in the winding line is set to…', ['42 A', '24.2 A', '14 A'], 1, '42 ÷ 1.732 ≈ 24.2 A.'),
      QuizQuestion('A 230/400 V motor on a 415 V supply…', ['Can be started star-delta', 'Runs in star, so it cannot be started star-delta', 'Must run in delta'], 1, 'Star-delta needs a motor that runs in delta on your supply.'),
      QuizQuestion('Which contactors are on while the motor runs?', ['K1 and K2', 'K1 and K3', 'K2 and K3'], 1, 'Main K1 plus delta K3. Star K2 is only on while starting.'),
    ],
  ),
  // ---------------------------------------------------------------- el-10
  Lesson(
    moduleId: 'el-10',
    title: 'Projects: ventilation, freight lift, pump',
    intro: 'Three small projects that combine everything in this course. For each: understand the task, draw the power and control circuits, '
        'list the parts, wire, test without the motor supply, then commission. Ask the AI tutor to review your drawings.',
    sections: [
      LessonSection('Project 1: ventilation fan with run-on',
          'Task: a 2.2 kW exhaust fan starts with a START button and stops with STOP. After STOP it must keep running for 3 minutes to clear fumes. A green lamp shows "running", a red lamp "overload".\n'
          'Solution: DOL starter (MPCB Q1, contactor K1) plus an off-delay timer KT. STOP drops the self-holding relay; KT keeps K1 on for 180 s. The MPCB auxiliary contact drops K1 and lights the red lamp.\n'
          'Numbers: FLC from the plate about 4.7 A → MPCB range 4.5–6.3 A set to 4.7 A; contactor 9 A AC-3.',
          formulas: ['I = P ÷ (√3 × V × PF × η) | I = fan motor current (A); P = 2200 W; V = 415 V; PF ≈ 0.80; η ≈ 0.84; Use the plate current when you have it']),
      LessonSection('Project 2: freight lift',
          'Task: a goods lift between two floors. UP and DOWN buttons, a STOP button, end limit switches at the top and the bottom, and a door switch: the lift may only move with the door closed.\n'
          'Solution: reversing starter (K1 up, K2 down) with electrical and mechanical interlocks. The top limit (NC) is in series with K1 only, the bottom limit with K2 only. '
          'The door switch (NC when closed, positively opened) and an E-stop are in series with both. Hold-to-run buttons (no self-holding) are the simplest safe choice for a beginner\'s lift.\n'
          'A real passenger or goods lift must follow the lift rules and be inspected: treat this as a training exercise.'),
      LessonSection('Project 3: pump with level control',
          'Task: a 15 kW borewell pump fills an overhead tank. It starts when the tank is low and stops when it is full, with a HAND-OFF-AUTO selector, '
          'dry-run protection, and star-delta starting because the board does not allow DOL at this size.\n'
          'Solution: star-delta starter. In AUTO a level relay (or two float switches) starts and stops it; in HAND the START button does. A dry-run relay (low current or a sump level probe) stops it if the well runs dry.\n'
          'Numbers: FLC from the plate about 28 A → overload set to 28 ÷ 1.732 ≈ 16.2 A; K1 and K3 at least 16.2 A (choose 18 A), K2 at least 9.2 A.',
          formulas: ['I(OLR) = I(FL) ÷ √3 | I(OLR) = overload setting (A); I(FL) = motor full-load current (A)', 'I(K2) = 0.33 × I(FL) | I(K2) = star contactor rating (A)']),
      LessonSection('Testing before power-on',
          '1. Check every wire against the drawing, and tighten every terminal.\n'
          '2. Isolation test: power circuit to earth with a megger at 500 V DC, at least 1 MΩ (electronics disconnected).\n'
          '3. Control only: switch on the control supply with the motor supply off. Press every button, trip every protection, open every limit switch and watch the contactors.\n'
          '4. Then the motor supply: a short run to check the direction, then measure the current with a clamp meter and compare it with the plate.'),
      LessonSection('What to hand in for review',
          'A power drawing, a control drawing, a parts list with makes and ratings, the overload and timer settings, and your test record (what you tested, what you saw). '
          'This is the same set of documents an employer or customer expects when you hand over a real panel.'),
    ],
    stepsTitle: 'Working through a project',
    steps: [
      'Write the task in your own words: what starts it, what stops it, what must never happen.',
      'Draw the power circuit, then the control circuit, using the device letters (Q, K, F, S, H, M).',
      'Work out the currents and settings with the calculators.',
      'Wire, test without the motor supply, then commission and record the results.',
    ],
    safety: 'Build and test training panels only with an experienced person present, on a supply protected by a 30 mA RCCB.',
    quiz: [
      QuizQuestion('In project 1, which timer keeps the fan running after STOP?', ['On-delay', 'Off-delay', 'Flasher'], 1, 'Off-delay holds its contact for the set time after the signal goes.'),
      QuizQuestion('In the lift, the top limit switch is wired…', ['In series with both coils', 'In series with the UP contactor coil only', 'In parallel with the UP button'], 1,
          'It stops upward travel only, so the lift can still go down.'),
      QuizQuestion('A 15 kW pump with FLC 28 A is started star-delta. The overload is set to about…', ['28 A', '16.2 A', '9.3 A'], 1, '28 ÷ 1.732 ≈ 16.2 A.'),
      QuizQuestion('What do you test first on a new panel?', ['Run the motor at full load', 'The control circuit with the motor supply off', 'The motor direction'], 1,
          'Prove the logic and protections safely before the motor can move.'),
    ],
  ),
];
