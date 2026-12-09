import 'package:material_ui/material_ui.dart';

import '../theme.dart';

/// Shows a formula the way a textbook prints it: italic serif letters, stacked fractions for ÷ and ½,
/// a real root sign, word subscripts (F(moving) → F with "moving" below), and no × between letters (m × a → ma).
///
/// Input is the plain formula text used in the lessons, for example `s = u × t + ½ × a × t²`.
/// If the text cannot be read as a formula, it is shown as plain text instead (see [MathText.tryParse]).
class MathText extends StatelessWidget {
  const MathText(this.text, {super.key, this.size = 21, this.color = AppColors.ink, this.fallbackStyle});
  final String text;
  final double size;
  final Color color;

  /// Style for the plain-text fallback.
  final TextStyle? fallbackStyle;

  /// The formula as pieces split at its top-level relations (=, ≈, ≤ …), or null if it cannot be parsed.
  static List<MNode>? tryParse(String text) {
    try {
      final pieces = _Parser(text).parse();
      // A sentence such as "Slides by itself when tan θ > μ" reads better as plain text.
      if (pieces.any(_hasSentence)) return null;
      return pieces;
    } on FormatException {
      return null;
    }
  }

  static bool _hasSentence(MNode n) => switch (n) {
        MAtom a => a.word && a.text.split(' ').length >= 3,
        MSeq s => s.items.any(_hasSentence),
        _ => false,
      };

  @override
  Widget build(BuildContext context) {
    final pieces = tryParse(text);
    if (pieces == null) {
      return Text(text, style: fallbackStyle ?? TextStyle(fontSize: size * 0.85, fontWeight: FontWeight.w700, color: color));
    }
    final r = _Renderer(color);
    return LayoutBuilder(builder: (context, c) {
      return Wrap(
        crossAxisAlignment: WrapCrossAlignment.center,
        runSpacing: 6,
        children: [
          for (final p in pieces)
            ConstrainedBox(
              constraints: BoxConstraints(maxWidth: c.maxWidth.isFinite ? c.maxWidth : double.infinity),
              child: FittedBox(fit: BoxFit.scaleDown, alignment: Alignment.centerLeft, child: r.build(p, size)),
            ),
        ],
      );
    });
  }
}

// ------------------------------------------------------------------------------------------------ tree

sealed class MNode {}

/// A run of text: a variable (italic), a number, a word or an operator (upright).
class MAtom extends MNode {
  MAtom(this.text, {this.italic = false, this.op = false, this.word = false});
  String text;
  final bool italic;
  final bool op;
  final bool word;
}

class MSeq extends MNode {
  MSeq(this.items);
  final List<MNode> items;
}

class MFrac extends MNode {
  MFrac(this.num, this.den);
  final MNode num;
  final MNode den;
}

class MSqrt extends MNode {
  MSqrt(this.child);
  final MNode child;
}

class MParen extends MNode {
  MParen(this.child);
  final MNode child;
  String sup = '';
}

class MSub extends MNode {
  MSub(this.base, this.sub, {this.italicSub = false});
  final MNode base;
  final String sub;
  final bool italicSub;
}

class MSup extends MNode {
  MSup(this.base, this.sup);
  final MNode base;
  final MNode sup;
}

/// A thin gap that stands for multiplication between two factors.
class MGap extends MNode {
  MGap(this.space);
  final bool space;
}

// ------------------------------------------------------------------------------------------------ tokens

enum _T { num, ident, op, rel, open, close, supRun, subRun, frac, root, caret, comma, end }

class _Tok {
  _Tok(this.type, this.text, this.spaceBefore);
  final _T type;
  final String text;
  final bool spaceBefore;
  @override
  String toString() => '$type:$text';
}

const _sups = '⁰¹²³⁴⁵⁶⁷⁸⁹⁻';
const _subs = '₀₁₂₃₄₅₆₇₈₉';
const _fracs = {'½': ('1', '2'), '⅓': ('1', '3'), '¼': ('1', '4'), '¾': ('3', '4'), '⅖': ('2', '5')};
const _rels = {'=', '≈', '≤', '≥', '<', '>', '∝', '⇔'};
const _ops = {'+', '−', '-', '×', '÷', '/', '·', '%', '…', '°'};
const _funcs = {'sin', 'cos', 'tan', 'ln', 'log', 'exp'};

