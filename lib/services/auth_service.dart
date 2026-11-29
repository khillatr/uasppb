import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';

import '../models/user_model.dart';
import 'user_service.dart';

class AuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _db = FirebaseFirestore.instance;
  final UserService _users = UserService();

  User? get currentUser => _auth.currentUser;

  /// Memantau status login (dipakai AuthGate di main.dart).
  Stream<User?> get authChanges => _auth.authStateChanges();

  /// Registrasi + menyimpan profil ke users/{uid} (role: student).
  Future<UserCredential> register({
    required String email,
    required String password,
    String nama = '',
    String nim = '',
    String programStudi = '',
    String noTelepon = '',
  }) async {
    final cred = await _auth.createUserWithEmailAndPassword(
      email: email.trim(),
      password: password,
    );
    try {
      await _users.createProfile(
        AppUser(
          uid: cred.user!.uid,
          nama: nama.trim(),
          nim: nim.trim(),
          email: email.trim(),
          programStudi: programStudi.trim(),
          noTelepon: noTelepon.trim(),
        ),
      );
    } catch (e) {
      // Akun tetap terbuat; kemungkinan Firestore Rules menolak write.
      debugPrint('Gagal menyimpan profil users: $e');
    }
    return cred;
  }

  Future<UserCredential> login({
    required String email,
    required String password,
  }) {
    return _auth.signInWithEmailAndPassword(
      email: email.trim(),
      password: password,
    );
  }

  Future<void> logout() => _auth.signOut();

  /// Mengambil role pengguna ('student' atau 'admin').
  Future<String> getRole(String uid) => _users.getRole(uid);

  /// Membaca profil pengguna dari koleksi `users`.
  Future<Map<String, dynamic>?> getProfile(String uid) async {
    try {
      final doc = await _db.collection('users').doc(uid).get();
      return doc.data();
    } catch (e) {
      debugPrint('Gagal membaca profil: $e');
      return null;
    }
  }

  /// Pesan error berbahasa Indonesia untuk ditampilkan di UI.
  static String errorMessage(FirebaseAuthException e) {
    switch (e.code) {
      case 'invalid-email':
        return 'Format email tidak valid.';
      case 'user-not-found':
      case 'wrong-password':
      case 'invalid-credential':
        return 'Email atau password salah.';
      case 'user-disabled':
        return 'Akun ini dinonaktifkan.';
      case 'email-already-in-use':
        return 'Email sudah terdaftar. Silakan login.';
      case 'weak-password':
        return 'Password terlalu lemah (minimal 6 karakter).';
      case 'network-request-failed':
        return 'Tidak ada koneksi internet.';
      case 'too-many-requests':
        return 'Terlalu banyak percobaan. Coba lagi nanti.';
      default:
        return 'Terjadi kesalahan (${e.code}).';
    }
  }
}