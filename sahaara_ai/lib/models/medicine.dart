enum MedType { tablet, capsule, syrup, bottle }

enum MealTiming { anytime, beforeMeal, afterMeal }

enum DoseStatus { taken, upcoming, dueNow, missed }

extension MedTypeX on MedType {
  String get label {
    switch (this) {
      case MedType.tablet:
        return 'Tablet';
      case MedType.capsule:
        return 'Capsule';
      case MedType.syrup:
        return 'Syrup';
      case MedType.bottle:
        return 'Bottle';
    }
  }

  String get asset => 'assets/illustrations/$name.svg';
}

extension MealTimingX on MealTiming {
  String get label {
    switch (this) {
      case MealTiming.anytime:
        return 'Any time';
      case MealTiming.beforeMeal:
        return 'Before meal';
      case MealTiming.afterMeal:
        return 'After meal';
    }
  }
}

String two(int n) => n.toString().padLeft(2, '0');

String dateKey(DateTime d) => '${d.year}-${two(d.month)}-${two(d.day)}';

class Medicine {
  final String id;
  final String name;
  final String dosage;
  final MedType type;
  final MealTiming meal;
  final int hour;
  final int minute;
  final String notes;

  /// Date (yyyy-MM-dd) on which the dose was last marked as taken.
  final String? lastTaken;

  const Medicine({
    required this.id,
    required this.name,
    required this.dosage,
    required this.type,
    required this.meal,
    required this.hour,
    required this.minute,
    this.notes = '',
    this.lastTaken,
  });

  int get minutesOfDay => hour * 60 + minute;

  String get timeLabel {
    final h = hour % 12 == 0 ? 12 : hour % 12;
    return '$h:${two(minute)} ${hour < 12 ? 'AM' : 'PM'}';
  }

  bool isTakenOn(DateTime now) => lastTaken == dateKey(now);

  /// taken -> already marked today
  /// upcoming -> time not reached yet
  /// dueNow -> time reached, within 60 minutes
  /// missed -> more than 60 minutes late and not taken
  DoseStatus statusAt(DateTime now) {
    if (isTakenOn(now)) return DoseStatus.taken;
    final scheduled = DateTime(now.year, now.month, now.day, hour, minute);
    if (now.isBefore(scheduled)) return DoseStatus.upcoming;
    if (now.difference(scheduled).inMinutes <= 60) return DoseStatus.dueNow;
    return DoseStatus.missed;
  }

  Medicine copyWith({String? lastTaken, bool clearTaken = false}) => Medicine(
        id: id,
        name: name,
        dosage: dosage,
        type: type,
        meal: meal,
        hour: hour,
        minute: minute,
        notes: notes,
        lastTaken: clearTaken ? null : (lastTaken ?? this.lastTaken),
      );

  // JSON keys match the Node.js / MySQL backend (see backend/server.js).
  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'dosage': dosage,
        'type': type.name,
        'meal': meal.name,
        'hour': hour,
        'minute': minute,
        'notes': notes,
        'lastTaken': lastTaken,
      };

  factory Medicine.fromJson(Map<String, dynamic> j) => Medicine(
        id: j['id'].toString(),
        name: j['name'] as String,
        dosage: j['dosage'] as String,
        type: MedType.values.firstWhere((e) => e.name == j['type'],
            orElse: () => MedType.tablet),
        meal: MealTiming.values.firstWhere((e) => e.name == j['meal'],
            orElse: () => MealTiming.anytime),
        hour: j['hour'] as int,
        minute: j['minute'] as int,
        notes: (j['notes'] ?? '') as String,
        lastTaken: j['lastTaken'] as String?,
      );
}
