class Activity {
  int? id;
  String title;
  String category;
  int duration;
  int calories;
  DateTime date;

  Activity({
    this.id,
    required this.title,
    required this.category,
    required this.duration,
    required this.calories,
    required this.date,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'title': title,
      'category': category,
      'duration': duration,
      'calories': calories,
      'date': date.toIso8601String(),
    };
  }

  factory Activity.fromMap(Map<String, dynamic> map) {
    return Activity(
      id: map['id'],
      title: map['title'],
      category: map['category'],
      duration: map['duration'],
      calories: map['calories'],
      date: DateTime.parse(map['date']),
    );
  }

  Activity copyWith({
    int? id,
    String? title,
    String? category,
    int? duration,
    int? calories,
    DateTime? date,
  }) {
    return Activity(
      id: id ?? this.id,
      title: title ?? this.title,
      category: category ?? this.category,
      duration: duration ?? this.duration,
      calories: calories ?? this.calories,
      date: date ?? this.date,
    );
  }

  @override
  String toString() {
    return 'Activity(id: $id, title: $title, category: $category, duration: $duration, calories: $calories, date: $date)';
  }
}