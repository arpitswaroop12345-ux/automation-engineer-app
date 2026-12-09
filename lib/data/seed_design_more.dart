import 'modules.dart';

/// Mechanical design engineer course, modules 11–16: the checks a design engineer does
/// after the part is drawn — stack-ups, strength, joints, failures, vibration and the design review.

const meDesign2Modules = <LearningModule>[
  LearningModule(id: 'md-11', number: 11, title: 'Tolerance stack-up', meta: 'Loop method, worst case, RSS · 12 min', tier: Tier.free, track: 'me-design'),
  LearningModule(id: 'md-12', number: 12, title: 'Strength checks a design engineer does', meta: 'Load path, combined stress, fatigue, buckling · 13 min', tier: Tier.free, track: 'me-design'),
  LearningModule(id: 'md-13', number: 13, title: 'Bolted and welded joints', meta: 'Preload, tightening torque, locking, weld size · 12 min', tier: Tier.free, track: 'me-design'),
  LearningModule(id: 'md-14', number: 14, title: 'Why parts fail: reading a broken part', meta: 'Fracture faces, corrosion, wear · 11 min', tier: Tier.free, track: 'me-design'),
  LearningModule(id: 'md-15', number: 15, title: 'Vibration basics for machine design', meta: 'Natural frequency, isolation, balancing · 10 min', tier: Tier.free, track: 'me-design'),
  LearningModule(id: 'md-16', number: 16, title: 'Design review, DFMEA and release', meta: 'Checklists, risk, test plan, ECO · 11 min', tier: Tier.free, track: 'me-design'),
];

