import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';

import '../models/kebun_model.dart';
import '../models/titik_model.dart';
import '../services/kebun_service.dart';

class InputKebunPage extends StatefulWidget {
  const InputKebunPage({super.key});

  @override
  State<InputKebunPage> createState() => _InputKebunPageState();
}

class _InputKebunPageState extends State<InputKebunPage> {
  final _formKey = GlobalKey<FormState>();

  final TextEditingController pemilikController = TextEditingController();
  final TextEditingController bibitController = TextEditingController();
  final TextEditingController tahunTanamController = TextEditingController();
  final TextEditingController tahunProduksiController = TextEditingController();
  final TextEditingController keteranganController = TextEditingController();

  final List<LatLng> titikPolygon = [];

  void tambahTitik(LatLng point) {
    setState(() {
      titikPolygon.add(point);
    });
  }

  void hapusTitikTerakhir() {
    if (titikPolygon.isNotEmpty) {
      setState(() {
        titikPolygon.removeLast();
      });
    }
  }

  void resetTitik() {
    setState(() {
      titikPolygon.clear();
    });
  }

  Future<void> simpanData() async {
    if (!_formKey.currentState!.validate()) return;

    if (titikPolygon.length < 4) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Poligon minimal harus memiliki 4 titik koordinat'),
        ),
      );
      return;
    }

    final kebun = KebunModel(
      pemilikKebun: pemilikController.text,
      jenisBibit: bibitController.text,
      tahunPenanaman: tahunTanamController.text,
      tahunProduksi: tahunProduksiController.text,
      polygon: titikPolygon
          .map((point) => TitikModel(lat: point.latitude, lng: point.longitude))
          .toList(),
      keterangan: keteranganController.text,
    );

    final berhasil = await KebunService.tambahKebun(kebun);

    if (!mounted) return;

    if (berhasil) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Data kebun berhasil disimpan')),
      );

      Navigator.pop(context);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Data kebun gagal disimpan')),
      );
    }
  }

  Widget inputText({
    required TextEditingController controller,
    required String label,
    TextInputType keyboardType = TextInputType.text,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: TextFormField(
        controller: controller,
        keyboardType: keyboardType,
        decoration: InputDecoration(
          labelText: label,
          border: const OutlineInputBorder(),
        ),
        validator: (value) {
          if (value == null || value.isEmpty) {
            return '$label wajib diisi';
          }
          return null;
        },
      ),
    );
  }

  List<Marker> buildMarkerTitik() {
    return titikPolygon.asMap().entries.map((entry) {
      final index = entry.key;
      final point = entry.value;

      return Marker(
        point: point,
        width: 40,
        height: 40,
        child: CircleAvatar(
          backgroundColor: Colors.red,
          child: Text(
            '${index + 1}',
            style: const TextStyle(color: Colors.white, fontSize: 12),
          ),
        ),
      );
    }).toList();
  }

  @override
  void dispose() {
    pemilikController.dispose();
    bibitController.dispose();
    tahunTanamController.dispose();
    tahunProduksiController.dispose();
    keteranganController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final LatLng posisiAwal = const LatLng(1.4800, 102.1300);

    return Scaffold(
      appBar: AppBar(title: const Text('Input Data Kebun')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Form(
            key: _formKey,
            child: Column(
              children: [
                inputText(
                  controller: pemilikController,
                  label: 'Pemilik Kebun',
                ),
                inputText(controller: bibitController, label: 'Jenis Bibit'),
                inputText(
                  controller: tahunTanamController,
                  label: 'Tahun Penanaman',
                  keyboardType: TextInputType.number,
                ),
                inputText(
                  controller: tahunProduksiController,
                  label: 'Tahun Produksi',
                  keyboardType: TextInputType.number,
                ),
                TextFormField(
                  controller: keteranganController,
                  minLines: 2,
                  maxLines: 4,
                  decoration: const InputDecoration(
                    labelText: 'Keterangan',
                    border: OutlineInputBorder(),
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 20),

          const Text(
            'Klik pada peta untuk membuat titik poligon area kebun',
            style: TextStyle(fontWeight: FontWeight.bold),
          ),

          const SizedBox(height: 8),

          SizedBox(
            height: 400,
            child: FlutterMap(
              options: MapOptions(
                initialCenter: posisiAwal,
                initialZoom: 15,
                onTap: (tapPosition, point) {
                  tambahTitik(point);
                },
              ),
              children: [
                TileLayer(
                  urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                  userAgentPackageName: 'com.example.flutter_kebun_sawit',
                ),

                if (titikPolygon.length >= 3)
                  PolygonLayer(
                    polygons: [
                      Polygon(
                        points: titikPolygon,
                        color: Colors.green.withOpacity(0.4),
                        borderColor: Colors.green,
                        borderStrokeWidth: 3,
                      ),
                    ],
                  ),

                MarkerLayer(markers: buildMarkerTitik()),
              ],
            ),
          ),

          const SizedBox(height: 10),

          Text('Jumlah titik: ${titikPolygon.length}'),

          const SizedBox(height: 10),

          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  icon: const Icon(Icons.undo),
                  label: const Text('Hapus Titik'),
                  onPressed: hapusTitikTerakhir,
                ),
              ),

              const SizedBox(width: 10),

              Expanded(
                child: OutlinedButton.icon(
                  icon: const Icon(Icons.refresh),
                  label: const Text('Reset'),
                  onPressed: resetTitik,
                ),
              ),
            ],
          ),

          const SizedBox(height: 20),

          ElevatedButton.icon(
            icon: const Icon(Icons.save),
            label: const Text('Simpan Data Kebun'),
            onPressed: simpanData,
          ),
        ],
      ),
    );
  }
}
