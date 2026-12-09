import 'modules.dart';

/// Mechanical · Production & quality engineer course: how parts are made in volume,
/// measured, kept within tolerance and made cheaper, step by step.

const meProdModules = <LearningModule>[
  LearningModule(id: 'pq-01', number: 1, title: 'Casting, forging and forming', meta: 'Choosing a process, design rules, defects · 11 min', tier: Tier.free, track: 'me-prod'),
  LearningModule(id: 'pq-02', number: 2, title: 'Plastic moulding and 3D printing', meta: 'Injection moulding rules, defects, AM · 10 min', tier: Tier.free, track: 'me-prod'),
  LearningModule(id: 'pq-03', number: 3, title: 'Machining in production', meta: 'Speeds, feeds, tool life, cycle time · 11 min', tier: Tier.free, track: 'me-prod'),
  LearningModule(id: 'pq-04', number: 4, title: 'Welding in production', meta: 'Processes, heat input, preheat, NDT · 11 min', tier: Tier.free, track: 'me-prod'),
  LearningModule(id: 'pq-05', number: 5, title: 'Measuring instruments and calibration', meta: 'Vernier to CMM, 10:1 rule, gauges · 11 min', tier: Tier.free, track: 'me-prod'),
  LearningModule(id: 'pq-06', number: 6, title: 'Can you trust the measurement? (MSA)', meta: 'Repeatability, reproducibility, GR&R · 9 min', tier: Tier.free, track: 'me-prod'),
  LearningModule(id: 'pq-07', number: 7, title: 'SPC and process capability', meta: 'Control charts, Cp, Cpk · 12 min', tier: Tier.free, track: 'me-prod'),
  LearningModule(id: 'pq-08', number: 8, title: 'Launching a new part: APQP and PPAP', meta: 'Process flow, PFMEA, control plan · 11 min', tier: Tier.free, track: 'me-prod'),
  LearningModule(id: 'pq-09', number: 9, title: 'Problem solving: 8D and root cause', meta: '5 Why, fishbone, containment · 10 min', tier: Tier.free, track: 'me-prod'),
  LearningModule(id: 'pq-10', number: 10, title: 'Lean: waste, flow and takt time', meta: '8 wastes, VSM, takt, line balancing · 12 min', tier: Tier.free, track: 'me-prod'),
  LearningModule(id: 'pq-11', number: 11, title: '5S, kaizen, poka-yoke and SMED', meta: 'Standard work, quick changeover · 10 min', tier: Tier.free, track: 'me-prod'),
  LearningModule(id: 'pq-12', number: 12, title: 'Maintenance, TPM and OEE', meta: 'OEE, MTBF, MTTR, predictive · 11 min', tier: Tier.free, track: 'me-prod'),
  LearningModule(id: 'pq-13', number: 13, title: 'What a part costs', meta: 'Cost build-up, batch size, make or buy · 9 min', tier: Tier.free, track: 'me-prod'),
];

