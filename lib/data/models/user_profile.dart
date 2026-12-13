/// Body data of the signed-in user. Matches the planned Firestore document
/// users/{uid} (name, gender, age, height, weight).
class UserProfile {
  const UserProfile({
    required this.name,
    required this.male,
    required this.age,
    required this.heightCm,
    required this.weightKg,
  });

  final String name;
  final bool male;
  final int age;
  final double heightCm;
  final double weightKg;

  Map<String, dynamic> toMap() => {
    'name': name,
    'male': male,
    'age': age,
    'heightCm': heightCm,
    'weightKg': weightKg,
  };

  factory UserProfile.fromMap(Map<String, dynamic> data) {
    return UserProfile(
      name: data['name'] as String,
      male: data['male'] as bool,
      age: (data['age'] as num).toInt(),
      heightCm: (data['heightCm'] as num).toDouble(),
      weightKg: (data['weightKg'] as num).toDouble(),
    );
  }

  /// Same example values DailyGoals.defaults was calculated from.
  static const example = UserProfile(
    name: 'Spartan',
    male: true,
    age: 21,
    heightCm: 170,
    weightKg: 82.5,
  );

  /// Body mass index: kg / m².
  double get bmi => weightKg / ((heightCm / 100) * (heightCm / 100));

  String get bmiLabel {
    final value = bmi;
    if (value < 18.5) return 'Underweight';
    if (value < 25) return 'Normal';
    if (value < 30) return 'Overweight';
    return 'Obese';
  }

  UserProfile copyWith({
    String? name,
    bool? male,
    int? age,
    double? heightCm,
    double? weightKg,
  }) {
    return UserProfile(
      name: name ?? this.name,
      male: male ?? this.male,
      age: age ?? this.age,
      heightCm: heightCm ?? this.heightCm,
      weightKg: weightKg ?? this.weightKg,
    );
  }
}
