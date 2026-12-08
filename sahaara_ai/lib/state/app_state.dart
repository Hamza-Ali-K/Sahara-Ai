import 'dart:async';
import 'dart:convert';

import 'package:crypto/crypto.dart';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/medicine.dart';

/// App-wide state: login session + medicine list.
///
/// Data is kept on the device (SharedPreferences) so the frontend works on its
/// own. When the Node.js API is ready, only the methods in this class need to
/// call the REST endpoints instead - the screens do not change.
class AppState extends ChangeNotifier {
  static const _usersKey = 'sahaara_users';
  static const _sessionKey = 'sahaara_session';
  static const _medsPrefix = 'sahaara_meds_';
  static const demoEmail = 'demo@sahaara.ai';
  static const demoPassword = 'demo123';

  late SharedPreferences _prefs;
  Timer? _ticker;

  DateTime now = DateTime.now();
  String? _email;
  String? _name;
  List<Medicine> _meds = [];

  bool get isLoggedIn => _email != null;
  String get userName => _name ?? '';
  String get userEmail => _email ?? '';

  List<Medicine> get medicines {
    final copy = List<Medicine>.from(_meds);
    copy.sort((a, b) => a.minutesOfDay.compareTo(b.minutesOfDay));
    return copy;
  }

  int get totalCount => _meds.length;
  int get takenCount => _meds.where((m) => m.isTakenOn(now)).length;
  int get dueNowCount =>
      _meds.where((m) => m.statusAt(now) == DoseStatus.dueNow).length;

  Medicine? get nextUp {
    for (final m in medicines) {
      if (m.statusAt(now) == DoseStatus.upcoming) return m;
    }
    return null;
  }

  Future<void> init() async {
    _prefs = await SharedPreferences.getInstance();
    final users = _readUsers();
    if (!users.containsKey(demoEmail)) {
      users[demoEmail] = {'name': 'Demo User', 'hash': _hash(demoPassword)};
      await _writeUsers(users);
      await _saveMeds(demoEmail, _demoMedicines());
    }
    final session = _prefs.getString(_sessionKey);
    if (session != null && users.containsKey(session)) {
      _openSession(session, (users[session] as Map)['name'] as String);
    }
    _ticker = Timer.periodic(const Duration(seconds: 30), (_) {
      now = DateTime.now();
      notifyListeners();
    });
  }

  @override
  void dispose() {
    _ticker?.cancel();
    super.dispose();
  }

  // ---------------------------------------------------------------- auth

  /// Returns an error message, or null on success.
  Future<String?> signup(String name, String email, String password) async {
    final key = email.trim().toLowerCase();
    final users = _readUsers();
    if (users.containsKey(key)) {
      return 'An account with this email already exists. Please log in.';
    }
    users[key] = {'name': name.trim(), 'hash': _hash(password)};
    await _writeUsers(users);
    await _prefs.setString(_sessionKey, key);
    _openSession(key, name.trim());
    notifyListeners();
    return null;
  }

  /// Returns an error message, or null on success.
  Future<String?> login(String email, String password) async {
    final key = email.trim().toLowerCase();
    final user = _readUsers()[key];
    if (user == null || (user as Map)['hash'] != _hash(password)) {
      return 'Email or password is incorrect. Please try again.';
    }
    await _prefs.setString(_sessionKey, key);
    _openSession(key, user['name'] as String);
    notifyListeners();
    return null;
  }

  Future<void> logout() async {
    await _prefs.remove(_sessionKey);
    _email = null;
    _name = null;
    _meds = [];
    notifyListeners();
  }

  // ------------------------------------------------------------ medicines

  /// Returns an error message, or null on success.
  Future<String?> addMedicine({
    required String name,
    required String dosage,
    required MedType type,
    required MealTiming meal,
    required int hour,
    required int minute,
    String notes = '',
  }) async {
    final clash = _meds.any((m) =>
        m.name.toLowerCase() == name.trim().toLowerCase() &&
        m.hour == hour &&
        m.minute == minute);
    if (clash) return 'This medicine is already added at the same time.';
    _meds.add(Medicine(
      id: DateTime.now().microsecondsSinceEpoch.toString(),
      name: name.trim(),
      dosage: dosage.trim(),
      type: type,
      meal: meal,
      hour: hour,
      minute: minute,
      notes: notes.trim(),
    ));
    await _persist();
    return null;
  }

  Future<void> markTaken(String id) async {
    final today = dateKey(DateTime.now());
    _meds = [
      for (final m in _meds) m.id == id ? m.copyWith(lastTaken: today) : m
    ];
    await _persist();
  }

  Future<void> undoTaken(String id) async {
    _meds = [
      for (final m in _meds) m.id == id ? m.copyWith(clearTaken: true) : m
    ];
    await _persist();
  }

  Future<void> deleteMedicine(String id) async {
    _meds = _meds.where((m) => m.id != id).toList();
    await _persist();
  }

  // -------------------------------------------------------------- helpers

  void _openSession(String email, String name) {
    _email = email;
    _name = name;
    _meds = _loadMeds(email);
  }

  Future<void> _persist() async {
    await _saveMeds(_email!, _meds);
    notifyListeners();
  }

  String _hash(String p) => sha256.convert(utf8.encode(p)).toString();

  Map<String, dynamic> _readUsers() {
    final raw = _prefs.getString(_usersKey);
    if (raw == null) return {};
    return Map<String, dynamic>.from(jsonDecode(raw) as Map);
  }

  Future<void> _writeUsers(Map<String, dynamic> users) =>
      _prefs.setString(_usersKey, jsonEncode(users));

  List<Medicine> _loadMeds(String email) {
    final raw = _prefs.getString('$_medsPrefix$email');
    if (raw == null) return [];
    try {
      return (jsonDecode(raw) as List)
          .map((e) => Medicine.fromJson(Map<String, dynamic>.from(e as Map)))
          .toList();
    } catch (_) {
      return [];
    }
  }

  Future<void> _saveMeds(String email, List<Medicine> meds) => _prefs.setString(
      '$_medsPrefix$email', jsonEncode(meds.map((m) => m.toJson()).toList()));

  List<Medicine> _demoMedicines() => const [
        Medicine(
            id: 'd1',
            name: 'Omeprazole',
            dosage: '20 mg',
            type: MedType.capsule,
            meal: MealTiming.beforeMeal,
            hour: 7,
            minute: 30),
        Medicine(
            id: 'd2',
            name: 'Metformin',
            dosage: '500 mg',
            type: MedType.tablet,
            meal: MealTiming.afterMeal,
            hour: 9,
            minute: 0),
        Medicine(
            id: 'd3',
            name: 'Calcium + Vitamin D',
            dosage: '1 tablet',
            type: MedType.bottle,
            meal: MealTiming.afterMeal,
            hour: 13,
            minute: 30),
        Medicine(
            id: 'd4',
            name: 'Cough syrup',
            dosage: '10 ml',
            type: MedType.syrup,
            meal: MealTiming.anytime,
            hour: 18,
            minute: 0),
        Medicine(
            id: 'd5',
            name: 'Amlodipine',
            dosage: '5 mg',
            type: MedType.tablet,
            meal: MealTiming.anytime,
            hour: 21,
            minute: 30),
      ];
}
