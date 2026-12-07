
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
    const titles = [
      'Pengajuan',
      'Kelola Ruangan',
      'Akun Admin',
    ];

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
              onPressed: () {
                Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => const AdminJadwalPage(),
                  ),
                );
              },
            ),
        ],
      ),
      body: pages[_index],
      bottomNavigationBar: NavigationBar(
        selectedIndex: _index,
        onDestinationSelected: (i) {
          setState(() => _index = i);
        },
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

// =====================================================
// MENU KELOLA RUANGAN
// =====================================================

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
            final room = rooms[i];

            return ListTile(
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 16,
                vertical: 6,
              ),
              leading: RoomImage(
                roomId: room.id,
                foto: room.foto,
                width: 56,
                height: 56,
                radius: 12,
              ),
              title: Text(
                room.nama,
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                ),
              ),
              subtitle: Text(
                '${room.lokasi.isEmpty ? '-' : room.lokasi}'
                ' • ${room.kapasitas} orang\n'
                '${room.statusAktif ? 'Aktif' : 'Nonaktif'}',
              ),
              isThreeLine: true,
              trailing: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  IconButton(
                    tooltip: 'Edit Ruangan',
                    icon: const Icon(Icons.edit_outlined),
                    onPressed: () {
                      _showEditRoomDialog(
                        context,
                        service,
                        room,
                      );
                    },
                  ),
                  Switch(
                    value: room.statusAktif,
                    onChanged: (aktif) async {
                      try {
                        await service.setStatusAktif(
                          room.id,
                          aktif,
                        );
                      } catch (e) {
                        if (!context.mounted) return;

                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text(
                              'Gagal mengubah status ruangan.',
                            ),
                          ),
                        );
                      }
                    },
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }
}

// =====================================================
// FORM EDIT RUANGAN
// =====================================================

Future<void> _showEditRoomDialog(
  BuildContext context,
  RoomService service,
  Room room,
) async {
  final formKey = GlobalKey<FormState>();

  final namaController = TextEditingController(text: room.nama);
  final lokasiController = TextEditingController(text: room.lokasi);
  final kapasitasController = TextEditingController(
    text: room.kapasitas.toString(),
  );
  final fasilitasController = TextEditingController(
    text: room.fasilitas.join(', '),
  );
  final deskripsiController = TextEditingController(
    text: room.deskripsi,
  );
  final fotoController = TextEditingController(text: room.foto);

  bool statusAktif = room.statusAktif;
  bool sedangMenyimpan = false;

  try {
    await showDialog<void>(
      context: context,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              title: const Text('Edit Ruangan'),
              content: SizedBox(
                width: 400,
                child: SingleChildScrollView(
                  child: Form(
                    key: formKey,
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        TextFormField(
                          controller: namaController,
                          decoration: const InputDecoration(
                            labelText: 'Nama Ruangan',
                            border: OutlineInputBorder(),
                          ),
                          validator: (value) {
                            if (value == null ||
                                value.trim().isEmpty) {
                              return 'Nama ruangan wajib diisi';
                            }
                            return null;
                          },
                        ),
                        const SizedBox(height: 12),
                        TextFormField(
                          controller: lokasiController,
                          decoration: const InputDecoration(
                            labelText: 'Lokasi / Gedung',
                            border: OutlineInputBorder(),
                          ),
                        ),
                        const SizedBox(height: 12),
                        TextFormField(
                          controller: kapasitasController,
                          keyboardType: TextInputType.number,
                          decoration: const InputDecoration(
                            labelText: 'Kapasitas',
                            border: OutlineInputBorder(),
                          ),
                          validator: (value) {
                            final angka = int.tryParse(value ?? '');

                            if (angka == null || angka < 0) {
                              return 'Masukkan kapasitas berupa angka';
                            }
                            return null;
                          },
                        ),
                        const SizedBox(height: 12),
                        TextFormField(
                          controller: fasilitasController,
                          decoration: const InputDecoration(
                            labelText: 'Fasilitas',
                            hintText: 'AC, Proyektor, WiFi',
                            border: OutlineInputBorder(),
                          ),
                        ),
                        const SizedBox(height: 12),
                        TextFormField(
                          controller: deskripsiController,
                          maxLines: 3,
                          decoration: const InputDecoration(
                            labelText: 'Deskripsi',
                            border: OutlineInputBorder(),
                          ),
                        ),
                        const SizedBox(height: 12),
                        TextFormField(
                          controller: fotoController,
                          decoration: const InputDecoration(
                            labelText: 'Foto (URL atau path asset)',
                            border: OutlineInputBorder(),
                          ),
                        ),
                        const SizedBox(height: 8),
                        SwitchListTile(
                          contentPadding: EdgeInsets.zero,
                          title: const Text('Ruangan Aktif'),
                          value: statusAktif,
                          onChanged: (value) {
                            setDialogState(() {
                              statusAktif = value;
                            });
                          },
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              actions: [
                TextButton(
                  onPressed: sedangMenyimpan
                      ? null
                      : () => Navigator.pop(dialogContext),
                  child: const Text('Batal'),
                ),
                ElevatedButton(
                  onPressed: sedangMenyimpan
                      ? null
                      : () async {
                          if (!formKey.currentState!.validate()) {
                            return;
                          }

                          setDialogState(() {
                            sedangMenyimpan = true;
                          });

                          try {
                            final fasilitas = fasilitasController.text
                                .split(',')
                                .map((e) => e.trim())
                                .where((e) => e.isNotEmpty)
                                .toList();

                            final roomBaru = Room(
                              id: room.id,
                              nama: namaController.text.trim(),
                              lokasi: lokasiController.text.trim(),
                              kapasitas: int.parse(
                                kapasitasController.text.trim(),
                              ),
                              fasilitas: fasilitas,
                              deskripsi: deskripsiController.text.trim(),
                              foto: fotoController.text.trim(),
                              statusAktif: statusAktif,
                            );

                            await service.saveRoom(roomBaru);

                            if (!dialogContext.mounted) return;

                            Navigator.pop(dialogContext);

                            if (context.mounted) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                  content: Text(
                                    'Data ruangan berhasil diperbarui.',
                                  ),
                                ),
                              );
                            }
                          } catch (e) {
                            if (!dialogContext.mounted) return;

                            setDialogState(() {
                              sedangMenyimpan = false;
                            });

                            ScaffoldMessenger.of(dialogContext).showSnackBar(
                              const SnackBar(
                                content: Text(
                                  'Gagal menyimpan perubahan ruangan.',
                                ),
                              ),
                            );
                          }
                        },
                  child: sedangMenyimpan
                      ? const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                          ),
                        )
                      : const Text('Simpan'),
                ),
              ],
            );
          },
        );
      },
    );
  } finally {
    namaController.dispose();
    lokasiController.dispose();
    kapasitasController.dispose();
    fasilitasController.dispose();
    deskripsiController.dispose();
    fotoController.dispose();
  }
}

// =====================================================
// MENU AKUN ADMIN
// =====================================================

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
              child: Icon(
                Icons.admin_panel_settings,
                size: 40,
              ),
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
              child: Chip(
                label: Text('Admin'),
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
