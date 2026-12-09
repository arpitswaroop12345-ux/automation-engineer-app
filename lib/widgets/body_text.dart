import 'package:material_ui/material_ui.dart';

import '../theme.dart';

/// Lesson text that may contain tables.
///
/// Lines that start with `|` form a table, one row per line, cells split by `|`; the first row is the header:
/// ```
/// Typical values:
/// | Surfaces | μ |
/// | Steel on steel, dry | 0.15–0.3 |
/// ```
/// Every other line is its own paragraph. `- ` lines become bullets, `1. ` lines numbered steps,
/// a short `Label:` at the start is bold, and lines starting with Example / Memory aid / Tip / Note
/// sit in a tinted box, so the text reads like a book.
class BodyText extends StatelessWidget {
  const BodyText(this.text, {super.key, this.style = const TextStyle(fontSize: 14.5, height: 1.55)});
  final String text;
  final TextStyle style;

  static bool _isRow(String l) => l.trimLeft().startsWith('|');

  static List<String> _cells(String l) {
    var t = l.trim();
    if (t.startsWith('|')) t = t.substring(1);
    if (t.endsWith('|')) t = t.substring(0, t.length - 1);
    return [for (final c in t.split('|')) c.trim()];
  }

  @override
  Widget build(BuildContext context) {
    final lines = text.split('\n');
    final blocks = <Widget>[];
    var i = 0;
    while (i < lines.length) {
      if (_isRow(lines[i])) {
        final rows = <List<String>>[];
        while (i < lines.length && _isRow(lines[i])) {
          rows.add(_cells(lines[i]));
          i++;
        }
        blocks.add(Padding(padding: const EdgeInsets.symmetric(vertical: 8), child: _table(rows)));
      } else {
        final start = i;
        while (i < lines.length && !_isRow(lines[i])) {
          i++;
        }
        for (final raw in lines.sublist(start, i)) {
          final l = raw.trim();
          if (l.isEmpty) continue;
          if (blocks.isNotEmpty) blocks.add(SizedBox(height: _gapBefore(l)));
          blocks.add(_line(l));
        }
      }
    }
    if (blocks.length == 1) return blocks.first;
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: blocks);
  }

  static final _bullet = RegExp(r'^[-•]\s+');
  static final _numbered = RegExp(r'^(\d{1,2})[.)]\s+');
  static final _callout = RegExp(r'^(Example|For example|Worked example|Memory aid|Tip|Note|Rule of thumb|Remember|Golden rule)\b', caseSensitive: false);

  static bool _isList(String l) => _bullet.hasMatch(l) || _numbered.hasMatch(l);

  // Lists sit close together; a new paragraph gets more air, like a printed book.
  double _gapBefore(String l) => _isList(l) ? 7 : 12;

  Widget _line(String l) {
    final b = _bullet.firstMatch(l);
    if (b != null) return _listRow(_dot(), l.substring(b.end));
    final n = _numbered.firstMatch(l);
    if (n != null) {
      return _listRow(
        Container(
          width: 22,
          height: 22,
          alignment: Alignment.center,
          decoration: BoxDecoration(color: AppColors.primarySoft, borderRadius: BorderRadius.circular(6)),
          child: Text(n.group(1)!, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: AppColors.primary)),
        ),
        l.substring(n.end),
      );
    }
    if (_callout.hasMatch(l)) {
      return Container(
        padding: const EdgeInsets.fromLTRB(14, 10, 14, 10),
        decoration: BoxDecoration(
          color: const Color(0xFFFFF8E6),
          borderRadius: BorderRadius.circular(10),
          border: const Border(left: BorderSide(color: AppColors.amber, width: 3)),
        ),
        child: Text.rich(_rich(l), style: style),
      );
    }
    return Text.rich(_rich(l), style: style);
  }

  Widget _dot() => Container(
        width: 22,
        alignment: Alignment.center,
        padding: EdgeInsets.only(top: (style.fontSize ?? 14.5) * ((style.height ?? 1.5) - 1) / 2 + (style.fontSize ?? 14.5) * .42),
        child: Container(width: 6, height: 6, decoration: const BoxDecoration(color: AppColors.primary, shape: BoxShape.circle)),
      );

  Widget _listRow(Widget marker, String text) => Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(padding: const EdgeInsets.only(top: 1), child: marker),
          const SizedBox(width: 10),
          Expanded(child: Text.rich(_rich(text), style: style)),
        ],
      );

  /// Bolds a short lead label ("Fibre laser: …") and the words "Why:" / "But:" inside a line.
  TextSpan _rich(String t) {
    final spans = <InlineSpan>[];
    const bold = TextStyle(fontWeight: FontWeight.w700);
    final c = t.indexOf(': ');
    if (c > 1 && c <= 42) {
      final label = t.substring(0, c);
      if (!label.contains('.') && !label.contains('=') && !label.contains('(') && label.split(' ').length <= 6) {
        spans.add(TextSpan(text: '$label:', style: bold));
        t = t.substring(c + 1);
      }
    }
    final key = RegExp(r'\b(Why|But|Result|Answer|So):');
    var last = 0;
    for (final m in key.allMatches(t)) {
      final before = t.substring(last, m.start);
      // "Why:" starts its own line inside a paragraph or bullet, so the reason stands apart.
      final breakLine = m.group(1) == 'Why' && before.trim().isNotEmpty;
      spans.add(TextSpan(text: breakLine ? '${before.trimRight()}\n' : before));
      spans.add(TextSpan(text: m.group(0), style: bold));
      last = m.end;
    }
    spans.add(TextSpan(text: t.substring(last)));
    return TextSpan(children: spans);
  }

  Widget _table(List<List<String>> rows) {
    final n = rows.map((r) => r.length).reduce((a, b) => a > b ? a : b);
    const border = Color(0xFFDDE1EA);
    // Below about 92 dp a column, words break letter by letter, so a wide table scrolls sideways
    // on a small phone instead of squeezing.
    final minWidth = n * 92.0;
    return LayoutBuilder(builder: (context, box) {
      final table = _tableBox(rows, n, border);
      if (box.maxWidth >= minWidth) return table;
      return SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: SizedBox(width: minWidth, child: table),
      );
    });
  }

  Widget _tableBox(List<List<String>> rows, int n, Color border) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: border),
      ),
      clipBehavior: Clip.antiAlias,
      child: Table(
        columnWidths: {0: FlexColumnWidth(n >= 4 ? 0.9 : 1.6), for (var c = 1; c < n; c++) c: const FlexColumnWidth(1)},
        defaultVerticalAlignment: TableCellVerticalAlignment.middle,
        border: TableBorder(horizontalInside: BorderSide(color: border), verticalInside: BorderSide(color: border)),
        children: [
          for (var r = 0; r < rows.length; r++)
            TableRow(
              decoration: BoxDecoration(color: r == 0 ? AppColors.primarySoft : (r.isEven ? const Color(0xFFF7F8FB) : Colors.white)),
              children: [
                for (var c = 0; c < n; c++)
                  Padding(
                    padding: EdgeInsets.symmetric(horizontal: n >= 4 ? 6 : 10, vertical: 9),
                    child: Text(
                      c < rows[r].length ? rows[r][c] : '',
                      style: TextStyle(
                        fontSize: n >= 4 ? 12 : 13,
                        height: 1.35,
                        fontWeight: r == 0 ? FontWeight.w700 : (c == 0 ? FontWeight.w600 : FontWeight.w500),
                        color: r == 0 ? AppColors.primary : AppColors.ink,
                      ),
                    ),
                  ),
              ],
            ),
        ],
      ),
    );
  }
}
