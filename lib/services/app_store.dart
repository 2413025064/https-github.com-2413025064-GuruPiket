import 'package:flutter/foundation.dart';

import '../models/app_models.dart';
import 'dummy_data.dart';
import 'firebase_service.dart';

class AppStore extends ChangeNotifier {
  AppStore({FirebaseService? firebaseService})
      : _firebaseService = firebaseService ?? FirebaseService();

  final FirebaseService _firebaseService;

  AppUser? _currentUser;
  bool _isLoading = false;

  final List<Guru> _teachers = List<Guru>.from(DummyData.daftarGuru);
  final List<Jadwal> _schedules = List<Jadwal>.from(DummyData.daftarJadwal);
  final List<Penugasan> _replacements =
      List<Penugasan>.from(DummyData.daftarPenugasan);
  final List<AppNotification> _notifications =
      List<AppNotification>.from(DummyData.daftarNotifikasi);

  AppUser? get currentUser => _currentUser;
  bool get isLoading => _isLoading;

  List<Guru> get teachers => List.unmodifiable(_teachers);
  List<Jadwal> get schedules => List.unmodifiable(_schedules);
  List<Penugasan> get replacements => List.unmodifiable(_replacements);
  List<AppNotification> get notifications => List.unmodifiable(_notifications);

  int get totalGuruAktif => _teachers.where((g) => g.aktif).length;
  int get perluPenggantiCount =>
      _replacements.where((p) => p.status == 'menunggu').length;

  void addTeacher(Guru guru) {
    _teachers.insert(0, guru);
    notifyListeners();
  }

  void updateTeacher(Guru updated) {
    final idx = _teachers.indexWhere((g) => g.id == updated.id);
    if (idx != -1) {
      _teachers[idx] = updated;
      notifyListeners();
    }
  }

  void deleteTeacher(String id) {
    _teachers.removeWhere((g) => g.id == id);
    notifyListeners();
  }

  void addSchedule(Jadwal jadwal) {
    _schedules.insert(0, jadwal);
    notifyListeners();
  }

  void updateSchedule(Jadwal updated) {
    final idx = _schedules.indexWhere((j) => j.id == updated.id);
    if (idx != -1) {
      _schedules[idx] = updated;
      notifyListeners();
    }
  }

  void deleteSchedule(String id) {
    _schedules.removeWhere((j) => j.id == id);
    notifyListeners();
  }

  Future<bool> checkSession() async {
    _isLoading = true;
    notifyListeners();

    try {
      final firebaseUser = _firebaseService.currentAuthUser;
      if (firebaseUser == null) {
        _currentUser = null;
        return false;
      }

      _currentUser = await _firebaseService.getUserData(firebaseUser.uid);
      return true;
    } on UserProfileException catch (e) {
      debugPrint('Sesi tidak memiliki profil valid: $e');
      _currentUser = null;
      try {
        await _firebaseService.logout();
      } catch (_) {}
      return false;
    } catch (e) {
      _currentUser = null;
      debugPrint('Sesi belum dapat dipulihkan: $e');
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> loginUser(String email, String password) async {
    _isLoading = true;
    notifyListeners();

    try {
      _currentUser = await _firebaseService.login(
        email.trim(),
        password,
      );
    } catch (_) {
      _currentUser = null;
      rethrow;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> logoutUser() async {
    try {
      await _firebaseService.logout();
    } finally {
      _currentUser = null;
      notifyListeners();
    }
  }

  void setLoading(bool value) {
    _isLoading = value;
    notifyListeners();
  }
}