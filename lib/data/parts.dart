/// Standard parts library: what each device is, how it works, how to wire it,
/// and common makes and model numbers. Stored in Firestore `parts/{id}`.
library;

import 'part_definitions.dart';
import 'tracks.dart';
import '../l10n/lang.dart';

enum PartCategory {
  protection('Protection', 'Breakers, overloads, RCCBs, fuses', Domain.electrical),
  switching('Switching & control', 'Contactors, relays, timers, buttons', Domain.electrical),
  sensors('Sensors', 'Proximity, photo, limit, temperature, pressure', Domain.electrical),
  power('Power & drives', '24 V supplies and VFDs', Domain.electrical),
  controllers('Controllers & wiring', 'PLCs and terminal blocks', Domain.electrical),
  transmission('Power transmission', 'Gearboxes, gears, chains and belts', Domain.mechanical),
  motion('Bearings & linear motion', 'Ball bearings, linear guides, ball screws', Domain.mechanical),
  fluid('Pneumatics & hydraulics', 'Cylinders, valves, air prep, power packs', Domain.mechanical);

  const PartCategory(this._title, this._sub, this.domain);
  final String _title;
  final String _sub;
  String get title => tr(_title);
  String get sub => tr(_sub);
  final Domain domain;

  static PartCategory parse(String? s) => values.firstWhere((c) => c.name == s, orElse: () => switching);
}

/// A design formula shown on a part page: name, the formula itself and what each symbol means.
class Formula {
  const Formula(this.name, this.expr, this.where);
  final String name;
  final String expr;
  final String where;

  Map<String, dynamic> toMap() => {'name': name, 'expr': expr, 'where': where};
  factory Formula.fromMap(Map<String, dynamic> m) =>
      Formula(m['name'] as String? ?? '', m['expr'] as String? ?? '', m['where'] as String? ?? '');
}

class PartModel {
  const PartModel(this.make, this.model, this.spec);
  final String make;
  final String model;
  final String spec;

  Map<String, dynamic> toMap() => {'make': make, 'model': model, 'spec': spec};
  factory PartModel.fromMap(Map<String, dynamic> m) =>
      PartModel(m['make'] as String? ?? '', m['model'] as String? ?? '', m['spec'] as String? ?? '');
}

class Part {
  const Part({
    required this.id,
    required this.order,
    required this.category,
    required this.name,
    required this.short,
    required this.symbol,
    required this.kid,
    required this.animation,
    required this.how,
    required this.choose,
    required this.models,
    this.wiring,
    this.wiringSteps = const [],
    this.safety,
    this.formulas = const [],
    this.calc,
  });

  final String id;
  final int order;
  final PartCategory category;
  final String name;

  /// One line: what it is.
  final String short;

  /// The definition shown first on the part page: what the part is, in plain words.
  String get definition => partDefinitions[id] ?? short;

  /// Device letter used on drawings (IEC 81346), e.g. "Q", "K", "B".
  final String symbol;

  /// Explained like to a child, with an everyday comparison.
  final String kid;

  /// Key of the built-in animation (see widgets/part_animations.dart).
  final String animation;
  final List<String> how;
  final List<String> choose;
  final List<PartModel> models;
  final WiringDiagram? wiring;
  final List<String> wiringSteps;
  final String? safety;

  /// Sizing formulas ("How to calculate").
  final List<Formula> formulas;

  /// Key of a built-in calculator (see widgets/part_calcs.dart), or null.
  final String? calc;

  Map<String, dynamic> toMap() => {
        'order': order,
        'category': category.name,
        'name': name,
        'short': short,
        'symbol': symbol,
        'kid': kid,
        'animation': animation,
        'how': how,
        'choose': choose,
        'models': [for (final m in models) m.toMap()],
        'wiring': wiring?.toMap(),
        'wiringSteps': wiringSteps,
        'safety': safety,
        'formulas': [for (final f in formulas) f.toMap()],
        'calc': calc,
      };

  factory Part.fromMap(String id, Map<String, dynamic> raw) => Part._fromMap(id, localized(raw));

  factory Part._fromMap(String id, Map<String, dynamic> m) => Part(
        id: id,
        order: (m['order'] as num?)?.toInt() ?? 0,
        category: PartCategory.parse(m['category'] as String?),
        name: m['name'] as String? ?? '',
        short: m['short'] as String? ?? '',
        symbol: m['symbol'] as String? ?? '',
        kid: m['kid'] as String? ?? '',
        animation: m['animation'] as String? ?? 'none',
        how: List<String>.from(m['how'] as List? ?? const []),
        choose: List<String>.from(m['choose'] as List? ?? const []),
        models: [for (final x in (m['models'] as List? ?? const [])) PartModel.fromMap(Map<String, dynamic>.from(x as Map))],
        wiring: m['wiring'] == null ? null : WiringDiagram.fromMap(Map<String, dynamic>.from(m['wiring'] as Map)),
        wiringSteps: List<String>.from(m['wiringSteps'] as List? ?? const []),
        safety: m['safety'] as String?,
        formulas: [for (final x in (m['formulas'] as List? ?? const [])) Formula.fromMap(Map<String, dynamic>.from(x as Map))],
        calc: m['calc'] as String?,
      );
}

