import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/room_model.dart';

/// Layanan akses data ruangan pada Cloud Firestore.
class RoomService {
  final CollectionReference<Map<String, dynamic>> _col =
      FirebaseFirestore.instance.collection('rooms');

  /// Daftar ruangan secara real-time, diurutkan berdasarkan nama.
  /// Jika [hanyaAktif] true, ruangan nonaktif tidak ikut ditampilkan.
  Stream<List<Room>> rooms({bool hanyaAktif = true}) {
    return _col.snapshots().map((snap) {
      final list = snap.docs
          .map(Room.fromDoc)
          .where((r) => !hanyaAktif || r.statusAktif)
          .toList()
        ..sort((a, b) => a.nama.compareTo(b.nama));
      return list;
    });
  }

  /// Mengambil satu ruangan. Null jika dokumen tidak ada.
  Future<Room?> getRoom(String roomId) async {
    final doc = await _col.doc(roomId).get();
    return doc.exists ? Room.fromDoc(doc) : null;
  }

  /// Menambah ruangan baru atau menimpa data ruangan dengan ID yang sama.
  /// Hanya berhasil untuk akun admin (sesuai Firestore Rules).
  Future<void> saveRoom(Room room) => _col.doc(room.id).set(room.toMap());

  /// Mengaktifkan atau menonaktifkan ruangan tanpa menghapus datanya.
  /// Hanya berhasil untuk akun admin.
  Future<void> setStatusAktif(String roomId, bool aktif) =>
      _col.doc(roomId).update({'statusAktif': aktif});
}