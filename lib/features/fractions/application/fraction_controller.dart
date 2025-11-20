import 'dart:math';
import 'package:flutter/foundation.dart';
import '../domain/fraction.dart';
import '../domain/fraction_problem.dart';
import '../domain/fraction_explanation.dart';

class FractionController {
  static const int baseSessionLength = 10;
  final _rand = Random();

  int difficultyLevel =
      0; // 0 básico (suma/resta mismas bases), 1 mix suma/resta distintas bases, 2 incluye mul/div
  int solved = 0;
  int score = 0;
  bool locked = false;

  late FractionProblem current;
  bool? lastCorrect;
  List<int> lastSuggestions = [];
  List<FractionExplanationStep> explanation = []; // mantener explicación actual

  VoidCallback? _listener;
  void attach(VoidCallback l) => _listener = l;
  void _notify() => _listener?.call();

  void init() {
    solved = 0;
    score = 0;
    _generate();
  }

  void updateDifficulty(int level) {
    difficultyLevel = level.clamp(0, 2);
    solved = 0;
    score = 0;
    locked = false;
    lastSuggestions = [];
    _generate(); // explicación para nuevo primer problema
  }

  bool get finished => solved >= baseSessionLength;

  int _denominatorRange() {
    switch (difficultyLevel) {
      case 0:
        return 6;
      case 1:
        return 9;
      default:
        return 12;
    }
  }

  Fraction _randomFraction(bool forceSameDen, int baseD) {
    final d = forceSameDen ? baseD : _rand.nextInt(_denominatorRange() - 2) + 2;
    final n = _rand.nextInt(d - 1) + 1;
    return Fraction(n, d);
  }

  void _generate() {
    final includeMulDiv = difficultyLevel == 2;
    final ops = includeMulDiv
        ? [FractionOp.add, FractionOp.sub, FractionOp.mul, FractionOp.div]
        : (difficultyLevel == 0
            ? [FractionOp.add, FractionOp.sub]
            : [FractionOp.add, FractionOp.sub]);
    final op = ops[_rand.nextInt(ops.length)];
    bool sameDen =
        difficultyLevel == 0 && (op == FractionOp.add || op == FractionOp.sub);
    final baseD = _rand.nextInt(_denominatorRange() - 2) + 2;
    final a = _randomFraction(sameDen, baseD);
    final b = _randomFraction(sameDen, baseD);
    current = FractionProblem(a: a, b: b, op: op);
    locked = false;
    lastCorrect = null;
    lastSuggestions = [];
    generateExplanation(); // nuevo: siempre actualizar pasos
    _notify();
  }

  bool? submit(String numStr, String denStr) {
    if (locked || finished) return null;
    if (numStr.isEmpty || denStr.isEmpty) return null;
    final n = int.tryParse(numStr);
    final d = int.tryParse(denStr);
    if (n == null || d == null || d == 0) return null;
    locked = true;
    final expected = current.result();
    final correct = expected.n == n && expected.d == d;
    if (correct) {
      solved++;
      score++;
    }
    lastCorrect = correct;
    _notify();
    return correct;
  }

  void next() {
    if (!locked) return;
    if (finished) return;
    _generate(); // ya recalcula explicación
  }

  void retryClear() {
    if (!locked) return;
    locked = false;
    lastCorrect = null;
    _notify();
  }

  void refreshSuggestions() {
    lastSuggestions = [];
    final target = current.result();
    final baseVal = target.n / target.d;
    final set = <Fraction>{};
    set.add(target);
    int guard = 0;
    while (set.length < 3 && guard < 200) {
      guard++;
      final dn = _rand.nextInt(_denominatorRange() - 2) + 2;
      final num =
          (baseVal * dn + (_rand.nextInt(3) - 1)).clamp(1, dn * 2).round();
      final f = Fraction(num, dn).normalized();
      if (f.n == target.n && f.d == target.d) continue;
      set.add(f);
    }
    lastSuggestions = set
        .map((f) => f.n << 16 | f.d) // pack para simple uso
        .toList()
      ..shuffle(_rand);
    _notify();
  }

  int _gcd(int a, int b) {
    while (b != 0) {
      final t = b;
      b = a % b;
      a = t;
    }
    return a == 0 ? 1 : a.abs();
  }

  int _lcm(int a, int b) => (a ~/ _gcd(a, b)) * b;

