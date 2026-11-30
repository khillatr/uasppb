import 'package:flutter/material.dart';

import '../../models/booking_model.dart';
import '../../models/room_model.dart';
import '../../services/auth_service.dart';
import '../../services/availability_service.dart';
import '../../services/booking_service.dart';

/// Formulir pengajuan peminjaman ruangan.
class BookingFormPage extends StatefulWidget {
  final Room room;

  const BookingFormPage({super.key, required this.room});

  @override
  State<BookingFormPage> createState() => _BookingFormPageState();
}

class _BookingFormPageState extends State<BookingFormPage> {
  final _formKey = GlobalKey<FormState>();
  final _kegiatan = TextEditingController();
  final _pj = TextEditingController();
  final _nim = TextEditingController();
  final _prodi = TextEditingController();
  final _organisasi = TextEditingController();
  final _peserta = TextEditingController();
  final _tujuan = TextEditingController();
  final _telepon = TextEditingController();

  DateTime? _tanggal;
  TimeOfDay? _mulai;
  TimeOfDay? _selesai;
  String? _waktuError;
  bool _loading = false;

  @override
  void initState() {
    super.initState();
    _isiDariProfil();
  }

  @override
  void dispose() {
    _kegiatan.dispose();
    _pj.dispose();
    _nim.dispose();
    _prodi.dispose();
    _organisasi.dispose();
    _peserta.dispose();
    _tujuan.dispose();
    _telepon.dispose();
    super.dispose();
  }

  /// Mengisi data penanggung jawab dari profil users/{uid}.
  Future<void> _isiDariProfil() async {
    final user = AuthService().currentUser;
    if (user == null) return;
    final p = await AuthService().getProfile(user.uid);
    if (!mounted || p == null) return;
    setState(() {
      _pj.text = (p['nama'] ?? '').toString();
      _nim.text = (p['nim'] ?? '').toString();
      _prodi.text = (p['programStudi'] ?? '').toString();
      _telepon.text = (p['noTelepon'] ?? '').toString();
    });
  }

  Future<void> _pilihTanggal() async {
    final now = DateTime.now();
    final hariIni = DateTime(now.year, now.month, now.day);
    final d = await showDatePicker(
      context: context,
      initialDate: _tanggal ?? hariIni,
      firstDate: hariIni,
      lastDate: DateTime(now.year + 1, now.month, now.day),
    );
    if (d != null) setState(() => _tanggal = d);
  }

  Future<void> _pilihJam({required bool mulai}) async {
    final t = await showTimePicker(
      context: context,
      initialTime:
          (mulai ? _mulai : _selesai) ?? const TimeOfDay(hour: 8, minute: 0),
    );
    if (t == null) return;
    setState(() {
      if (mulai) {
        _mulai = t;
      } else {
        _selesai = t;
      }
    });
  }

  DateTime _gabung(DateTime tgl, TimeOfDay t) =>
      DateTime(tgl.year, tgl.month, tgl.day, t.hour, t.minute);

  String _formatTanggal(DateTime d) {
    final dd = d.day.toString().padLeft(2, '0');
    final mm = d.month.toString().padLeft(2, '0');
    return '$dd/$mm/${d.year}';
  }

