import 'package:cloud_firestore/cloud_firestore.dart';

/// Model data pengguna (koleksi `users`).
/// Skema mengikuti rancangan database Laporan Minggu 1.
class AppUser {
  final String uid; // = ID dokumen = uid Firebase Authentication
  final String nama;
  final String nim;
  final String email;
  final String programStudi;
  final String role; // student | admin
  final String noTelepon;

  const AppUser({
    required this.uid,
    required this.nama,
    required this.nim,
    required this.email,
    required this.programStudi,
    this.role = 'student',
    this.noTelepon = '',
  });

  bool get isAdmin => role == 'admin';

  Map<String, dynamic> toMap() => {
        'uid': uid,
        'nama': nama,
        'nim': nim,
        'email': email,
        'programStudi': programStudi,
        'role': role,
        'noTelepon': noTelepon,
      };

  factory AppUser.fromDoc(DocumentSnapshot<Map<String, dynamic>> doc) {
    final d = doc.data() ?? <String, dynamic>{};
    return AppUser(
      uid: doc.id,
      nama: (d['nama'] ?? '') as String,
      nim: (d['nim'] ?? '') as String,
      email: (d['email'] ?? '') as String,
      programStudi: (d['programStudi'] ?? '') as String,
      role: (d['role'] ?? 'student') as String,
      noTelepon: (d['noTelepon'] ?? '') as String,
    );
  }
}