/// The definition shown first on every part page ("What is it?"): what the part is, in one or two
/// plain sentences, before how it works. Keyed by part id. A fresher should be able to answer
/// "What is a …?" in an interview from this alone.
const partDefinitions = <String, String>{
  // Protection
  'mcb': 'An MCB (miniature circuit breaker) is a small automatic switch that turns the power off by itself when too much current flows, because of an overload or a short circuit. Unlike a fuse, it can be switched on again after the fault is cleared.',
  'mpcb': 'An MPCB (motor protection circuit breaker) is a circuit breaker made for one motor. It switches the motor off on a short circuit and on overload, with a dial set to the motor\'s rated current.',
  'overload': 'A thermal overload relay is a protection device fitted under a contactor. It measures the motor current and, if the motor draws too much for too long, it opens a contact that switches the contactor off.',
  'rccb': 'An RCCB (residual current circuit breaker) is a safety switch that compares the current going out and coming back. If some current leaks to earth, for example through a person, it switches off in a fraction of a second.',
  'fuse': 'A fuse is a protective device with a thin metal link inside. When too much current flows, the link melts and breaks the circuit. It must be replaced after it blows.',
  // Switching
  'contactor': 'A contactor is an electrically operated switch for heavy loads such as motors and heaters. A small coil current pulls its main contacts closed, so a low-power control circuit can switch a high-power load.',
  'relay': 'A control relay is a small electrically operated switch. A coil moves its contacts, so one circuit (for example a 24 V PLC output) can switch another, separate circuit.',
  'timer': 'A timer relay is a relay with a built-in time delay. It switches its contacts only after a set time (on-delay or off-delay), or switches them on and off repeatedly (flashing).',
  // Operator devices
  'pushbutton': 'A push button is a switch worked by pressing it with a finger. A normally open (NO) button closes its contact while pressed (START); a normally closed (NC) button opens it (STOP).',
  'estop': 'An emergency stop is a large red mushroom-head push button on a yellow background. When pressed it latches and stops the machine safely; it must be turned or pulled to release.',
  'pilotlamp': 'A pilot lamp (indicator light) is a small light on the panel door that shows the operator the state of the machine, such as power on, running or fault.',
  'selector': 'A selector switch is a rotary switch with fixed positions. Turning it chooses one mode, for example Hand, Off or Auto.',
  // Sensors
  'inductive': 'An inductive proximity sensor is a sensor that detects metal objects without touching them, using a magnetic field at its face. Its output switches when metal comes within a few millimetres.',
  'capacitive': 'A capacitive proximity sensor is a sensor that detects almost any material (metal, plastic, liquid, grain, paper) without touching it, by sensing a change in capacitance at its face.',
  'photoelectric': 'A photoelectric sensor is a sensor that detects objects with a beam of light. The output switches when an object blocks the beam or reflects it back.',
  'limitswitch': 'A limit switch is a mechanical switch with a lever or plunger. A moving part of the machine presses it, and its contacts switch, to show that a position has been reached.',
  'ultrasonic': 'An ultrasonic sensor is a sensor that measures distance with sound. It sends out a high-frequency sound pulse and times the echo coming back from the object.',
  'pt100': 'A PT100 is a temperature sensor made of platinum whose resistance rises with temperature: 100 Ω at 0 °C. It is a type of RTD (resistance temperature detector).',
  'pressure': 'A pressure transmitter is a device that measures the pressure of a gas or liquid and sends it to the PLC as a standard 4–20 mA current signal.',
  'encoder': 'An incremental encoder is a sensor fitted to a shaft that gives out a fixed number of pulses per turn. Counting the pulses tells how far the shaft has turned, and the two channels A and B tell the direction.',
  // Control
  'smps': 'An SMPS (switched-mode power supply) is a power supply that converts mains AC (230 V) into a steady low DC voltage, usually 24 V DC, for PLCs, sensors and relays.',
  'vfd': 'A VFD (variable frequency drive) is an electronic controller that changes the frequency and voltage given to an AC motor, so the motor\'s speed can be set and it can start and stop smoothly.',
  'plc': 'A PLC (programmable logic controller) is an industrial computer that controls a machine. It reads inputs (buttons, sensors), runs a program written by the engineer and switches outputs (contactors, valves, lamps).',
  'terminals': 'Terminal blocks are insulated connectors mounted on a DIN rail in the panel. Field cables and panel wires are clamped into them, so wires can be joined, tested and changed neatly.',
  // Transmission
  'gearbox': 'A gearbox (speed reducer) is a closed housing with a set of gears inside, fitted between a motor and a machine. It reduces the speed of rotation and increases the torque by the same ratio.',
  'spurgear': 'A spur gear is a toothed wheel with straight teeth parallel to its axis. Two spur gears in mesh pass rotation between parallel shafts at an exact speed ratio.',
  'chain': 'A chain drive is a power transmission made of a roller chain running over toothed wheels (sprockets). It passes rotation between shafts that are some distance apart, without slipping.',
  'timingbelt': 'A timing belt is a toothed rubber or polyurethane belt that runs on toothed pulleys. The teeth stop it from slipping, so the driven shaft keeps an exact position relative to the motor.',
  'coupling': 'A shaft coupling is a part that joins the ends of two shafts, for example a motor and a gearbox, so that one drives the other. Flexible couplings also absorb small misalignment and shocks.',
  'bearing': 'A bearing is a machine element that supports a rotating shaft and lets it turn with very little friction. A deep groove ball bearing has balls rolling between an inner ring and an outer ring.',
  'linearguide': 'A linear guide is a precision rail with a carriage (block) that runs along it on recirculating balls. It guides a moving part in a straight line with very little friction and play.',
  'ballscrew': 'A ball screw is a screw and nut with steel balls rolling between them. It turns rotary motion from a motor into precise straight-line motion with very little friction.',
  // Fluid power
  'pneucylinder': 'A pneumatic cylinder is a tube with a piston and rod inside. Compressed air pushed into one end moves the piston, so the rod pushes or pulls in a straight line.',
  'valve52': 'A solenoid valve is a valve worked by electricity. When its coil (solenoid) is energised, it moves a plunger or spool that opens, closes or changes the path of the air or liquid. A 5/2 valve has 5 ports and 2 positions.',
  'frl': 'An FRL unit is a set of three air-preparation devices in one line: a Filter that cleans the compressed air, a Regulator that sets its pressure and a Lubricator that adds a little oil mist if needed.',
  'hydraulic': 'A hydraulic system uses oil under high pressure to make large forces. The power pack (motor, pump, tank and valves) pushes oil into a hydraulic cylinder, whose piston and rod move the load.',
};
