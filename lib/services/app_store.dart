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

  int get unreadNotificationCount =>
      _notifications.where((n) => !n.isRead).length;

  Penugasan? getReplacementById(String id) {
    final idx = _replacements.indexWhere((p) => p.id == id);
    return idx == -1 ? null : _replacements[idx];
  }

  void addReplacement(Penugasan penugasan) {
    _replacements.insert(0, penugasan);
    _notifications.insert(
      0,
      AppNotification(
        id: 'n_${DateTime.now().millisecondsSinceEpoch}',
        userId: penugasan.guruPenggantiId,
        title: 'Penugasan Piket Baru',
        message:
            '${penugasan.guruPenggantiNama} ditugaskan menggantikan ${penugasan.guruAsliNama} di kelas ${penugasan.kelas} (${penugasan.mataPelajaran}) pukul ${penugasan.jam}.',
        type: 'penugasan',
        isRead: false,
        createdAt: DateTime.now(),
      ),
    );
    notifyListeners();
  }

  void updateReplacementStatus(String id, String status) {
    final idx = _replacements.indexWhere((p) => p.id == id);
    if (idx == -1) return;
    final old = _replacements[idx];
    _replacements[idx] = Penugasan(
      id: old.id,
      guruPenggantiId: old.guruPenggantiId,
      guruPenggantiNama: old.guruPenggantiNama,
      guruAsliId: old.guruAsliId,
      guruAsliNama: old.guruAsliNama,
      mataPelajaran: old.mataPelajaran,
      kelas: old.kelas,
      tanggal: old.tanggal,
      jam: old.jam,
      status: status,
    );
    _notifications.insert(
      0,
      AppNotification(
        id: 'n_${DateTime.now().millisecondsSinceEpoch}',
        userId: 'admin',
        title:
            status == 'diterima' ? 'Penugasan Diterima' : 'Penugasan Ditolak',
        message:
            '${old.guruPenggantiNama} telah ${status == 'diterima' ? 'menerima' : 'menolak'} penugasan kelas ${old.kelas} (${old.mataPelajaran}).',
        type: 'perubahan_jadwal',
        isRead: false,
        createdAt: DateTime.now(),
      ),
    );
    notifyListeners();
  }

  void markNotificationRead(String id) {
    final idx = _notifications.indexWhere((n) => n.id == id);
    if (idx == -1 || _notifications[idx].isRead) return;
    final n = _notifications[idx];
    _notifications[idx] = AppNotification(
      id: n.id,
      userId: n.userId,
      title: n.title,
      message: n.message,
      type: n.type,
      isRead: true,
      createdAt: n.createdAt,
    );
    notifyListeners();
  }

  void markAllNotificationsRead() {
    for (int i = 0; i < _notifications.length; i++) {
      final n = _notifications[i];
      if (!n.isRead) {
        _notifications[i] = AppNotification(
          id: n.id,
          userId: n.userId,
          title: n.title,
          message: n.message,
          type: n.type,
          isRead: true,
          createdAt: n.createdAt,
        );
      }
    }
    notifyListeners();
  }

  void updateCurrentUserProfile({
    required String nama,
    required String nip,
    required String noHp,
  }) {
    if (_currentUser == null) return;
    final u = _currentUser!;
    _currentUser = AppUser(
      uid: u.uid,
      email: u.email,
      nama: nama,
      role: u.role,
      nip: nip,
      noHp: noHp,
      photoUrl: u.photoUrl,
    );
    notifyListeners();
  }

  void toggleTeacherAvailabilityByEmail(String email, bool tersedia) {
    final idx = _teachers.indexWhere(
      (g) => g.email.toLowerCase() == email.toLowerCase(),
    );
    if (idx == -1) return;
    final g = _teachers[idx];
    _teachers[idx] = Guru(
      id: g.id,
      nama: g.nama,
      nip: g.nip,
      email: g.email,
      noHp: g.noHp,
      mataPelajaran: g.mataPelajaran,
      tersedia: tersedia,
      aktif: g.aktif,
    );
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