bool _isLetter(int c) =>
    (c >= 0x41 && c <= 0x5A) || (c >= 0x61 && c <= 0x7A) || (c >= 0x391 && c <= 0x3C9) || c == 0x304 || c == 0x3D5;

List<_Tok> _tokenize(String s) {
  final out = <_Tok>[];
  var i = 0;
  var space = false;
  while (i < s.length) {
    final ch = s[i];
    final c = s.codeUnitAt(i);
    if (ch == ' ') {
      space = true;
      i++;
      continue;
    }
    _Tok tok;
    if (RegExp(r'[0-9]').hasMatch(ch)) {
      var j = i;
      while (j < s.length && RegExp(r'[0-9.]').hasMatch(s[j])) {
        j++;
      }
      // "60 000": a space followed by exactly three digits is a thousands separator, not a new term.
      bool isDigit(int k) => k < s.length && RegExp(r'[0-9]').hasMatch(s[k]);
      while (j < s.length && s[j] == ' ' && isDigit(j + 1) && isDigit(j + 2) && isDigit(j + 3) && !isDigit(j + 4) &&
          (j + 4 >= s.length || s[j + 4] != '.')) {
        j += 4;
      }
      if (s[j - 1] == '.') j--;
      tok = _Tok(_T.num, s.substring(i, j).replaceAll(' ', ' '), space);
      i = j;
    } else if (_isLetter(c)) {
      var j = i;
      while (j < s.length && _isLetter(s.codeUnitAt(j))) {
        j++;
      }
      tok = _Tok(_T.ident, s.substring(i, j), space);
      i = j;
    } else if (_sups.contains(ch)) {
      var j = i;
      while (j < s.length && _sups.contains(s[j])) {
        j++;
      }
      tok = _Tok(_T.supRun, s.substring(i, j), space);
      i = j;
    } else if (_subs.contains(ch)) {
      var j = i;
      while (j < s.length && _subs.contains(s[j])) {
        j++;
      }
      tok = _Tok(_T.subRun, s.substring(i, j), space);
      i = j;
    } else if (_fracs.containsKey(ch)) {
      tok = _Tok(_T.frac, ch, space);
      i++;
    } else if (_rels.contains(ch)) {
      tok = _Tok(_T.rel, ch, space);
      i++;
    } else if (_ops.contains(ch)) {
      tok = _Tok(_T.op, ch, space);
      i++;
    } else if (ch == '(') {
      tok = _Tok(_T.open, ch, space);
      i++;
    } else if (ch == ')') {
      tok = _Tok(_T.close, ch, space);
      i++;
    } else if (ch == '√') {
      tok = _Tok(_T.root, ch, space);
      i++;
    } else if (ch == '^') {
      tok = _Tok(_T.caret, ch, space);
      i++;
    } else if (ch == ',') {
      tok = _Tok(_T.comma, ch, space);
      i++;
    } else {
      throw FormatException('unexpected "$ch"');
    }
    out.add(tok);
    space = false;
  }
  out.add(_Tok(_T.end, '', space));
  return out;
}

// ------------------------------------------------------------------------------------------------ parser

class _Parser {
  _Parser(this.src)
      : toks = _tokenize(src),
        unitMode = RegExp(r'^[0-9]').hasMatch(src.trim());
  final String src;
  final List<_Tok> toks;

  /// A unit conversion such as "1 kN = 1000 N": every letter is a unit, so upright.
  final bool unitMode;
  var p = 0;

  _Tok get t => toks[p];
  _Tok next() => toks[p++];

  List<MNode> parse() {
    final pieces = <MNode>[];
    while (true) {
      pieces.add(_sum());
      if (t.type == _T.rel) {
        final r = next().text;
        pieces.add(MAtom(r == '⇔' ? '⇔' : r, op: true));
      } else if (t.type == _T.comma) {
        next();
        final last = pieces.removeLast();
        pieces.add(MSeq([last, MAtom(',', op: false)]));
      } else {
        break;
      }
    }
    if (t.type != _T.end) throw FormatException('trailing ${t.text}');
    return pieces;
  }

