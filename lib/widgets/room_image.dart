import 'package:flutter/material.dart';

/// Gambar ruangan dengan urutan pencarian otomatis:
///   1. field `foto` di Firestore (URL http atau path asset), jika ada
///   2. assets/rooms/<roomId>.jpg, .jpeg, .png, .webp
///   3. placeholder (ikon ruangan) jika semuanya tidak ditemukan
///
/// Cara termudah menambah foto: simpan file bernama persis sama dengan roomId
/// (misalnya 5B104.jpg) di folder assets/rooms/.
class RoomImage extends StatelessWidget {
  final String roomId;
  final String foto;
  final double? width;
  final double? height;
  final double radius;
  final BoxFit fit;

  const RoomImage({
    super.key,
    required this.roomId,
    this.foto = '',
    this.width,
    this.height,
    this.radius = 12,
    this.fit = BoxFit.cover,
  });

  static const _ekstensi = ['jpg', 'jpeg', 'png', 'webp'];

  List<String> get _kandidat => [
        if (foto.trim().isNotEmpty) foto.trim(),
        for (final e in _ekstensi) 'assets/rooms/$roomId.$e',
      ];

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(radius),
      child: SizedBox(
        width: width,
        height: height,
        child: _coba(context, 0),
      ),
    );
  }

  /// Mencoba kandidat ke-[i]; kalau gagal dimuat, lanjut ke kandidat berikutnya.
  Widget _coba(BuildContext context, int i) {
    final daftar = _kandidat;
    if (i >= daftar.length) return _placeholder(context);

    final path = daftar[i];
    Widget berikutnya(BuildContext c, Object e, StackTrace? s) =>
        _coba(c, i + 1);

    if (path.startsWith('http')) {
      return Image.network(
        path,
        fit: fit,
        errorBuilder: berikutnya,
        loadingBuilder: (c, child, progress) =>
            progress == null ? child : _placeholder(c),
      );
    }
    return Image.asset(path, fit: fit, errorBuilder: berikutnya);
  }

  Widget _placeholder(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final ukuran = ((height ?? 80) / 3).clamp(24.0, 64.0);
    return Container(
      color: scheme.primaryContainer,
      alignment: Alignment.center,
      child: Icon(Icons.meeting_room_outlined,
          size: ukuran, color: scheme.onPrimaryContainer),
    );
  }
}