const meProdLessons = <Lesson>[
  // ------------------------------------------------------------------ pq-01
  Lesson(
    moduleId: 'pq-01',
    title: 'Casting, forging and forming',
    intro: 'Machining cuts a part out of a solid block. For larger quantities it is often cheaper to give the metal its shape directly: pour it (casting), '
        'hammer or press it hot (forging), or press and bend sheet and bar cold (forming). Then only the important faces are machined.',
    sections: [
      LessonSection('Which process when',
          '| Process | How it works | Good for | Quantity |\n'
          '| Sand casting | Molten metal poured into a sand mould, mould broken after | Big, complex parts: pump bodies, machine bases | 1 to thousands |\n'
          '| Die casting | Molten aluminium or zinc forced into a steel die | Thin-walled, accurate housings | Thousands to millions |\n'
          '| Investment casting | Wax copy coated in ceramic, wax melted out, metal poured in | Small complex parts with fine detail, stainless | Hundreds to tens of thousands |\n'
          '| Forging | Hot metal pressed or hammered between dies | Strong parts under shock: crankshafts, hooks, flanges | Hundreds to millions |\n'
          '| Sheet pressing | Punching, bending, deep drawing in a press tool | Brackets, covers, cups | Thousands up |\n'
          '| Extrusion | Metal pushed through a shaped die | Long constant profiles: aluminium frame sections | Metres to tonnes |\n'
          'Rule of thumb: the higher the quantity, the more you can spend on tooling to save cost per part.'),
      LessonSection('Why forgings are stronger',
          'Rolled bar and forged parts have a "grain flow": the metal fibres follow the shape like the grain in wood. '
          'A forged hook has fibres running around the curve; a hook machined from a plate has fibres cut through at the curve, where cracks start easily.\n'
          'Casting has no grain flow and can hide small gas holes, so for shock and fatigue loads a forging is usually chosen, and a casting for complex shapes with steady loads.'),
      LessonSection('Designing a casting or forging',
          '- Draft: walls that the mould or die pulls away from need a small taper, about 1–3° for sand castings and forgings, 0.5–2° for die castings.\n'
          '- Uniform walls: thick spots cool last and shrink, leaving holes (shrinkage). Keep wall thickness as even as possible and core out heavy sections.\n'
          '- Generous radii: sharp inside corners crack and stop the metal flowing. Use fillets of at least the wall thickness.\n'
          '- Machining allowance: add about 2–3 mm on faces that will be machined in a sand casting, less on die castings.\n'
          '- Parting line: decide early where the two mould halves meet; it leaves a line of flash and affects draft and datums.\n'
          'Tip: pick datums for the first machining operation on cast faces that are big, flat and away from the parting line.'),
      LessonSection('Typical defects',
          '| Defect | What it looks like | Usual cause |\n'
          '| Gas porosity | Round smooth holes | Gas in metal or damp mould |\n'
          '| Shrinkage | Rough, jagged holes in thick spots | Thick section cooling last |\n'
          '| Cold shut | A line where two streams of metal did not fuse | Metal too cold, thin long walls |\n'
          '| Misrun | Part not filled | Metal too cold or thin section too long |\n'
          '| Forging lap | A fold pressed into the surface | Wrong die shape or too much metal |\n'
          '| Sheet cracking or wrinkling | Splits at bends or waves in drawn cups | Bend radius too small, wrong blank holding |'),
    ],
    stepsTitle: 'Choosing a forming process',
    steps: [
      'How many parts per year? Tooling only pays at volume.',
      'What material? Die casting is mainly aluminium and zinc.',
      'Shock or fatigue load? Prefer forging.',
      'Complex inside shape? Prefer casting.',
      'Add draft, radii and machining allowance before asking for a quote.',
    ],
    quiz: [
      QuizQuestion('A crane hook under shock load is best made by…', ['Sand casting', 'Forging', 'Laser cutting'], 1, 'Forging gives grain flow along the curve and no hidden gas holes.'),
      QuizQuestion('Why should walls of a casting be uniform?', ['For looks', 'Thick spots cool last and leave shrinkage holes', 'Moulds need it for draft'], 1, 'Uneven cooling causes shrinkage defects.'),
      QuizQuestion('500,000 thin aluminium housings a year:', ['Die casting', 'Sand casting', 'Machining from solid'], 0, 'Die casting is fast and accurate at high volume.'),
    ],
  ),

  // ------------------------------------------------------------------ pq-02
  Lesson(
    moduleId: 'pq-02',
    title: 'Plastic moulding and 3D printing',
    intro: 'Most plastic parts are made by injection moulding: molten plastic is forced into a steel mould, cooled and pushed out, every few seconds. '
        'The mould is expensive, so the part must be designed for it from the start. 3D printing needs no mould and suits prototypes and small batches.',
    sections: [
      LessonSection('The moulding cycle',
          '1. Mould closes.\n'
          '2. Screw injects molten plastic until the cavity is full.\n'
          '3. Hold pressure packs in more plastic as it shrinks.\n'
          '4. Part cools (the longest step; it grows with the square of wall thickness).\n'
          '5. Mould opens and ejector pins push the part out.\n'
          'Tip: halving a wall from 4 mm to 2 mm cuts cooling time to about a quarter. Thin, even walls mean a fast, cheap cycle.'),
      LessonSection('Design rules for moulded parts',
          '- Wall thickness: keep it even, usually 1.5–3 mm. Change thickness gradually, never in steps.\n'
          '- Ribs: about 50–60% of the wall they sit on, or the opposite face shows a dent (sink mark).\n'
          '- Draft: at least 0.5–1° on walls in the direction the mould opens, more on textured faces.\n'
          '- Radii: inside radius at least half the wall; outside radius = inside radius + wall.\n'
          '- Bosses for screws: core them out and tie them to walls with ribs; do not make solid lumps.\n'
          '- Undercuts (hooks, side holes) need moving parts in the mould: avoid them or turn them into snap fits that pop off.'),
      LessonSection('Moulding defects',
          '| Defect | Looks like | Usual cause |\n'
          '| Sink mark | Shallow dent over a rib or boss | Thick section shrinking |\n'
          '| Warpage | Part bends or twists after moulding | Uneven walls or cooling |\n'
          '| Short shot | Part not full | Too little pressure, thin far corners |\n'
          '| Flash | Thin fin of plastic at the parting line | Worn mould or too much pressure |\n'
          '| Weld line | A visible line where two flow fronts met, weaker | Flow around holes; move the gate |'),
      LessonSection('3D printing (additive manufacturing)',
          '| Method | How | Use |\n'
          '| FDM | Plastic filament melted and laid line by line | Cheap prototypes, jigs and fixtures |\n'
          '| SLA | Liquid resin cured by light | Fine detail, smooth surface, show models |\n'
          '| SLS | Nylon powder fused by laser | Strong functional plastic parts, no supports |\n'
          '| Metal powder bed | Metal powder melted by laser | Complex metal parts, internal channels, low volume |\n'
          'Note: printed parts are often weaker across the layers than along them. Orient the part so the main load runs along the layers.'),
    ],
    stepsTitle: 'Moulded part review',
    steps: ['Walls even and thin enough?', 'Ribs 50–60% of wall?', 'Draft on every wall?', 'Undercuts removed?', 'Gate and weld lines away from loaded areas?'],
    quiz: [
      QuizQuestion('A sink mark over a rib means the rib is…', ['Too thin', 'Too thick', 'Too long'], 1, 'Thick ribs shrink more and pull the opposite face in.'),
      QuizQuestion('The longest step in an injection moulding cycle is usually…', ['Injection', 'Cooling', 'Ejection'], 1, 'Cooling time grows with the square of wall thickness.'),
      QuizQuestion('20 custom fixture parts needed next week:', ['Injection moulding', 'FDM 3D printing', 'Die casting'], 1, 'No tooling needed, fast for small numbers.'),
    ],
  ),

  // ------------------------------------------------------------------ pq-03
  Lesson(
    moduleId: 'pq-03',
    title: 'Machining in production',
    intro: 'In production, machining is about time and tools: the right cutting speed, a feed that removes metal fast without ruining the finish, and a tool life you can plan for.',
    sections: [
      LessonSection('Cutting speed and spindle speed',
          'Cutting speed (Vc) is how fast the edge of the tool moves through the metal, in metres per minute. Tool makers give Vc for each material; you turn it into spindle rpm.\n'
          '| Material (carbide tool) | Vc about (m/min) |\n'
          '| Aluminium | 300 – 1,000 |\n'
          '| Mild steel | 180 – 300 |\n'
          '| Stainless steel | 100 – 180 |\n'
          '| Cast iron | 150 – 250 |\n'
          'Worked example: turning a Ø50 mm mild steel bar at Vc = 200 m/min. n = 1,000 × 200 / (π × 50) = 1,273 rpm.',
          diagram: 'machining',
          formulas: [
            'n = 1000 × Vc / (π × D) | n = spindle speed (rpm); Vc = cutting speed (m/min); D = diameter of the work (turning) or the cutter (milling) (mm)',
          ]),
      LessonSection('Metal removal rate and cycle time',
          'Metal removal rate (MRR) tells you how quickly material is turned into chips. Roughing aims for a high MRR; finishing aims for size and surface.\n'
          'Worked example: turning with Vc = 200 m/min, feed f = 0.25 mm/rev, depth ap = 2 mm. MRR = 200 × 0.25 × 2 = 100 cm³/min.\n'
          'Cycle time = cutting time + tool changes + loading and unloading + measuring. In many jobs the non-cutting time is bigger than the cutting time, so look there first.',
          formulas: [
            'MRR = Vc × f × ap | MRR = removal rate in turning (cm³/min); Vc = cutting speed (m/min); f = feed (mm/rev); ap = depth of cut (mm)',
            't = L / (f × n) | t = cutting time of one pass (min); L = length of cut (mm); f = feed (mm/rev); n = spindle speed (rpm)',
          ]),
      LessonSection('Tool life',
          'A tool wears faster when you run it faster. The relationship is steep: for carbide, 20% more speed roughly halves tool life.\n'
          'Worked example: with n = 0.25, raising speed from 200 to 240 m/min gives T₂ / T₁ = (200 / 240)^(1 / 0.25) = 0.48. Tool life falls to about half.\n'
          'So the cheapest speed is a balance: faster cutting saves machine time, but costs tools and tool-change time.',
          formulas: ['Vc × T^n = C | Vc = cutting speed (m/min); T = tool life (min); n = exponent, about 0.1–0.15 for HSS, 0.2–0.3 for carbide; C = constant for the tool and material']),
      LessonSection('How tools wear and what it tells you',
          '| Wear | Looks like | Means |\n'
          '| Flank wear | Even worn band below the edge | Normal; change at the planned limit |\n'
          '| Crater wear | Dish on the top face | Too hot: lower speed or use a coated grade |\n'
          '| Built-up edge | Metal welded on the edge, poor finish | Speed too low, sticky material: raise speed, use coolant |\n'
          '| Chipping | Small pieces broken off the edge | Vibration, interrupted cuts: tougher grade, stiffer set-up |\n'
          '| Notch wear | Groove at the depth-of-cut line | Hard skin or work-hardening: vary the depth |'),
      LessonSection('Coolant and chips',
          'Coolant cools the tool, lubricates the cut and washes chips away. In deep holes and pockets, chips that stay in the cut break tools.\n'
          '- Good chips are short "6" or "9" shapes; long ribbons wrap around the part: change feed or the chip-breaker of the insert.\n'
          '- Cast iron and many aluminium jobs can be cut dry or with a mist; stainless and titanium need plenty of coolant.\n'
          '- Keep coolant concentration right (a refractometer check each shift): too weak causes rust, too strong causes skin trouble and foam.'),
    ],
    stepsTitle: 'Cutting a cycle time',
    steps: ['Time every element: cut, rapid, tool change, load, measure.', 'Attack the biggest non-cutting time first.', 'Check speeds and feeds against the tool maker data.', 'Combine operations into fewer set-ups.', 'Plan tool changes by count, not by breakage.'],
    quiz: [
      QuizQuestion('Ø100 mm cutter, Vc = 157 m/min. Spindle speed?', ['50 rpm', '500 rpm', '5,000 rpm'], 1, '1,000 × 157 / (π × 100) = 500 rpm.'),
      QuizQuestion('Metal welded onto the cutting edge (built-up edge) is cured by…', ['Lower speed', 'Higher speed and coolant', 'More depth'], 1, 'BUE forms at low cutting speed in sticky materials.'),
      QuizQuestion('Vc = 150 m/min, f = 0.2 mm/rev, ap = 3 mm. MRR?', ['90 cm³/min', '9 cm³/min', '900 cm³/min'], 0, '150 × 0.2 × 3 = 90 cm³/min.'),
    ],
  ),

  // ------------------------------------------------------------------ pq-04
  Lesson(
    moduleId: 'pq-04',
    title: 'Welding in production',
    intro: 'A good production weld is repeatable: the same process, settings, filler and sequence every time, written down and proved by test. '
        'The production engineer controls heat, distortion and inspection.',
    sections: [
      LessonSection('Common welding processes',
          '| Process | How | Used for |\n'
          '| MIG/MAG (GMAW) | Wire fed through a gun, shielding gas | Most steel fabrication, fast, easy to automate |\n'
          '| TIG (GTAW) | Tungsten electrode, filler added by hand | Thin sheet, stainless, aluminium, neat welds |\n'
          '| Stick (MMA) | Coated electrode | Site work, outdoors, repairs |\n'
          '| Resistance spot | Two copper tips squeeze and pass current | Sheet metal bodies, very fast |\n'
          '| Laser | Focused laser beam | Thin precise parts, low distortion |',
          diagram: 'weld-joints'),
      LessonSection('Heat input',
          'Heat input is how much energy goes into each millimetre of weld. Too little gives lack of fusion; too much gives distortion, a wide soft zone and loss of toughness.\n'
          'Worked example: MAG welding at 24 V, 220 A, travel 300 mm/min, efficiency 0.8.\n'
          'Q = 0.8 × 24 × 220 × 60 / (1,000 × 300) = 0.84 kJ/mm.\n'
          'Write the allowed range (for example 0.6–1.2 kJ/mm) in the procedure and check it with the real settings.',
          formulas: ['Q = k × U × I × 60 / (1000 × v) | Q = heat input (kJ/mm); k = process efficiency, about 0.8 for MIG/MAG and stick, 0.6 for TIG; U = voltage (V); I = current (A); v = travel speed (mm/min)']),
      LessonSection('Preheat and cracking',
          'Steels with more carbon and alloy get hard and brittle next to the weld if they cool fast, and can crack hours later (hydrogen cracking).\n'
          'A quick check is the carbon equivalent (CE). Example: C 0.20, Mn 1.40, others small: CE = 0.20 + 1.40/6 = 0.43.\n'
          '- CE below about 0.40: usually no preheat for normal thickness.\n'
          '- CE about 0.40–0.50: preheat (often 100–150 °C) for thicker sections.\n'
          '- CE above 0.50: preheat and a written procedure always; consider post-heating.\n'
          'Also: use dry, low-hydrogen consumables and keep the joint clean of oil, rust and paint.',
          formulas: ['CE = C + Mn/6 + (Cr + Mo + V)/5 + (Ni + Cu)/15 | CE = carbon equivalent (%); C, Mn, Cr, Mo, V, Ni, Cu = content of each element (%)']),
      LessonSection('Procedures and welder approval',
          'Three documents keep production welding under control:\n'
          '- WPS (welding procedure specification): the recipe: process, joint, filler, gas, current and voltage range, preheat, sequence.\n'
          '- PQR (procedure qualification record): proof that a test weld made to that recipe was cut up and tested and passed.\n'
          '- Welder qualification: proof that this welder can make a sound weld with that process and position.\n'
          'Remember: a WPS without a PQR is only a wish.'),
      LessonSection('Distortion',
          'Weld metal shrinks as it cools and pulls the parts out of shape.\n'
          '- Use the smallest weld that does the job.\n'
          '- Weld in a balanced order: both sides alternately, from the middle outwards, in short steps.\n'
          '- Tack and clamp in fixtures; pre-set parts at a small opposite angle.\n'
          '- Machine critical faces after welding, not before.'),
      LessonSection('Checking welds (NDT)',
          '| Method | Finds | Notes |\n'
          '| Visual (VT) | Surface faults, size, undercut | Always first, cheapest |\n'
          '| Dye penetrant (PT) | Surface cracks | Any non-porous metal |\n'
          '| Magnetic particle (MT) | Surface and near-surface cracks | Magnetic steels only |\n'
          '| Ultrasonic (UT) | Inside faults, lack of fusion | Skilled operator needed |\n'
          '| Radiography (RT) | Inside porosity and slag | Needs radiation safety |\n'
          'Common faults: porosity, undercut, lack of fusion, cracks, spatter, wrong size.'),
    ],
    stepsTitle: 'Production weld control',
    steps: ['Approved WPS at the station.', 'Qualified welder.', 'Material and filler as per WPS; preheat if required.', 'Settings within range; heat input checked.', 'Visual inspection of every weld; NDT as per plan.'],
    quiz: [
      QuizQuestion('25 V, 200 A, 400 mm/min, k = 0.8. Heat input?', ['0.6 kJ/mm', '6 kJ/mm', '0.06 kJ/mm'], 0, '0.8 × 25 × 200 × 60 / 400,000 = 0.6 kJ/mm.'),
      QuizQuestion('Which test finds surface cracks in aluminium?', ['Magnetic particle', 'Dye penetrant', 'None'], 1, 'Aluminium is not magnetic, so MT cannot be used.'),
      QuizQuestion('The document that proves a weld recipe works:', ['WPS', 'PQR', 'BOM'], 1, 'The PQR records the tests on the qualification weld.'),
    ],
  ),

  // ------------------------------------------------------------------ pq-05
  Lesson(
    moduleId: 'pq-05',
    title: 'Measuring instruments and calibration',
    intro: 'A tolerance means nothing if you cannot measure it. Each instrument has a smallest step it can show (resolution) and a range where it is accurate. '
        'Pick one that is much finer than the tolerance and make sure it is calibrated.',
    sections: [
      LessonSection('The common instruments',
          '| Instrument | Resolution | Use |\n'
          '| Steel rule | 0.5 mm | Rough lengths |\n'
          '| Vernier / digital caliper | 0.02 / 0.01 mm | Outside, inside, depth, general work |\n'
          '| Micrometer | 0.01 / 0.001 mm | Accurate outside diameters and thickness |\n'
          '| Bore gauge | 0.001–0.01 mm | Hole diameters and roundness |\n'
          '| Dial / test indicator | 0.01 / 0.002 mm | Runout, flatness, comparing to a master |\n'
          '| Height gauge on surface plate | 0.01 mm | Heights and hole positions |\n'
          '| CMM | 0.001 mm | Complex parts, GD&T, first-article reports |\n'
          '| Surface roughness tester | 0.01 µm | Ra and Rz of surfaces |'),
      LessonSection('The 10:1 rule',
          'The instrument should resolve about one tenth of the tolerance (some companies accept 1/4 to 1/5).\n'
          'Example: a hole of 20 +0.021/0 (H7) has a tolerance of 0.021 mm. One tenth is 0.002 mm, so a caliper (0.01–0.02) is not good enough; use a bore gauge or plug gauges.\n'
          'Memory aid: tolerance in hundredths needs an instrument in thousandths.'),
      LessonSection('GO / NO-GO gauges',
          'For high volume, measuring each size is slow. Fixed gauges answer only "good or bad":\n'
          '- Plug gauge for holes: the GO end (lower limit) must enter, the NO-GO end (upper limit) must not.\n'
          '- Ring or snap gauge for shafts: the GO side (upper limit) must pass, the NO-GO side (lower limit) must not.\n'
          'They are fast and operator-proof, but tell you nothing about how close to the limit the part is, so they cannot be used for SPC.'),
      LessonSection('Temperature and other errors',
          'Parts and gauges are defined at 20 °C. A warm part straight from the machine is bigger.\n'
          'Worked example: a 100 mm steel part at 30 °C: ΔL = 0.0000115 × 100 × 10 = 0.0115 mm, half of an H7 tolerance.\n'
          'Other errors: too much measuring force (micrometer ratchet exists for this), dirt and burrs, measuring at an angle, and parallax when reading a dial from the side.',
          formulas: ['ΔL = α × L × ΔT | ΔL = growth (mm); α = expansion coefficient (1/°C), about 0.0000115 for steel and 0.000023 for aluminium; L = length (mm); ΔT = temperature above 20 °C']),
      LessonSection('Calibration',
          'Calibration compares an instrument against a better reference (gauge blocks, master rings) whose accuracy is traceable through national labs to the definition of the metre.\n'
          '- Every instrument has an ID, a calibration interval (often 6–12 months) and a label with the due date.\n'
          '- An instrument found out of tolerance at calibration triggers a check of every part measured with it since the last good calibration.\n'
          '- Dropped instruments go for calibration before use, whatever the label says.'),
    ],
    stepsTitle: 'Before you measure',
    steps: ['Pick an instrument that resolves 1/10 of the tolerance.', 'Check its calibration label.', 'Clean the part and the instrument; remove burrs.', 'Let hot parts cool to room temperature.', 'Zero the instrument and use the correct force.'],
    quiz: [
      QuizQuestion('Tolerance 0.05 mm. Minimum resolution by the 10:1 rule?', ['0.05 mm', '0.005 mm', '0.5 mm'], 1, 'One tenth of 0.05 is 0.005 mm: a micrometer, not a caliper.'),
      QuizQuestion('An aluminium part 200 mm long measured at 30 °C reads too big by about…', ['0.005 mm', '0.046 mm', '0.46 mm'], 1, '0.000023 × 200 × 10 = 0.046 mm.'),
      QuizQuestion('A plug gauge NO-GO end goes into the hole. The hole is…', ['Too small', 'Too big', 'Good'], 1, 'NO-GO is the upper limit; if it enters, the hole is oversize.'),
    ],
  ),

  // ------------------------------------------------------------------ pq-06
  Lesson(
    moduleId: 'pq-06',
    title: 'Can you trust the measurement? (MSA)',
    intro: 'Measure the same part ten times and you will not get the same number ten times. If the measuring system scatters as much as the parts do, '
        'you cannot tell good parts from bad. Measurement system analysis (MSA) finds out how big that scatter is.',
    sections: [
      LessonSection('Words you need',
          '- Repeatability: the same person measures the same part many times with the same instrument. The spread is the instrument (equipment variation).\n'
          '- Reproducibility: different people measure the same parts. A difference between them comes from method or skill (appraiser variation).\n'
          '- GR&R (gauge repeatability and reproducibility): both together.\n'
          '- Bias: the average reading is off from the true value (needs calibration).\n'
          '- Stability: the same gauge drifts over days or weeks.'),
      LessonSection('A simple GR&R study',
          '1. Take 10 parts that cover the real spread of production.\n'
          '2. Three operators measure each part 2 or 3 times, in random order, without seeing earlier results.\n'
          '3. Calculate the GR&R spread and compare it with the tolerance (software or a standard sheet does the maths).\n'
          '| %GR&R of tolerance | Decision |\n'
          '| Below 10% | Good |\n'
          '| 10% – 30% | May be accepted for less critical features |\n'
          '| Above 30% | Not acceptable: improve the gauge or method |\n'
          'Worked example: the GR&R standard deviation is 0.004 mm, tolerance 0.10 mm. %GR&R = 6 × 0.004 / 0.10 = 24%: borderline.',
          formulas: ['%GRR = 6 × σ(grr) / (USL − LSL) × 100 | %GRR = measurement spread as a share of tolerance (%); σ(grr) = standard deviation of the measurement system (mm); USL, LSL = upper and lower specification limits (mm)']),
      LessonSection('Fixing a bad gauge',
          '- Repeatability bad (instrument): better fixture so the part sits the same way, finer instrument, cleaner contact faces.\n'
          '- Reproducibility bad (people): clear written method, training, a fixture that removes the choice of where to measure.\n'
          '- Parts too similar: the study needs parts that cover the real range, not ten nearly identical ones.\n'
          'Note: attribute gauges (pass/fail, visual checks) are studied with an attribute agreement study: do appraisers agree with each other and with an expert?'),
    ],
    stepsTitle: 'MSA checklist',
    steps: ['Calibration valid?', 'GR&R study on every gauge in the control plan.', '%GR&R below 10% for critical features.', 'Written method and fixture for measuring.', 'Repeat the study after any change of gauge or method.'],
    quiz: [
      QuizQuestion('Different operators get different averages on the same parts. That is poor…', ['Repeatability', 'Reproducibility', 'Bias'], 1, 'Reproducibility is the variation between appraisers.'),
      QuizQuestion('%GR&R = 35%. The gauge is…', ['Good', 'Borderline', 'Not acceptable'], 2, 'Above 30% the gauge cannot separate parts reliably.'),
      QuizQuestion('σ(grr) = 0.002 mm, tolerance 0.12 mm. %GR&R?', ['10%', '1.7%', '24%'], 0, '6 × 0.002 / 0.12 = 0.10 = 10%.'),
    ],
  ),

  // ------------------------------------------------------------------ pq-07
  Lesson(
    moduleId: 'pq-07',
    title: 'SPC and process capability',
    intro: 'Every process varies a little. Statistical process control (SPC) watches that variation over time and warns you when something changes, '
        'before bad parts are made. Capability (Cp, Cpk) tells you whether the process fits comfortably inside the tolerance.',
    sections: [
      LessonSection('Two kinds of variation',
          '- Common cause: the normal small scatter of a stable process (tiny changes in material, temperature, vibration). It is always there.\n'
          '- Special cause: something has changed: a worn tool, a new batch of material, a loose fixture, a new operator.\n'
          'Rule: do not adjust the machine for common-cause scatter; chasing every small change makes the scatter bigger. Act only on special causes.'),
      LessonSection('Control charts',
          'An X̄–R chart is the most common: every hour, measure a small sample (say 5 parts), plot their average (X̄) and range (R).\n'
          'Control limits are calculated from the process itself (about ±3 standard deviations of the averages). They are not the drawing tolerance.\n'
          'Signals of a special cause:\n'
          '- one point outside a control limit\n'
          '- 7 or more points in a row on one side of the centre line\n'
          '- 7 or more points in a row going steadily up or down (a trend, often tool wear)\n'
          '- an obvious repeating pattern\n'
          'When you see one: stop, find the cause, fix it, and write what you did on the chart.'),
      LessonSection('Cp and Cpk',
          'Cp compares the tolerance width with the process spread (6 standard deviations). It shows what the process could do if it were centred.\n'
          'Cpk also looks at where the process average is: the distance to the nearer limit, divided by 3 standard deviations.\n'
          'Worked example: shaft Ø20 ± 0.05 mm, process average 20.02 mm, σ = 0.01 mm.\n'
          'Cp = 0.10 / (6 × 0.01) = 1.67.\n'
          'Cpk = min(20.05 − 20.02, 20.02 − 19.95) / (3 × 0.01) = 0.03 / 0.03 = 1.00.\n'
          'Answer: the process is capable but off-centre. Moving the average to 20.00 raises Cpk to 1.67 with no other change.',
          formulas: [
            'Cp = (USL − LSL) / (6 × σ) | Cp = potential capability; USL, LSL = upper and lower specification limits; σ = process standard deviation',
            'Cpk = min(USL − μ, μ − LSL) / (3 × σ) | Cpk = actual capability; μ = process average; σ = process standard deviation',
          ]),
      LessonSection('What the numbers mean',
          '| Cpk | Out of tolerance (one side) | Meaning |\n'
          '| 1.00 | about 1,350 ppm | Just fits; any drift makes scrap |\n'
          '| 1.33 | about 32 ppm | Normal minimum target |\n'
          '| 1.67 | below 1 ppm | Usual target for new or critical features |\n'
          '| 2.00 | almost none | Six sigma level |\n'
          'Note: capability is only meaningful for a stable process (control chart with no special causes) and enough data, usually 100 or more measurements.'),
    ],
    stepsTitle: 'Running SPC on a feature',
    steps: ['Prove the gauge first (GR&R).', 'Collect 20–25 samples to set control limits.', 'Plot every sample at the machine, as it is made.', 'React to signals, not to single readings inside the limits.', 'Calculate Cpk once the process is stable.'],
    quiz: [
      QuizQuestion('Tolerance 0.12 mm, σ = 0.01 mm. Cp?', ['1.0', '2.0', '1.2'], 1, '0.12 / 0.06 = 2.0.'),
      QuizQuestion('Cp = 2.0 but Cpk = 0.8. The process is…', ['Too scattered', 'Off-centre', 'Perfect'], 1, 'Spread is small but the average sits near one limit.'),
      QuizQuestion('8 points in a row above the centre line, all inside the limits:', ['Ignore, all inside', 'Special cause: investigate', 'Change the tolerance'], 1, 'A run of 7 or more on one side is a signal.'),
      QuizQuestion('Control limits come from…', ['The drawing', 'The process data', 'The customer'], 1, 'Control limits describe what the process does; specification limits describe what is wanted.'),
    ],
  ),

  // ------------------------------------------------------------------ pq-08
  Lesson(
    moduleId: 'pq-08',
    title: 'Launching a new part: APQP and PPAP',
    intro: 'When a new part goes into production, especially for car makers and their suppliers, a fixed set of steps proves the process will make good parts every time, '
        'before series supply starts. APQP is the plan for that; PPAP is the evidence pack handed to the customer.',
    sections: [
      LessonSection('The chain of documents',
          'Each document feeds the next:\n'
          '1. Process flow diagram: every step from goods receipt to dispatch, including inspection, storage and rework.\n'
          '2. PFMEA: for each step, what can go wrong, its effect, cause and current controls; risks ranked.\n'
          '3. Control plan: for each step, which product and process characteristics are checked, how, how often, and what to do if wrong.\n'
          '4. Work instructions at the machine, written from the control plan.\n'
          'Golden rule: the step names and numbers must match across all four documents.'),
      LessonSection('PFMEA example',
          '| Column | Example: drilling a Ø8.5 hole |\n'
          '| Process step | 30 – Drill hole |\n'
          '| Failure mode | Hole missing |\n'
          '| Effect | Part cannot be assembled at customer |\n'
          '| Cause | Operator skips drilling after tool change |\n'
          '| Prevention | Machine counts holes; cycle will not end without it |\n'
          '| Detection | Pin gauge check at next station |\n'
          'Strong controls stop the cause (prevention); weaker ones only catch the defect afterwards (detection). Poka-yoke turns detection into prevention.'),
      LessonSection('Control plan',
          'A control plan line says: characteristic, specification, measuring method, sample size and frequency, who checks, how it is recorded, and the reaction plan.\n'
          'Example: "Ø8.5 +0.1/0 · plug gauge GO/NO-GO · 5 parts per hour · operator · check sheet · if NO-GO enters: stop, quarantine since last good check, inform supervisor".\n'
          'Note: special characteristics (safety or fit critical) are marked with a symbol and get tighter control, often SPC.'),
      LessonSection('PPAP: the evidence pack',
          'PPAP (production part approval process) is submitted after a production trial run, using real tools, real operators and the real line. Main contents:\n'
          '- drawing with every dimension numbered (ballooned) and measured on sample parts\n'
          '- material and performance test results\n'
          '- process flow, PFMEA and control plan\n'
          '- MSA studies of the gauges\n'
          '- initial capability (Cpk / Ppk) of special characteristics\n'
          '- appearance approval if required\n'
          '- the part submission warrant (a signed cover sheet)\n'
          'Only after customer approval may series parts be shipped. Any later change to process, place, tool or supplier needs a new approval.'),
    ],
    stepsTitle: 'New part launch',
    steps: ['Feasibility check of the drawing.', 'Process flow → PFMEA → control plan.', 'Gauges ready and MSA done.', 'Trial run on the real line; measure and study capability.', 'Submit PPAP; ship only after approval.'],
    quiz: [
      QuizQuestion('Which document says how often each feature is checked in production?', ['PFMEA', 'Control plan', 'Process flow'], 1, 'The control plan lists method, frequency and reaction for each characteristic.'),
      QuizQuestion('Best kind of control for a missed hole:', ['Final visual check', 'Machine will not finish the cycle without drilling it', 'Training only'], 1, 'Prevention at the source beats detection later.'),
      QuizQuestion('You move a machine to another plant. PPAP…', ['Not needed', 'Needs re-approval', 'Only an email'], 1, 'A change of location is a process change that needs customer approval.'),
    ],
  ),

  // ------------------------------------------------------------------ pq-09
  Lesson(
    moduleId: 'pq-09',
    title: 'Problem solving: 8D and root cause',
    intro: 'When a defect reaches the customer, a quick fix is not enough. The 8D method is a team routine that protects the customer at once, '
        'finds the real root cause, fixes it permanently and stops it happening on similar parts.',
    sections: [
      LessonSection('The 8 disciplines',
          '1. D1 Team: people who know the product and the process.\n'
          '2. D2 Describe the problem: what, where, when, how many, compared with what is good.\n'
          '3. D3 Contain: protect the customer now: stop shipment, sort stock at the plant, in transit and at the customer.\n'
          '4. D4 Root cause: why it was made, and why it was not caught.\n'
          '5. D5 Choose permanent actions and prove they work.\n'
          '6. D6 Put the actions in place and check the results.\n'
          '7. D7 Prevent recurrence: update PFMEA, control plan, instructions and similar parts.\n'
          '8. D8 Close and thank the team.'),
      LessonSection('Describing the problem: is / is not',
          'A sharp problem statement is half the solution. Compare where the problem is with where it could be but is not.\n'
          '| Question | Is | Is not |\n'
          '| What part? | Bracket rev B | Bracket rev A |\n'
          '| Where on the part? | Hole 2 burr | Holes 1, 3 |\n'
          '| When? | Night shift since 12 March | Day shift |\n'
          '| How many? | 40 of 600 | — |\n'
          'Differences between "is" and "is not" (night shift, rev B, hole 2) point to the cause.'),
      LessonSection('5 Why',
          'Ask "why?" until you reach a cause you can act on in the process or system, not a person.\n'
          'Example: burr on hole 2.\n'
          '1. Why? The drill was blunt.\n'
          '2. Why? It ran 2,000 holes instead of 800.\n'
          '3. Why? Tool life counter was reset at the wrong time.\n'
          '4. Why? Night shift resets the counter at shift start, not at tool change.\n'
          '5. Why? The instruction does not say when to reset it.\n'
          'Ask a second chain too: why did the burr escape? (No check for burrs on hole 2 in the control plan.)'),
      LessonSection('Fishbone (cause and effect) diagram',
          'When causes are unclear, list possible ones under six headings, then test them:\n'
          '- Man (people, skill, training)\n'
          '- Machine (equipment, tools, wear)\n'
          '- Method (instructions, sequence, settings)\n'
          '- Material (supplier, batch, hardness)\n'
          '- Measurement (gauge, method, frequency)\n'
          '- Environment (temperature, dust, light)\n'
          'Rule: a root cause is proved when you can switch the problem on and off with it.'),
    ],
    stepsTitle: '8D in practice',
    steps: ['Contain within 24 hours.', 'Write the problem with is / is not.', 'Find both the occurrence and the escape root cause.', 'Prove the root cause by switching it on and off.', 'Update PFMEA, control plan and similar parts.'],
    quiz: [
      QuizQuestion('Which step protects the customer immediately?', ['D3 Containment', 'D5 Permanent action', 'D8 Close'], 0, 'Containment sorts and stops suspect stock right away.'),
      QuizQuestion('"Operator was careless" as a root cause is…', ['Good', 'Too shallow: ask why the process allowed it', 'Final'], 1, 'Look for the system gap that let a person make the error.'),
      QuizQuestion('A root cause is proved when…', ['The team agrees', 'You can switch the defect on and off with it', 'The customer accepts'], 1, 'Turning the cause on and off confirms it.'),
    ],
  ),

  // ------------------------------------------------------------------ pq-10
  Lesson(
    moduleId: 'pq-10',
    title: 'Lean: waste, flow and takt time',
    intro: 'Lean means doing only the work the customer pays for and removing the rest. Most of the time a part spends in a factory, nothing is being done to it: '
        'it is waiting, being moved or being counted. Lean makes that time visible and cuts it.',
    sections: [
      LessonSection('The eight wastes',
          'An easy way to remember them is the word TIMWOODS:\n'
          '- Transport: moving parts between distant stations\n'
          '- Inventory: stock and work-in-progress piling up\n'
          '- Motion: people walking, bending, searching for tools\n'
          '- Waiting: people or machines idle\n'
          '- Over-production: making more or earlier than needed (the worst; it hides all the others)\n'
          '- Over-processing: tighter tolerance or more finish than needed\n'
          '- Defects: scrap and rework\n'
          '- Skills not used: ideas of the people doing the work ignored'),
      LessonSection('Value stream map',
          'A value stream map is a drawing of the whole flow of one product family, from raw material to dispatch, with information flow on top.\n'
          'For each step it shows cycle time, changeover time, uptime and the stock waiting in front of it. At the bottom a timeline compares value-adding time with total lead time.\n'
          'Example: total lead time 12 days, value-adding time 8 minutes. That gap is where the improvement is.'),
      LessonSection('Takt time',
          'Takt time is the rhythm the customer demands: how often one finished part must leave the line.\n'
          'Worked example: two shifts of 450 working minutes = 900 min = 54,000 s per day. Demand 1,200 parts per day. Takt = 54,000 / 1,200 = 45 s.\n'
          'Every station must finish its work in 45 s or less; a station slower than takt is the bottleneck.',
          formulas: ['Takt = available time / demand | Takt = time per part the customer needs (s); available time = working time per day minus breaks (s); demand = parts needed per day']),
      LessonSection('Line balancing',
          'Share the work between stations so each one is close to, but not above, takt time.\n'
          'Worked example: tasks A 20 s, B 25 s, C 15 s, D 30 s, E 10 s, F 20 s, G 30 s in this order; total 150 s; takt 45 s.\n'
          'Minimum stations = 150 / 45 = 3.3, so 4.\n'
          'Station 1: A + B = 45 s. Station 2: C + D = 45 s. Station 3: E + F = 30 s (adding G would give 60 s). Station 4: G = 30 s.\n'
          'Balance efficiency = 150 / (4 × 45) = 83%. Station 3 and 4 have spare time: a good place to add checks or improve the split later.',
          formulas: ['N = W / takt | N = minimum number of stations, rounded up to the next whole number; W = total work content, the sum of all task times (s); takt = takt time (s)']),
      LessonSection('Flow and pull',
          '- One-piece flow: pass parts one at a time between stations close together instead of in big batches. Lead time and hidden defects drop.\n'
          '- Pull: a station makes a part only when the next one takes one. A kanban card (or an empty bin) is the signal to make more.\n'
          '- Work-in-progress and lead time are linked: lead time = stock in the system ÷ output rate. 300 parts in progress at 60 parts per hour = 5 hours lead time.',
          formulas: ['Lead time = WIP / throughput | lead time (h); WIP = parts in progress; throughput = output (parts/h)']),
    ],
    stepsTitle: 'Starting lean on a line',
    steps: ['Walk the flow and draw the value stream.', 'Calculate takt time from demand.', 'Time every station; find the bottleneck.', 'Balance work to takt; cut batch sizes.', 'Replace push schedules with pull signals.'],
    quiz: [
      QuizQuestion('27,000 s available, demand 600 parts. Takt time?', ['45 s', '4.5 s', '450 s'], 0, '27,000 / 600 = 45 s.'),
      QuizQuestion('Which waste is called the worst because it hides the others?', ['Motion', 'Over-production', 'Waiting'], 1, 'Making too much creates stock, transport, storage and hides defects.'),
      QuizQuestion('Work content 200 s, takt 60 s. Minimum stations?', ['3', '4', '5'], 1, '200 / 60 = 3.3, rounded up to 4.'),
      QuizQuestion('400 parts in progress, output 50 parts/h. Lead time?', ['8 h', '20 h', '0.125 h'], 0, '400 / 50 = 8 h.'),
    ],
  ),

  // ------------------------------------------------------------------ pq-11
  Lesson(
    moduleId: 'pq-11',
    title: '5S, kaizen, poka-yoke and SMED',
    intro: 'These are the everyday tools of a good shop floor: an orderly workplace, small improvements every week, mistake-proof fixtures and fast changeovers.',
    sections: [
      LessonSection('5S',
          '1. Sort: remove everything not needed at the workplace.\n'
          '2. Set in order: a fixed, marked place for everything that remains, nearest to where it is used.\n'
          '3. Shine: clean, and inspect while cleaning (leaks and loose bolts show up).\n'
          '4. Standardise: photos and checklists of how the area should look.\n'
          '5. Sustain: short regular audits so it stays that way.\n'
          'Tip: 5S is not about looks. A shadow board where a missing spanner is obvious saves search time every day.'),
      LessonSection('Kaizen and standard work',
          'Kaizen means continuous small improvement by the people who do the job. Many small changes beat one big project.\n'
          'Standard work is the current best way written down: sequence of steps, time for each, and the stock needed at the station. '
          'It is the baseline: you cannot improve a job that is done differently every time.\n'
          'Cycle: do it the standard way → find a better way → test → update the standard.'),
      LessonSection('Poka-yoke (mistake-proofing)',
          'Design the process so a mistake cannot happen, or is caught at once.\n'
          '- Shape: a fixture pin that only lets the part sit one way round.\n'
          '- Count: a sensor counts the screws fitted; the next step will not start until all are in.\n'
          '- Sequence: a light shows which bin to pick from; picking from the wrong bin sounds an alarm.\n'
          'Best: make the error impossible (prevention). Next best: stop the machine when it happens. Weakest: only a warning.',
          diagram: 'poka-yoke'),
      LessonSection('SMED: quick changeover',
          'Changeover time (last good part of job A to first good part of job B) is pure waiting. SMED cuts it in steps:\n'
          '1. Film and list every changeover task.\n'
          '2. Split them: internal (only possible with the machine stopped) and external (can be done while it runs: fetching tools, preheating dies, preparing the next material).\n'
          '3. Move every external task to before or after the stop.\n'
          '4. Turn internal into external where possible (preset tools off-line, standard die heights).\n'
          '5. Speed up what remains: quick clamps instead of bolts, no adjustments, locating pins instead of measuring.\n'
          'Example: a press changeover goes from 90 min to 25 min; batches can then be smaller and stock falls.'),
    ],
    stepsTitle: 'A first SMED on your line',
    steps: ['Film one changeover from last good part to first good part.', 'Mark each task internal or external.', 'Move external tasks out of the stop.', 'Replace bolts and adjustments with quick clamps and stops.', 'Write the new standard and train everyone.'],
    quiz: [
      QuizQuestion('Fetching the next die while the press still runs is…', ['Internal', 'External', 'Waste'], 1, 'It can be done while the machine runs, so it is external work.'),
      QuizQuestion('Strongest kind of poka-yoke:', ['Warning light', 'Making the mistake impossible', 'Training'], 1, 'Prevention at the source is best.'),
      QuizQuestion('Which S finds leaks and loose bolts?', ['Sort', 'Shine', 'Sustain'], 1, 'Cleaning is also inspecting.'),
    ],
  ),

  // ------------------------------------------------------------------ pq-12
  Lesson(
    moduleId: 'pq-12',
    title: 'Maintenance, TPM and OEE',
    intro: 'A machine earns money only when it runs, at full speed, making good parts. OEE measures how close it comes; maintenance and TPM keep it there.',
    sections: [
      LessonSection('OEE',
          'OEE (overall equipment effectiveness) multiplies three losses:\n'
          '- Availability: running time ÷ planned time (breakdowns, changeovers)\n'
          '- Performance: actual speed ÷ ideal speed (small stops, slow running)\n'
          '- Quality: good parts ÷ all parts (scrap, rework)\n'
          'Worked example: planned 480 min, down 60 min → A = 420 / 480 = 0.875. Ideal cycle 1 min, 380 parts made → P = 380 / 420 = 0.905. 361 good → Q = 361 / 380 = 0.95.\n'
          'OEE = 0.875 × 0.905 × 0.95 = 0.75, so 75%.\n'
          'Check: 361 good parts × 1 min = 361 min of the 480 planned = 75%.',
          formulas: ['OEE = A × P × Q | OEE = overall equipment effectiveness; A = availability; P = performance; Q = quality, each as a fraction']),
      LessonSection('The six big losses',
          '| Loss | Part of OEE |\n'
          '| Breakdowns | Availability |\n'
          '| Set-up and adjustment | Availability |\n'
          '| Small stops (jams, sensor trips) | Performance |\n'
          '| Reduced speed | Performance |\n'
          '| Start-up scrap | Quality |\n'
          '| Production defects | Quality |\n'
          'Note: world-class OEE is often quoted near 85%; many plants run at 40–60%. Use OEE to compare a machine with itself over time, not to blame people.'),
      LessonSection('Kinds of maintenance',
          '| Type | When work is done | Good for |\n'
          '| Breakdown | After it fails | Cheap, non-critical items |\n'
          '| Preventive | At fixed intervals (hours, months) | Wear parts with known life: filters, belts |\n'
          '| Predictive (condition based) | When measurements show it is needed | Critical machines: vibration, temperature, oil analysis |\n'
          '| Autonomous | Daily by the operator | Cleaning, checks, lubrication, tightening |\n'
          'TPM (total productive maintenance) gets operators to do daily care so maintenance staff can focus on bigger problems and improvements.'),
      LessonSection('MTBF and MTTR',
          'MTBF (mean time between failures) says how often a machine fails; MTTR (mean time to repair) says how long each repair takes.\n'
          'Worked example: 500 h running, 4 failures, 10 h total repair. MTBF = 125 h, MTTR = 2.5 h. Availability = 125 / 127.5 = 98%.\n'
          'To improve availability, raise MTBF (better design, maintenance) or cut MTTR (spares at hand, quick diagnosis, modular parts).',
          formulas: [
            'MTBF = running time / failures | MTBF = mean time between failures (h)',
            'MTTR = repair time / failures | MTTR = mean time to repair (h)',
            'A = MTBF / (MTBF + MTTR) | A = inherent availability (fraction)',
          ]),
    ],
    stepsTitle: 'Raising OEE on one machine',
    steps: ['Record every stop with its reason for two weeks.', 'Sort losses into the six big losses.', 'Attack the biggest loss first.', 'Start daily operator checks (clean, inspect, lubricate).', 'Track OEE weekly and keep the gains.'],
    quiz: [
      QuizQuestion('A = 0.9, P = 0.9, Q = 0.9. OEE?', ['90%', '81%', '73%'], 2, '0.9 × 0.9 × 0.9 = 0.729.'),
      QuizQuestion('Small stops due to jams reduce…', ['Availability', 'Performance', 'Quality'], 1, 'Short stops and slow running are counted as performance loss.'),
      QuizQuestion('MTBF 200 h, MTTR 4 h. Availability?', ['98%', '96%', '50%'], 0, '200 / 204 = 0.98.'),
    ],
  ),

  // ------------------------------------------------------------------ pq-13
  Lesson(
    moduleId: 'pq-13',
    title: 'What a part costs',
    intro: 'Every design and process decision changes the cost of a part. A production engineer must be able to build up a cost from its pieces '
        'and see which one to attack.',
    sections: [
      LessonSection('Building up a part cost',
          'Cost per part = material + machine and labour time + share of set-up + share of tooling + overhead, then allow for scrap.\n'
          'Worked example: a machined bracket.\n'
          '- Material: ₹180\n'
          '- Cycle 6 min on a machine costing ₹900 per hour (machine + operator): ₹90\n'
          '- Set-up 60 min = ₹900, shared over a batch of 100: ₹9\n'
          '- Subtotal ₹279; with 3% scrap: 279 / 0.97 = ₹288\n'
          'Answer: about ₹288 per part before profit and transport. The cycle time is the biggest thing you can change.',
          formulas: ['Cost = (material + time × rate + set-up / batch + tooling / quantity) / (1 − scrap) | Cost = cost per good part (₹); time = cycle time (h); rate = machine and labour cost (₹/h); scrap = fraction scrapped']),
      LessonSection('Batch size',
          'Set-up cost is shared by the batch: a ₹900 set-up adds ₹90 per part for 10 parts and ₹0.90 for 1,000. '
          'But big batches tie up money in stock and space and hide defects. Cutting set-up time (SMED) lets you run small batches cheaply.'),
      LessonSection('Tooling and break-even',
          'A press tool or mould costs a lot once but makes each part cheaper. Find where it starts to pay.\n'
          'Worked example: laser cutting and bending costs ₹95 per part. A press tool costs ₹3,00,000 and makes the part for ₹35.\n'
          'Break-even = 3,00,000 / (95 − 35) = 5,000 parts. Below 5,000 parts in the life of the product, stay with laser cutting.',
          formulas: ['Q(be) = C(tool) / (c₁ − c₂) | Q(be) = break-even quantity, where both choices cost the same; C(tool) = tooling cost (₹); c₁ = cost per part without the tool (₹); c₂ = cost per part with the tool (₹)']),
      LessonSection('Make or buy, and where cost is decided',
          '- About 70–80% of a product cost is fixed by the design before production starts: material, number of parts, tolerances, process.\n'
          '- Buying a standard part is almost always cheaper than making a special one.\n'
          '- Compare make and buy on full cost: include inspection, stock, transport, quality risk and the engineering time.\n'
          'Tip: the cheapest tolerance is the loosest one that still works; each step tighter can add a process (grinding, honing) and inspection time.'),
    ],
    stepsTitle: 'Reducing a part cost',
    steps: ['Break the cost into material, time, set-up, tooling, scrap.', 'Attack the biggest piece first.', 'Question every tight tolerance and extra operation.', 'Check the batch size against set-up time.', 'Compare with buying a standard part.'],
    quiz: [
      QuizQuestion('Set-up ₹1,200, batch 40 parts. Set-up share per part?', ['₹30', '₹3', '₹300'], 0, '1,200 / 40 = ₹30.'),
      QuizQuestion('Mould ₹5,00,000 saves ₹50 per part. Break-even?', ['1,000 parts', '10,000 parts', '100,000 parts'], 1, '5,00,000 / 50 = 10,000 parts.'),
      QuizQuestion('Most of a product cost is decided…', ['On the shop floor', 'During design', 'At dispatch'], 1, 'Design fixes material, parts, tolerances and processes.'),
    ],
  ),
];