// ---------------------------------------------------------------------------
// Wiring diagrams as data
// ---------------------------------------------------------------------------

enum Side { top, bottom, left, right }

/// A terminal on a block edge. [o] is the distance in units from the block's
/// left edge (top/bottom sides) or top edge (left/right sides).
class WTerm {
  const WTerm(this.id, this.side, this.o, [this.label]);
  final String id;
  final Side side;
  final double o;
  final String? label;

  Map<String, dynamic> toMap() => {'id': id, 'side': side.name, 'o': o, 'label': label};
  factory WTerm.fromMap(Map<String, dynamic> m) => WTerm(
        m['id'] as String,
        Side.values.firstWhere((s) => s.name == m['side'], orElse: () => Side.top),
        (m['o'] as num).toDouble(),
        m['label'] as String?,
      );
}

enum BlockKind { supply, device, load, plc }

class WBlock {
  const WBlock(this.id, this.label, this.x, this.y, this.w, this.h, this.terms, {this.kind = BlockKind.device, this.sub});
  final String id;
  final String label;
  final String? sub;
  final double x, y, w, h;
  final List<WTerm> terms;
  final BlockKind kind;

  Map<String, dynamic> toMap() => {
        'id': id,
        'label': label,
        'sub': sub,
        'x': x,
        'y': y,
        'w': w,
        'h': h,
        'kind': kind.name,
        'terms': [for (final t in terms) t.toMap()],
      };

  factory WBlock.fromMap(Map<String, dynamic> m) => WBlock(
        m['id'] as String,
        m['label'] as String? ?? '',
        (m['x'] as num).toDouble(),
        (m['y'] as num).toDouble(),
        (m['w'] as num).toDouble(),
        (m['h'] as num).toDouble(),
        [for (final t in (m['terms'] as List? ?? const [])) WTerm.fromMap(Map<String, dynamic>.from(t as Map))],
        kind: BlockKind.values.firstWhere((k) => k.name == m['kind'], orElse: () => BlockKind.device),
        sub: m['sub'] as String?,
      );
}

/// Wire colours (IEC 60445 / common panel practice).
enum WColor {
  brown('Brown', 'L / L1 / +24 V'),
  black('Black', 'L2 / sensor signal'),
  grey('Grey', 'L3'),
  blue('Blue', 'N / 0 V'),
  pe('Green-yellow', 'Protective earth'),
  red('Red', 'AC control'),
  darkBlue('Dark blue', 'DC control'),
  white('White', 'Signal'),
  orange('Orange', 'Signal'),
  air('Air tube', 'Compressed air'),
  oil('Hydraulic hose', 'Oil under pressure');

  const WColor(this.label, this.use);
  final String label;
  final String use;
}

/// A wire between two terminals, "block.term". It leaves each terminal straight out
/// from its side, then runs at right angles. [midX] / [midY] pin the middle run.
class WWire {
  const WWire(this.from, this.to, this.color, {this.midX, this.midY, this.label});
  final String from;
  final String to;
  final WColor color;
  final double? midX;
  final double? midY;
  final String? label;

  Map<String, dynamic> toMap() =>
      {'from': from, 'to': to, 'color': color.name, 'midX': midX, 'midY': midY, 'label': label};
  factory WWire.fromMap(Map<String, dynamic> m) => WWire(
        m['from'] as String,
        m['to'] as String,
        WColor.values.firstWhere((c) => c.name == m['color'], orElse: () => WColor.black),
        midX: (m['midX'] as num?)?.toDouble(),
        midY: (m['midY'] as num?)?.toDouble(),
        label: m['label'] as String?,
      );
}

class WiringDiagram {
  const WiringDiagram({required this.title, required this.height, required this.blocks, required this.wires, this.width = 340});
  final String title;
  final double width;
  final double height;
  final List<WBlock> blocks;
  final List<WWire> wires;

  Map<String, dynamic> toMap() => {
        'title': title,
        'width': width,
        'height': height,
        'blocks': [for (final b in blocks) b.toMap()],
        'wires': [for (final w in wires) w.toMap()],
      };

  factory WiringDiagram.fromMap(Map<String, dynamic> m) => WiringDiagram(
        title: m['title'] as String? ?? '',
        width: (m['width'] as num?)?.toDouble() ?? 340,
        height: (m['height'] as num).toDouble(),
        blocks: [for (final b in (m['blocks'] as List? ?? const [])) WBlock.fromMap(Map<String, dynamic>.from(b as Map))],
        wires: [for (final w in (m['wires'] as List? ?? const [])) WWire.fromMap(Map<String, dynamic>.from(w as Map))],
      );
}
