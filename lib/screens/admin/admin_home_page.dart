
import 'package:flutter/material.dart';

import '../../models/booking_model.dart';
import '../../models/room_model.dart';
import '../../services/auth_service.dart';
import '../../services/room_service.dart';
import '../../services/booking_service.dart';

class AdminHomePage extends StatefulWidget {
  const AdminHomePage({super.key});

  @override
  State<AdminHomePage> createState() => _AdminHomePageState();
}

class _AdminHomePageState extends State<AdminHomePage> {
  int _index = 0;

  @override
  Widget build(BuildContext context) {
    const titles = ['Pengajuan', 'Kelola Ruangan', 'Akun Admin'];

    final pages = <Widget>[
      const _PengajuanTab(),
      const _RuanganTab(),
      const _AdminAccountTab(),
    ];

    return Scaffold(
      appBar: AppBar(
        title: Text(
          titles[_index],
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
      ),
      body: pages[_index],
      bottomNavigationBar: NavigationBar(
        selectedIndex: _index,
        onDestinationSelected: (i) => setState(() => _index = i),
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.assignment_outlined),
            selectedIcon: Icon(Icons.assignment),
            label: 'Pengajuan',
          ),
          NavigationDestination(
            icon: Icon(Icons.meeting_room_outlined),
            selectedIcon: Icon(Icons.meeting_room),
            label: 'Ruangan',
          ),
          NavigationDestination(
            icon: Icon(Icons.person_outline),
            selectedIcon: Icon(Icons.person),
            label: 'Akun',
          ),
        ],
      ),
    );
  }
}

// TAB PENGAJUAN
class _PengajuanTab extends StatelessWidget {
  const _PengajuanTab();