  MNode _rel() {
    final items = <MNode>[_sum()];
    while (t.type == _T.rel || t.type == _T.comma) {
      final r = next();
      items.add(MAtom(r.text, op: r.type == _T.rel));
      items.add(_sum());
    }
    return items.length == 1 ? items.first : MSeq(items);
  }

  MNode _sum() {
    final items = <MNode>[];
    if (t.type == _T.op && (t.text == '−' || t.text == '-')) {
      next();
      items.add(MAtom('−', op: true));
    }
    items.add(_term());
    while (t.type == _T.op && (t.text == '+' || t.text == '−' || t.text == '-')) {
      final o = next().text;
      items.add(MAtom(o == '+' ? '+' : '−', op: true));
      items.add(_term());
    }
    return items.length == 1 ? items.first : MSeq(items);
  }

  bool get _startsFactor => switch (t.type) {
        _T.num || _T.ident || _T.open || _T.frac || _T.root => true,
        _T.op => t.text == '…' || t.text == '%',
        _ => false,
      };

  MNode _term() {
    var cur = _factor();
    while (true) {
      if (t.type == _T.op && t.text == '×') {
        next();
        cur = _mul(cur, _factor());
      } else if (t.type == _T.op && t.text == '÷') {
        next();
        cur = MFrac(_strip(cur), _strip(_factor()));
      } else if (t.type == _T.op && (t.text == '/' || t.text == '·')) {
        final o = next().text;
        cur = MSeq([cur, MAtom(o == '·' ? '·' : '/'), _factor()]);
      } else if (_startsFactor) {
        cur = _mul(cur, _factor(), implicit: true);
      } else {
        return cur;
      }
    }
  }

  static bool _isWord(MNode n) => n is MAtom && n.word;
  static bool _startsDigit(MNode n) => switch (n) {
        MAtom a => RegExp(r'^[0-9]').hasMatch(a.text),
        MSeq s => s.items.isNotEmpty && _startsDigit(s.items.first),
        MSub s => _startsDigit(s.base),
        MSup s => _startsDigit(s.base),
        _ => false,
      };

  MNode _mul(MNode a, MNode b, {bool implicit = false}) {
    if (a is MParen && a.sup.isEmpty && a.child is MFrac) a = a.child;
    if (b is MParen && b.sup.isEmpty && b.child is MFrac) b = b.child;
    if (_isWord(a) && _isWord(b) && implicit) return MAtom('${(a as MAtom).text} ${(b as MAtom).text}', word: true);
    if (!implicit && _startsDigit(b)) return MSeq([a, MAtom('×', op: true), b]);
    return MSeq([a, MGap(unitMode || _isWord(a) || _isWord(b) || _startsFunc(b)), b]);
  }

  static bool _startsFunc(MNode n) => switch (n) {
        MAtom a => _funcs.contains(a.text.replaceAll(RegExp('[⁻¹]'), '')),
        MSeq s => s.items.isNotEmpty && _startsFunc(s.items.first),
        _ => false,
      };

  /// Drops brackets that only group a numerator or denominator: (u + v) ÷ 2 → a fraction with u + v on top.
  static MNode _strip(MNode n) => n is MParen && n.sup.isEmpty ? n.child : n;

  MNode _factor() {
    var a = _atom();
    while (true) {
      if (t.type == _T.supRun && !t.spaceBefore) {
        final s = next().text;
        if (a is MAtom) {
          a.text += s;
        } else if (a is MParen) {
          a.sup += s;
        } else {
          a = MSup(a, MAtom(_fromSup(s)));
        }
      } else if (t.type == _T.subRun && !t.spaceBefore) {
        final s = next().text;
        if (a is MAtom) {
          a.text += s;
        } else {
          a = MSeq([a, MAtom(s)]);
        }
      } else if (t.type == _T.caret) {
        next();
        a = MSup(a, _strip(_atom()));
      } else if (t.type == _T.op && t.text == '°' && !t.spaceBefore) {
        next();
        if (a is MAtom) a.text += '°';
      } else {
        return a;
      }
    }
  }

  static String _fromSup(String s) => s.split('').map((c) => '0123456789−'[_sups.indexOf(c)]).join();

