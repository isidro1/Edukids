class Fraction {
  final int n;
  final int d;
  const Fraction(this.n, this.d);

  Fraction normalized() {
    final g = _gcd(n.abs(), d.abs());
    return Fraction(n ~/ g, d ~/ g);
  }

  static int _gcd(int a, int b) {
    while (b != 0) {
      final t = b;
      b = a % b;
      a = t;
    }
    return a == 0 ? 1 : a;
  }

  @override
  String toString() => '$n/$d';
}
