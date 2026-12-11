// ============================================================
// models/trip.dart : a planned trip (destination, dates, notes)
// ============================================================

class Trip {
  final String id;
  final String countryCode;
  final String countryName;
  final DateTime start;
  final DateTime end;
  final String notes;

  const Trip({
    required this.id,
    required this.countryCode,
    required this.countryName,
    required this.start,
    required this.end,
    required this.notes,
  });

  // ---------- toJson / fromJson: used by shared_preferences ----------
  Map<String, dynamic> toJson() => {
        'id': id,
        'countryCode': countryCode,
        'countryName': countryName,
        'start': start.toIso8601String(),
        'end': end.toIso8601String(),
        'notes': notes,
      };

  factory Trip.fromJson(Map<String, dynamic> json) => Trip(
        id: json['id'] as String,
        countryCode: json['countryCode'] as String,
        countryName: json['countryName'] as String,
        start: DateTime.parse(json['start'] as String),
        end: DateTime.parse(json['end'] as String),
        notes: (json['notes'] as String?) ?? '',
      );

  // ---------- Date formatting without extra packages ----------
  static String formatDate(DateTime d) =>
      '${d.day.toString().padLeft(2, '0')}/${d.month.toString().padLeft(2, '0')}/${d.year}';

  String get dateRangeText => '${formatDate(start)} → ${formatDate(end)}';
}
