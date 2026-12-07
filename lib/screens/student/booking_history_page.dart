import 'package:flutter/material.dart';

import '../../models/booking_model.dart';
import '../../services/auth_service.dart';
import '../../services/booking_service.dart';
import '../../utils/format.dart';
import '../../widgets/firestore_name.dart';
import '../../widgets/room_image.dart';
import '../../widgets/status_chip.dart';

/// Riwayat pengajuan peminjaman milik mahasiswa yang sedang login.
class BookingHistoryPage extends StatelessWidget {
  const BookingHistoryPage({super.key});

  @override
  Widget build(BuildContext context) {
    final user = AuthService().currentUser;
    if (user == null) {
      return const Center(child: Text('Silakan login terlebih dahulu.'));
    }

    return StreamBuilder<List<Booking>>(
      stream: BookingService().bookingsByUser(user.uid),
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return const Center(child: Text('Gagal memuat riwayat peminjaman.'));
        }
        if (!snapshot.hasData) {
          return const Center(child: CircularProgressIndicator());
        }
        // Terbaru di atas (query belum memakai orderBy).
        final list = [...snapshot.data!]
          ..sort((a, b) => b.waktuMulai.compareTo(a.waktuMulai));

        if (list.isEmpty) {
          return const Center(
            child: Padding(
              padding: EdgeInsets.all(24),
              child: Text(
                'Belum ada pengajuan. Pilih ruangan di katalog untuk mulai meminjam.',
                textAlign: TextAlign.center,
              ),
            ),
          );
        }

        return ListView.builder(
          padding: const EdgeInsets.all(16),
          itemCount: list.length,
          itemBuilder: (context, i) => _HistoryCard(booking: list[i]),
        );
      },
    );
  }
}

class _HistoryCard extends StatelessWidget {
  final Booking booking;

  const _HistoryCard({required this.booking});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final ditolakDenganCatatan =
        booking.status == 'rejected' && booking.catatanAdmin.isNotEmpty;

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
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                RoomImage(
                  roomId: booking.roomId,
                  width: 64,
                  height: 64,
                  radius: 12,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(booking.namaKegiatan,
                          style: Theme.of(context)
                              .textTheme
                              .titleMedium
                              ?.copyWith(fontWeight: FontWeight.bold)),
                      const SizedBox(height: 2),
                      FirestoreName(
                        collection: 'rooms',
                        docId: booking.roomId,
                        field: 'namaRuangan',
                        fallback: booking.roomId,
                        style: Theme.of(context).textTheme.bodyMedium,
                      ),
                      const SizedBox(height: 6),
                      StatusChip(status: booking.status),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            info(Icons.calendar_today_outlined,
                Text(formatTanggal(booking.tanggal))),
            info(
              Icons.access_time,
              Text(
                  '${formatJam(booking.waktuMulai)} - ${formatJam(booking.waktuSelesai)}'),
            ),
            info(Icons.people_outline,
                Text('${booking.jumlahPeserta} peserta')),
            if (ditolakDenganCatatan) ...[
              const SizedBox(height: 12),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: const Color(0xFFFEE2E2),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text('Catatan admin: ${booking.catatanAdmin}',
                    style: const TextStyle(
                        color: Color(0xFF991B1B), fontSize: 13)),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
