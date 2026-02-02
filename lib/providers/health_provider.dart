import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:pedometer/pedometer.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../data/models/health_data.dart';

/// Health Provider - Manages all health data and step counting
class HealthProvider extends ChangeNotifier {
  int _steps = 0;
  int _calories = 0;
  int _sleepMinutes = 420; // Default 7 hours
  int _healthScore = 75;
  String _stepStatus = 'Loading...';
  
  StreamSubscription<StepCount>? _stepSubscription;
  int _initialSteps = 0;
  bool _isInitialized = false;
  
  List<VitalsData> _vitalsHistory = [];
  UserProfile _userProfile = UserProfile();
  
  // Getters
  int get steps => _steps;
  int get calories => _calories;
  int get sleepMinutes => _sleepMinutes;
  int get healthScore => _healthScore;
  String get stepStatus => _stepStatus;
  List<VitalsData> get vitalsHistory => _vitalsHistory;
  UserProfile get userProfile => _userProfile;
  
  /// Initialize the provider
  Future<void> initialize() async {
    if (_isInitialized) return;
    _isInitialized = true;
    
    await _loadSavedData();
    await _initPedometer();
    _calculateHealthScore();
  }
  
  /// Initialize pedometer for step counting
  Future<void> _initPedometer() async {
    try {
      final status = await Permission.activityRecognition.request();
      
      if (status.isGranted) {
        _stepSubscription = Pedometer.stepCountStream.listen(
          _onStepCount,
          onError: _onStepCountError,
        );
        _stepStatus = 'Active';
      } else {
        _stepStatus = 'Permission Denied';
      }
    } catch (e) {
      _stepStatus = 'Unavailable';
    }
    notifyListeners();
  }
  
  void _onStepCount(StepCount event) {
    if (_initialSteps == 0) {
      _initialSteps = event.steps;
    }
    _steps = event.steps - _initialSteps;
    _calories = (_steps * 0.04).round(); // Approx 0.04 cal per step
    _calculateHealthScore();
    _saveData();
    notifyListeners();
  }
  
  void _onStepCountError(dynamic error) {
    _stepStatus = 'Error';
    notifyListeners();
  }
  
  /// Calculate health score based on activities
  void _calculateHealthScore() {
    int score = 50; // Base score
    
    // Steps contribution (max 25 points)
    if (_steps > 10000) {
      score += 25;
    } else {
      score += ((_steps / 10000) * 25).round();
    }
    
    // Sleep contribution (max 25 points)
    if (_sleepMinutes >= 420 && _sleepMinutes <= 540) {
      score += 25;
    } else if (_sleepMinutes >= 360) {
      score += 15;
    } else {
      score += 5;
    }
    
    _healthScore = score.clamp(0, 100);
  }
  
  /// Log a new vitals entry
  void logVitals(VitalsData vitals) {
    _vitalsHistory.insert(0, vitals);
    if (_vitalsHistory.length > 100) {
      _vitalsHistory = _vitalsHistory.sublist(0, 100);
    }
    _calculateHealthScore();
    _saveData();
    notifyListeners();
  }
  
  /// Update user profile
  void updateProfile(UserProfile profile) {
    _userProfile = profile;
    _saveData();
    notifyListeners();
  }
  
  /// Update sleep duration
  void updateSleep(int minutes) {
    _sleepMinutes = minutes;
    _calculateHealthScore();
    _saveData();
    notifyListeners();
  }
  
  /// Load saved data from SharedPreferences
  Future<void> _loadSavedData() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      _steps = prefs.getInt('steps') ?? 0;
      _calories = prefs.getInt('calories') ?? 0;
      _sleepMinutes = prefs.getInt('sleepMinutes') ?? 420;
      _healthScore = prefs.getInt('healthScore') ?? 75;
      
      // Load profile
      final profileName = prefs.getString('profileName');
      if (profileName != null) {
        _userProfile = UserProfile(
          name: profileName,
          age: prefs.getInt('profileAge') ?? 0,
          height: prefs.getDouble('profileHeight') ?? 0,
          weight: prefs.getDouble('profileWeight') ?? 0,
          emergencyContact: prefs.getString('emergencyContact'),
        );
      }
    } catch (e) {
      // Silent fail - use defaults
    }
    notifyListeners();
  }
  
  /// Save data to SharedPreferences
  Future<void> _saveData() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setInt('steps', _steps);
      await prefs.setInt('calories', _calories);
      await prefs.setInt('sleepMinutes', _sleepMinutes);
      await prefs.setInt('healthScore', _healthScore);
      
      // Save profile
      await prefs.setString('profileName', _userProfile.name);
      await prefs.setInt('profileAge', _userProfile.age);
      await prefs.setDouble('profileHeight', _userProfile.height);
      await prefs.setDouble('profileWeight', _userProfile.weight);
      if (_userProfile.emergencyContact != null) {
        await prefs.setString('emergencyContact', _userProfile.emergencyContact!);
      }
    } catch (e) {
      // Silent fail
    }
  }
  
  @override
  void dispose() {
    _stepSubscription?.cancel();
    super.dispose();
  }
}
