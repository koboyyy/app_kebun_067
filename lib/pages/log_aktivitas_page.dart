import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../services/firestore_service.dart';

class LogAktivitasPage extends StatelessWidget {
  const LogAktivitasPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Log Aktivitas'),
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream: FirestoreService().streamLogAktivitas(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (snapshot.hasError) {
            return Center(child: Text('Error: ${snapshot.error}'));
          }

          final docs = snapshot.data?.docs ?? [];
          if (docs.isEmpty) {
            return const Center(child: Text('Belum ada log aktivitas'));
          }

          return ListView.builder(
            padding: const EdgeInsets.all(12),
            itemCount: docs.length,
            itemBuilder: (context, index) {
              final data = docs[index].data() as Map<String, dynamic>;
              
              String waktuStr = '-';
              try {
                if (data['waktu'] != null) {
                  final parts = data['waktu'].toString().split('T');
                  if (parts.length == 2) {
                    waktuStr = '${parts[0]} ${parts[1].substring(0, 5)}';
                  } else {
                    waktuStr = parts[0];
                  }
                }
              } catch (_) {}

              return Card(
                margin: const EdgeInsets.symmetric(vertical: 6),
                child: ListTile(
                  leading: const CircleAvatar(
                    backgroundColor: Color(0xFFF5F2F9),
                    child: Icon(Icons.history, color: Color(0xFF5E4E7A)),
                  ),
                  title: Text(
                    data['aksi'] ?? '-',
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                  subtitle: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const SizedBox(height: 4),
                      Text(data['keterangan'] ?? '-'),
                      const SizedBox(height: 4),
                      Text(
                        'Oleh: ${data['nama'] ?? data['email'] ?? 'Anonim'}',
                        style: const TextStyle(fontSize: 12, fontStyle: FontStyle.italic),
                      ),
                    ],
                  ),
                  trailing: Text(
                    waktuStr,
                    style: const TextStyle(fontSize: 11, color: Colors.grey),
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