  Future<void> _ubahStatus(
    BuildContext context,
    Booking booking,
    String status,
  ) async {
    final catatanController = TextEditingController();

    final konfirmasi = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(
          status == 'approved'
              ? 'Setujui Pengajuan?'
              : 'Tolak Pengajuan?',
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              status == 'approved'
                  ? 'Apakah kamu yakin ingin menyetujui pengajuan ini?'
                  : 'Masukkan alasan penolakan (jika ada).',
            ),
            if (status == 'rejected') ...[
              const SizedBox(height: 12),
              TextField(
                controller: catatanController,
                maxLines: 3,
                decoration: const InputDecoration(
                  labelText: 'Catatan admin',
                  border: OutlineInputBorder(),
                ),
              ),
            ],
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Batal'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Ya, Lanjutkan'),
          ),
        ],
      ),
    );

    if (konfirmasi == true) {
      try {
        await BookingService().updateStatus(
          booking.id,
          status,
          catatanAdmin: catatanController.text.trim(),
        );

        if (!context.mounted) return;

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              status == 'approved'
                  ? 'Pengajuan berhasil disetujui.'
                  : 'Pengajuan berhasil ditolak.',
            ),
          ),
        );
      } catch (e) {
        if (!context.mounted) return;

        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Gagal mengubah status pengajuan.'),
          ),
        );
      }
    }

    catatanController.dispose();
  }

  String _tanggal(DateTime date) {
    return '${date.day.toString().padLeft(2, '0')}/'
        '${date.month.toString().padLeft(2, '0')}/'
        '${date.year}';
  }

  String _jam(DateTime date) {
    return '${date.hour.toString().padLeft(2, '0')}:'
        '${date.minute.toString().padLeft(2, '0')}';
  }

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<List<Booking>>(
      stream: BookingService().allBookings(),
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return const Center(
            child: Text('Gagal memuat pengajuan.'),
          );
        }

        if (!snapshot.hasData) {
          return const Center(
            child: CircularProgressIndicator(),
          );
        }

        final bookings = snapshot.data!;

        if (bookings.isEmpty) {
          return const Center(
            child: Text('Belum ada pengajuan peminjaman.'),
          );
        }

        return ListView.builder(
          padding: const EdgeInsets.all(16),
          itemCount: bookings.length,
          itemBuilder: (context, index) {
            final b = bookings[index];

            final pending = b.status == 'pending';

            final statusText = switch (b.status) {
              'approved' => 'Disetujui',
              'rejected' => 'Ditolak',
              _ => 'Menunggu persetujuan',
            };

            return Card(
              margin: const EdgeInsets.only(bottom: 14),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      b.namaKegiatan,
                      style: Theme.of(context)
                          .textTheme
                          .titleMedium
                          ?.copyWith(fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 8),
                    Text('Penanggung jawab: ${b.namaPenanggungJawab}'),
                    Text('NIM: ${b.nimPenanggungJawab}'),
                    Text('Program studi: ${b.programStudi}'),
                    Text('Ruangan ID: ${b.roomId}'),
                    Text('Tanggal: ${_tanggal(b.tanggal)}'),
                    Text(
                      'Waktu: ${_jam(b.waktuMulai)} - ${_jam(b.waktuSelesai)}',
                    ),
                    Text('Jumlah peserta: ${b.jumlahPeserta} orang'),
                    Text('Tujuan: ${b.tujuanKegiatan}'),
                    const SizedBox(height: 10),
                    Text(
                      'Status: $statusText',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        color: b.status == 'approved'
                            ? Colors.green
                            : b.status == 'rejected'
                                ? Colors.red
                                : Colors.orange,
                      ),
                    ),
                    if (b.catatanAdmin.isNotEmpty)
                      Text('Catatan admin: ${b.catatanAdmin}'),
                    if (pending) ...[
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          Expanded(
                            child: FilledButton(
                              onPressed: () => _ubahStatus(
                                context,
                                b,
                                'approved',
                              ),
                              child: const Text('Setujui'),
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: OutlinedButton(
                              onPressed: () => _ubahStatus(
                                context,
                                b,
                                'rejected',
                              ),
                              child: const Text('Tolak'),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }
}

// TAB KELOLA RUANGAN
class _RuanganTab extends StatelessWidget {
  const _RuanganTab();

  @override
  Widget build(BuildContext context) {
    final service = RoomService();

    return StreamBuilder<List<Room>>(
      stream: service.rooms(hanyaAktif: false),
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return const Center(
            child: Text('Gagal memuat data ruangan.'),
          );
        }

        if (!snapshot.hasData) {
          return const Center(
            child: CircularProgressIndicator(),
          );
        }

        final rooms = snapshot.data!;

        if (rooms.isEmpty) {
          return const Center(
            child: Text('Belum ada data ruangan.'),
          );
        }

        return ListView.separated(
          itemCount: rooms.length,
          separatorBuilder: (_, _) => const Divider(height: 1),
          itemBuilder: (context, i) {
            final r = rooms[i];

            return SwitchListTile(
              title: Text(r.nama),
              subtitle: Text(
                '${r.lokasi.isEmpty ? '-' : r.lokasi} • ${r.kapasitas} orang',
              ),
              value: r.statusAktif,
              onChanged: (aktif) async {
                try {
                  await service.setStatusAktif(r.id, aktif);
                } catch (e) {
                  if (!context.mounted) return;

                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Gagal mengubah status ruangan.'),
                    ),
                  );
                }
              },
            );
          },
        );
      },
    );
  }
}

// TAB AKUN ADMIN
class _AdminAccountTab extends StatelessWidget {
  const _AdminAccountTab();

  @override
  Widget build(BuildContext context) {
    final auth = AuthService();
    final user = auth.currentUser;

    return FutureBuilder<Map<String, dynamic>?>(
      future: user == null ? null : auth.getProfile(user.uid),
      builder: (context, snap) {
        final nama = (snap.data?['nama'] ?? '-').toString();

        return ListView(
          padding: const EdgeInsets.all(16),
          children: [
            const CircleAvatar(
              radius: 40,
              child: Icon(Icons.admin_panel_settings, size: 40),
            ),
            const SizedBox(height: 16),
            Text(
              nama,
              textAlign: TextAlign.center,
              style: Theme.of(context)
                  .textTheme
                  .titleLarge
                  ?.copyWith(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 4),
            Text(user?.email ?? '', textAlign: TextAlign.center),
            const SizedBox(height: 8),
            const Center(
              child: Chip(label: Text('Admin')),
            ),
            const SizedBox(height: 24),
            OutlinedButton.icon(
              icon: const Icon(Icons.logout),
              label: const Text('Keluar'),
              onPressed: () => auth.logout(),
            ),
          ],
        );
      },
    );
  }
}