  void generateExplanation() {
    explanation = [];
    final p = current;
    final r = p.result();
    final a = p.a;
    final b = p.b;

    switch (p.op) {
      case FractionOp.add:
      case FractionOp.sub:
        final opTxt = p.op == FractionOp.add ? '+' : '−';
        if (a.d == b.d) {
          explanation.add(FractionExplanationStep('Paso 1: Denominador igual', [
            'Se mantienen denominadores: ${a.d}',
            'Se ${p.op == FractionOp.add ? 'suman' : 'restan'} numeradores: ${a.n} $opTxt ${b.n} = ${p.op == FractionOp.add ? a.n + b.n : a.n - b.n}'
          ]));
          explanation.add(FractionExplanationStep('Paso 2: Resultado', [
            '${a.n} $opTxt ${b.n} sobre ${a.d} = ${r.n}/${r.d} (simplificado)'
          ]));
        } else {
          final l = _lcm(a.d, b.d);
          final fa = l ~/ a.d;
          final fb = l ~/ b.d;
          explanation.add(FractionExplanationStep('Paso 1: Encontrar MCM',
              ['Denominadores: ${a.d} y ${b.d}', 'MCM = $l']));
          explanation.add(
              FractionExplanationStep('Paso 2: Convertir a denominador común', [
            '${a.n}/${a.d} → (${a.n}×$fa)/(${a.d}×$fa) = ${a.n * fa}/$l',
            '${b.n}/${b.d} → (${b.n}×$fb)/(${b.d}×$fb) = ${b.n * fb}/$l'
          ]));
          final na = a.n * fa;
          final nb = b.n * fb;
          final raw = p.op == FractionOp.add ? na + nb : na - nb;
          explanation.add(FractionExplanationStep(
              'Paso 3: ${p.op == FractionOp.add ? 'Sumar' : 'Restar'} numeradores',
              [
                '$na $opTxt $nb = $raw',
                'Fracción previa a simplificar: $raw/$l'
              ]));
          explanation.add(FractionExplanationStep(
              'Paso 4: Simplificar', ['Resultado final: ${r.n}/${r.d}']));
        }
        break;
      case FractionOp.mul:
        final unsN = a.n * b.n;
        final unsD = a.d * b.d;
        final g = _gcd(unsN, unsD);
        // Paso 1: multiplicar
        explanation.add(FractionExplanationStep(
          'Paso 1: Multiplicar numeradores y denominadores',
          [
            '${a.n}×${b.n} = $unsN',
            '${a.d}×${b.d} = $unsD',
          ],
        ));
        // Paso 2: fracción intermedia
        explanation.add(FractionExplanationStep(
          'Paso 2: Fracción obtenida',
          ['Fracción: $unsN/$unsD'],
        ));
        // Paso 3: simplificar o resultado
        if (g > 1) {
          explanation.add(FractionExplanationStep(
            'Paso 3: Simplificar',
            [
              'MCD = $g',
              '$unsN ÷ $g = ${unsN ~/ g}',
              '$unsD ÷ $g = ${unsD ~/ g}',
              'Resultado: ${r.n}/${r.d}',
            ],
          ));
        } else {
          explanation.add(FractionExplanationStep(
            'Paso 3: Resultado',
            ['Resultado: ${r.n}/${r.d}'],
          ));
        }
        break;
      case FractionOp.div:
        final unsN = a.n * b.d;
        final unsD = a.d * b.n;
        final g = _gcd(unsN, unsD);
        // Paso 1: invertir segunda fracción
        explanation.add(FractionExplanationStep(
          'Paso 1: Invertir divisor',
          ['${a.n}/${a.d} ÷ ${b.n}/${b.d} = ${a.n}/${a.d} × ${b.d}/${b.n}'],
        ));
        // Paso 2: multiplicar
        explanation.add(FractionExplanationStep(
          'Paso 2: Multiplicar numeradores y denominadores',
          [
            '${a.n}×${b.d} = $unsN',
            '${a.d}×${b.n} = $unsD',
          ],
        ));
        // Paso 3: fracción intermedia
        explanation.add(FractionExplanationStep(
          'Paso 3: Fracción obtenida',
          ['Fracción: $unsN/$unsD'],
        ));
        // Paso 4: simplificar o resultado
        if (g > 1) {
          explanation.add(FractionExplanationStep(
            'Paso 4: Simplificar',
            [
              'MCD = $g',
              '$unsN ÷ $g = ${unsN ~/ g}',
              '$unsD ÷ $g = ${unsD ~/ g}',
              'Resultado: ${r.n}/${r.d}',
            ],
          ));
        } else {
          explanation.add(FractionExplanationStep(
            'Paso 4: Resultado',
            ['Resultado: ${r.n}/${r.d}'],
          ));
        }
        break;
    }
    _notify();
  }
}
