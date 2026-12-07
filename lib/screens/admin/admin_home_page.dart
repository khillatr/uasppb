
import 'package:flutter/material.dart';

import '../../models/room_model.dart';
import '../../services/auth_service.dart';
import '../../services/room_service.dart';
import '../../widgets/room_image.dart';
import 'admin_pengajuan_tab.dart';
import 'admin_jadwal_page.dart';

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
      const AdminPengajuanTab(),
      const _RuanganTab(),
      const _AdminAccountTab(),
    ];

    return Scaffold(
      appBar: AppBar(
        title: Text(
          titles[_index],
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        actions: [
          if (_index == 1)
            IconButton(
              tooltip: 'Jadwal Kuliah',
              icon: const Icon(Icons.calendar_month),
              onPressed: () => Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => const AdminJadwalPage(),
                ),
              ),
            ),
        ],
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
              secondary: RoomImage(
                roomId: r.id,
                foto: r.foto,
                width: 56,
                height: 56,
                radius: 12,
              ),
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
            Text(
              user?.email ?? '',
              textAlign: TextAlign.center,
            ),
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
