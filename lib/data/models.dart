import 'dart:convert';

/// Satu hari: sholat yang dicentang dan status puasa.
class DayLog {
  final Set<String> prayers;
  final bool fasting;

  const DayLog({this.prayers = const {}, this.fasting = false});

  DayLog copyWith({Set<String>? prayers, bool? fasting}) => DayLog(
        prayers: prayers ?? this.prayers,
        fasting: fasting ?? this.fasting,
      );

  Map<String, dynamic> toJson() => {'p': prayers.toList(), 'f': fasting};

  factory DayLog.fromJson(Map<String, dynamic> json) => DayLog(
        prayers: (json['p'] as List? ?? []).cast<String>().toSet(),
        fasting: json['f'] == true,
      );
}

class AppData {
  String name;
  String cityId;
  String methodId;
  int hijriOffset;

  /// Kunci: yyyy-MM-dd
  Map<String, DayLog> logs;

  AppData({
    this.name = '',
    this.cityId = 'jakarta',
    this.methodId = 'kemenag',
    this.hijriOffset = 0,
    Map<String, DayLog>? logs,
  }) : logs = logs ?? {};

  Map<String, dynamic> toJson() => {
        'name': name,
        'city': cityId,
        'method': methodId,
        'hijriOffset': hijriOffset,
        'logs': logs.map((k, v) => MapEntry(k, v.toJson())),
      };

  factory AppData.fromJson(Map<String, dynamic> json) => AppData(
        name: json['name'] as String? ?? '',
        cityId: json['city'] as String? ?? 'jakarta',
        methodId: json['method'] as String? ?? 'kemenag',
        hijriOffset: json['hijriOffset'] as int? ?? 0,
        logs: (json['logs'] as Map<String, dynamic>? ?? {}).map(
          (k, v) => MapEntry(k, DayLog.fromJson(v as Map<String, dynamic>)),
        ),
      );

  void pruneOldEntries() {
    final cutoff = DateTime.now().subtract(const Duration(days: 400));
    logs.removeWhere((key, _) {
      final d = DateTime.tryParse(key);
      return d == null || d.isBefore(DateTime(cutoff.year, cutoff.month, cutoff.day));
    });
  }
}

String dateKey(DateTime date) {
  final m = date.month.toString().padLeft(2, '0');
  final d = date.day.toString().padLeft(2, '0');
  return '${date.year}-$m-$d';
}

DateTime dateFromKey(String key) {
  final parts = key.split('-');
  if (parts.length != 3) return DateTime.now();
  return DateTime(
    int.tryParse(parts[0]) ?? 1,
    int.tryParse(parts[1]) ?? 1,
    int.tryParse(parts[2]) ?? 1,
  );
}
