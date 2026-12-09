/// Short forms used on part pages, spelled out, so every page can be read on its own.
const abbreviations = <String, String>{
  'AC-1': 'contactor rating for heaters and other non-inductive loads',
  'AC-3': 'contactor rating for starting and stopping squirrel-cage motors',
  'AC-15': 'contact rating for switching AC coils',
  'DC-13': 'contact rating for switching DC coils',
  'DIN': 'the standard 35 mm mounting rail (from the German standards body DIN)',
  'DOL': 'direct-on-line: the motor is switched straight onto full voltage',
  'EMC': 'electromagnetic compatibility: not disturbing, and not being disturbed by, other equipment',
  'FLC': 'full-load current: the motor current at rated load, from the rating plate',
  'HMI': 'human–machine interface: the operator touch screen',
  'HRC': 'high rupturing capacity: a fuse that can safely break very large fault currents',
  'Icu': 'ultimate breaking capacity: the largest fault current a breaker can break',
  'Ics': 'service breaking capacity: the fault current a breaker can break and still be used',
  'IΔn': 'rated residual (leakage) current at which an RCCB must trip, e.g. 30 mA',
  'IP': 'ingress protection: how well a device keeps out dust (first digit) and water (second digit)',
  'MCB': 'miniature circuit breaker',
  'MPCB': 'motor protection circuit breaker',
  'NC': 'normally closed: the contact is closed until operated',
  'NO': 'normally open: the contact is open until operated',
  'NPN': 'a sensor or output that switches the 0 V side (sinking)',
  'PELV': 'protective extra-low voltage: a safe low voltage (such as 24 V DC) with one side earthed',
  'PE': 'protective earth (the green-yellow wire)',
  'PLC': 'programmable logic controller',
  'PNP': 'a sensor or output that switches the +24 V side (sourcing)',
  'PPR': 'pulses per revolution',
  'PT100': 'platinum resistance thermometer of 100 Ω at 0 °C',
  'RCCB': 'residual current circuit breaker: trips on leakage current to earth',
  'RCBO': 'RCCB and MCB in one device',
  'RTD': 'resistance temperature detector',
  'SELV': 'safety extra-low voltage: a safe low voltage with no connection to earth',
  'SMPS': 'switch-mode power supply',
  'VFD': 'variable frequency drive',
  'SF': 'service factor: a safety multiplier on the load',
};

/// The short forms that appear in [text] as whole words, in the order of [abbreviations].
List<MapEntry<String, String>> abbreviationsIn(String text) => [
      for (final e in abbreviations.entries)
        if (RegExp('(?<![A-Za-z0-9])${RegExp.escape(e.key)}(?![A-Za-z${RegExp(r'[0-9]$').hasMatch(e.key) ? '0-9' : ''}])').hasMatch(text)) e,
    ];
