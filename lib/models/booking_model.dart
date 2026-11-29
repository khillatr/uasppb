import 'package:cloud_firestore/cloud_firestore.dart';

/// Model data pengajuan peminjaman ruangan (koleksi `bookings`).
/// Skema mengikuti rancangan database Laporan Minggu 1.
class Booking {
  final String id; // = bookingId (ID dokumen Firestore)
  final String userId;
  final String roomId;
  final String namaKegiatan;
  final String namaPenanggungJawab;
  final String nimPenanggungJawab;
  final String programStudi;
  final String organisasi; // kosong jika bukan kegiatan organisasi/UKM
  final DateTime tanggal;
  final DateTime waktuMulai; // tanggal + jam mulai
  final DateTime waktuSelesai; // tanggal + jam selesai
  final int jumlahPeserta;
  final String tujuanKegiatan;
  final String noTelepon;
  final String status; // pending | approved | rejected
  final String catatanAdmin;
  final DateTime? createdAt;

  const Booking({
    this.id = '',
    required this.userId,
    required this.roomId,
    required this.namaKegiatan,
    required this.namaPenanggungJawab,
    required this.nimPenanggungJawab,
    required this.programStudi,
    this.organisasi = '',
    required this.tanggal,
    required this.waktuMulai,
    required this.waktuSelesai,
    required this.jumlahPeserta,
    required this.tujuanKegiatan,
    required this.noTelepon,
    this.status = 'pending',
    this.catatanAdmin = '',
    this.createdAt,
  });

  /// Data yang dikirim ke Firestore saat pengajuan dibuat.
  Map<String, dynamic> toMap() => {
        'userId': userId,
        'roomId': roomId,
        'namaKegiatan': namaKegiatan,
        'namaPenanggungJawab': namaPenanggungJawab,
        'nimPenanggungJawab': nimPenanggungJawab,
        'programStudi': programStudi,
        'organisasi': organisasi,
        'tanggal': Timestamp.fromDate(tanggal),
        'waktuMulai': Timestamp.fromDate(waktuMulai),
        'waktuSelesai': Timestamp.fromDate(waktuSelesai),
        'jumlahPeserta': jumlahPeserta,
        'tujuanKegiatan': tujuanKegiatan,
        'noTelepon': noTelepon,
        'status': status,
        'catatanAdmin': catatanAdmin,
        'createdAt': FieldValue.serverTimestamp(),
      };

  /// Membuat objek Booking dari dokumen Firestore.
  factory Booking.fromDoc(DocumentSnapshot<Map<String, dynamic>> doc) {
    final d = doc.data() ?? <String, dynamic>{};

    DateTime toDate(dynamic v) =>
        v is Timestamp ? v.toDate() : DateTime.now();

    return Booking(
      id: doc.id,
      userId: (d['userId'] ?? '') as String,
      roomId: (d['roomId'] ?? '') as String,
      namaKegiatan: (d['namaKegiatan'] ?? '') as String,
      namaPenanggungJawab: (d['namaPenanggungJawab'] ?? '') as String,
      nimPenanggungJawab: (d['nimPenanggungJawab'] ?? '') as String,
      programStudi: (d['programStudi'] ?? '') as String,
      organisasi: (d['organisasi'] ?? '') as String,
      tanggal: toDate(d['tanggal']),
      waktuMulai: toDate(d['waktuMulai']),
      waktuSelesai: toDate(d['waktuSelesai']),
      jumlahPeserta: (d['jumlahPeserta'] ?? 0) as int,
      tujuanKegiatan: (d['tujuanKegiatan'] ?? '') as String,
      noTelepon: (d['noTelepon'] ?? '') as String,
      status: (d['status'] ?? 'pending') as String,
      catatanAdmin: (d['catatanAdmin'] ?? '') as String,
      createdAt: d['createdAt'] is Timestamp
          ? (d['createdAt'] as Timestamp).toDate()
          : null,
    );
  }
}