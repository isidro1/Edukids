import 'package:flutter/material.dart';
import '../../../memory/domain/memory_record.dart';

class MemoryLeaderboardSheet extends StatelessWidget {
  final Map<int, List<MemoryRecord>> data;
  final int maxLevel;
  const MemoryLeaderboardSheet({
    super.key,
    required this.data,
    required this.maxLevel,
  });

  String _fmt(int s) {
    final m = (s ~/ 60).toString().padLeft(2, '0');
    final ss = (s % 60).toString().padLeft(2, '0');
    return '$m:$ss';
  }

  String _fmtDate(int ts) {
    if (ts <= 0) return '';
    final d = DateTime.fromMillisecondsSinceEpoch(ts);
    return '${d.day.toString().padLeft(2, '0')}/${d.month.toString().padLeft(2, '0')}/${d.year}';
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const ListTile(
              leading: Icon(Icons.emoji_events, color: Colors.amber),
              title: Text('Récords de Memoria',
                  style: TextStyle(fontWeight: FontWeight.bold)),
              subtitle: Text('Top 5 por nivel'),
            ),
            const Divider(height: 1),
            for (int lvl = 1; lvl <= maxLevel; lvl++) ...[
              ListTile(
                leading: CircleAvatar(
                  backgroundColor: Colors.deepPurple.shade100,
                  child:
                      Text('$lvl', style: const TextStyle(color: Colors.black)),
                ),
                title: Text('Nivel $lvl'),
                subtitle: Text(data[lvl]?.isEmpty ?? true
                    ? 'Sin registros'
                    : 'Mejores tiempos'),
              ),
              if (data[lvl]?.isNotEmpty ?? false)
                ...List.generate(data[lvl]!.length, (i) {
                  final r = data[lvl]![i];
                  final timeText = _fmt(r.seconds);
                  final nick = r.name.trim();
                  final date = _fmtDate(r.timestamp);
                  return ListTile(
                    leading: CircleAvatar(
                      radius: 14,
                      backgroundColor:
                          i == 0 ? Colors.amber : Colors.grey.shade300,
                      child: Text('${i + 1}',
                          style: const TextStyle(
                              fontSize: 12, color: Colors.black)),
                    ),
                    title: Text(timeText,
                        style: const TextStyle(fontWeight: FontWeight.w600)),
                    subtitle: Text(nick.isNotEmpty ? '$nick • $date' : date),
                  );
                }),
              const SizedBox(height: 8),
            ],
            Align(
              alignment: Alignment.centerRight,
              child: TextButton.icon(
                onPressed: () => Navigator.pop(context),
                icon: const Icon(Icons.close),
                label: const Text('Cerrar'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
