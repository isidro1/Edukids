class ExpressionParser {
  double evaluate(String raw) {
    final expr = raw.replaceAll('×', '*').replaceAll('÷', '/');
    if (expr.isEmpty) return 0;
    final tokens = <String>[];
    final buf = StringBuffer();
    for (final c in expr.split('')) {
      if ('+-*/'.contains(c)) {
        if (buf.isNotEmpty) {
          tokens.add(buf.toString());
          buf.clear();
        }
        tokens.add(c);
      } else {
        buf.write(c);
      }
    }
    if (buf.isNotEmpty) tokens.add(buf.toString());
    if (tokens.isEmpty) return 0;

    double total = double.tryParse(tokens[0]) ?? 0;
    for (int i = 1; i < tokens.length - 1; i += 2) {
      final op = tokens[i];
      final next = double.tryParse(tokens[i + 1]) ?? 0;
      switch (op) {
        case '+':
          total += next;
          break;
        case '-':
          total -= next;
          break;
        case '*':
          total *= next;
          break;
        case '/':
          total /= next;
          break;
      }
    }
    return total;
  }
}
