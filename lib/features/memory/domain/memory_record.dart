class MemoryRecord {
  final int seconds;
  final String name;
  final int timestamp;
  const MemoryRecord({
    required this.seconds,
    required this.name,
    required this.timestamp,
  });

  Map<String, dynamic> toJson() => {
        'seconds': seconds,
        'name': name,
        'ts': timestamp,
      };

  static MemoryRecord fromJson(Map<String, dynamic> json) => MemoryRecord(
        seconds: (json['seconds'] as num).toInt(),
        name: (json['name'] ?? '') as String,
        timestamp: (json['ts'] as num?)?.toInt() ?? 0,
      );
}
