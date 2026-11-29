import 'package:cloud_firestore/cloud_firestore.dart';

/// Model data ruangan (koleksi `rooms`).
/// Nama field disesuaikan dengan dokumen contoh `rooms/5B104` (namaRuangan).
/// Jika struktur dari Ani berbeda, cukup ubah di factory `fromDoc` ini.
class Room {
  final String id;
  final String nama;
  final String lokasi;
  final String deskripsi;
  final int kapasitas;
  final List<String> fasilitas;

  const Room({
    required this.id,
    required this.nama,
    this.lokasi = '',
    this.deskripsi = '',
    this.kapasitas = 0,
    this.fasilitas = const [],
  });

  factory Room.fromDoc(DocumentSnapshot<Map<String, dynamic>> doc) {
    final d = doc.data() ?? <String, dynamic>{};

    // fasilitas bisa berupa List atau String dipisah koma
    final f = d['fasilitas'];
    var fasilitas = <String>[];
    if (f is List) {
      fasilitas = f.map((e) => e.toString()).toList();
    } else if (f is String && f.trim().isNotEmpty) {
      fasilitas = f
          .split(',')
          .map((e) => e.trim())
          .where((e) => e.isNotEmpty)
          .toList();
    }

    final k = d['kapasitas'];
    return Room(
      id: doc.id,
      nama: (d['namaRuangan'] ?? doc.id).toString(),
      lokasi: (d['lokasi'] ?? d['gedung'] ?? '').toString(),
      deskripsi: (d['deskripsi'] ?? '').toString(),
      kapasitas: k is num ? k.toInt() : (int.tryParse('$k') ?? 0),
      fasilitas: fasilitas,
    );
  }
}
