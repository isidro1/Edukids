class DivideProblem {
  final int dividend;
  final int divisor;
  const DivideProblem({required this.dividend, required this.divisor});
  int get result => dividend ~/ divisor;
  @override
  String toString() => '$dividend ÷ $divisor';
}
