
import 'package:flutter/material.dart';

import '../../models/room_model.dart';
import '../../services/auth_service.dart';
import '../../services/room_service.dart';
import '../../widgets/room_card.dart';
import 'room_katalog_page.dart';
import 'room_detail_page.dart';
import 'booking_history_page.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  int _index = 0;

  @override
  Widget build(BuildContext context) {
    final titles = [
      'LokaKampus',
      'Katalog Ruangan',
      'Pengajuan Saya',
      'Akun',
    ];

    final pages = <Widget>[
      _HomeTab(onSeeCatalog: () => setState(() => _index = 1)),
      const RoomCatalogPage(),
      const BookingHistoryPage(),
      const _AccountTab(),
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
            icon: Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home),
            label: 'Beranda',
          ),
          NavigationDestination(
            icon: Icon(Icons.meeting_room_outlined),
            selectedIcon: Icon(Icons.meeting_room),
            label: 'Katalog',
          ),
          NavigationDestination(
            icon: Icon(Icons.assignment_outlined),
            selectedIcon: Icon(Icons.assignment),
            label: 'Pengajuan',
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

class _HomeTab extends StatelessWidget {
  final VoidCallback onSeeCatalog;

  const _HomeTab({required this.onSeeCatalog});

  @override
  Widget build(BuildContext context) {
    final auth = AuthService();
    final user = auth.currentUser;
    final scheme = Theme.of(context).colorScheme;

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        FutureBuilder<Map<String, dynamic>?>(
          future: user == null ? null : auth.getProfile(user.uid),
          builder: (context, snap) {
            final nama = (snap.data?['nama'] ?? '').toString();
            final tampil = nama.isNotEmpty ? nama : (user?.email ?? '');

            return Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: scheme.primary,
                borderRadius: BorderRadius.circular(20),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Halo, $tampil!',
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                          color: scheme.onPrimary,
                          fontWeight: FontWeight.bold,
                        ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'Cari dan pinjam ruangan kampus dengan mudah.',
                    style: TextStyle(color: scheme.onPrimary),
                  ),
                  const SizedBox(height: 16),
                  FilledButton.tonal(
                    onPressed: onSeeCatalog,
                    child: const Text('Lihat Katalog Ruangan'),
                  ),
                ],
              ),
            );
          },
        ),
        const SizedBox(height: 24),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Ruangan Tersedia',
              style: Theme.of(context)
                  .textTheme
                  .titleMedium
                  ?.copyWith(fontWeight: FontWeight.bold),
            ),
            TextButton(
              onPressed: onSeeCatalog,
              child: const Text('Semua'),
            ),
          ],
        ),
        StreamBuilder<List<Room>>(
          stream: RoomService().rooms(),
          builder: (context, snapshot) {
            if (snapshot.hasError) {
              return const Padding(
                padding: EdgeInsets.all(16),
                child: Text('Gagal memuat data ruangan.'),
              );
            }

            if (!snapshot.hasData) {
              return const Padding(
                padding: EdgeInsets.all(24),
                child: Center(child: CircularProgressIndicator()),
              );
            }

            // Menampilkan maksimal 3 ruangan aktif.
            final rooms = snapshot.data!.take(3).toList();

            if (rooms.isEmpty) {
              return const Padding(
                padding: EdgeInsets.all(16),
                child: Text('Belum ada data ruangan.'),
              );
            }

            return Column(
              children: rooms
                  .map(
                    (r) => RoomCard(
                      room: r,
                      onTap: () => Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => RoomDetailPage(room: r),
                        ),
                      ),
                    ),
                  )
                  .toList(),
            );
          },
        ),
      ],
    );
  }
}

class _AccountTab extends StatelessWidget {
  const _AccountTab();

  @override
  Widget build(BuildContext context) {
    final auth = AuthService();
    final user = auth.currentUser;

    return FutureBuilder<Map<String, dynamic>?>(
      future: user == null ? null : auth.getProfile(user.uid),
      builder: (context, snap) {
        final nama = (snap.data?['nama'] ?? '-').toString();
        final role = (snap.data?['role'] ?? 'student').toString();

        return ListView(
          padding: const EdgeInsets.all(16),
          children: [
            const CircleAvatar(
              radius: 40,
              child: Icon(Icons.person, size: 40),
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
            Center(
              child: Chip(
                label: Text(role == 'admin' ? 'Admin' : 'Mahasiswa'),
              ),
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
