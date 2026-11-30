import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

/// Menampilkan satu field teks dari sebuah dokumen Firestore.
/// Dipakai untuk mengubah roomId menjadi nama ruangan.
/// Jika dokumen/field tidak ada atau gagal dibaca, tampil [fallback].
class FirestoreName extends StatelessWidget {
  final String collection;
  final String docId;
  final String field;
  final String fallback;
  final TextStyle? style;

  const FirestoreName({
    super.key,
    required this.collection,
    required this.docId,
    required this.field,
    required this.fallback,
    this.style,
  });

  @override
  Widget build(BuildContext context) {
    if (docId.isEmpty) return Text(fallback, style: style);
    return FutureBuilder<DocumentSnapshot<Map<String, dynamic>>>(
      future:
          FirebaseFirestore.instance.collection(collection).doc(docId).get(),
      builder: (context, snap) {
        final v = snap.data?.data()?[field];
        return Text(v is String && v.isNotEmpty ? v : fallback, style: style);
      },
    );
  }
}
