import '../data/modules.dart';
import '../data/parts.dart';

/// What the AI must know about this app's field, so it does not pick a meaning from another industry
/// (a learner asked "BOP" and got "Balance of Plant"; here it means bought-out part).
const aiDomainRules = '''
Context: the learners work in Indian machine building: special purpose machines (SPM), assembly and test machines,
conveyors, fixtures, pneumatic and electrical automation, mechanical design in CAD (SolidWorks), and buying standard
parts from catalogues such as MISUMI, SMC, Festo, Schneider and Siemens.

Accuracy rules (most important):
- Every abbreviation and term means what it means in this field. Use the glossary below first. Only after giving that
  meaning may you add, in one short line, what it means in other industries.
- If a word or abbreviation is not in the glossary and you are not sure what it means here, ask the student where they
  saw it instead of guessing.
- Facts must be correct. If you do not know a value for certain (a part number, a catalogue value, a clause of a
  standard, a price, a tap drill for an unusual thread), say so and tell the student where to check it
  (the maker's catalogue, the IS/ISO standard). Never invent part numbers, model names, standards or numbers.
- When reference notes from the app are given with a question, they are checked and correct: follow them, use the same
  terms and numbers, and do not contradict them. Go beyond them only with facts you are sure of.
- Check every calculation once before you send it (units, decimal point, formula).

Glossary (meaning in this app):
BOP = bought-out part: a standard part bought ready-made from a supplier (motor, bearing, cylinder, sensor, MISUMI part), not made in-house. Not "balance of plant".
MFG / made part = a part manufactured to our drawing (machined, sheet metal, welded).
BOM = bill of materials. GA drawing = general arrangement drawing. SPM = special purpose machine. OEM = original equipment manufacturer.
MOC = material of construction. MS = mild steel (IS 2062). SS = stainless steel (SS 304, SS 316). EN8, EN19, EN24, EN31 = Indian/British steel grades. Al 6061 / 6063 = aluminium alloys.
SHS / RHS = square / rectangular hollow section. ISMC / ISA / ISMB = Indian standard channel / angle / I-beam.
HFS5-2020 etc. = MISUMI aluminium extrusion (series 5, 20 × 20 mm).
CNC = computer numerical control. VMC / HMC = vertical / horizontal machining centre. EDM = electrical discharge machining. CMM = coordinate measuring machine.
GD&T = geometric dimensioning and tolerancing. FCF = feature control frame. MMC / LMC = maximum / least material condition. RFS = regardless of feature size.
PCD = pitch circle diameter. CSK = countersink. CBORE = counterbore. THK = thickness. TYP = typical. EQ SP = equally spaced. Ø = diameter.
BA = bend allowance. K-factor = position of the neutral axis in a bend. DXF = 2D drawing exchange file used for laser cutting. HAZ = heat-affected zone.
LM guide = linear motion guide. FOS = factor of safety. UTS = ultimate tensile strength. HRC = Rockwell hardness (C scale).
FRL = filter, regulator, lubricator unit. DCV = directional control valve. 5/2, 3/2 = ports / positions of a valve. NC / NO = normally closed / normally open. PU tube = polyurethane air tube.
PLC = programmable logic controller. HMI = operator touch panel. VFD = variable frequency drive. DOL = direct-on-line starter. SMPS = switch-mode power supply.
MCB / MCCB = miniature / moulded case circuit breaker. MPCB = motor protection circuit breaker. RCCB = residual current circuit breaker. OLR = overload relay.
PNP / NPN = sensor output types. I/O = inputs and outputs. RTD = resistance temperature detector. PID = proportional-integral-derivative control. IP65 = ingress protection rating.
LOTO = lockout-tagout. PPE = personal protective equipment. FAT / SAT = factory / site acceptance test. ECN = engineering change note. MTC = mill test certificate. PO = purchase order. RFQ = request for quotation.''';

const _stop = {
  'the', 'and', 'for', 'are', 'was', 'what', 'why', 'how', 'when', 'which', 'who', 'this', 'that', 'with', 'from', 'into',
  'does', 'did', 'can', 'could', 'should', 'would', 'will', 'you', 'your', 'about', 'explain', 'tell', 'give', 'me', 'is',
  'of', 'to', 'in', 'on', 'a', 'an', 'it', 'its', 'be', 'do', 'my', 'we', 'our', 'or', 'as', 'at', 'by', 'if', 'so', 'not',
  'please', 'kya', 'hai', 'ka', 'ki', 'ke', 'ko', 'se', 'aur', 'kaise', 'kyu', 'kyon', 'mean', 'means', 'meaning',
  'example', 'simple', 'words', 'difference', 'between', 'use', 'used', 'using', 'make', 'some', 'all', 'one', 'two',
};

