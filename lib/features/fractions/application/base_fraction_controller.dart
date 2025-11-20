import 'dart:math';
import 'package:flutter/foundation.dart';
import '../domain/fraction.dart';
import '../domain/fraction_problem.dart';
import '../domain/fraction_explanation.dart';

abstract class BaseFractionController {
  final _rand = Random();
  int difficultyLevel = 0; // 0 básico, 1 intermedio, 2 avanzado
  int solved = 0;
  int score = 0;
  bool locked = false;
  static const int baseSessionLength = 10;
  late FractionProblem current;
  bool? lastCorrect;
  List<int> lastSuggestions = [];
  List<FractionExplanationStep> explanation = [];
  VoidCallback? _listener;
  void attach(VoidCallback l) => _listener = l;
  void _notify() => _listener?.call();

  // Implementado por subclasses para definir operaciones a usar
  List<FractionOp> allowedOps();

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
    _generate();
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
    final ops = allowedOps();
    final op = ops[_rand.nextInt(ops.length)];
    final sameDen =
        difficultyLevel == 0 && (op == FractionOp.add || op == FractionOp.sub);
    final baseD = _rand.nextInt(_denominatorRange() - 2) + 2;
    final a = _randomFraction(sameDen, baseD);
    final b = _randomFraction(sameDen, baseD);
    current = FractionProblem(a: a, b: b, op: op);
    locked = false;
    lastCorrect = null;
    lastSuggestions = [];
    generateExplanation();
    _notify();
  }

  void regenerate() => _generate(); // nuevo método público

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
    _generate();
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
    final set = <Fraction>{}..add(target);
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
    lastSuggestions = set.map((f) => f.n << 16 | f.d).toList()..shuffle(_rand);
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

  int _lcm(int a, int b) =>
      (a ~/ _gcd(a, b)) * b; // agregado correctamente dentro de la clase

  List<int> _primeFactors(int n) {
    final f = <int>[];
    int x = n.abs();
    for (int p = 2; p * p <= x; p++) {
      while (x % p == 0) {
        f.add(p);
        x ~/= p;
      }
    }
    if (x > 1) f.add(x);
    return f.isEmpty ? [n] : f;
  }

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
          explanation.add(FractionExplanationStep('Denominador igual', [
            'Se usa denominador ${a.d}',
            'Operar numeradores: ${a.n} $opTxt ${b.n} = ${p.op == FractionOp.add ? a.n + b.n : a.n - b.n}'
          ]));
          explanation.add(FractionExplanationStep(
              'Resultado', ['Fracción simplificada: ${r.n}/${r.d}']));
        } else {
          final int l = _lcm(a.d, b.d);
          final int fa = l ~/ a.d;
          final int fb = l ~/ b.d;
          final int na = a.n * fa;
          final int nb = b.n * fb;
          final int raw = p.op == FractionOp.add ? na + nb : na - nb;
          explanation.add(FractionExplanationStep('Encontrar denominador común',
              ['Buscamos un número donde caben ${a.d} y ${b.d}: $l']));
          explanation.add(FractionExplanationStep('Convertir',
              ['${a.n}/${a.d} = $na/$l', '${b.n}/${b.d} = $nb/$l']));
          explanation.add(FractionExplanationStep('Operar numeradores', [
            '${na} ${p.op == FractionOp.add ? '+' : '−'} $nb = $raw',
            'Fracción previa: $raw/$l'
          ]));

          final int g = _gcd(raw, l);
          final String factorsN = _primeFactors(raw).join('×');
          final String factorsD = _primeFactors(l).join('×');
          final linesDes = [
            'Numerador: $raw = $factorsN',
            'Denominador: $l = $factorsD',
            if (g > 1)
              'Número común más grande = $g'
            else
              'No hay número común más grande (1)'
          ];
          explanation.add(FractionExplanationStep('Descomponer', linesDes));
          if (g > 1) {
            explanation.add(FractionExplanationStep('Simplificar', [
              'Dividir por $g: $raw ÷ $g = ${raw ~/ g}, $l ÷ $g = ${l ~/ g}',
              'CANCEL: $raw/$l -> ${r.n}/${r.d} (usamos $g)'
            ]));
          } else {
            explanation.add(FractionExplanationStep('Resultado', [
              'No se puede reducir (g = 1)',
              'Fracción final: ${r.n}/${r.d}'
            ]));
          }
        }
        break;
      case FractionOp.mul:
        final int unsN = a.n * b.n;
        final int unsD = a.d * b.d;
        final int g = _gcd(unsN, unsD);
        explanation.add(FractionExplanationStep('Paso 1: Multiplicar',
            ['${a.n}×${b.n} = $unsN', '${a.d}×${b.d} = $unsD']));
        explanation.add(FractionExplanationStep(
            'Paso 2: Fracción obtenida', ['Fracción: $unsN/$unsD']));
        final String factorsN = _primeFactors(unsN).join('×');
        final String factorsD = _primeFactors(unsD).join('×');
        final linesDesMul = [
          '$unsN = $factorsN',
          '$unsD = $factorsD',
          if (g > 1)
            'Número común más grande = $g'
          else
            'No hay número común más grande (1)'
        ];
        explanation
            .add(FractionExplanationStep('Paso 3: Descomponer', linesDesMul));
        if (g > 1) {
          explanation.add(FractionExplanationStep('Paso 4: Simplificar', [
            '$unsN ÷ $g = ${unsN ~/ g}',
            '$unsD ÷ $g = ${unsD ~/ g}',
            'CANCEL: $unsN/$unsD -> ${r.n}/${r.d} (usamos $g)'
          ]));
        } else {
          explanation.add(FractionExplanationStep('Paso 4: Resultado', [
            'No se puede reducir (g = 1)',
            'Fracción final: ${r.n}/${r.d}'
          ]));
        }
        break;
      case FractionOp.div:
        final int unsN = a.n * b.d;
        final int unsD = a.d * b.n;
        final int g = _gcd(unsN, unsD);
        explanation.add(FractionExplanationStep('Paso 1: Invertir divisor',
            ['${a.n}/${a.d} ÷ ${b.n}/${b.d} = ${a.n}/${a.d} × ${b.d}/${b.n}']));
        explanation.add(FractionExplanationStep('Paso 2: Multiplicar',
            ['${a.n}×${b.d} = $unsN', '${a.d}×${b.n} = $unsD']));
        explanation.add(FractionExplanationStep(
            'Paso 3: Fracción obtenida', ['Fracción: $unsN/$unsD']));
        final String factorsN2 = _primeFactors(unsN).join('×');
        final String factorsD2 = _primeFactors(unsD).join('×');
        final linesDesDiv = [
          '$unsN = $factorsN2',
          '$unsD = $factorsD2',
          if (g > 1)
            'Número común más grande = $g'
          else
            'No hay número común más grande (1)'
        ];
        explanation
            .add(FractionExplanationStep('Paso 4: Descomponer', linesDesDiv));
        if (g > 1) {
          explanation.add(FractionExplanationStep('Paso 5: Simplificar', [
            '$unsN ÷ $g = ${unsN ~/ g}',
            '$unsD ÷ $g = ${unsD ~/ g}',
            'CANCEL: $unsN/$unsD -> ${r.n}/${r.d} (usamos $g)'
          ]));
        } else {
          explanation.add(FractionExplanationStep('Paso 5: Resultado', [
            'No se puede reducir (g = 1)',
            'Fracción final: ${r.n}/${r.d}'
          ]));
        }
        break;
    }
    _notify();
  }
}
