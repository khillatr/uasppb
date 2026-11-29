import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

import '../../models/room_model.dart';
import '../../widgets/room_card.dart';
import 'room_detail_page.dart';

class RoomCatalogPage extends StatefulWidget {
  const RoomCatalogPage({super.key});

  @override
  State<RoomCatalogPage> createState() => _RoomCatalogPageState();
}

class _RoomCatalogPageState extends State<RoomCatalogPage> {
  String _query = '';

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
          child: TextField(
            onChanged: (v) => setState(() => _query = v.trim().toLowerCase()),
            decoration: const InputDecoration(
              hintText: 'Cari ruangan...',
              prefixIcon: Icon(Icons.search),
            ),
          ),
        ),
        Expanded(
          child: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
            stream: FirebaseFirestore.instance.collection('rooms').snapshots(),
            builder: (context, snapshot) {
              if (snapshot.hasError) {
                return const Center(child: Text('Gagal memuat data ruangan.'));
              }
              if (!snapshot.hasData) {
                return const Center(child: CircularProgressIndicator());
              }
              final rooms = snapshot.data!.docs
                  .map(Room.fromDoc)
                  .where((r) =>
                      _query.isEmpty ||
                      r.nama.toLowerCase().contains(_query) ||
                      r.lokasi.toLowerCase().contains(_query))
                  .toList()
                ..sort((a, b) => a.nama.compareTo(b.nama));

              if (rooms.isEmpty) {
                return const Center(child: Text('Ruangan tidak ditemukan.'));
              }
              return ListView.builder(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
                itemCount: rooms.length,
                itemBuilder: (context, i) => RoomCard(
                  room: rooms[i],
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                        builder: (_) => RoomDetailPage(room: rooms[i])),
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}
