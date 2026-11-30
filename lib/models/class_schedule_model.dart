import 'package:cloud_firestore/cloud_firestore.dart';

const daftarHari = [
  'Senin',
  'Selasa',
  'Rabu',
  'Kamis',
  'Jumat',
  'Sabtu',
  'Minggu',
];

/// Model jadwal perkuliahan (koleksi `class_schedules`).
/// Skema mengikuti rancangan database Laporan Minggu 1.
class ClassSchedule {
  final String id; // = scheduleId (ID dokumen Firestore)
  final String roomId;
  final String namaMataKuliah;
  final String hari;
  final DateTime waktuMulai;
  final DateTime waktuSelesai;
  final String dosen;

  const ClassSchedule({
    this.id = '',
    required this.roomId,
    required this.namaMataKuliah,
    required this.hari,
    required this.waktuMulai,
    required this.waktuSelesai,
    this.dosen = '',
  });

  /// Timestamp jadwal berulang: tanggalnya diambil dari hari terdekat
  /// yang cocok dengan [hari], hanya jamnya yang dipakai pengecekan bentrok.
  static DateTime waktuAcuan(String hari, int jam, int menit) {
    final idx = daftarHari.indexOf(hari);
    if (idx < 0) throw ArgumentError('Hari tidak dikenal: $hari');
    final target = idx + 1; // DateTime.weekday: 1 = Senin
    final now = DateTime.now();
    var d = DateTime(now.year, now.month, now.day);
    while (d.weekday != target) {
      d = d.add(const Duration(days: 1));
    }
    return DateTime(d.year, d.month, d.day, jam, menit);
  }

  Map<String, dynamic> toMap() => {
        'scheduleId': id,
        'roomId': roomId,
        'namaMataKuliah': namaMataKuliah,
        'hari': hari,
        'waktuMulai': Timestamp.fromDate(waktuMulai),
        'waktuSelesai': Timestamp.fromDate(waktuSelesai),
        'dosen': dosen,
      };

  factory ClassSchedule.fromDoc(DocumentSnapshot<Map<String, dynamic>> doc) {
    final d = doc.data() ?? <String, dynamic>{};
    DateTime toDate(dynamic v) => v is Timestamp ? v.toDate() : DateTime.now();

    return ClassSchedule(
      id: doc.id,
      roomId: (d['roomId'] ?? '').toString(),
      namaMataKuliah: (d['namaMataKuliah'] ?? '').toString(),
      hari: (d['hari'] ?? '').toString(),
      waktuMulai: toDate(d['waktuMulai']),
      waktuSelesai: toDate(d['waktuSelesai']),
      dosen: (d['dosen'] ?? '').toString(),
    );
  }
}