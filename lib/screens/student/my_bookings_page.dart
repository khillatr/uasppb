
import 'package:flutter/material.dart';

import '../../models/booking_model.dart';
import '../../services/auth_service.dart';
import '../../services/booking_service.dart';

class MyBookingsPage extends StatelessWidget {
  const MyBookingsPage({super.key});

  String formatTanggal(DateTime tanggal) {
    return '${tanggal.day.toString().padLeft(2, '0')}-'
        '${tanggal.month.toString().padLeft(2, '0')}-'
        '${tanggal.year}';
  }

  String formatWaktu(DateTime waktu) {
    return '${waktu.hour.toString().padLeft(2, '0')}:'
        '${waktu.minute.toString().padLeft(2, '0')}';
  }

  String namaStatus(String status) {
    switch (status) {
      case 'approved':
        return 'Disetujui';
      case 'rejected':
        return 'Ditolak';
      default:
        return 'Menunggu Persetujuan';
    }
  }

  Color warnaStatus(String status) {
    switch (status) {
      case 'approved':
        return Colors.green;
      case 'rejected':
        return Colors.red;
      default:
        return Colors.orange;
    }
  }

  @override
  Widget build(BuildContext context) {
    final user = AuthService().currentUser;

    if (user == null) {
      return const Center(
        child: Text('Silakan login terlebih dahulu.'),
      );
    }

    return StreamBuilder<List<Booking>>(
      stream: BookingService().bookingsByUser(user.uid),
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return const Center(
            child: Text('Gagal memuat data pengajuan.'),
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
            final booking = bookings[index];
            final warna = warnaStatus(booking.status);

            return Card(
              margin: const EdgeInsets.only(bottom: 12),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      booking.namaKegiatan,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 10),
                    Text('Tanggal: ${formatTanggal(booking.tanggal)}'),
                    Text(
                      'Waktu: ${formatWaktu(booking.waktuMulai)} - '
                      '${formatWaktu(booking.waktuSelesai)}',
                    ),
                    Text('Penanggung Jawab: ${booking.namaPenanggungJawab}'),
                    Text('Jumlah Peserta: ${booking.jumlahPeserta} orang'),
                    const SizedBox(height: 12),
                    Chip(
                      label: Text(
                        namaStatus(booking.status),
                        style: TextStyle(
                          color: warna,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      backgroundColor: warna.withOpacity(0.12),
                    ),
                    if (booking.catatanAdmin.isNotEmpty)
                      Text('Catatan Admin: ${booking.catatanAdmin}'),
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
