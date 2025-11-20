import 'dart:math';

class SqrtProblem {
  final int value;
  SqrtProblem(this.value);

  double exactRoot() => sqrt(value.toDouble());
  int? perfectRoot() {
    final r = sqrt(value).round();
    return r * r == value ? r : null;
  }
}
