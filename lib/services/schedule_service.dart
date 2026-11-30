import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/class_schedule_model.dart';

/// Layanan akses data jadwal perkuliahan pada Cloud Firestore.
/// Tulis dan hapus hanya berhasil untuk akun admin (sesuai Firestore Rules).
class ScheduleService {
  final CollectionReference<Map<String, dynamic>> _col =
      FirebaseFirestore.instance.collection('class_schedules');

  /// Daftar jadwal secara real-time, diurutkan menurut hari lalu jam mulai.
  Stream<List<ClassSchedule>> schedules() {
    return _col.snapshots().map((snap) {
      final list = snap.docs.map(ClassSchedule.fromDoc).toList();
      list.sort((a, b) {
        final h = daftarHari.indexOf(a.hari).compareTo(daftarHari.indexOf(b.hari));
        if (h != 0) return h;
        final ma = a.waktuMulai.hour * 60 + a.waktuMulai.minute;
        final mb = b.waktuMulai.hour * 60 + b.waktuMulai.minute;
        return ma.compareTo(mb);
      });
      return list;
    });
  }

  /// Menambah jadwal baru (id kosong) atau memperbarui jadwal yang ada.
  Future<void> simpan(ClassSchedule s) {
    final doc = s.id.isEmpty ? _col.doc() : _col.doc(s.id);
    final data = s.toMap()..['scheduleId'] = doc.id;
    return doc.set(data);
  }

  Future<void> hapus(String scheduleId) => _col.doc(scheduleId).delete();
}