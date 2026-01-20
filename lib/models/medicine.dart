class Medicine {
  final int? id;
  final String name;
  final String dose;
  final DateTime time;

  Medicine({
    this.id,
    required this.name,
    required this.dose,
    required this.time,
  });

  // Convert Medicine to Map for SQLite
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'dose': dose,
      'time': time.millisecondsSinceEpoch,
    };
  }

  // Create Medicine from Map
  factory Medicine.fromMap(Map<String, dynamic> map) {
    return Medicine(
      id: map['id'],
      name: map['name'],
      dose: map['dose'],
      time: DateTime.fromMillisecondsSinceEpoch(map['time']),
    );
  }

  // For sorting by time
  int compareTo(Medicine other) {
    final thisMinutes = time.hour * 60 + time.minute;
    final otherMinutes = other.time.hour * 60 + other.time.minute;
    return thisMinutes.compareTo(otherMinutes);
  }

  // Copy with method for updates
  Medicine copyWith({
    int? id,
    String? name,
    String? dose,
    DateTime? time,
  }) {
    return Medicine(
      id: id ?? this.id,
      name: name ?? this.name,
      dose: dose ?? this.dose,
      time: time ?? this.time,
    );
  }
}