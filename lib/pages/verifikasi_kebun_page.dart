import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

import '../models/kebun_model.dart';
import '../services/firestore_service.dart';
import '../services/kebun_service.dart';

class VerifikasiKebunPage extends StatefulWidget {
  const VerifikasiKebunPage({super.key});

  @override
  State<VerifikasiKebunPage> createState() => _VerifikasiKebunPageState();
}

class _VerifikasiKebunPageState extends State<VerifikasiKebunPage> {
  final FirestoreService _firestoreService = FirestoreService();
  late Future<List<KebunModel>> _futureKebun;

  @override
  void initState() {
    super.initState();
    _futureKebun = KebunService.getKebun();
  }

  Future<void> _tampilkanFormVerifikasi(KebunModel kebun) async {
    if (kebun.id == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Kebun tidak memiliki ID')),
      );
      return;
    }

    String status = 'disetujui';
    final catatanController = TextEditingController();

    final disimpan = await showDialog<bool>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Text('Verifikasi ${kebun.pemilikKebun}'),
          content: StatefulBuilder(
            builder: (context, setDialogState) {
              return Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  DropdownButtonFormField<String>(
                    initialValue: status,
                    decoration: const InputDecoration(
                      labelText: 'Status',
                      border: OutlineInputBorder(),
                    ),
                    items: const [
                      DropdownMenuItem(
                        value: 'disetujui',
                        child: Text('Disetujui'),
                      ),
                      DropdownMenuItem(
                        value: 'ditolak',
                        child: Text('Ditolak'),
                      ),
                      DropdownMenuItem(
                        value: 'pending',
                        child: Text('Pending'),
                      ),
                    ],
                    onChanged: (value) {
                      if (value != null) {
                        setDialogState(() {
                          status = value;
                        });
                      }
                    },
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: catatanController,
                    minLines: 2,
                    maxLines: 4,
                    decoration: const InputDecoration(
                      labelText: 'Catatan',
                      border: OutlineInputBorder(),
                    ),
                  ),
                ],
              );
            },
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Batal'),
            ),
            ElevatedButton(
              onPressed: () => Navigator.pop(context, true),
              child: const Text('Simpan'),
            ),
          ],
        );
      },
    );

    if (disimpan != true || !mounted) {
      catatanController.dispose();
      return;
    }

    await _firestoreService.verifikasiKebun(
      kebunId: kebun.id!,
      status: status,
      catatan: catatanController.text.trim(),
    );

    catatanController.dispose();

    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Verifikasi kebun berhasil disimpan')),
    );

    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Verifikasi Kebun')),
      body: FutureBuilder<List<KebunModel>>(
        future: _futureKebun,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (snapshot.hasError) {
            return Center(child: Text('Gagal memuat data: ${snapshot.error}'));
          }

          final dataKebun = snapshot.data ?? [];
          if (dataKebun.isEmpty) {
            return const Center(child: Text('Belum ada data kebun'));
          }

          return ListView.builder(
            itemCount: dataKebun.length,
            itemBuilder: (context, index) {
              final kebun = dataKebun[index];
              final kebunId = kebun.id;

              if (kebunId == null) {
                return ListTile(
                  title: Text(kebun.pemilikKebun),
                  subtitle: const Text('ID kebun tidak tersedia'),
                );
              }

              return StreamBuilder<DocumentSnapshot>(
                stream: FirebaseFirestore.instance
                    .collection('verifikasi_kebun')
                    .doc(kebunId.toString())
                    .snapshots(),
                builder: (context, verifikasiSnapshot) {
                  String statusLabel = 'Belum diverifikasi';
                  if (verifikasiSnapshot.hasData &&
                      verifikasiSnapshot.data!.exists) {
                    final data =
                        verifikasiSnapshot.data!.data() as Map<String, dynamic>;
                    statusLabel = data['status'] ?? 'Belum diverifikasi';
                  }

                  return ListTile(
                    leading: const Icon(Icons.forest),
                    title: Text(kebun.pemilikKebun),
                    subtitle: Text(
                      'Bibit: ${kebun.jenisBibit} | Status: $statusLabel',
                    ),
                    trailing: const Icon(Icons.verified),
                    onTap: () => _tampilkanFormVerifikasi(kebun),
                  );
                },
              );
            },
          );
        },
      ),
    );
  }
}