  MNode _atom() {
    final k = next();
    switch (k.type) {
      case _T.num:
        return MAtom(k.text);
      case _T.frac:
        final (n, d) = _fracs[k.text]!;
        return MFrac(MAtom(n), MAtom(d));
      case _T.root:
        return MSqrt(_strip(_factor()));
      case _T.open:
        final inner = _rel();
        if (next().type != _T.close) throw const FormatException('missing )');
        return MParen(inner);
      case _T.op when k.text == '…' || k.text == '%':
        return MAtom(k.text);
      case _T.ident:
        return _ident(k.text);
      default:
        throw FormatException('unexpected ${k.text}');
    }
  }

  /// Is the bracket that starts here a label, such as (moving) or (load at motor), rather than a group?
  bool _labelParen() {
    if (t.type != _T.open || t.spaceBefore) return false;
    var j = p + 1;
    while (toks[j].type == _T.ident || toks[j].type == _T.num || toks[j].type == _T.comma || toks[j].type == _T.subRun) {
      j++;
    }
    return toks[j].type == _T.close && j > p + 1;
  }

  String _readLabel() {
    next(); // (
    final b = StringBuffer();
    while (t.type != _T.close) {
      final x = next();
      if (b.isNotEmpty && x.spaceBefore) b.write(' ');
      b.write(x.text);
    }
    next(); // )
    return b.toString();
  }

  MNode _ident(String s) {
    // Σ, Δ in front of a symbol: ΣFx, Δv.
    if (s.length > 1 && (s.startsWith('Σ') || s.startsWith('Δ'))) {
      return MSeq([MAtom(s[0]), _ident(s.substring(1))]);
    }
    if (s == 'Σ') return MSeq([MAtom('Σ'), MGap(false), _factor()]);
    if (_funcs.contains(s)) {
      var name = s;
      if (t.type == _T.supRun && !t.spaceBefore) name += next().text;
      return MSeq([MAtom(name), MGap(true), _factor()]);
    }
    // dv, dt, da, ds: the d of a derivative is upright.
    if (s.length == 2 && s[0] == 'd' && 'vtasx'.contains(s[1])) {
      return MSeq([MAtom('d'), MAtom(s[1], italic: true)]);
    }
    MNode base;
    final plain = s.replaceAll('̄', '');
    if (unitMode) {
      base = MAtom(s, word: s.length > 1);
    } else if (plain.length == 1) {
      base = MAtom(s, italic: true);
    } else if (s.length == 2 && ('xy'.contains(s[1]) || const {'μk', 'μs', 'Rm', 'Re'}.contains(s))) {
      base = MSub(MAtom(s[0], italic: true), s[1], italicSub: !const {'Rm', 'Re'}.contains(s));
    } else {
      // A name in words, such as "actual stress" or "Travel per rev": keep the words together.
      var w = s;
      while (t.type == _T.ident && t.spaceBefore && t.text.length > 1 && !_funcs.contains(t.text) && toks[p + 1].type != _T.open) {
        w += ' ${next().text}';
      }
      base = MAtom(w, word: true);
    }
    if (!unitMode && _labelParen()) {
      final label = _readLabel();
      final single = label.length == 1 || (label.length == 2 && _subs.contains(label[1]));
      return MSub(base, label, italicSub: single && !const {'N'}.contains(label));
    }
    return base;
  }
}

// ------------------------------------------------------------------------------------------------ render

class _Renderer {
  _Renderer(this.color);
  final Color color;

  TextStyle _style(double size, {bool italic = false}) => TextStyle(
        fontFamily: 'serif',
        fontFamilyFallback: const ['Noto Serif', 'Roboto'],
        fontSize: size,
        height: 1.15,
        fontStyle: italic ? FontStyle.italic : FontStyle.normal,
        fontWeight: FontWeight.w400,
        color: color,
      );

  Widget _row(List<Widget> c) => Row(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.center, children: c);

