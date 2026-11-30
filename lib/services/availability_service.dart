import 'package:cloud_firestore/cloud_firestore.dart';

import '../utils/jadwal_util.dart';

/// Satu sumber bentrok yang ditemukan saat pengecekan ketersediaan.
class BentrokInfo {
  final String jenis; // 'kuliah' | 'peminjaman'
  final String keterangan;

  const BentrokInfo({required this.jenis, required this.keterangan});
}

/// Memeriksa apakah ruangan tersedia pada tanggal dan jam tertentu.
/// Sumber pemeriksaan: class_schedules dan bookings berstatus approved.
class AvailabilityService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  /// Mengembalikan daftar bentrok. Daftar kosong berarti ruangan tersedia.
  /// [waktuMulai] dan [waktuSelesai] berupa tanggal + jam lengkap.
  Future<List<BentrokInfo>> cariBentrok({
    required String roomId,
    required DateTime waktuMulai,
    required DateTime waktuSelesai,
  }) async {
    if (!waktuSelesai.isAfter(waktuMulai)) {
      throw ArgumentError('Waktu selesai harus lebih akhir dari waktu mulai.');
    }

    final hasil = <BentrokInfo>[];
    hasil.addAll(await _bentrokKuliah(roomId, waktuMulai, waktuSelesai));
    hasil.addAll(await _bentrokPeminjaman(roomId, waktuMulai, waktuSelesai));
    return hasil;
  }

  /// Cara singkat: true jika tidak ada bentrok sama sekali.
  Future<bool> tersedia({
    required String roomId,
    required DateTime waktuMulai,
    required DateTime waktuSelesai,
  }) async {
    final bentrok = await cariBentrok(
      roomId: roomId,
      waktuMulai: waktuMulai,
      waktuSelesai: waktuSelesai,
    );
    return bentrok.isEmpty;
  }

  /// Jadwal kuliah berulang tiap pekan: dicocokkan lewat nama hari dan jam.
  /// Tanggal pada timestamp class_schedules diabaikan, hanya jamnya yang dipakai.
  Future<List<BentrokInfo>> _bentrokKuliah(
    String roomId,
    DateTime mulai,
    DateTime selesai,
  ) async {
    // Peminjaman dibatasi dalam satu hari. Rentang lintas hari tidak dicek di sini.
    final hari = JadwalUtil.namaHari(mulai);
    final snap = await _db
        .collection('class_schedules')
        .where('roomId', isEqualTo: roomId)
        .get();

    final hasil = <BentrokInfo>[];
    for (final doc in snap.docs) {
      final d = doc.data();
      if ((d['hari'] ?? '').toString() != hari) continue;

      final m = d['waktuMulai'];
      final s = d['waktuSelesai'];
      if (m is! Timestamp || s is! Timestamp) continue;

      final kuliahMulai = JadwalUtil.menitDalamHari(m.toDate());
      final kuliahSelesai = JadwalUtil.menitDalamHari(s.toDate());
      final cekMulai = JadwalUtil.menitDalamHari(mulai);
      final cekSelesai = JadwalUtil.menitDalamHari(selesai);

      if (JadwalUtil.beririsan(
          cekMulai, cekSelesai, kuliahMulai, kuliahSelesai)) {
        hasil.add(BentrokInfo(
          jenis: 'kuliah',
          keterangan:
              'Kuliah ${(d['namaMataKuliah'] ?? '-')} pada hari $hari',
        ));
      }
    }
    return hasil;
  }

  /// Peminjaman lain yang sudah disetujui pada ruangan yang sama.
  Future<List<BentrokInfo>> _bentrokPeminjaman(
    String roomId,
    DateTime mulai,
    DateTime selesai,
  ) async {
    // Filter status approved wajib ada di query agar sesuai Firestore Rules.
    final snap = await _db
        .collection('bookings')
        .where('roomId', isEqualTo: roomId)
        .where('status', isEqualTo: 'approved')
        .get();

    final hasil = <BentrokInfo>[];
    for (final doc in snap.docs) {
      final d = doc.data();
      final m = d['waktuMulai'];
      final s = d['waktuSelesai'];
      if (m is! Timestamp || s is! Timestamp) continue;

      final bMulai = m.toDate().millisecondsSinceEpoch;
      final bSelesai = s.toDate().millisecondsSinceEpoch;

      if (JadwalUtil.beririsan(
        mulai.millisecondsSinceEpoch,
        selesai.millisecondsSinceEpoch,
        bMulai,
        bSelesai,
      )) {
        hasil.add(BentrokInfo(
          jenis: 'peminjaman',
          keterangan:
              'Sudah dipinjam untuk "${(d['namaKegiatan'] ?? '-')}"',
        ));
      }
    }
    return hasil;
  }
}