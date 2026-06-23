import 'package:flutter/material.dart';
import '../models/kebun_model.dart';
import '../pages/komentar_kebun_page.dart';
import '../utils/plantation_calculator.dart';

class InfoKebunCard extends StatelessWidget {
  final KebunModel kebun;

  const InfoKebunCard({super.key, required this.kebun});

  void _tampilkanDialogKalkulator(BuildContext context) {
    final luas = PlantationCalculator.hitungLuasHektar(kebun.polygon);
    final pohon = PlantationCalculator.estimasiJumlahPohon(luas);
    
    int tahunTanam = 2020; // default if parsing fails
    try {
      tahunTanam = int.parse(kebun.tahunPenanaman);
    } catch (_) {}

    final hasilPanen = PlantationCalculator.estimasiHasilPanen(
      tahunTanam: tahunTanam,
      luasHektar: luas,
      jenisBibit: kebun.jenisBibit,
    );

    final pupuk = PlantationCalculator.rekomendasiPupuk(tahunTanam);
    final umur = DateTime.now().year - tahunTanam;
    final statusTanaman = umur < 3 ? 'TBM (Tanaman Belum Menghasilkan)' : 'TM (Tanaman Menghasilkan)';

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          title: Row(
            children: [
              const Icon(Icons.calculate, color: Color(0xFF5E4E7A)),
              const SizedBox(width: 8),
              Expanded(child: Text('Kalkulator Kebun: ${kebun.pemilikKebun}')),
            ],
          ),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Info Kebun
                const Text('Informasi Tanaman:', style: TextStyle(fontWeight: FontWeight.bold)),
                const SizedBox(height: 6),
                Text('• Umur Pohon: $umur Tahun ($statusTanaman)'),
                Text('• Luas Area: ${luas.toStringAsFixed(2)} Ha'),
                Text('• Jumlah Pohon: $pohon Pohon'),
                const Divider(height: 24),

                // Panen
                const Text('Estimasi Produksi Panen:', style: TextStyle(fontWeight: FontWeight.bold)),
                const SizedBox(height: 6),
                Text(
                  '• Hasil Panen: ${hasilPanen.toStringAsFixed(1)} Ton TBS / Tahun',
                  style: const TextStyle(color: Colors.green, fontWeight: FontWeight.bold, fontSize: 15),
                ),
                const Divider(height: 24),

                // Pupuk
                const Text('Rekomendasi Pemupukan (per tahun):', style: TextStyle(fontWeight: FontWeight.bold)),
                const SizedBox(height: 8),
                ...pupuk.entries.map((entry) {
                  final kgPerPohon = entry.value;
                  final totalTon = (kgPerPohon * pohon) / 1000.0;
                  return Padding(
                    padding: const EdgeInsets.symmetric(vertical: 3),
                    child: Text(
                      '• ${entry.key}: ${kgPerPohon.toStringAsFixed(2)} kg/pohon (Total: ${totalTon.toStringAsFixed(2)} Ton)',
                      style: const TextStyle(fontSize: 13),
                    ),
                  );
                }),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Tutup', style: TextStyle(color: Color(0xFF5E4E7A))),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final luas = PlantationCalculator.hitungLuasHektar(kebun.polygon);
    final pohon = PlantationCalculator.estimasiJumlahPohon(luas);

    return Card(
      elevation: 8,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              kebun.pemilikKebun,
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),

            const Divider(),

            Text('Jenis Bibit: ${kebun.jenisBibit}'),
            const SizedBox(height: 4),
            Text('Tahun Penanaman: ${kebun.tahunPenanaman}'),
            const SizedBox(height: 4),
            Text('Tahun Produksi: ${kebun.tahunProduksi}'),
            const SizedBox(height: 4),
            Text('Luas Area: ${luas.toStringAsFixed(2)} Ha'),
            const SizedBox(height: 4),
            Text('Jumlah Pohon: ~$pohon Pohon'),
            const SizedBox(height: 4),
            if (kebun.keterangan != null && kebun.keterangan!.isNotEmpty) ...[
              Text('Keterangan: ${kebun.keterangan}'),
              const SizedBox(height: 12),
            ],

            const SizedBox(height: 8),

            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                ElevatedButton.icon(
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => KomentarKebunPage(kebun: kebun),
                      ),
                    );
                  },
                  icon: const Icon(Icons.comment, size: 18, color: Color(0xFF5E4E7A)),
                  label: const Text(
                    'Komentar',
                    style: TextStyle(
                      color: Color(0xFF5E4E7A),
                      fontWeight: FontWeight.w600,
                      fontSize: 13,
                    ),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFFF5F2F9),
                    elevation: 0,
                    shape: const StadiumBorder(),
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                  ),
                ),
                ElevatedButton.icon(
                  onPressed: () => _tampilkanDialogKalkulator(context),
                  icon: const Icon(Icons.calculate, size: 18, color: Color(0xFF5E4E7A)),
                  label: const Text(
                    'Estimasi Produksi & Pupuk',
                    style: TextStyle(
                      color: Color(0xFF5E4E7A),
                      fontWeight: FontWeight.w600,
                      fontSize: 13,
                    ),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFFF5F2F9),
                    elevation: 0,
                    shape: const StadiumBorder(),
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}