/// "Study more" pages for the new design modules (md-11 to md-16) and the production course.
/// Standards and deeper theory live here, not in the main lesson text.
const studyMoreProd = <String, List<LessonSection>>{
  'md-11|RSS (statistical)': [
    LessonSection('Why RSS works',
        'If each dimension varies at random and independently, the spreads (variances) add, not the tolerances. '
        'The standard deviation of the gap is the square root of the sum of the squared standard deviations. '
        'When every tolerance is set at ±3σ of its process, the gap tolerance at ±3σ is the RSS of the tolerances.\n'
        'Because the real processes are rarely perfectly centred, many companies use a corrected RSS: multiply the RSS result by about 1.5, '
        'or use a Monte Carlo simulation in the CAD tool with the real process data.'),
    LessonSection('Standards',
        '- ISO 2768-1 and -2 give general tolerances (classes f, m, c, v) for dimensions without their own tolerance.\n'
        '- ASME Y14.5 has a statistical tolerance symbol (ST in a box): the drawing then demands the process be in statistical control, usually with a Cpk requirement.\n'
        '- ISO 286 gives the limits of fits used in many stack-ups (H7, g6 and so on).'),
  ],
  'md-12|Notches and fatigue': [
    LessonSection('Estimating fatigue strength',
        'For steel up to about 1,400 MPa tensile strength, the endurance limit of a polished test bar in rotating bending is about half the tensile strength (Se\' ≈ 0.5 Rm). '
        'A real part is weaker: multiply by factors for surface finish (0.7–0.9 machined, 0.5–0.7 forged skin), size (about 0.85 for 20–50 mm shafts), and reliability. '
        'Divide the stress at the notch by the fatigue notch factor Kf (≤ Kt).\n'
        'With a mean stress present, the Goodman line is a common check: σa / Se + σm / Rm = 1 / n, where n is the safety factor.'),
    LessonSection('Standards and guides',
        '- DIN 743: strength calculation of shafts and axles.\n'
        '- FKM guideline: analytical strength assessment of machine parts, static and fatigue.\n'
        '- Peterson\'s stress concentration charts are the usual source of Kt values.'),
  ],
  'md-13|Tightening torque': [
    LessonSection('Property classes',
        'ISO 898-1 defines bolt grades. In 8.8 the first number × 100 is the tensile strength (800 MPa) and the product of the two numbers × 10 is the yield strength (640 MPa). '
        'Proof stress (the load a bolt must take without permanent stretch) is 580 MPa for 8.8 up to M16, 830 MPa for 10.9 and 970 MPa for 12.9.'),
    LessonSection('How exact is torque tightening?',
        'With a torque wrench the preload scatters by about ±25% because friction varies. Better methods:\n'
        '- torque + angle: snug torque, then a set angle of turn\n'
        '- yield-controlled tightening with electronic tools\n'
        '- measuring bolt stretch with ultrasonics, for critical joints\n'
        'VDI 2230 is the standard method for calculating bolted joints, including joint stiffness, embedding loss and the tightening factor αA.'),
  ],
  'md-14|Galvanic corrosion': [
    LessonSection('Using the anodic index',
        'Galvanic tables list metals with a voltage (anodic index). A common rule from MIL-STD-889 style tables: a difference up to about 0.50 V is acceptable indoors in a controlled climate, '
        'up to 0.25 V in normal outdoor conditions, and 0.15 V or less in harsh (salt, wet) environments.'),
    LessonSection('Standards',
        '- ISO 9223: corrosivity categories of the atmosphere, C1 (dry indoor) to CX (extreme).\n'
        '- ISO 12944: paint systems for steel structures, chosen by category and required life.\n'
        '- ISO 4042 and ISO 10683: electroplated and zinc-flake coatings on fasteners, including the baking needed against hydrogen embrittlement.'),
  ],
  'md-15|Balancing rotors': [
    LessonSection('Standards',
        '- ISO 21940-11 (earlier ISO 1940-1): balance quality grades G 0.4 to G 4000 and how to calculate the allowed residual unbalance. Split the allowed unbalance between two correction planes for long rotors.\n'
        '- ISO 20816 (earlier ISO 10816): limits of vibration velocity (mm/s RMS) measured on machine housings, with zones A (new) to D (damage likely).'),
  ],
  'md-16|DFMEA in plain words': [
    LessonSection('AIAG–VDA FMEA',
        'Since 2019 car makers use the joint AIAG–VDA FMEA handbook. It has seven steps: planning, structure analysis, function analysis, failure analysis, risk analysis, optimisation and documentation.\n'
        'It replaces ranking by RPN with an Action Priority table (High, Medium, Low) that weights severity first, then occurrence, then detection, '
        'so a severity 9–10 failure can never hide behind a low RPN.'),
  ],
  'pq-04|Procedures and welder approval': [
    LessonSection('Welding standards',
        '- ISO 15614-1: qualification of welding procedures for steels and nickel alloys (the PQR test).\n'
        '- ISO 9606-1: qualification test of welders for fusion welding of steels.\n'
        '- ASME Section IX: procedure and welder qualification for pressure equipment.\n'
        '- AWS D1.1: structural welding code for steel, often used for frames and structures.\n'
        '- ISO 5817: quality levels B (strict), C (intermediate) and D (moderate) for weld imperfections.\n'
        '- ISO 3834: quality requirements for a welding workshop as a whole.'),
  ],
  'pq-05|Calibration': [
    LessonSection('Standards and traceability',
        '- ISO/IEC 17025: requirements for testing and calibration laboratories. In India accreditation is given by NABL.\n'
        '- ISO 10012: measurement management systems in a company.\n'
        '- ISO 1: the standard reference temperature for length measurement is 20 °C.\n'
        'Measurement uncertainty is reported with each calibration; it should be small compared with the tolerance the instrument checks.'),
  ],
  'pq-06|A simple GR&R study': [
    LessonSection('Methods and limits',
        'The AIAG MSA reference manual describes two ways to calculate GR&R: the average-and-range method (simple, by hand) and ANOVA (also shows operator × part interaction).\n'
        'Besides %GR&R, check the number of distinct categories (ndc): how many groups of parts the gauge can tell apart. It should be 5 or more.\n'
        '%GR&R can be expressed against the tolerance (for checking parts) or against the total process variation (for SPC and process improvement).'),
  ],
  'pq-07|What the numbers mean': [
    LessonSection('Cpk and Ppk',
        'Cpk uses the short-term σ estimated inside subgroups (for example R̄ / d₂ from the control chart; d₂ = 2.326 for samples of 5). '
        'Ppk uses the overall standard deviation of all data, including drift between subgroups. For a stable process the two are close; Ppk much lower than Cpk means the process moves over time.\n'
        'Customers often ask Ppk ≥ 1.67 at launch (PPAP) and Cpk ≥ 1.33 in series production.'),
    LessonSection('Control chart constants',
        'For an X̄–R chart with samples of n = 5: UCL(X̄) = X̿ + A₂ × R̄ and LCL(X̄) = X̿ − A₂ × R̄ with A₂ = 0.577; UCL(R) = D₄ × R̄ with D₄ = 2.114; LCL(R) = 0.\n'
        'The rules for special causes come from the Western Electric and Nelson rules; the AIAG SPC manual and ISO 7870-2 describe Shewhart control charts.'),
  ],
  'pq-08|PPAP: the evidence pack': [
    LessonSection('The 18 PPAP elements',
        'The AIAG PPAP manual lists 18 items: design records, engineering change documents, customer engineering approval, DFMEA, process flow diagram, PFMEA, control plan, MSA studies, '
        'dimensional results, material and performance test results, initial process studies, qualified laboratory documentation, appearance approval report, sample parts, master sample, '
        'checking aids, customer-specific requirements and the part submission warrant (PSW).\n'
        'Submission level 3 (warrant, samples and full supporting data) is the default unless the customer says otherwise.'),
    LessonSection('Quality system standards',
        '- ISO 9001: quality management system for any industry.\n'
        '- IATF 16949: automotive quality management system built on ISO 9001, which requires APQP, PPAP, FMEA, MSA and SPC (the "core tools").\n'
        '- German car makers often use VDA volume 2 (PPA) instead of PPAP.'),
  ],
  'pq-12|Kinds of maintenance': [
    LessonSection('The P–F interval',
        'Most failures give a warning: a point P where a defect can first be detected (rising vibration, heat, noise) comes before the functional failure F. '
        'Predictive checks must be done more often than this P–F interval, otherwise the failure slips through between two checks.\n'
        'Vibration is judged with ISO 20816, thermography with temperature rise against similar parts, and oil analysis by wear metals and particle counts (ISO 4406 cleanliness code).'),
  ],
};
