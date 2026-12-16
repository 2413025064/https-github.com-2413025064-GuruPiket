import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/app_models.dart';

class FirebaseService {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  User? get currentAuthUser => _auth.currentUser;

  Future<AppUser> login(String email, String password) async {
    try {
      UserCredential cred = await _auth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );
      return await getUserData(cred.user!.uid);
    } on FirebaseAuthException catch (e) {
      if (e.code == 'user-not-found' || e.code == 'invalid-credential') {
        return await _autoRegisterForTesting(email, password);
      }
      throw Exception('Gagal login: ${e.message}');
    } catch (e) {
      throw Exception('Terjadi kesalahan sistem: $e');
    }
  }

  Future<AppUser> getUserData(String uid) async {
    try {
      DocumentSnapshot doc =
          await _firestore.collection('users').doc(uid).get();

      if (doc.exists) {
        final data = doc.data() as Map<String, dynamic>;
        return AppUser(
          uid: uid,
          email: data['email'] ?? '',
          nama: data['nama'] ?? 'Pengguna Baru',
          role: data['role'] ?? 'Guru',
        );
      } else {
        // PERBAIKAN: Jika data di database kosong, jangan crash! Buatkan data baru.
        String currentEmail = _auth.currentUser?.email ?? 'admin@sekolah.com';
        String role =
            currentEmail.toLowerCase().contains('admin') ? 'Admin' : 'Guru';

        AppUser recoveredUser = AppUser(
          uid: uid,
          email: currentEmail,
          nama:
              role == 'Admin' ? 'Admin Utama (Pemulihan)' : 'Guru (Pemulihan)',
          role: role,
        );

        await _firestore.collection('users').doc(uid).set({
          'email': recoveredUser.email,
          'nama': recoveredUser.nama,
          'role': recoveredUser.role,
          'createdAt': FieldValue.serverTimestamp(),
        });

        return recoveredUser;
      }
    } catch (e) {
      // Menangkap error FirebaseException agar tidak menjadi layar merah JavaScript
      throw Exception(
          'Gagal memuat profil dari Firestore. Pastikan koneksi aman.');
    }
  }

  Future<void> logout() async {
    await _auth.signOut();
  }

  Future<AppUser> _autoRegisterForTesting(String email, String password) async {
    UserCredential cred = await _auth.createUserWithEmailAndPassword(
        email: email, password: password);
    String role = email.toLowerCase().contains('admin') ? 'Admin' : 'Guru';

    AppUser newUser = AppUser(
      uid: cred.user!.uid,
      email: email,
      nama: role == 'Admin' ? 'Admin Utama' : 'Guru Pengajar',
      role: role,
    );

    await _firestore.collection('users').doc(newUser.uid).set({
      'email': newUser.email,
      'nama': newUser.nama,
      'role': newUser.role,
      'createdAt': FieldValue.serverTimestamp(),
    });

    return newUser;
  }
}
