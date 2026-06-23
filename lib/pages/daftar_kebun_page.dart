import 'package:flutter/material.dart';

import '../models/kebun_model.dart';
import '../services/kebun_service.dart';
import 'komentar_kebun_page.dart';

class DaftarKebunPage extends StatefulWidget {
  const DaftarKebunPage({super.key});

  @override
  State<DaftarKebunPage> createState() => _DaftarKebunPageState();
}

class _DaftarKebunPageState extends State<DaftarKebunPage> {
  late Future<List<KebunModel>> _futureKebun;

  @override
  void initState() {
    super.initState();
    _futureKebun = KebunService.getKebun();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Pilih Kebun')),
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

              return ListTile(
                leading: const Icon(Icons.forest),
                title: Text(kebun.pemilikKebun),
                subtitle: Text(
                  'Bibit: ${kebun.jenisBibit} | ID: ${kebun.id ?? '-'}',
                ),
                trailing: const Icon(Icons.chevron_right),
                onTap: () {
                  if (kebun.id == null) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Kebun tidak memiliki ID')),
                    );
                    return;
                  }

                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => KomentarKebunPage(kebun: kebun),
                    ),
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