  Future<void> _submit() async {
    final formOk = _formKey.currentState!.validate();

    // Validasi tanggal dan jam (di luar TextFormField).
    String? err;
    if (_tanggal == null || _mulai == null || _selesai == null) {
      err = 'Tanggal, jam mulai, dan jam selesai wajib diisi.';
    } else {
      final mulai = _gabung(_tanggal!, _mulai!);
      final selesai = _gabung(_tanggal!, _selesai!);
      if (!selesai.isAfter(mulai)) {
        err = 'Jam selesai harus lebih akhir dari jam mulai.';
      } else if (mulai.isBefore(DateTime.now())) {
        err = 'Waktu mulai sudah lewat. Pilih waktu yang akan datang.';
      }
    }
    setState(() => _waktuError = err);
    if (!formOk || err != null) return;

    final user = AuthService().currentUser;
    if (user == null) return;

    setState(() => _loading = true);
    try {
      final mulai = _gabung(_tanggal!, _mulai!);
      final selesai = _gabung(_tanggal!, _selesai!);

      // Cek bentrok dengan jadwal kuliah dan peminjaman yang sudah disetujui.
      final bentrok = await AvailabilityService().cariBentrok(
        roomId: widget.room.id,
        waktuMulai: mulai,
        waktuSelesai: selesai,
      );
      if (bentrok.isNotEmpty) {
        if (!mounted) return;
        setState(() => _waktuError =
            'Ruangan tidak tersedia: ${bentrok.first.keterangan}. '
            'Pilih jadwal atau ruangan lain.');
        return;
      }

      await BookingService().createBooking(
        Booking(
          userId: user.uid,
          roomId: widget.room.id,
          namaKegiatan: _kegiatan.text.trim(),
          namaPenanggungJawab: _pj.text.trim(),
          nimPenanggungJawab: _nim.text.trim(),
          programStudi: _prodi.text.trim(),
          organisasi: _organisasi.text.trim(),
          tanggal: DateTime(_tanggal!.year, _tanggal!.month, _tanggal!.day),
          waktuMulai: mulai,
          waktuSelesai: selesai,
          jumlahPeserta: int.parse(_peserta.text.trim()),
          tujuanKegiatan: _tujuan.text.trim(),
          noTelepon: _telepon.text.trim(),
        ),
      );

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
            content: Text('Pengajuan terkirim. Status: menunggu persetujuan.')),
      );
      Navigator.of(context).pop();
    } catch (e) {
      if (!mounted) return;
      debugPrint('Gagal mengirim pengajuan: $e');
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Gagal mengirim pengajuan. Coba lagi.')),
      );
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  String? _wajib(String? v, String label) =>
      (v ?? '').trim().isEmpty ? '$label wajib diisi' : null;

  @override
  Widget build(BuildContext context) {
    final room = widget.room;
    return Scaffold(
      appBar: AppBar(title: const Text('Ajukan Peminjaman')),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Card(
                  child: ListTile(
                    leading: const Icon(Icons.meeting_room_outlined),
                    title: Text(room.nama,
                        style: const TextStyle(fontWeight: FontWeight.bold)),
                    subtitle: Text(
                        '${room.lokasi.isEmpty ? '-' : room.lokasi} • '
                        'kapasitas ${room.kapasitas} orang'),
                  ),
                ),
                const SizedBox(height: 20),
                Text('Data Penanggung Jawab',
                    style: Theme.of(context).textTheme.titleMedium),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _pj,
                  textCapitalization: TextCapitalization.words,
                  decoration: const InputDecoration(labelText: 'Nama lengkap'),
                  validator: (v) => _wajib(v, 'Nama'),
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _nim,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(labelText: 'NIM'),
                  validator: (v) => _wajib(v, 'NIM'),
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _prodi,
                  textCapitalization: TextCapitalization.words,
                  decoration:
                      const InputDecoration(labelText: 'Program studi'),
                  validator: (v) => _wajib(v, 'Program studi'),
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _telepon,
                  keyboardType: TextInputType.phone,
                  decoration: const InputDecoration(
                      labelText: 'Nomor telepon (WhatsApp)'),
                  validator: (v) => _wajib(v, 'Nomor telepon'),
                ),
                const SizedBox(height: 24),
                Text('Rincian Kegiatan',
                    style: Theme.of(context).textTheme.titleMedium),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _kegiatan,
                  textCapitalization: TextCapitalization.sentences,
                  decoration:
                      const InputDecoration(labelText: 'Nama kegiatan'),
                  validator: (v) => _wajib(v, 'Nama kegiatan'),
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _organisasi,
                  textCapitalization: TextCapitalization.words,
                  decoration: const InputDecoration(
                      labelText: 'Organisasi / UKM (jika ada)'),
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _peserta,
                  keyboardType: TextInputType.number,
                  decoration: InputDecoration(
                    labelText: 'Jumlah peserta',
                    helperText: room.kapasitas > 0
                        ? 'Kapasitas maksimal ${room.kapasitas} orang'
                        : null,
                  ),
                  validator: (v) {
                    final n = int.tryParse((v ?? '').trim());
                    if (n == null || n <= 0) {
                      return 'Masukkan jumlah peserta (angka)';
                    }
                    if (room.kapasitas > 0 && n > room.kapasitas) {
                      return 'Melebihi kapasitas ruangan (${room.kapasitas})';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _tujuan,
                  maxLines: 3,
                  textCapitalization: TextCapitalization.sentences,
                  decoration: const InputDecoration(
                      labelText: 'Tujuan / deskripsi kegiatan'),
                  validator: (v) => _wajib(v, 'Tujuan kegiatan'),
                ),
                const SizedBox(height: 24),
                Text('Waktu Penggunaan',
                    style: Theme.of(context).textTheme.titleMedium),
                const SizedBox(height: 12),
                OutlinedButton.icon(
                  icon: const Icon(Icons.calendar_today_outlined),
                  label: Text(_tanggal == null
                      ? 'Pilih tanggal'
                      : _formatTanggal(_tanggal!)),
                  onPressed: _pilihTanggal,
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton.icon(
                        icon: const Icon(Icons.schedule),
                        label: Text(_mulai == null
                            ? 'Jam mulai'
                            : _mulai!.format(context)),
                        onPressed: () => _pilihJam(mulai: true),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: OutlinedButton.icon(
                        icon: const Icon(Icons.schedule),
                        label: Text(_selesai == null
                            ? 'Jam selesai'
                            : _selesai!.format(context)),
                        onPressed: () => _pilihJam(mulai: false),
                      ),
                    ),
                  ],
                ),
                if (_waktuError != null)
                  Padding(
                    padding: const EdgeInsets.only(top: 8),
                    child: Text(
                      _waktuError!,
                      style: TextStyle(
                          color: Theme.of(context).colorScheme.error),
                    ),
                  ),
                const SizedBox(height: 28),
                FilledButton(
                  onPressed: _loading ? null : _submit,
                  style: FilledButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 16)),
                  child: _loading
                      ? const SizedBox(
                          height: 20,
                          width: 20,
                          child: CircularProgressIndicator(strokeWidth: 2))
                      : const Text('Kirim Pengajuan'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}