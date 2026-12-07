import 'package:flutter/material.dart';

import '../../models/booking_model.dart';
import '../../services/availability_service.dart';
import '../../services/booking_service.dart';
import '../../utils/format.dart';
import '../../widgets/firestore_name.dart';
import '../../widgets/status_chip.dart';

/// Isi tab "Pengajuan" di AdminHomePage: ringkasan, filter status, dan daftar pengajuan.
class AdminPengajuanTab extends StatelessWidget {
  const AdminPengajuanTab({super.key});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<List<Booking>>(
      stream: BookingService().allBookings(),
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return const Center(child: Text('Gagal memuat data pengajuan.'));
        }
        if (!snapshot.hasData) {
          return const Center(child: CircularProgressIndicator());
        }
        final all = snapshot.data!;
        List<Booking> by(String s) =>
            all.where((b) => b.status == s).toList();

        return DefaultTabController(
          length: 4,
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
                child: Row(children: [
                  _Stat(label: 'Menunggu', value: by('pending').length),
                  const SizedBox(width: 8),
                  _Stat(label: 'Disetujui', value: by('approved').length),
                  const SizedBox(width: 8),
                  _Stat(label: 'Ditolak', value: by('rejected').length),
                ]),
              ),
              const TabBar(
                tabs: [
                  Tab(text: 'Semua'),
                  Tab(text: 'Menunggu'),
                  Tab(text: 'Disetujui'),
                  Tab(text: 'Ditolak'),
                ],
              ),
              Expanded(
                child: TabBarView(
                  children: [
                    _BookingList(items: all),
                    _BookingList(items: by('pending')),
                    _BookingList(items: by('approved')),
                    _BookingList(items: by('rejected')),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _Stat extends StatelessWidget {
  final String label;
  final int value;

  const _Stat({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12),
        decoration: BoxDecoration(
          color: scheme.primaryContainer,
          borderRadius: BorderRadius.circular(14),
        ),
        child: Column(children: [
          Text('$value',
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.bold,
                  color: scheme.onPrimaryContainer)),
          Text(label,
              style: TextStyle(fontSize: 12, color: scheme.onPrimaryContainer)),
        ]),
      ),
    );
  }
}

class _BookingList extends StatelessWidget {
  final List<Booking> items;

  const _BookingList({required this.items});

  @override
  Widget build(BuildContext context) {
    if (items.isEmpty) {
      return const Center(child: Text('Tidak ada pengajuan.'));
    }
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: items.length,
      itemBuilder: (context, i) => _AdminBookingCard(booking: items[i]),
    );
  }
}

class _AdminBookingCard extends StatelessWidget {
  final Booking booking;

  const _AdminBookingCard({required this.booking});

  Future<void> _setujui(BuildContext context) async {
    final messenger = ScaffoldMessenger.of(context);
    try {
      // Cek ulang ketersediaan sebelum menyetujui, agar dua pengajuan pada
      // jam yang sama tidak sama-sama disetujui.
      final bentrok = await AvailabilityService().cariBentrok(
        roomId: booking.roomId,
        waktuMulai: booking.waktuMulai,
        waktuSelesai: booking.waktuSelesai,
      );
      if (bentrok.isNotEmpty) {
        messenger.showSnackBar(SnackBar(
          content: Text('Tidak dapat disetujui: ${bentrok.first.keterangan}. '
              'Tolak pengajuan ini atau minta pemohon memilih jadwal lain.'),
        ));
        return;
      }
      await BookingService().updateStatus(booking.id, 'approved');
      messenger.showSnackBar(
          const SnackBar(content: Text('Pengajuan disetujui.')));
    } catch (_) {
      messenger.showSnackBar(
          const SnackBar(content: Text('Gagal mengubah status. Coba lagi.')));
    }
  }

