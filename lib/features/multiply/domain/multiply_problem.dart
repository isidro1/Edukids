class MultiplyProblem {
  final int a;
  final int b;
  const MultiplyProblem({required this.a, required this.b});
  int get result => a * b;
  @override
  String toString() => '$a × $b';
}
