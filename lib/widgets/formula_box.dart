import 'formula_anims.dart';

import 'package:material_ui/material_ui.dart';

import '../l10n/lang.dart';
import '../theme.dart';
import 'math_text.dart';

/// One formula on its own line: a blue box with a "Formula" tag, so it is easy to spot and find again,
/// and under it what every symbol means (the nomenclature).
///
/// Text format: `'W = F × s | W = work done (J); F = force (N); s = distance moved (m)'`.
/// After ` | ` come the symbols, separated by `; `. An item without ` = ` is shown as a plain note.
/// The older format `'F = m × a   (F in N)'` (a note after three spaces) still works.
class FormulaBox extends StatelessWidget {
  const FormulaBox(this.text, {super.key});
  final String text;

  @override
  Widget build(BuildContext context) {
    final f = ParsedFormula(text);
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(16, 10, 14, 12),
      decoration: BoxDecoration(
        color: AppColors.primarySoft,
        borderRadius: BorderRadius.circular(14),
        border: const Border(
          left: BorderSide(color: AppColors.primary, width: 4),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(
                Icons.functions_rounded,
                size: 15,
                color: AppColors.primary,
              ),
              const SizedBox(width: 4),
              Text(
                tr('Formula'),
                style: const TextStyle(
                  fontSize: 11.5,
                  fontWeight: FontWeight.w700,
                  color: AppColors.primary,
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          const SizedBox(height: 2),
          MathText(
            f.expr,
            size: 22,
            fallbackStyle: const TextStyle(
              fontSize: 18,
              height: 1.3,
              fontWeight: FontWeight.w800,
              color: AppColors.ink,
            ),
          ),
          if (f.symbols.isNotEmpty || f.notes.isNotEmpty) ...[
            const SizedBox(height: 8),
            Container(height: 1, color: const Color(0x222456F5)),
            const SizedBox(height: 6),
            Text(
              tr('Where'),
              style: const TextStyle(
                fontSize: 11.5,
                fontWeight: FontWeight.w700,
                color: AppColors.grey,
              ),
            ),
            const SizedBox(height: 2),
            for (final (sym, meaning) in f.symbols)
              Padding(
                padding: const EdgeInsets.only(top: 4),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _Symbol(sym),
                    Expanded(
                      child: Text(
                        '  =  $meaning',
                        style: const TextStyle(
                          fontSize: 13,
                          height: 1.4,
                          color: AppColors.ink,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            for (final n in f.notes)
              Padding(
                padding: const EdgeInsets.only(top: 4),
                child: Text(
                  n,
                  style: const TextStyle(
                    fontSize: 12.5,
                    height: 1.4,
                    color: AppColors.grey,
                    fontStyle: FontStyle.italic,
                  ),
                ),
              ),
          ],
          SeeAnimationButton(text),
        ],
      ),
    );
  }
}

/// A symbol in the "Where" list, drawn like the formula: `F(moving)` → F with "moving" below.
/// A spoken name in brackets, as in `θ (theta)`, stays as plain text after it.
class _Symbol extends StatelessWidget {
  const _Symbol(this.sym);
  final String sym;

  @override
  Widget build(BuildContext context) {
    final m = RegExp(r'^(.+?) (\([a-z ]+\))$').firstMatch(sym);
    final math = m?.group(1) ?? sym;
    const plain = TextStyle(
      fontSize: 13,
      height: 1.4,
      fontWeight: FontWeight.w800,
      color: AppColors.ink,
    );
    final ok = MathText.tryParse(math) != null;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (ok) MathText(math, size: 16) else Text(math, style: plain),
        if (m != null)
          Text(
            ' ${m.group(2)}',
            style: const TextStyle(fontSize: 12, color: AppColors.grey),
          ),
      ],
    );
  }
}

/// A formula string split into the formula itself, its symbols with their meaning, and plain notes.
class ParsedFormula {
  factory ParsedFormula(String text) {
    final bar = text.indexOf(' | ');
    if (bar >= 0) {
      final symbols = <(String, String)>[];
      final notes = <String>[];
      for (final item in text.substring(bar + 3).split('; ')) {
        final t = item.trim();
        if (t.isEmpty) continue;
        final eq = t.indexOf(' = ');
        if (eq > 0) {
          symbols.add((t.substring(0, eq).trim(), t.substring(eq + 3).trim()));
        } else {
          notes.add(t);
        }
      }
      return ParsedFormula._(text.substring(0, bar).trim(), symbols, notes);
    }
    final cut = text.indexOf('   ');
    if (cut >= 0)
      return ParsedFormula._(text.substring(0, cut).trim(), const [], [
        text.substring(cut).trim(),
      ]);
    return ParsedFormula._(text.trim(), const [], const []);
  }
  const ParsedFormula._(this.expr, this.symbols, this.notes);

  final String expr;
  final List<(String, String)> symbols;
  final List<String> notes;
}
