import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';

import '../models/kebun_model.dart';
import '../services/kebun_service.dart';
import '../widgets/info_kebun_card.dart';

class MapsKebunPage extends StatefulWidget {
  const MapsKebunPage({super.key});

  @override
  State<MapsKebunPage> createState() => _MapsKebunPageState();
}

class _MapsKebunPageState extends State<MapsKebunPage> {
  late Future<List<KebunModel>> futureKebun;
  KebunModel? selectedKebun;

  @override
  void initState() {
    super.initState();
    futureKebun = KebunService.getKebun();
  }

  List<Polygon> buildPolygon(List<KebunModel> data) {
    return data.map((kebun) {
      final points = kebun.polygon
          .map((titik) => LatLng(titik.lat, titik.lng))
          .toList();

      return Polygon(
        points: points,
        color: Colors.green.withOpacity(0.45),
        borderColor: Colors.red,
        borderStrokeWidth: 4,
      );
    }).toList();
  }

  List<Marker> buildLabelMarker(List<KebunModel> data) {
    return data.map((kebun) {
      final points = kebun.polygon;

      final avgLat =
          points.map((e) => e.lat).reduce((a, b) => a + b) / points.length;

      final avgLng =
          points.map((e) => e.lng).reduce((a, b) => a + b) / points.length;

      return Marker(
        point: LatLng(avgLat, avgLng),
        width: 80,
        height: 30,
        child: GestureDetector(
          onTap: () {
            setState(() {
              selectedKebun = kebun;
            });
          },
          child: Container(
            alignment: Alignment.center,
            child: Text(
              kebun.pemilikKebun,
              style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold),
            ),
          ),
        ),
      );
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    final LatLng posisiAwal = const LatLng(1.4800, 102.1300);

    return Scaffold(
      appBar: AppBar(title: const Text('Peta Area Kebun Sawit')),
      body: FutureBuilder<List<KebunModel>>(
        future: futureKebun,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (snapshot.hasError) {
            return Center(child: Text('Error: ${snapshot.error}'));
          }

          final dataKebun = snapshot.data ?? [];

          if (dataKebun.isEmpty) {
            return const Center(child: Text('Belum ada data kebun'));
          }

          return Stack(
            children: [
              FlutterMap(
                options: MapOptions(
                  initialCenter: posisiAwal,
                  initialZoom: 16,
                  onTap: (tapPosition, point) {
                    setState(() {
                      selectedKebun = null;
                    });
                  },
                ),
                children: [
                  TileLayer(
                    urlTemplate:
                        'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                    userAgentPackageName: 'com.example.flutter_kebun_sawit',
                  ),

                  // MENAMPILKAN AREA POLYGON
                  PolygonLayer(polygons: buildPolygon(dataKebun)),

                  // LABEL NAMA DI TENGAH POLYGON
                  MarkerLayer(markers: buildLabelMarker(dataKebun)),
                ],
              ),

              if (selectedKebun != null)
                Positioned(
                  left: 16,
                  right: 16,
                  bottom: 16,
                  child: InfoKebunCard(kebun: selectedKebun!),
                ),
            ],
          );
        },
      ),
    );
  }
}
