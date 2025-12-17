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
    if (numStr.isEmpty) return null;

    final n = int.tryParse(numStr);
    if (n == null) return null;

    // resultado esperado (normalizado)
    final expected = current.result();

    // Permitir dejar el denominador vacío si el resultado es entero (d=1) o cero.
    int? d = int.tryParse(denStr);
    if (d == null) {
      if (expected.d == 1 || expected.n == 0) {
        d = 1;
      } else {
        return null;
      }
    }
    if (d == 0) return null;

    locked = true;

    // Para cero, aceptar cualquier denominador positivo (0/k == 0/1)
    final denomMatches = expected.n == 0 ? d > 0 : d == expected.d;
    final correct = (expected.n == n) && denomMatches;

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

  String _singleLine(List<String> parts) => parts.join(' = '); // nuevo

  void generateExplanation() {
    explanation = [];
    final p = current;
    final r = p.result();
    final a = p.a;
    final b = p.b;

    bool friendly = difficultyLevel == 0;
    String op = p.op == FractionOp.add
        ? '+'
        : (p.op == FractionOp.sub ? '−' : (p.op == FractionOp.mul ? '×' : '÷'));

    switch (p.op) {
      case FractionOp.add:
      case FractionOp.sub:
        if (a.d == b.d) {
          final rawN = p.op == FractionOp.add ? a.n + b.n : a.n - b.n;
          if (friendly) {
            // Mismo denominador (modo infantil)
            if (rawN == 0) {
              explanation.add(FractionExplanationStep('Mismo denominador', [
                'Ambas fracciones tienen el mismo denominador: ${a.d}',
                'El denominador no cambia; solo operamos los números de arriba.',
                '${a.n}/${a.d} $op ${b.n}/${b.d}'
              ]));
              explanation.add(FractionExplanationStep(
                  '➖ Restamos', ['${a.n} $op ${b.n} = 0']));
              explanation
                  .add(FractionExplanationStep('Resultado', ['0/${a.d} = 0']));
            } else {
              final g = _gcd(rawN, a.d);
              explanation.add(FractionExplanationStep('Mismo denominador', [
                'Ambas fracciones tienen ${a.d} abajo, no lo cambiamos.',
                'Usamos ${a.d}'
              ]));
              explanation.add(FractionExplanationStep(
                  op == '+' ? '➕ Sumamos' : '➖ Restamos',
                  ['${a.n} $op ${b.n} = $rawN']));
              explanation
                  .add(FractionExplanationStep('Fracción', ['$rawN/${a.d}']));
              if (g > 1) {
                explanation.add(FractionExplanationStep('✂️ Simplificar', [
                  '$rawN ÷ $g = ${rawN ~/ g}',
                  '${a.d} ÷ $g = ${a.d ~/ g}',
                  '✅ ${r.n}/${r.d}'
                ]));
              } else {
                explanation.add(
                    FractionExplanationStep('✅ Resultado', ['$rawN/${a.d}']));
              }
            }
          } else {
            final gSame = _gcd(rawN, a.d);
            final factorsN = _primeFactors(rawN).join('×');
            final factorsD = _primeFactors(a.d).join('×');
            explanation
                .add(FractionExplanationStep('Paso 1: Denominador igual', [
              'Ambas fracciones usan el mismo denominador: ${a.d}',
              'Operamos numeradores: ${a.n} $op ${b.n} = $rawN'
            ]));
            explanation.add(FractionExplanationStep(
                'Paso 2: Fracción obtenida', ['Fracción: $rawN/${a.d}']));
            explanation.add(FractionExplanationStep('Paso 3: Descomponer', [
              '$rawN = $factorsN',
              '${a.d} = $factorsD',
              gSame > 1
                  ? 'Número común más grande = $gSame'
                  : 'No hay número común más grande (1)'
            ]));
            if (gSame > 1) {
              explanation.add(FractionExplanationStep('Paso 4: Simplificar', [
                '$rawN ÷ $gSame = ${rawN ~/ gSame}',
                '${a.d} ÷ $gSame = ${a.d ~/ gSame}',
                'CANCEL: $rawN/${a.d} -> ${r.n}/${r.d} (usamos $gSame)'
              ]));
              final sn = rawN ~/ gSame;
              final sd = a.d ~/ gSame;
              final last = sd == 1 ? '$sn' : '$sn/$sd';
              final chain = _singleLine([
                '${a.n}/${a.d} $op ${b.n}/${b.d}',
                '${a.n}$op${b.n}/${a.d}',
                '$rawN/${a.d}',
                '${rawN}÷$gSame/${a.d}÷$gSame',
                last
              ]);
              explanation
                  .add(FractionExplanationStep('Cadena completa', [chain]));
            } else {
              final last = a.d == 1 ? '$rawN' : '$rawN/${a.d}';
              final chain = _singleLine([
                '${a.n}/${a.d} $op ${b.n}/${b.d}',
                '${a.n}$op${b.n}/${a.d}',
                last
              ]);
              explanation
                  .add(FractionExplanationStep('Cadena completa', [chain]));
            }
          }
        } else {
          // Distinto denominador
          final l = _lcm(a.d, b.d);
          final fa = l ~/ a.d;
          final fb = l ~/ b.d;
          final na = a.n * fa;
          final nb = b.n * fb;
          final raw = p.op == FractionOp.add ? na + nb : na - nb;
          final g = _gcd(raw, l);
          if (friendly) {
            explanation.add(FractionExplanationStep('Nuevo denominador común', [
              'Buscamos un número donde caben ${a.d} y ${b.d}: $l',
              'Ahora ambos usarán $l como denominador.'
            ]));
            explanation.add(FractionExplanationStep('↗️ Convertir',
                ['${a.n}/${a.d} → $na/$l', '${b.n}/${b.d} → $nb/$l']));
            explanation.add(FractionExplanationStep(
                op == '+' ? '➕ Sumar' : '➖ Restar', ['$na $op $nb = $raw']));
            if (g > 1) {
              explanation.add(FractionExplanationStep('✂️ Simplificar', [
                '$raw/$l',
                'Dividir por $g',
                '$raw ÷ $g = ${raw ~/ g}',
                '$l ÷ $g = ${l ~/ g}',
                '✅ ${r.n}/${r.d}'
              ]));
            } else {
              explanation
                  .add(FractionExplanationStep('✅ Resultado', ['$raw/$l']));
            }
          } else {
            // Modo detallado (mantener lo existente, pero corregir signo en la cadena)
            final factorsN = _primeFactors(raw).join('×');
            final factorsD = _primeFactors(l).join('×');
            explanation.add(FractionExplanationStep(
                'Paso 1: Encontrar denominador común',
                ['Buscamos un número donde caben ${a.d} y ${b.d}: $l']));
            explanation.add(FractionExplanationStep('Paso 2: Convertir',
                ['${a.n}/${a.d} → ${na}/$l', '${b.n}/${b.d} → ${nb}/$l']));
            explanation.add(FractionExplanationStep(
                'Paso 3: Operar numeradores',
                ['$na $op $nb = $raw', 'Fracción previa: $raw/$l']));
            explanation.add(FractionExplanationStep('Paso 4: Descomponer', [
              '$raw = $factorsN',
              '$l = $factorsD',
              g > 1
                  ? 'Número común más grande = $g'
                  : 'No hay número común más grande (1)'
            ]));
            if (g > 1) {
              explanation.add(FractionExplanationStep('Paso 5: Simplificar', [
                '$raw ÷ $g = ${raw ~/ g}',
                '$l ÷ $g = ${l ~/ g}',
                'CANCEL: $raw/$l -> ${r.n}/${r.d} (usamos $g)'
              ]));
              final sn = raw ~/ g;
              final sd = l ~/ g;
              final chain = [
                '${a.n}/${a.d} $op ${b.n}/${b.d}',
                '${a.n}×${b.d} ${op == '+' ? '+' : '−'} ${b.n}×${a.d}/${a.d}×${b.d}',
                '${a.n * b.d} ${op == '+' ? '+' : '−'} ${b.n * a.d}/${a.d * b.d}',
                '${na} ${op == '+' ? '+' : '−'} ${nb}/$l',
                '$raw/$l',
                '${raw}÷$g/${l}÷$g',
                sd == 1 ? '$sn' : '$sn/$sd'
              ].join(' = ');
              explanation
                  .add(FractionExplanationStep('Cadena completa', [chain]));
            } else {
              final last = l == 1 ? '$raw' : '$raw/$l';
              final chain = [
                '${a.n}/${a.d} $op ${b.n}/${b.d}',
                '${a.n}×${b.d} ${op == '+' ? '+' : '−'} ${b.n}×${a.d}/${a.d}×${b.d}',
                '${a.n * b.d} ${op == '+' ? '+' : '−'} ${b.n * a.d}/${a.d * b.d}',
                '${na} ${op == '+' ? '+' : '−'} ${nb}/$l',
                last
              ].join(' = ');
              explanation
                  .add(FractionExplanationStep('Cadena completa', [chain]));
            }
          }
        }
        break;
      case FractionOp.mul:
        final unsN = a.n * b.n;
        final unsD = a.d * b.d;
        final g = _gcd(unsN, unsD);
        if (friendly) {
          explanation.add(FractionExplanationStep('✖️ Multiplicar',
              ['${a.n}×${b.n} = $unsN', '${a.d}×${b.d} = $unsD']));
          if (g > 1) {
            explanation.add(FractionExplanationStep('✂️ Simplificar', [
              '$unsN/$unsD',
              'Dividir por $g',
              '$unsN ÷ $g = ${unsN ~/ g}',
              '$unsD ÷ $g = ${unsD ~/ g}',
              '✅ ${r.n}/${r.d}'
            ]));
          } else {
            explanation
                .add(FractionExplanationStep('✅ Resultado', ['$unsN/$unsD']));
          }
        } else {
          final unsN = a.n * b.n;
          final unsD = a.d * b.d;
          final g = _gcd(unsN, unsD);
          explanation.add(FractionExplanationStep('Paso 1: Multiplicar',
              ['${a.n}×${b.n} = $unsN', '${a.d}×${b.d} = $unsD']));
          explanation.add(FractionExplanationStep(
              'Paso 2: Fracción obtenida', ['Fracción: $unsN/$unsD']));
          final factorsN = _primeFactors(unsN).join('×');
          final factorsD = _primeFactors(unsD).join('×');
          explanation.add(FractionExplanationStep('Paso 3: Descomponer', [
            '$unsN = $factorsN',
            '$unsD = $factorsD',
            g > 1
                ? 'Número común más grande = $g'
                : 'No hay número común más grande (1)'
          ]));
          if (g > 1) {
            explanation.add(FractionExplanationStep('Paso 4: Simplificar', [
              '$unsN ÷ $g = ${unsN ~/ g}',
              '$unsD ÷ $g = ${unsD ~/ g}',
              'CANCEL: $unsN/$unsD -> ${r.n}/${r.d} (usamos $g)'
            ]));
            final sn = unsN ~/ g;
            final sd = unsD ~/ g;
            final last = sd == 1 ? '$sn' : '$sn/$sd';
            final chain = _singleLine([
              '${a.n}/${a.d} × ${b.n}/${b.d}',
              '${a.n}×${b.n}/${a.d}×${b.d}',
              '$unsN/$unsD',
              '${unsN}÷$g/${unsD}÷$g',
              last
            ]);
            explanation
                .add(FractionExplanationStep('Cadena completa', [chain]));
          } else {
            final last = unsD == 1 ? '$unsN' : '$unsN/$unsD';
            final chain = _singleLine([
              '${a.n}/${a.d} × ${b.n}/${b.d}',
              '${a.n}×${b.n}/${a.d}×${b.d}',
              last
            ]);
            explanation
                .add(FractionExplanationStep('Cadena completa', [chain]));
          }
        }
        break;
      case FractionOp.div:
        final unsN2 = a.n * b.d;
        final unsD2 = a.d * b.n;
        final g2 = _gcd(unsN2, unsD2);
        if (friendly) {
          explanation.add(FractionExplanationStep('🔄 Invertir', [
            '${a.n}/${a.d} ÷ ${b.n}/${b.d} → ${a.n}/${a.d} × ${b.d}/${b.n}'
          ]));
          explanation.add(FractionExplanationStep('✖️ Multiplicar',
              ['${a.n}×${b.d} = $unsN2', '${a.d}×${b.n} = $unsD2']));
          if (g2 > 1) {
            explanation.add(FractionExplanationStep('✂️ Simplificar', [
              '$unsN2/$unsD2',
              'Dividir por $g2',
              '$unsN2 ÷ $g2 = ${unsN2 ~/ g2}',
              '$unsD2 ÷ $g2 = ${unsD2 ~/ g2}',
              '✅ ${r.n}/${r.d}'
            ]));
          } else {
            explanation
                .add(FractionExplanationStep('✅ Resultado', ['$unsN2/$unsD2']));
          }
        } else {
          final unsN2 = a.n * b.d;
          final unsD2 = a.d * b.n;
          final g2 = _gcd(unsN2, unsD2);
          explanation.add(FractionExplanationStep('Paso 1: Invertir divisor', [
            '${a.n}/${a.d} ÷ ${b.n}/${b.d} = ${a.n}/${a.d} × ${b.d}/${b.n}'
          ]));
          explanation.add(FractionExplanationStep('Paso 2: Multiplicar',
              ['${a.n}×${b.d} = $unsN2', '${a.d}×${b.n} = $unsD2']));
          explanation.add(FractionExplanationStep(
              'Paso 3: Fracción obtenida', ['Fracción: $unsN2/$unsD2']));
          final factorsN2 = _primeFactors(unsN2).join('×');
          final factorsD2 = _primeFactors(unsD2).join('×');
          explanation.add(FractionExplanationStep('Paso 4: Descomponer', [
            '$unsN2 = $factorsN2',
            '$unsD2 = $factorsD2',
            g2 > 1
                ? 'Número común más grande = $g2'
                : 'No hay número común más grande (1)'
          ]));
          if (g2 > 1) {
            explanation.add(FractionExplanationStep('Paso 5: Simplificar', [
              '$unsN2 ÷ $g2 = ${unsN2 ~/ g2}',
              '$unsD2 ÷ $g2 = ${unsD2 ~/ g2}',
              'CANCEL: $unsN2/$unsD2 -> ${r.n}/${r.d} (usamos $g2)'
            ]));
            final sn = unsN2 ~/ g2;
            final sd = unsD2 ~/ g2;
            final last = sd == 1 ? '$sn' : '$sn/$sd';
            final chain = _singleLine([
              '${a.n}/${a.d} ÷ ${b.n}/${b.d}',
              '${a.n}/${a.d} × ${b.d}/${b.n}',
              '${a.n}×${b.d}/${a.d}×${b.n}',
              '$unsN2/$unsD2',
              '${unsN2}÷$g2/${unsD2}÷$g2',
              last
            ]);
            explanation
                .add(FractionExplanationStep('Cadena completa', [chain]));
          } else {
            final last = unsD2 == 1 ? '$unsN2' : '$unsN2/$unsD2';
            final chain = _singleLine([
              '${a.n}/${a.d} ÷ ${b.n}/${b.d}',
              '${a.n}/${a.d} × ${b.d}/${b.n}',
              '${a.n}×${b.d}/${a.d}×${b.n}',
              last
            ]);
            explanation
                .add(FractionExplanationStep('Cadena completa', [chain]));
          }
        }
        break;
    }
    _notify();
  }
}