const meDesign2Lessons = <Lesson>[
  // ------------------------------------------------------------------ md-11
  Lesson(
    moduleId: 'md-11',
    title: 'Tolerance stack-up',
    intro: 'Every part is made a little bigger or smaller than its drawing. When several parts sit in a row, these small errors add up. '
        'A stack-up tells you, before anything is made, whether the parts will still fit and work.',
    sections: [
      LessonSection('What a stack-up answers',
          'A stack-up looks at one gap (or overlap) that matters: the clearance for a circlip, the float of a bearing, the gap between two moving parts. '
          'It answers two questions:\n'
          '1. What is the smallest and the largest this gap can be?\n'
          '2. Is that range acceptable for the function?\n'
          'Example: a shaft carries a bearing, a spacer and a gear, held by a circlip. If the parts are too long together, the circlip will not go into its groove. '
          'If they are too short, the gear rattles. The stack-up finds out which one can happen.'),
      LessonSection('The loop method, step by step',
          'Draw the parts in a row and follow a closed loop around the gap.\n'
          '1. Mark the gap you care about.\n'
          '2. Start at one side of the gap and walk through each part dimension until you come back to the other side.\n'
          '3. Give each dimension a sign: moving to the right (or up) is +, moving to the left (or down) is −.\n'
          '4. Nominal gap = sum of the signed nominal dimensions.\n'
          '5. Add up the tolerances to find the range (worst case or RSS, below).\n'
          'Rule: use only the dimensions that are really in the loop. A dimension from a different chain does not belong, even if it is on the same drawing.'),
      LessonSection('Worst case',
          'Assume every part is at its worst limit at the same time. Add all tolerances directly.\n'
          'Worked example: a housing has an inside length of 60 ± 0.10 mm. Inside it sit three parts: 20 ± 0.05, 15 ± 0.05 and 24 ± 0.05.\n'
          'Nominal gap = 60 − (20 + 15 + 24) = 1.00 mm.\n'
          'Worst-case tolerance = 0.10 + 0.05 + 0.05 + 0.05 = 0.25 mm.\n'
          'Answer: the gap is between 0.75 and 1.25 mm, for every assembly ever built.\n'
          'Use worst case when a failure is not allowed (safety parts), when only a few parts are made, or when there are only 2 or 3 parts in the chain.',
          formulas: ['T(wc) = T₁ + T₂ + T₃ + T₄ | T(wc) = worst-case tolerance of the gap (±); T₁, T₂… = ± tolerance of each dimension in the loop (add one term per dimension)']),
      LessonSection('RSS (statistical)',
          'In real production most parts come out near the middle of their tolerance. It is very unlikely that all of them are at the edge at the same time. '
          'The RSS (root sum of squares) method uses this.\n'
          'Same example: √(0.10² + 0.05² + 0.05² + 0.05²) = √0.0175 = 0.13 mm.\n'
          'Answer: the gap is 1.00 ± 0.13 mm, so 0.87 to 1.13 mm for about 99.7% of assemblies.\n'
          'But: RSS is only honest when parts are made in volume by a stable process, each dimension is centred, and there are about 4 or more dimensions in the loop. '
          'If one supplier runs all parts at the top limit, RSS gives a false comfort.',
          formulas: ['T(rss) = √(T₁² + T₂² + T₃² + T₄²) | T(rss) = statistical tolerance of the gap (±); T₁, T₂… = ± tolerance of each dimension (one term per dimension)']),
      LessonSection('What to do with the result',
          'Compare the range with what the function needs.\n'
          '- Range is fine: done; write the stack-up number in the design notes.\n'
          '- Range is too wide: tighten only the one or two largest tolerances in the loop; they usually give most of the spread.\n'
          '- Still too wide: add an adjuster (shim, slotted hole, set screw) or machine the parts together as a pair.\n'
          '- Too tight to make: change the design so fewer parts are in the loop. Fewer parts in the chain is the cheapest fix of all.\n'
          'Tip: hole positions with GD&T also add to the stack. A position tolerance of Ø0.2 means the hole can move ±0.1 in any direction: use ±0.1 in the loop.'),
    ],
    stepsTitle: 'Stack-up checklist',
    steps: [
      'Name the gap and the reason it matters (fit, float, clearance, rattle).',
      'Draw the loop and list only the dimensions inside it, each with a sign.',
      'Change every tolerance to ± around a middle value before adding.',
      'Do worst case first; use RSS only for volume parts with 4+ dimensions.',
      'If the range is too wide, attack the biggest tolerances or cut the number of parts.',
    ],
    quiz: [
      QuizQuestion('Parts 10 ± 0.1, 20 ± 0.1 and 30 ± 0.2 are stacked in a row. Worst-case tolerance of the total length?', ['± 0.2', '± 0.4', '± 0.25'], 1, '0.1 + 0.1 + 0.2 = 0.4 mm.'),
      QuizQuestion('Same three parts with RSS: about…', ['± 0.24', '± 0.40', '± 0.10'], 0, '√(0.01 + 0.01 + 0.04) = √0.06 ≈ 0.245 mm.'),
      QuizQuestion('When is worst case the right choice?', ['Large volume, stable process', 'Safety parts or only 2–3 dimensions in the chain', 'Never'], 1, 'Worst case guarantees every assembly fits; RSS is a statistical bet.'),
      QuizQuestion('The cheapest way to make a stack-up tighter is usually…', ['Tighten every tolerance', 'Fewer parts in the loop', 'Use RSS instead'], 1, 'Each part removed from the loop removes its whole tolerance.'),
    ],
  ),

  // ------------------------------------------------------------------ md-12
  Lesson(
    moduleId: 'md-12',
    title: 'Strength checks a design engineer does',
    intro: 'You do not need a big simulation for most parts. A few hand checks — done in the right order — catch almost every weak design: '
        'follow the load, find the highest stress, compare with what the material can take, and check that it does not bend or buckle too much.',
    sections: [
      LessonSection('Follow the load path first',
          'Before any formula, trace how the force travels from where it is applied to the ground: through which parts, joints, bolts and welds.\n'
          '- Every part and joint on that path must be checked; parts off the path carry nothing.\n'
          '- A short, straight load path is strong and stiff. A path that goes around corners puts parts in bending.\n'
          '- Look for the weakest link: often a bolt, a weld or a thin neck, not the big plate.\n'
          'Memory aid: "Where does the force go?" is the first question of every design review.',
          diagram: 'load-types'),
      LessonSection('Stress in the three basic loads',
          'Tension or compression: the force spreads over the cross-section. Bending: the outer fibres carry the most stress, the middle carries none. '
          'Twisting (torsion): the outside of a shaft carries the most shear.\n'
          'Worked example: a 20 × 40 mm steel bar is a cantilever, 300 mm long, with 1,000 N on the end, the 40 mm side vertical.\n'
          'M = 1,000 × 300 = 300,000 N·mm. Z = b h² / 6 = 20 × 40² / 6 = 5,333 mm³. σ = 300,000 / 5,333 = 56 MPa.\n'
          'Answer: 56 MPa against about 235 MPa yield for mild steel, so a safety factor of about 4.',
          formulas: [
            'σ = F / A | σ = tensile or compressive stress (MPa); F = force (N); A = cross-section area (mm²)',
            'σ(b) = M / Z | σ(b) = bending stress (MPa); M = bending moment (N·mm); Z = section modulus (mm³), b·h²/6 for a rectangle, π·d³/32 for a round bar',
            'τ = T / Zp | τ = torsional shear stress (MPa); T = torque (N·mm); Zp = polar section modulus (mm³), π·d³/16 for a round shaft',
          ]),
      LessonSection('Combined stress (von Mises)',
          'A shaft is usually bent and twisted at the same time. You cannot just compare each stress alone. '
          'For steel and other ductile metals, combine them into one "equivalent" stress and compare that with the yield strength.\n'
          'Worked example: a shaft has 60 MPa bending stress and 40 MPa torsional shear at the same point.\n'
          'σ(eq) = √(60² + 3 × 40²) = √(3,600 + 4,800) = √8,400 = 92 MPa.\n'
          'Answer: with C45 steel (yield about 370 MPa) the safety factor is 370 / 92 = 4.0.',
          formulas: ['σ(eq) = √(σ² + 3τ²) | σ(eq) = von Mises equivalent stress (MPa); σ = normal stress from bending and tension (MPa); τ = shear stress from torsion (MPa)']),
      LessonSection('Notches and fatigue',
          'A sudden change of shape — a shoulder, a keyway, a groove, a hole — raises the local stress. This factor is called Kt (stress concentration factor): '
          'a sharp shoulder can have Kt of 2.5 to 3, a well-rounded one about 1.5.\n'
          'Under a steady load a ductile part simply yields a little at the notch. But under a load that changes again and again (a rotating shaft, a vibrating bracket), '
          'cracks start at that notch and grow a little every cycle. This is fatigue, and it causes most broken machine parts.\n'
          'Rules that prevent fatigue:\n'
          '- use the biggest fillet radius you can at every shoulder (at least r = 0.1 × d where possible)\n'
          '- never put a notch (groove, keyway end, weld toe, hole) where the bending stress is highest\n'
          '- keep the changing stress well below about one third of the tensile strength for steel parts\n'
          '- smooth surfaces last longer than rough ones'),
      LessonSection('Stiffness and buckling',
          'A part can be strong enough and still fail its job because it bends too much (a sagging guide rail, a shaking bracket). '
          'Check the deflection, not only the stress.\n'
          'A long thin part in compression can also suddenly bow sideways at a load far below its crushing strength: this is buckling.\n'
          'Worked example: a Ø20 mm steel rod, 500 mm long, pinned at both ends. I = π × 20⁴ / 64 = 7,854 mm⁴.\n'
          'F(cr) = π² × 210,000 × 7,854 / 500² = 65,100 N ≈ 65 kN.\n'
          'Answer: it buckles at about 65 kN. Use a safety factor of 3 or more on buckling, so design for no more than about 20 kN. '
          'Doubling the length cuts this to one quarter.',
          formulas: [
            'δ = F × L³ / (3 × E × I) | δ = tip deflection of a cantilever (mm); F = end load (N); L = length (mm); E = Young modulus (MPa), 210,000 for steel; I = second moment of area (mm⁴)',
            'F(cr) = π² × E × I / (K × L)² | F(cr) = buckling load (N); K = end factor: 1 pinned–pinned, 2 fixed–free, 0.7 fixed–pinned, 0.5 fixed–fixed; L = length (mm)',
          ]),
      LessonSection('Safety factor and margin',
          'Safety factor (FoS) = what the part can take ÷ what it actually sees. Margin of safety = FoS − 1: a margin above 0 means it passes.\n'
          '| Situation | Typical FoS on yield |\n'
          '| Loads well known, steady, good material data | 1.5 – 2 |\n'
          '| Normal machine parts | 2 – 3 |\n'
          '| Shock loads, unknown loads, people at risk | 3 – 5 or more |\n'
          '| Buckling | 3 or more |\n'
          'Rule of thumb: a hand check that gives FoS below 1.5 needs a closer look (better load data, FEA or a test) before release.',
          formulas: ['FoS = strength / stress | FoS = factor of safety; strength = yield (or fatigue) strength of the material (MPa); stress = highest working stress (MPa)']),
    ],
    stepsTitle: 'Order of a hand strength check',
    steps: [
      'Sketch the free-body diagram and the load path.',
      'Find the worst section: biggest moment, smallest area, a notch.',
      'Calculate the stress there (combine bending and torsion with von Mises).',
      'Compare with yield for steady loads, with fatigue strength for changing loads.',
      'Check deflection and buckling, then write down the safety factor.',
    ],
    quiz: [
      QuizQuestion('Bending stress 80 MPa and torsional shear 0 MPa. Von Mises stress?', ['80 MPa', '139 MPa', '0 MPa'], 0, 'With τ = 0 the formula gives √(80²) = 80 MPa.'),
      QuizQuestion('Most broken machine parts fail by…', ['Overload on the first day', 'Fatigue starting at a notch', 'Buckling'], 1, 'Repeated stress grows a crack from a notch a little each cycle.'),
      QuizQuestion('A pinned column is made twice as long. Its buckling load becomes…', ['Half', 'One quarter', 'The same'], 1, 'F(cr) depends on 1/L², so twice the length gives one quarter.'),
      QuizQuestion('FoS = 1.2 on a shock-loaded part near people. You should…', ['Release it', 'Redesign or verify before release', 'Paint it red'], 1, 'Shock loads and people at risk call for FoS of 3 or more.'),
    ],
  ),

  // ------------------------------------------------------------------ md-13
  Lesson(
    moduleId: 'md-13',
    title: 'Bolted and welded joints',
    intro: 'Joints are where most machines come apart. A bolt works by being stretched like a stiff spring, clamping the parts so hard that they cannot slide. '
        'A weld works only if it is big enough and placed where the load can reach it.',
    sections: [
      LessonSection('How a bolt really works: preload',
          'When you tighten a bolt it stretches a tiny amount and pulls the parts together. That clamping force is called preload.\n'
          '- The parts are held by friction between them, not by the bolt shank touching the hole.\n'
          '- As long as the clamping force is bigger than the load trying to open the joint, the bolt hardly feels the changing load. This is why a well-tightened bolt does not fail in fatigue.\n'
          '- A loose bolt lets the joint slide and open a little on every cycle; then the bolt bends, loosens further and breaks.\n'
          'Golden rule: most bolt failures are caused by too little preload, not by a bolt that is too small.'),
      LessonSection('Tightening torque',
          'Preload is set by the torque on the spanner. Most of that torque is lost to friction under the head and in the thread, so the friction (the "K" factor) matters a lot: '
          'oil on the thread can give 30–40% more preload for the same torque.\n'
          'Worked example: M8, grade 8.8, dry steel. Stress area 36.6 mm², proof stress 580 MPa. Aim for 75% of proof: F = 0.75 × 580 × 36.6 ≈ 15,900 N.\n'
          'T = 0.2 × 15,900 × 8 = 25,400 N·mm ≈ 25 N·m.\n'
          '| Size (8.8, dry, K ≈ 0.2) | Preload ≈ | Torque ≈ |\n'
          '| M6 | 8.7 kN | 10 N·m |\n'
          '| M8 | 15.9 kN | 25 N·m |\n'
          '| M10 | 25 kN | 50 N·m |\n'
          '| M12 | 37 kN | 88 N·m |\n'
          'Note: always use the torque from the fastener supplier or your company standard if one exists; this table is a starting point.',
          formulas: ['T = K × F × d | T = tightening torque (N·mm); K = nut factor, about 0.2 dry and 0.15 oiled; F = preload wanted (N); d = nominal bolt diameter (mm)']),
      LessonSection('Thread engagement and locking',
          'A tapped hole in a softer material needs more thread length so that the internal thread does not strip before the bolt breaks.\n'
          '| Tapped into | Minimum engagement |\n'
          '| Steel | 1 × d |\n'
          '| Cast iron | 1.5 × d |\n'
          '| Aluminium | 2 × d |\n'
          '| Soft aluminium, plastics with inserts | 2.5 × d or a threaded insert |\n'
          'Keeping bolts tight under vibration, best first:\n'
          '1. Correct preload and long, slim bolts (they keep their stretch).\n'
          '2. Wedge-locking washer pairs, or a liquid thread-locker (medium strength if it must come apart).\n'
          '3. Prevailing-torque nuts (nylon insert or all-metal).\n'
          'Plain spring (split) washers do very little in a vibrating joint; do not rely on them.'),
      LessonSection('Shear joints: friction or fit',
          'When a load tries to slide two plates past each other you have two choices:\n'
          '- Friction joint: the bolts only clamp; friction carries the load. Needed force per bolt = load ÷ (number of bolts × friction coefficient), so with μ = 0.2 the clamp must be 5 times the shear load. '
          'Clearance holes are fine.\n'
          '- Fitted joint: dowel pins or fitted bolts carry the shear by bearing on the hole. Use when position must be exact or loads are large.\n'
          'Tip: for parts that must go back in the same place after service, use two dowel pins for position and bolts for clamping. Never ask a bolt in a clearance hole to locate a part.'),
      LessonSection('Fillet weld size',
          'A fillet weld is a triangle in section. It breaks through its thinnest part, the throat, which is about 0.7 of the leg length.\n'
          'For mild steel under a steady load a safe working shear stress in the throat is about 100 MPa, so the weld carries about 100 N for each mm² of throat area.\n'
          'Worked example: a bracket is welded with two fillet welds, each 50 mm long, throat a = 4 mm (leg about 6 mm).\n'
          'F = 100 × 4 × (2 × 50) = 40,000 N = 40 kN.\n'
          'Rules:\n'
          '- weld size about the thickness of the thinner plate is usually enough; a bigger weld adds heat, distortion and cost\n'
          '- put welds where the load path goes, and away from the point of highest bending stress where possible\n'
          '- under changing loads the weld toe is a notch: grind it smooth or move the weld',
          diagram: 'weld-joints',
          formulas: [
            'a = 0.7 × z | a = throat thickness of a fillet weld (mm); z = leg length (mm)',
            'F = τ × a × L | F = safe load of the weld (N); τ = allowed shear stress in the throat (MPa), about 100 for mild steel, steady load; a = throat (mm); L = total weld length (mm)',
          ]),
    ],
    stepsTitle: 'Joint checklist',
    steps: [
      'Is the joint loaded in tension, shear or both? Draw it.',
      'Does the clamp force beat the separating and sliding loads with margin?',
      'Is the torque written on the drawing or assembly instruction?',
      'Enough thread engagement for the material of the tapped part?',
      'Will it vibrate? Choose a real locking method.',
      'Welds: right size, on the load path, toes away from high stress?',
    ],
    quiz: [
      QuizQuestion('Main reason bolted joints fail in service:', ['Bolt too small', 'Too little preload', 'Wrong colour of plating'], 1, 'Without enough clamp the joint slips and the bolt sees every load cycle.'),
      QuizQuestion('M10 8.8 bolt, K = 0.2, preload 25 kN. Torque?', ['5 N·m', '50 N·m', '500 N·m'], 1, '0.2 × 25,000 × 10 = 50,000 N·mm = 50 N·m.'),
      QuizQuestion('Minimum engagement for a bolt in a tapped aluminium plate:', ['0.5 × d', '1 × d', '2 × d'], 2, 'Aluminium threads are weaker than the steel bolt, so about twice the diameter.'),
      QuizQuestion('Fillet weld throat for a 10 mm leg:', ['7 mm', '10 mm', '14 mm'], 0, 'Throat ≈ 0.7 × leg = 7 mm.'),
    ],
  ),

  // ------------------------------------------------------------------ md-14
  Lesson(
    moduleId: 'md-14',
    title: 'Why parts fail: reading a broken part',
    intro: 'A broken part tells a story. Its fracture face shows whether it failed at once from overload, slowly from fatigue, or because the material was brittle. '
        'Reading that story tells you what to change so it does not happen again.',
    sections: [
      LessonSection('Three kinds of fracture face',
          '| Kind | What you see | What it means |\n'
          '| Ductile overload | Necked, stretched, dull and fibrous; cup-and-cone on a round bar | The load was simply too big for a tough material |\n'
          '| Brittle overload | Flat, shiny or grainy, little bending; V-shaped ridges point back to the start | Hard or cold material, or a sharp notch, broke at once |\n'
          '| Fatigue | Smooth area with curved "beach marks", then a small rough area where it finally tore | A crack grew slowly over many load cycles |\n'
          'Tip: in a fatigue break, the smooth part is the slow crack and the rough part is the last bit of metal that gave way. '
          'A big smooth area and a small rough area means the load was low but cycled many times.'),
      LessonSection('Reading a fatigue break',
          'Beach marks are curved lines, like rings in a pond, centred on the origin where the crack started. Look there for the cause: a sharp corner, a tool mark, a keyway end, a weld toe, a rust pit.\n'
          '- One origin: one local stress raiser; fix that notch.\n'
          '- Many origins along an edge (small steps called ratchet marks): the stress over the whole surface was too high; make the section bigger or the load smaller.\n'
          '- On a twisted shaft a fatigue crack often runs at 45° along the length.\n'
          'Answer to most fatigue failures: a bigger radius, a smoother surface, or a lower changing stress, not a stronger material.'),
      LessonSection('Galvanic corrosion',
          'When two different metals touch in the presence of water (even humid air), they form a small battery. The more "active" metal is eaten away.\n'
          'From most active (corrodes) to most noble (protected):\n'
          'magnesium → zinc → aluminium → carbon steel → cast iron → stainless steel (passive) → copper, brass → graphite.\n'
          'Rules:\n'
          '- The further apart two metals are in the list, the worse the attack.\n'
          '- A small active part on a large noble part is the worst case: aluminium rivets in a stainless sheet fail fast.\n'
          '- A large active part with small noble fasteners is acceptable: stainless screws in an aluminium plate, ideally with insulating washers or paste.\n'
          '- Keep water out, insulate the two metals, or coat the noble one.'),
      LessonSection('Other corrosion traps',
          '- Crevice corrosion: inside narrow gaps (under washers, overlapping sheets) where water sits and oxygen cannot reach. Seal or open up the gap.\n'
          '- Stress corrosion cracking: a tensile stress plus a particular chemical plus a sensitive material, for example austenitic stainless steel in warm water with chlorides. Cracks appear with almost no rust.\n'
          '- Hydrogen embrittlement: very strong steel parts (bolts of grade 10.9 and 12.9, springs, hardened parts) can absorb hydrogen during acid cleaning and electroplating, then crack days later under load. '
          'Plated high-strength parts must be baked soon after plating, or use a different coating such as zinc flake.'),
      LessonSection('Wear',
          '| Type | Cause | Cure |\n'
          '| Abrasive | Hard particles or a harder surface scratch the softer one | Harder surface, seals to keep dirt out, filtering |\n'
          '| Adhesive (galling) | Similar metals rub without lubricant and weld together locally | Lubricate, use different materials, coatings |\n'
          '| Fretting | Tiny back-and-forth slip between clamped parts; red-brown powder on steel | Stop the slip: more clamp, fewer gaps |\n'
          '| Pitting (surface fatigue) | Repeated rolling contact stress in bearings and gears | Correct size and lubrication, clean oil |\n'
          '| Erosion | Fast fluid or particles hitting a surface | Lower velocity, harder or rubber-lined surface |'),
    ],
    stepsTitle: 'When a part breaks',
    steps: [
      'Keep both halves. Do not fit the faces back together (it damages the marks).',
      'Photograph the faces before cleaning; note where and when it broke.',
      'Decide: ductile, brittle or fatigue. Find the origin.',
      'Look for the cause at the origin: notch, tool mark, corrosion pit, weld.',
      'Fix the cause in the design or process, not just the material grade.',
    ],
    quiz: [
      QuizQuestion('Curved beach marks on a fracture face show…', ['Ductile overload', 'Fatigue', 'Galvanic corrosion'], 1, 'They are the stops and starts of a crack growing over many cycles.'),
      QuizQuestion('Which pair is the worst for galvanic corrosion?', ['Stainless screws in an aluminium plate', 'Aluminium rivets in a stainless sheet', 'Steel bolts in a steel plate'], 1, 'A small active part (aluminium) on a big noble part is attacked fastest.'),
      QuizQuestion('A zinc-plated 12.9 bolt cracks two days after fitting. Likely cause:', ['Hydrogen embrittlement', 'Abrasive wear', 'Buckling'], 0, 'High-strength steel plus plating without baking.'),
      QuizQuestion('Red-brown powder between two clamped steel plates means…', ['Fretting', 'Erosion', 'Galling'], 0, 'Tiny slips between clamped faces grind out iron oxide powder.'),
    ],
  ),

  // ------------------------------------------------------------------ md-15
  Lesson(
    moduleId: 'md-15',
    title: 'Vibration basics for machine design',
    intro: 'Every part with mass and springiness has a frequency at which it likes to shake: its natural frequency. '
        'If a motor, a fan or a moving axis pushes it at that frequency, the shaking grows very large. Design keeps these two apart.',
    sections: [
      LessonSection('Natural frequency',
          'Think of a mass on a spring. A stiffer spring makes it shake faster; a heavier mass makes it slower.\n'
          'A handy shortcut: put the part under its own weight and see how much it sags (the static deflection). The less it sags, the higher its natural frequency.\n'
          'Worked example: a motor on rubber mounts sinks 2 mm under its weight. fn ≈ 15.8 / √2 = 11 Hz (about 670 per minute).',
          formulas: [
            'fn = (1 / 2π) × √(k / m) | fn = natural frequency (Hz); k = stiffness (N/m); m = mass (kg)',
            'fn ≈ 15.8 / √δ | fn = natural frequency (Hz); δ = static deflection under the weight of the part (mm)',
          ]),
      LessonSection('Resonance and how to avoid it',
          'Resonance happens when the forcing frequency (for example the running speed of a motor, 1,450 rpm = 24 Hz) is close to the natural frequency. '
          'Small forces then make big movement, noise and cracks.\n'
          'Rules:\n'
          '- keep the natural frequency at least 20–30% away from every running speed and its double\n'
          '- for frames and brackets, make them stiff so their natural frequency is well above the running speed\n'
          '- if a machine must run up through a resonance, pass through it quickly'),
      LessonSection('Isolation mounts',
          'To stop a vibrating machine from shaking the floor (or a sensitive instrument from the floor), put it on soft mounts. '
          'The mounts only help when the natural frequency on the mounts is well below the forcing frequency.\n'
          '| Forcing ÷ natural frequency | Result |\n'
          '| Below 1.4 | Mounts make it worse |\n'
          '| About 1 | Resonance: very bad |\n'
          '| 3 | About 88% of the vibration is blocked |\n'
          '| 5 | About 96% is blocked |\n'
          'Worked example: the motor above runs at 24 Hz on mounts at 11 Hz: ratio 2.2, only fair. Softer mounts sinking 6 mm give fn ≈ 6.4 Hz, ratio 3.7: good.',
          formulas: ['TR = 1 / (r² − 1) | TR = fraction of vibration passed to the floor (no damping); r = forcing frequency ÷ natural frequency (must be above √2)']),
      LessonSection('Reading a vibration problem',
          'Maintenance teams measure vibration and look at which frequency is strong compared with the running speed (1× = once per revolution).\n'
          '| Strong at | Likely cause |\n'
          '| 1× running speed, radial | Unbalance |\n'
          '| 2× running speed, also axial | Misalignment of shafts |\n'
          '| Many multiples of running speed | Looseness (loose bolts, worn fits) |\n'
          '| High, non-whole multiples | Rolling bearing damage |\n'
          '| Tooth count × speed | Gear mesh problems |'),
      LessonSection('Balancing rotors',
          'An unbalanced rotor has its centre of mass slightly off its axis. The force grows with the square of speed, so fast parts need better balance.\n'
          'Balance quality grades: G 6.3 for general machines, fans and pumps; G 2.5 for motors, spindles and machine tools.\n'
          'Worked example: a 10 kg rotor at 1,500 rpm, grade G 6.3. e = 9,549 × 6.3 / 1,500 = 40 µm. Allowed unbalance = 10,000 g × 0.040 mm = 400 g·mm, '
          'for example 4 g at 100 mm radius.',
          formulas: ['e = 9549 × G / n | e = allowed offset of the centre of mass (µm); G = balance grade (mm/s), e.g. 6.3 or 2.5; n = speed (rpm)']),
    ],
    stepsTitle: 'Vibration design check',
    steps: [
      'List every running speed (motors, fans, gears) in Hz.',
      'Estimate the natural frequency of frames, brackets and mounts.',
      'Keep them 20–30% apart; stiffen or add mass if not.',
      'Isolate with mounts only if the ratio is 3 or more.',
      'Ask for a balance grade on drawings of fast rotating parts.',
    ],
    quiz: [
      QuizQuestion('A part sags 1 mm under its weight. Natural frequency about:', ['1.6 Hz', '16 Hz', '160 Hz'], 1, '15.8 / √1 ≈ 16 Hz.'),
      QuizQuestion('Mounts reduce vibration only when forcing ÷ natural frequency is…', ['Below 1', 'About 1', 'Above about 1.4, best 3 or more'], 2, 'Below √2 the mounts amplify; near 1 is resonance.'),
      QuizQuestion('Strong vibration at 2× running speed with a big axial reading suggests…', ['Unbalance', 'Misalignment', 'Bearing damage'], 1, 'Misalignment shows at twice running speed and in the axial direction.'),
    ],
  ),

  // ------------------------------------------------------------------ md-16
  Lesson(
    moduleId: 'md-16',
    title: 'Design review, DFMEA and release',
    intro: 'A design is not finished when the CAD looks good. Before release the team reviews it, lists what could go wrong, plans the tests that prove it works '
        'and controls every later change. This is how companies stop the same mistakes from reaching the customer.',
    sections: [
      LessonSection('The design review',
          'A design review is a meeting where people who did not draw the part check it: another designer, someone from production, quality, purchase and service.\n'
          'Good reviews:\n'
          '- happen at more than one stage: concept, detailed design, before release\n'
          '- use a written checklist so nothing depends on memory\n'
          '- end with a list of actions, each with an owner and a date\n'
          'Tip: bring the stack-ups, strength checks and the BOM, not only the 3D model.'),
      LessonSection('DFMEA in plain words',
          'DFMEA (Design Failure Mode and Effects Analysis) is a table where, for each function, the team asks: how could the design fail, what would happen, why, and what stops it.\n'
          '| Column | Example: belt conveyor roller |\n'
          '| Function | Carry the belt at 1 m/s |\n'
          '| Failure mode | Roller bearing seizes |\n'
          '| Effect | Belt burns, line stops |\n'
          '| Cause | Dust enters bearing |\n'
          '| Prevention | Sealed 2RS bearing chosen |\n'
          '| Detection | Dust test on prototype |\n'
          'Each line is scored 1–10 for Severity (how bad), Occurrence (how likely) and Detection (how likely we are to miss it before release). '
          'Fix the high-severity lines first, whatever their other scores.',
          formulas: ['RPN = S × O × D | RPN = risk priority number (1–1,000); S = severity; O = occurrence; D = detection, each scored 1–10']),
      LessonSection('Test plan (DVP&R)',
          'DVP&R (Design Verification Plan and Report) lists every requirement and the test that proves it: what is tested, how, how many samples, the pass rule, and the result.\n'
          'Example lines: "Lifts 50 kg for 100,000 cycles without cracks", "Runs 8 h at 45 °C ambient", "Guard withstands a 1 kg impact".\n'
          'Rule: every high-severity line in the DFMEA must point to a test or a calculation in the DVP&R.'),
      LessonSection('Common drawing mistakes',
          'Check every drawing for these before it leaves you:\n'
          '- a dimension missing, or the same feature dimensioned twice\n'
          '- tolerances tighter than the function needs\n'
          '- no datums, or datums the workshop cannot hold or measure from\n'
          '- material, heat treatment or finish not written\n'
          '- surface finish missing on fits, seal faces and sliding surfaces\n'
          '- sharp inside corners that no cutter can make\n'
          '- thread callouts without depth or class\n'
          '- the wrong or an old revision letter\n'
          '- a note that says "see model" with no model attached'),
      LessonSection('Release and engineering changes',
          'Release means the drawing is approved and the shop and suppliers may use it. After that, nothing changes quietly.\n'
          '1. Someone raises an engineering change request (ECR): what, why, and which parts are affected.\n'
          '2. The team checks the effect on stock, parts at suppliers, spares, tooling and cost.\n'
          '3. The approved change (ECO / ECN) updates the drawing and the revision letter (A → B) with a short note of what changed.\n'
          '4. Everyone using the old revision is told, and old stock is used, reworked or scrapped as decided.\n'
          'Remember: a part that changes form, fit or function needs a new part number, not just a new revision.'),
    ],
    stepsTitle: 'Before you press release',
    steps: [
      'Design review held, actions closed.',
      'DFMEA updated; every severity 9–10 line has a control.',
      'DVP&R tests passed or calculations attached.',
      'Drawing checked against the mistakes list.',
      'BOM, revision letter and change note correct.',
    ],
    quiz: [
      QuizQuestion('In a DFMEA, which line do you fix first?', ['The one with the highest detection score', 'The one with the highest severity', 'The last line'], 1, 'High-severity failures (safety, law) come first.'),
      QuizQuestion('S = 8, O = 3, D = 4. RPN?', ['15', '96', '120'], 1, '8 × 3 × 4 = 96.'),
      QuizQuestion('A hole moves so the part no longer fits the old assembly. You should…', ['Change the revision letter only', 'Give a new part number', 'Change nothing'], 1, 'A change in form, fit or function needs a new part number.'),
    ],
  ),
];
