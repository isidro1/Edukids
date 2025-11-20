import 'package:flutter/material.dart';
import 'fraction_add_sub_game_screen.dart';
import 'fraction_mul_div_game_screen.dart';

class FractionModeSelectionScreen extends StatelessWidget {
  const FractionModeSelectionScreen({super.key});

  Widget _modeCard({
    required BuildContext context,
    required Color color,
    required String title,
    required String subtitle,
    required IconData icon,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(24),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 250),
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [color.withOpacity(.85), color.withOpacity(.55)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(24),
          boxShadow: [
            BoxShadow(
              color: color.withOpacity(.35),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Row(
          children: [
            CircleAvatar(
              radius: 34,
              backgroundColor: Colors.white.withOpacity(.9),
              child: Icon(icon, color: color, size: 40),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title,
                      style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.w800,
                        color: Colors.white,
                      )),
                  const SizedBox(height: 6),
                  Text(subtitle,
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w500,
                        color: Colors.white70,
                      )),
                  const SizedBox(height: 10),
                  Row(
                    children: List.generate(
                      3,
                      (i) => Padding(
                        padding: const EdgeInsets.only(right: 4),
                        child: Icon(Icons.star,
                            size: 16, color: Colors.yellow.shade300),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const Icon(Icons.chevron_right, color: Colors.white, size: 34),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(title: const Text('Fracciones')),
      body: Padding(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Encabezado amigable
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.orange.shade50,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: Colors.orange.shade200),
              ),
              child: Row(
                children: [
                  const Text('🧮',
                      style: TextStyle(fontSize: 40, color: Colors.orange)),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Elige tu práctica',
                            style: theme.textTheme.titleMedium?.copyWith(
                                fontWeight: FontWeight.w800,
                                color: Colors.orange.shade800)),
                        Text(
                          'Empieza por sumar y restar, luego prueba multiplicar y dividir fracciones.',
                          style: theme.textTheme.bodyMedium
                              ?.copyWith(color: Colors.orange.shade700),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 18),
            _modeCard(
              context: context,
              color: Colors.deepOrange,
              title: 'Suma y Resta',
              subtitle: 'Fracciones con igual o distinto denominador.',
              icon: Icons.add_chart,
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => const FractionAddSubGameScreen(),
                ),
              ),
            ),
            const SizedBox(height: 16),
            _modeCard(
              context: context,
              color: Colors.indigo,
              title: 'Multiplicación y División',
              subtitle: 'Aplica producto, inversa y simplifica.',
              icon: Icons.calculate_outlined,
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => const FractionMulDivGameScreen(),
                ),
              ),
            ),
            const Spacer(),
            Center(
              child: Text(
                'Aprende paso a paso y usa las pistas cuando las necesites.',
                style: theme.textTheme.bodySmall?.copyWith(
                    color: Colors.black54, fontStyle: FontStyle.italic),
                textAlign: TextAlign.center,
              ),
            ),
            const SizedBox(height: 8),
          ],
        ),
      ),
    );
  }
}
