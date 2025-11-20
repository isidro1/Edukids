class MultiplyAttempt {
  final int a;
  final int b;
  final int userAnswer;
  final bool correct;
  final String difficulty; // nuevo
  final String tableLabel; // nuevo (ej. "Aleatoria" o "Tabla 3")
  MultiplyAttempt({
    required this.a,
    required this.b,
    required this.userAnswer,
    required this.correct,
    required this.difficulty,
    required this.tableLabel,
  });
}
