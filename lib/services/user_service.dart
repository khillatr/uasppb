import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/user_model.dart';

/// Layanan akses data profil pengguna pada Cloud Firestore.
class UserService {
  final CollectionReference<Map<String, dynamic>> _col =
      FirebaseFirestore.instance.collection('users');

  /// Menyimpan profil baru ke users/{uid}.
  /// Role dipaksa 'student' karena Firestore Rules menolak nilai lain.
  Future<void> createProfile(AppUser user) {
    final data = user.toMap()..['role'] = 'student';
    return _col.doc(user.uid).set(data);
  }

  /// Mengambil profil berdasarkan uid. Null jika dokumen belum ada.
  Future<AppUser?> getProfile(String uid) async {
    final doc = await _col.doc(uid).get();
    return doc.exists ? AppUser.fromDoc(doc) : null;
  }

  /// Mengambil role pengguna ('student' atau 'admin').
  Future<String> getRole(String uid) async {
    final profile = await getProfile(uid);
    return profile?.role ?? 'student';
  }

  /// Memperbarui data profil. Field role tidak ikut diubah.
  Future<void> updateProfile(
    String uid, {
    String? nama,
    String? programStudi,
    String? noTelepon,
  }) {
    final data = <String, dynamic>{
      'nama': ?nama,
      'programStudi': ?programStudi,
      'noTelepon': ?noTelepon,
    };
    return _col.doc(uid).update(data);
  }
}