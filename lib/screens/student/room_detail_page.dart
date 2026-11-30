import 'package:flutter/material.dart';

import '../../models/room_model.dart';
import 'booking_form_page.dart';

class RoomDetailPage extends StatelessWidget {
  final Room room;

  const RoomDetailPage({super.key, required this.room});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(title: Text(room.nama)),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Container(
            height: 160,
            decoration: BoxDecoration(
              color: scheme.primaryContainer,
              borderRadius: BorderRadius.circular(20),
            ),
            child: Icon(Icons.meeting_room_outlined,
                size: 72, color: scheme.onPrimaryContainer),
          ),
          const SizedBox(height: 20),
          Text(room.nama,
              style: text.headlineSmall?.copyWith(fontWeight: FontWeight.bold)),
          if (room.lokasi.isNotEmpty) ...[
            const SizedBox(height: 6),
            Row(children: [
              const Icon(Icons.location_on_outlined, size: 18),
              const SizedBox(width: 4),
              Text(room.lokasi),
            ]),
          ],
          const SizedBox(height: 12),
          Row(children: [
            const Icon(Icons.people_outline, size: 18),
            const SizedBox(width: 4),
            Text('Kapasitas ${room.kapasitas} orang'),
          ]),
          const SizedBox(height: 24),
          Text('Fasilitas',
              style: text.titleMedium?.copyWith(fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          if (room.fasilitas.isEmpty)
            const Text('Belum ada data fasilitas.')
          else
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children:
                  room.fasilitas.map((f) => Chip(label: Text(f))).toList(),
            ),
          if (room.deskripsi.isNotEmpty) ...[
            const SizedBox(height: 24),
            Text('Deskripsi',
                style:
                    text.titleMedium?.copyWith(fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            Text(room.deskripsi),
          ],
        ],
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: FilledButton.icon(
            icon: const Icon(Icons.event_available_outlined),
            label: const Text('Ajukan Peminjaman'),
            style: FilledButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 16)),
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => BookingFormPage(room: room),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