  Widget build(MNode n, double size) {
    switch (n) {
      case MAtom a:
        final t = Text(a.text, style: _style(size, italic: a.italic));
        return a.op ? Padding(padding: EdgeInsets.symmetric(horizontal: size * 0.28), child: t) : t;
      case MGap g:
        return SizedBox(width: g.space ? size * 0.25 : size * 0.06);
      case MSeq s:
        return _row([for (final i in s.items) build(i, size)]);
      case MFrac f:
        final fs = size >= 17 ? size * 0.88 : size * 0.92;
        return Padding(
          padding: EdgeInsets.symmetric(horizontal: size * 0.08),
          child: IntrinsicWidth(
            child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
              Center(child: Padding(padding: const EdgeInsets.symmetric(horizontal: 2), child: build(f.num, fs))),
              Padding(
                padding: EdgeInsets.symmetric(vertical: size * 0.08),
                child: Container(height: (size / 16).clamp(1.0, 1.6), color: color),
              ),
              Center(child: Padding(padding: const EdgeInsets.symmetric(horizontal: 2), child: build(f.den, fs))),
            ]),
          ),
        );
      case MSqrt r:
        return IntrinsicHeight(
          child: Row(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            CustomPaint(size: Size(size * 0.62, 0), painter: _RootPainter(color, (size / 16).clamp(1.0, 1.6))),
            Container(
              decoration: BoxDecoration(border: Border(top: BorderSide(color: color, width: (size / 16).clamp(1.0, 1.6)))),
              padding: EdgeInsets.fromLTRB(2, size * 0.12, 2, 0),
              child: Center(widthFactor: 1, child: build(r.child, size)),
            ),
          ]),
        );
      case MParen pr:
        final tall = _tall(pr.child);
        final inner = build(pr.child, size);
        final body = tall
            ? IntrinsicHeight(
                child: Row(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                  CustomPaint(size: Size(size * 0.38, 0), painter: _ParenPainter(color, left: true)),
                  Center(widthFactor: 1, child: inner),
                  CustomPaint(size: Size(size * 0.38, 0), painter: _ParenPainter(color, left: false)),
                ]),
              )
            : _row([Text('(', style: _style(size)), inner, Text(')', style: _style(size))]);
        if (pr.sup.isEmpty) return body;
        return Row(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
          body,
          Text(pr.sup, style: _style(size)),
        ]);
      case MSub s:
        return Row(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.end, children: [
          build(s.base, size),
          Transform.translate(
            offset: Offset(size * 0.03, size * (s.sub.length > 2 ? 0.16 : 0.2)),
            child: Text(s.sub, style: _style(size * (s.sub.length > 2 ? 0.5 : 0.62), italic: s.italicSub)),
          ),
        ]);
      case MSup s:
        return Row(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
          build(s.base, size),
          Transform.translate(offset: Offset(size * 0.04, -size * 0.28), child: build(s.sup, size * 0.66)),
        ]);
    }
  }

  static bool _tall(MNode n) => switch (n) {
        MFrac _ || MSqrt _ => true,
        MSeq s => s.items.any(_tall),
        MSub s => _tall(s.base),
        MSup s => _tall(s.base),
        MParen p => _tall(p.child),
        _ => false,
      };
}

class _RootPainter extends CustomPainter {
  _RootPainter(this.color, this.stroke);
  final Color color;
  final double stroke;

  @override
  void paint(Canvas canvas, Size s) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = stroke
      ..style = PaintingStyle.stroke
      ..strokeJoin = StrokeJoin.round;
    final path = Path()
      ..moveTo(0, s.height * 0.62)
      ..lineTo(s.width * 0.22, s.height * 0.52)
      ..lineTo(s.width * 0.5, s.height)
      ..lineTo(s.width, stroke / 2);
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(_RootPainter o) => o.color != color;
}

class _ParenPainter extends CustomPainter {
  _ParenPainter(this.color, {required this.left});
  final Color color;
  final bool left;

  @override
  void paint(Canvas canvas, Size s) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = 1.3
      ..style = PaintingStyle.stroke;
    final x0 = left ? s.width * 0.8 : s.width * 0.2;
    final x1 = left ? s.width * 0.15 : s.width * 0.85;
    final path = Path()
      ..moveTo(x0, 1)
      ..quadraticBezierTo(x1, s.height / 2, x0, s.height - 1);
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(_ParenPainter o) => o.color != color;
}
