import 'package:flutter/material.dart';

import '../../models/class_schedule_model.dart';
import '../../models/room_model.dart';
import '../../services/room_service.dart';
import '../../services/schedule_service.dart';

/// Halaman admin untuk mengelola jadwal perkuliahan.
class AdminJadwalPage extends StatelessWidget {
  const AdminJadwalPage({super.key});

  static String _jam(DateTime d) =>
      '${d.hour.toString().padLeft(2, '0')}:${d.minute.toString().padLeft(2, '0')}';

  void _bukaForm(BuildContext context, [ClassSchedule? awal]) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (sheetContext) => Padding(
        padding: EdgeInsets.only(
            bottom: MediaQuery.of(sheetContext).viewInsets.bottom),
        child: _JadwalForm(awal: awal),
      ),
    );
  }

  Future<void> _hapus(BuildContext context, ClassSchedule s) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Hapus jadwal?'),
        content: Text('${s.namaMataKuliah} (${s.hari}) akan dihapus.'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: const Text('Batal')),
          FilledButton(
              onPressed: () => Navigator.pop(dialogContext, true),
              child: const Text('Hapus')),
        ],
      ),
    );
    if (ok != true) return;
    try {
      await ScheduleService().hapus(s.id);
    } catch (e) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Gagal menghapus jadwal.')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Jadwal Kuliah')),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _bukaForm(context),
        icon: const Icon(Icons.add),
        label: const Text('Tambah'),
      ),
      body: StreamBuilder<List<ClassSchedule>>(
        stream: ScheduleService().schedules(),
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return const Center(child: Text('Gagal memuat jadwal.'));
          }
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }
          final list = snapshot.data!;
          if (list.isEmpty) {
            return const Center(child: Text('Belum ada jadwal kuliah.'));
          }
          return ListView.separated(
            padding: const EdgeInsets.only(bottom: 88),
            itemCount: list.length,
            separatorBuilder: (_, _) => const Divider(height: 1),
            itemBuilder: (context, i) {
              final s = list[i];
              return ListTile(
                isThreeLine: true,
                title: Text(s.namaMataKuliah),
                subtitle: Text(
                  '${s.hari} • ${_jam(s.waktuMulai)} - ${_jam(s.waktuSelesai)}\n'
                  'Ruang ${s.roomId}'
                  '${s.dosen.isEmpty ? '' : ' • ${s.dosen}'}',
                ),
                onTap: () => _bukaForm(context, s),
                trailing: IconButton(
                  icon: const Icon(Icons.delete_outline),
                  onPressed: () => _hapus(context, s),
                ),
              );
            },
          );
        },
      ),
    );
  }
}

class _JadwalForm extends StatefulWidget {
  final ClassSchedule? awal;

  const _JadwalForm({this.awal});

  @override
  State<_JadwalForm> createState() => _JadwalFormState();
}

class _JadwalFormState extends State<_JadwalForm> {
  final _formKey = GlobalKey<FormState>();
  final _mk = TextEditingController();
  final _dosen = TextEditingController();
  String? _roomId;
  String? _hari;
  TimeOfDay? _mulai;
  TimeOfDay? _selesai;
  String? _error;
  bool _loading = false;

  @override
  void initState() {
    super.initState();
    final a = widget.awal;
    if (a != null) {
      _mk.text = a.namaMataKuliah;
      _dosen.text = a.dosen;
      _roomId = a.roomId;
      _hari = a.hari;
      _mulai = TimeOfDay.fromDateTime(a.waktuMulai);
      _selesai = TimeOfDay.fromDateTime(a.waktuSelesai);
    }
  }

  @override
  void dispose() {
    _mk.dispose();
    _dosen.dispose();
    super.dispose();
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

  Future<void> _simpan() async {
    final formOk = _formKey.currentState!.validate();

    String? err;
    if (_mulai == null || _selesai == null) {
      err = 'Jam mulai dan jam selesai wajib diisi.';
    } else if (_selesai!.hour * 60 + _selesai!.minute <=
        _mulai!.hour * 60 + _mulai!.minute) {
      err = 'Jam selesai harus lebih akhir dari jam mulai.';
    }
    setState(() => _error = err);
    if (!formOk || err != null) return;

    setState(() => _loading = true);
    try {
      await ScheduleService().simpan(
        ClassSchedule(
          id: widget.awal?.id ?? '',
          roomId: _roomId!,
          namaMataKuliah: _mk.text.trim(),
          hari: _hari!,
          waktuMulai: ClassSchedule.waktuAcuan(
              _hari!, _mulai!.hour, _mulai!.minute),
          waktuSelesai: ClassSchedule.waktuAcuan(
              _hari!, _selesai!.hour, _selesai!.minute),
          dosen: _dosen.text.trim(),
        ),
      );
      if (!mounted) return;
      Navigator.of(context).pop();
    } catch (e) {
      if (!mounted) return;
      setState(() => _error = 'Gagal menyimpan jadwal. Coba lagi.');
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(widget.awal == null ? 'Tambah Jadwal' : 'Ubah Jadwal',
                style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 16),
            StreamBuilder<List<Room>>(
              stream: RoomService().rooms(hanyaAktif: false),
              builder: (context, snapshot) {
                final rooms = snapshot.data ?? const <Room>[];
                final ids = rooms.map((r) => r.id).toSet();
                return DropdownButtonFormField<String>(
                  initialValue: ids.contains(_roomId) ? _roomId : null,
                  decoration: const InputDecoration(labelText: 'Ruangan'),
                  items: rooms
                      .map((r) => DropdownMenuItem(
                            value: r.id,
                            child: Text(r.nama),
                          ))
                      .toList(),
                  onChanged: (v) => setState(() => _roomId = v),
                  validator: (v) => v == null ? 'Pilih ruangan' : null,
                );
              },
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _mk,
              textCapitalization: TextCapitalization.words,
              decoration: const InputDecoration(labelText: 'Mata kuliah'),
              validator: (v) =>
                  (v ?? '').trim().isEmpty ? 'Mata kuliah wajib diisi' : null,
            ),
            const SizedBox(height: 12),
            DropdownButtonFormField<String>(
              initialValue: _hari,
              decoration: const InputDecoration(labelText: 'Hari'),
              items: daftarHari
                  .map((h) => DropdownMenuItem(value: h, child: Text(h)))
                  .toList(),
              onChanged: (v) => setState(() => _hari = v),
              validator: (v) => v == null ? 'Pilih hari' : null,
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    icon: const Icon(Icons.schedule),
                    label: Text(
                        _mulai == null ? 'Jam mulai' : _mulai!.format(context)),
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
            const SizedBox(height: 12),
            TextFormField(
              controller: _dosen,
              textCapitalization: TextCapitalization.words,
              decoration: const InputDecoration(labelText: 'Dosen pengampu'),
            ),
            if (_error != null)
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Text(_error!,
                    style: TextStyle(color: Theme.of(context).colorScheme.error)),
              ),
            const SizedBox(height: 20),
            FilledButton(
              onPressed: _loading ? null : _simpan,
              style: FilledButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 16)),
              child: _loading
                  ? const SizedBox(
                      height: 20,
                      width: 20,
                      child: CircularProgressIndicator(strokeWidth: 2))
                  : const Text('Simpan'),
            ),
          ],
        ),
      ),
    );
  }
}