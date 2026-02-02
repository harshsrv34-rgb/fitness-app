/// Health data model for storing vitals and activities
class HealthData {
  final int steps;
  final int calories;
  final int sleepMinutes;
  final int healthScore;
  final DateTime date;
  
  HealthData({
    this.steps = 0,
    this.calories = 0,
    this.sleepMinutes = 0,
    this.healthScore = 0,
    required this.date,
  });
  
  Map<String, dynamic> toJson() => {
    'steps': steps,
    'calories': calories,
    'sleepMinutes': sleepMinutes,
    'healthScore': healthScore,
    'date': date.toIso8601String(),
  };
  
  factory HealthData.fromJson(Map<String, dynamic> json) => HealthData(
    steps: json['steps'] ?? 0,
    calories: json['calories'] ?? 0,
    sleepMinutes: json['sleepMinutes'] ?? 0,
    healthScore: json['healthScore'] ?? 0,
    date: DateTime.parse(json['date']),
  );
}

/// Vitals data model for BP, glucose, heart rate
class VitalsData {
  final int? systolic;
  final int? diastolic;
  final int? glucose;
  final int? heartRate;
  final double? weight;
  final DateTime timestamp;
  
  VitalsData({
    this.systolic,
    this.diastolic,
    this.glucose,
    this.heartRate,
    this.weight,
    required this.timestamp,
  });
  
  Map<String, dynamic> toJson() => {
    'systolic': systolic,
    'diastolic': diastolic,
    'glucose': glucose,
    'heartRate': heartRate,
    'weight': weight,
    'timestamp': timestamp.toIso8601String(),
  };
  
  factory VitalsData.fromJson(Map<String, dynamic> json) => VitalsData(
    systolic: json['systolic'],
    diastolic: json['diastolic'],
    glucose: json['glucose'],
    heartRate: json['heartRate'],
    weight: json['weight']?.toDouble(),
    timestamp: DateTime.parse(json['timestamp']),
  );
  
  String get bpStatus {
    if (systolic == null || diastolic == null) return 'N/A';
    if (systolic! < 120 && diastolic! < 80) return 'Normal';
    if (systolic! < 130 && diastolic! < 80) return 'Elevated';
    if (systolic! < 140 || diastolic! < 90) return 'High Stage 1';
    return 'High Stage 2';
  }
}

/// User profile model
class UserProfile {
  final String name;
  final int age;
  final double height;
  final double weight;
  final String? emergencyContact;
  final List<String> medicalConditions;
  
  UserProfile({
    this.name = '',
    this.age = 0,
    this.height = 0,
    this.weight = 0,
    this.emergencyContact,
    this.medicalConditions = const [],
  });
  
  Map<String, dynamic> toJson() => {
    'name': name,
    'age': age,
    'height': height,
    'weight': weight,
    'emergencyContact': emergencyContact,
    'medicalConditions': medicalConditions,
  };
  
  factory UserProfile.fromJson(Map<String, dynamic> json) => UserProfile(
    name: json['name'] ?? '',
    age: json['age'] ?? 0,
    height: json['height']?.toDouble() ?? 0,
    weight: json['weight']?.toDouble() ?? 0,
    emergencyContact: json['emergencyContact'],
    medicalConditions: List<String>.from(json['medicalConditions'] ?? []),
  );
}