  Future<void> _tolak(BuildContext context) async {
    final messenger = ScaffoldMessenger.of(context);
    final catatan = await showDialog<String>(
      context: context,
      builder: (_) => const _TolakDialog(),
    );
    if (catatan == null) return; // dibatalkan
    try {
      await BookingService()
          .updateStatus(booking.id, 'rejected', catatanAdmin: catatan);
      messenger.showSnackBar(
          const SnackBar(content: Text('Pengajuan ditolak.')));
    } catch (_) {
      messenger.showSnackBar(
          const SnackBar(content: Text('Gagal mengubah status. Coba lagi.')));
    }
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final isPending = booking.status == 'pending';

    Widget info(IconData icon, Widget child) => Padding(
          padding: const EdgeInsets.only(top: 4),
          child: Row(children: [
            Icon(icon, size: 16),
            const SizedBox(width: 6),
            Expanded(child: child),
          ]),
        );

    return Card(
      elevation: 0,
      margin: const EdgeInsets.only(bottom: 12),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: scheme.outlineVariant),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Text(booking.namaKegiatan,
                      style: Theme.of(context)
                          .textTheme
                          .titleMedium
                          ?.copyWith(fontWeight: FontWeight.bold)),
                ),
                const SizedBox(width: 8),
                StatusChip(status: booking.status),
              ],
            ),
            const SizedBox(height: 4),
            info(
              Icons.meeting_room_outlined,
              FirestoreName(
                collection: 'rooms',
                docId: booking.roomId,
                field: 'namaRuangan',
                fallback: booking.roomId,
              ),
            ),
            info(
              Icons.person_outline,
              Text(
                  '${booking.namaPenanggungJawab} (${booking.nimPenanggungJawab})'),
            ),
            info(Icons.calendar_today_outlined,
                Text(formatTanggal(booking.tanggal))),
            info(
              Icons.access_time,
              Text(
                  '${formatJam(booking.waktuMulai)} - ${formatJam(booking.waktuSelesai)}'),
            ),
            info(Icons.people_outline,
                Text('${booking.jumlahPeserta} peserta')),
            if (booking.tujuanKegiatan.isNotEmpty) ...[
              const SizedBox(height: 8),
              Text(booking.tujuanKegiatan,
                  style: Theme.of(context).textTheme.bodySmall),
            ],
            if (booking.status == 'rejected' &&
                booking.catatanAdmin.isNotEmpty) ...[
              const SizedBox(height: 8),
              Text('Catatan: ${booking.catatanAdmin}',
                  style: Theme.of(context)
                      .textTheme
                      .bodySmall
                      ?.copyWith(color: scheme.error)),
            ],
            // --- Aksi persetujuan (bagian Aulya). Hapus blok ini jika Aulya
            // --- memasangnya sendiri, supaya tidak dobel.
            if (isPending) ...[
              const SizedBox(height: 12),
              Row(children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () => _tolak(context),
                    child: const Text('Tolak'),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: FilledButton(
                    onPressed: () => _setujui(context),
                    child: const Text('Setujui'),
                  ),
                ),
              ]),
            ],
          ],
        ),
      ),
    );
  }
}

/// Dialog penolakan dengan kolom catatan untuk mahasiswa (opsional).
class _TolakDialog extends StatefulWidget {
  const _TolakDialog();

  @override
  State<_TolakDialog> createState() => _TolakDialogState();
}

class _TolakDialogState extends State<_TolakDialog> {
  final _catatan = TextEditingController();

  @override
  void dispose() {
    _catatan.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Tolak pengajuan?'),
      content: TextField(
        controller: _catatan,
        maxLines: 3,
        decoration: const InputDecoration(
          labelText: 'Alasan penolakan (opsional)',
          alignLabelWithHint: true,
        ),
      ),
      actions: [
        TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Batal')),
        FilledButton(
            onPressed: () => Navigator.pop(context, _catatan.text.trim()),
            child: const Text('Tolak')),
      ],
    );
  }
}
