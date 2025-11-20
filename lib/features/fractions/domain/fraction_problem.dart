import 'fraction.dart';

enum FractionOp { add, sub, mul, div }

class FractionProblem {
  final Fraction a;
  final Fraction b;
  final FractionOp op;
  const FractionProblem({required this.a, required this.b, required this.op});

  Fraction result() {
    switch (op) {
      case FractionOp.add:
        if (a.d == b.d) return Fraction(a.n + b.n, a.d).normalized();
        return Fraction(a.n * b.d + b.n * a.d, a.d * b.d).normalized();
      case FractionOp.sub:
        if (a.d == b.d) return Fraction(a.n - b.n, a.d).normalized();
        return Fraction(a.n * b.d - b.n * a.d, a.d * b.d).normalized();
      case FractionOp.mul:
        return Fraction(a.n * b.n, a.d * b.d).normalized();
      case FractionOp.div:
        return Fraction(a.n * b.d, a.d * b.n).normalized();
    }
  }

  String opSymbol() {
    switch (op) {
      case FractionOp.add:
        return '+';
      case FractionOp.sub:
        return '−';
      case FractionOp.mul:
        return '×';
      case FractionOp.div:
        return '÷';
    }
  }
}
