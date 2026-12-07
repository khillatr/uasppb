import 'package:cloud_firestore/cloud_firestore.dart';

/// Model data ruangan (koleksi `rooms`).
/// Skema mengikuti rancangan database Laporan Minggu 1.
class Room {
  final String id; // = roomId (ID dokumen Firestore)
  final String nama; // field namaRuangan
  final String lokasi;
  final String deskripsi;
  final int kapasitas;
  final List<String> fasilitas;
  final bool statusAktif;

  /// Foto ruangan (opsional): path asset atau URL http. Jika kosong, widget
  /// RoomImage mencari assets/rooms/<roomId>.jpg secara otomatis.
  final String foto;

  const Room({
    required this.id,
    required this.nama,
    this.lokasi = '',
    this.deskripsi = '',
    this.kapasitas = 0,
    this.fasilitas = const [],
    this.statusAktif = true,
    this.foto = '',
  });

  /// Data yang dikirim ke Firestore (dipakai admin saat tambah/ubah ruangan).
  Map<String, dynamic> toMap() => {
        'roomId': id,
        'namaRuangan': nama,
        'lokasi': lokasi,
        'kapasitas': kapasitas,
        'fasilitas': fasilitas,
        'deskripsi': deskripsi,
        'statusAktif': statusAktif,
        if (foto.isNotEmpty) 'foto': foto,
      };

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
    final aktif = d['statusAktif'];
    return Room(
      id: doc.id,
      nama: (d['namaRuangan'] ?? doc.id).toString(),
      lokasi: (d['lokasi'] ?? d['gedung'] ?? '').toString(),
      deskripsi: (d['deskripsi'] ?? '').toString(),
      kapasitas: k is num ? k.toInt() : (int.tryParse('$k') ?? 0),
      fasilitas: fasilitas,
      // Jika field belum ada, anggap ruangan aktif.
      statusAktif: aktif is bool ? aktif : true,
      foto: (d['foto'] ?? d['fotoUrl'] ?? '').toString(),
    );
  }
}