import 'package:flutter/material.dart';

import '../../models/room_model.dart';
import '../../widgets/room_image.dart';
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
          RoomImage(
            roomId: room.id,
            foto: room.foto,
            width: double.infinity,
            height: 220,
            radius: 20,
          ),
          const SizedBox(height: 20),
          Text(room.nama,
              style: text.headlineSmall?.copyWith(fontWeight: FontWeight.bold)),
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              if (room.lokasi.isNotEmpty)
                _InfoPill(icon: Icons.location_on_outlined, label: room.lokasi),
              _InfoPill(
                  icon: Icons.people_outline,
                  label: 'Kapasitas ${room.kapasitas} orang'),
            ],
          ),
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
          const SizedBox(height: 8),
        ],
      ),
      bottomNavigationBar: SafeArea(
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: scheme.surface,
            border: Border(top: BorderSide(color: scheme.outlineVariant)),
          ),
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

class _InfoPill extends StatelessWidget {
  final IconData icon;
  final String label;

  const _InfoPill({required this.icon, required this.label});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: scheme.primaryContainer,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(mainAxisSize: MainAxisSize.min, children: [
        Icon(icon, size: 16, color: scheme.onPrimaryContainer),
        const SizedBox(width: 6),
        Flexible(
          child: Text(label,
              style: TextStyle(color: scheme.onPrimaryContainer)),
        ),
      ]),
    );
  }
}