Set<String> _words(String s) {
  final out = <String>{};
  for (final w in s.toLowerCase().split(RegExp(r'[^a-z0-9&/+.-]+'))) {
    final t = w.replaceAll(RegExp(r'^[^a-z0-9]+|[^a-z0-9]+$'), '');
    if (t.length < 2 || _stop.contains(t)) continue;
    out.add(t);
    if (t.contains('-')) out.addAll(t.split('-').where((x) => x.length > 2));
    // plural → singular, so "bearings" finds "bearing"
    if (t.length > 3 && t.endsWith('s') && !t.endsWith('ss')) out.add(t.substring(0, t.length - 1));
  }
  return out;
}

class _Hit {
  _Hit(this.score, this.text);
  final double score;
  final String text;
}

/// Abbreviations a learner may type, and the words the lessons use for them.
const _expand = {
  'bop': ['bought-out', 'bought'], 'bom': ['bill', 'materials'], 'spm': ['special', 'purpose'],
  'frl': ['filter', 'regulator', 'lubricator'], 'dcv': ['valve'], 'vfd': ['drive', 'frequency'], 'dol': ['starter'],
  'gd&t': ['gd&t', 'geometric'], 'mmc': ['maximum', 'material'], 'lmc': ['least', 'material'], 'fcf': ['feature', 'frame'],
  'haz': ['heat-affected'], 'pcd': ['pitch', 'circle'], 'ba': ['bend', 'allowance'], 'shs': ['hollow', 'section'],
  'rhs': ['hollow', 'section'], 'vmc': ['machining', 'centre'], 'hmc': ['machining', 'centre'], 'fos': ['safety', 'factor'],
  'loto': ['lockout'], 'ms': ['mild', 'steel'],
};

String _cut(String s, int n) => s.length <= n ? s : '${s.substring(0, n)}…';

/// Finds the app's own lesson, "Study more" and part text that best matches [question],
/// so the AI answers from checked content. Returns '' when nothing matches well.
String groundingNotes(String question, {List<Lesson> lessons = const [], List<Part> parts = const [], int maxChars = 6000}) {
  final q = _words(question);
  if (q.isEmpty) return '';
  for (final w in q.toList()) {
    q.addAll(_expand[w] ?? const []);
  }
  final hits = <_Hit>[];

  double score(String head, String body) {
    final h = _words(head), b = _words(body);
    var s = 0.0;
    for (final w in q) {
      if (h.contains(w)) s += 3;
      if (b.contains(w)) s += 1;
    }
    return s;
  }

  for (final l in lessons) {
    final li = score(l.title, l.intro);
    if (li > 0) hits.add(_Hit(li, '[${l.title}]\n${_cut(l.intro, 800)}'));
    for (final sec in l.sections) {
      final formulas = sec.formulas.isEmpty ? '' : '\nFormulas: ${sec.formulas.join(' ; ')}';
      final s = score('${l.title} ${sec.heading}', sec.body);
      if (s > 0) hits.add(_Hit(s, '[${l.title} › ${sec.heading}]\n${_cut(sec.body, 1400)}$formulas'));
      for (final p in sec.more) {
        final ps = score('${sec.heading} ${p.heading}', p.body);
        if (ps > 0) hits.add(_Hit(ps, '[${l.title} › ${sec.heading} › ${p.heading}]\n${_cut(p.body, 1400)}'));
      }
    }
  }
  for (final p in parts) {
    final body = '${p.short}\n${p.how.join(' ')}\n${p.choose.join(' ')}';
    final s = score(p.name, body);
    if (s > 0) {
      final models = p.models.isEmpty ? '' : '\nExample models: ${p.models.map((m) => '${m.make} ${m.model} (${m.spec})').join('; ')}';
      final formulas = p.formulas.isEmpty ? '' : '\nFormulas: ${p.formulas.map((f) => '${f.name}: ${f.expr} (${f.where})').join('; ')}';
      hits.add(_Hit(s + 1, '[Part: ${p.name}]\n${_cut(body, 1400)}$models$formulas'));
    }
  }
  if (hits.isEmpty) return '';
  hits.sort((a, b) => b.score.compareTo(a.score));
  final best = hits.first.score;
  // Only matches of at least two words or one heading word, and not far below the best one.
  final keep = hits.where((h) => h.score >= 2 && h.score >= best * 0.5).take(4);
  final out = StringBuffer();
  for (final h in keep) {
    if (out.length + h.text.length > maxChars) break;
    out.writeln(h.text);
    out.writeln();
  }
  return out.toString().trim();
}

/// The message sent to the model: the question, with the matching app notes in front when there are any.
String groundedQuestion(String question, String notes) => notes.isEmpty
    ? question
    : 'Reference notes from the app (checked content; follow them):\n$notes\n\n---\nStudent question: $question';
