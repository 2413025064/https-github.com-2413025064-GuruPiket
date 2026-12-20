import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';

import '../models/app_models.dart';

/// Dilempar ketika akun Firebase Authentication belum memiliki profil Firestore
/// yang valid atau role akunnya tidak dikenali.
class UserProfileException implements Exception {
  final String message;

  const UserProfileException(this.message);

  @override
  String toString() => message;
}

class FirebaseService {
  FirebaseService({FirebaseAuth? auth, FirebaseFirestore? firestore})
      : _auth = auth ?? FirebaseAuth.instance,
        _firestore = firestore ?? FirebaseFirestore.instance;

  final FirebaseAuth _auth;
  final FirebaseFirestore _firestore;

  User? get currentAuthUser => _auth.currentUser;

  CollectionReference<Map<String, dynamic>> get _usersCollection =>
      _firestore.collection('users');

  /// Login hanya berhasil jika kredensial Firebase Auth valid DAN dokumen
  /// users/{uid} tersedia dengan role yang dikenal.
  ///
  /// Tidak ada pembuatan profil otomatis dan tidak ada penentuan role dari
  /// alamat email. Akun tanpa profil harus disiapkan oleh Admin/pengelola.
  Future<AppUser> login(String email, String password) async {
    try {
      final credential = await _auth.signInWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );

      final firebaseUser = credential.user;
      if (firebaseUser == null) {
        throw const UserProfileException(
          'Akun Firebase tidak dapat dibaca. Silakan coba login kembali.',
        );
      }

      try {
        return await getUserData(firebaseUser.uid);
      } catch (_) {
        // Jangan biarkan sesi Auth aktif jika profil tidak valid/tidak dapat
        // dimuat. Sign-out bersifat lokal pada Firebase Auth.
        try {
          await _auth.signOut();
        } catch (signOutError) {
          debugPrint('Gagal membersihkan sesi login: $signOutError');
        }
        rethrow;
      }
    } on FirebaseAuthException catch (e, stackTrace) {
      debugPrint('Login Firebase gagal (${e.code}).');
      debugPrintStack(stackTrace: stackTrace);
      rethrow;
    }
  }

  /// Mengambil profil berdasarkan UID akun yang sedang terautentikasi.
  /// Role dinormalisasi menjadi "Admin" atau "Guru" agar tetap kompatibel
  /// dengan pemeriksaan role pada halaman-halaman aplikasi saat ini.
  Future<AppUser> getUserData(String uid) async {
    try {
      final document = await _usersCollection.doc(uid).get();

      if (!document.exists) {
        throw const UserProfileException(
          'Profil akun belum terdaftar di database. Hubungi Admin sekolah.',
        );
      }

      final data = document.data();
      if (data == null) {
        throw const UserProfileException(
          'Data profil akun tidak dapat dibaca. Hubungi Admin sekolah.',
        );
      }

      final rawRole = (data['role'] ?? '').toString().trim().toLowerCase();
      final String normalizedRole;

      if (rawRole == 'admin') {
        normalizedRole = 'Admin';
      } else if (rawRole == 'guru') {
        normalizedRole = 'Guru';
      } else {
        throw const UserProfileException(
          'Role akun belum valid. Hubungi Admin sekolah untuk memperbaikinya.',
        );
      }

      final storedEmail = (data['email'] ?? '').toString().trim();
      final authEmail = (_auth.currentUser?.email ?? '').trim();

      if (storedEmail.isNotEmpty &&
          authEmail.isNotEmpty &&
          storedEmail.toLowerCase() != authEmail.toLowerCase()) {
        throw const UserProfileException(
          'Email pada profil tidak sesuai dengan akun Firebase. '
          'Hubungi Admin sekolah untuk memperbaikinya.',
        );
      }

      // Gunakan email dari Firebase Authentication sebagai email aktif agar
      // query dan validasi Firestore selalu cocok dengan token pengguna.
      final profileEmail = authEmail.isNotEmpty ? authEmail : storedEmail;

      if (profileEmail.isEmpty) {
        throw const UserProfileException(
          'Email profil tidak tersedia. Hubungi Admin sekolah.',
        );
      }

      final name = (data['nama'] ?? '').toString().trim();

      return AppUser(
        uid: uid,
        email: profileEmail,
        nama: name.isEmpty ? 'Pengguna' : name,
        role: normalizedRole,
        nip: (data['nip'] ?? '').toString(),
        noHp: (data['noHp'] ?? '').toString(),
        photoUrl: data['photoUrl']?.toString(),
      );
    } on UserProfileException {
      rethrow;
    } on FirebaseException catch (e, stackTrace) {
      debugPrint('Firestore gagal memuat profil (${e.code}).');
      debugPrintStack(stackTrace: stackTrace);
      rethrow;
    }
  }

  Future<void> logout() async {
    await _auth.signOut();
  }
}
