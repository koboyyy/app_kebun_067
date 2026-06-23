import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/kebun_model.dart';
import '../services/firestore_service.dart';

class KomentarKebunPage extends StatefulWidget {
  final KebunModel kebun;

  const KomentarKebunPage({super.key, required this.kebun});

  @override
  State<KomentarKebunPage> createState() => _KomentarKebunPageState();
}

class _KomentarKebunPageState extends State<KomentarKebunPage> {
  final TextEditingController komentarController = TextEditingController();

  Future<void> kirimKomentar() async {
    if (komentarController.text.trim().isEmpty) {
      return;
    }

    await FirestoreService().tambahKomentarKebun(
      kebunId: widget.kebun.id!,
      komentar: komentarController.text.trim(),
    );

    komentarController.clear();
  }

  @override
  void dispose() {
    komentarController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final kebun = widget.kebun;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Komentar Kebun'),
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // HEADER KEBUN
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  kebun.pemilikKebun,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Bibit: ${kebun.jenisBibit} | Tahun Tanam: ${kebun.tahunPenanaman}',
                  style: const TextStyle(
                    color: Colors.grey,
                    fontSize: 14,
                  ),
                ),
              ],
            ),
          ),
          const Divider(height: 1),

          // LIST KOMENTAR
          Expanded(
            child: StreamBuilder<QuerySnapshot>(
              stream: FirestoreService().streamKomentarKebun(kebun.id!),
              builder: (context, snapshot) {
                if (!snapshot.hasData) {
                  return const Center(child: CircularProgressIndicator());
                }

                final docs = snapshot.data!.docs;
                if (docs.isEmpty) {
                  return const Center(child: Text('Belum ada komentar'));
                }

                return ListView.builder(
                  itemCount: docs.length,
                  itemBuilder: (context, index) {
                    final data = docs[index].data() as Map<String, dynamic>;

                    return ListTile(
                      leading: const Icon(Icons.comment),
                      title: Text(data['komentar'] ?? '-'),
                      subtitle: Text(data['nama'] ?? '-'),
                    );
                  },
                );
              },
            ),
          ),

          // INPUT FIELD KOMENTAR
          Padding(
            padding: const EdgeInsets.all(12),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: komentarController,
                    decoration: const InputDecoration(
                      hintText: 'Tulis komentar...',
                      border: OutlineInputBorder(),
                    ),
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.send),
                  onPressed: kirimKomentar,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}


