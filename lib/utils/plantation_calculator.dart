import 'dart:math' as math;
import '../models/titik_model.dart';

class PlantationCalculator {
  // 1. Calculate polygon area in Hectares
  static double hitungLuasHektar(List<TitikModel> points) {
    if (points.length < 3) return 0.0;

    // Convert lat/lng to meters relative to the first point
    // 1 degree latitude = 111,319.9 meters
    const double latToMeters = 111319.9;
    
    // Average latitude of all points
    double avgLat = points.map((p) => p.lat).reduce((a, b) => a + b) / points.length;
    double lngToMeters = 111319.9 * math.cos(avgLat * math.pi / 180.0);

    double area = 0.0;
    int j = points.length - 1;

    for (int i = 0; i < points.length; i++) {
      double x1 = points[i].lng * lngToMeters;
      double y1 = points[i].lat * latToMeters;
      double x2 = points[j].lng * lngToMeters;
      double y2 = points[j].lat * latToMeters;

      area += (x2 + x1) * (y2 - y1);
      j = i;
    }

    double areaInSqm = (area / 2.0).abs();
    return areaInSqm / 10000.0; // 1 Hectare = 10,000 sqm
  }

  // 2. Estimate number of palm trees (Standard density is ~136 trees/ha)
  static int estimasiJumlahPohon(double luasHektar) {
    return (luasHektar * 136).round();
  }

  // 3. Project yield (ton/year) based on tree age and seed type
  static double estimasiHasilPanen({
    required int tahunTanam,
    required double luasHektar,
    required String jenisBibit,
  }) {
    int currentYear = DateTime.now().year;
    int umur = currentYear - tahunTanam;

    if (umur < 3) {
      return 0.0; // TBM (Tanaman Belum Menghasilkan)
    }

    // Base yield in tons per Hectare based on age
    double hasilPerHektar;
    if (umur <= 4) {
      hasilPerHektar = 7.0; // TM 1
    } else if (umur <= 7) {
      hasilPerHektar = 15.0; // TM 2
    } else if (umur <= 15) {
      hasilPerHektar = 23.0; // TM Prima (Masa Keemasan)
    } else if (umur <= 20) {
      hasilPerHektar = 19.0; // TM Sedang
    } else {
      hasilPerHektar = 15.0; // TM Tua
    }

    // Seed modifier (DxB, Topaz, DxP are high yield)
    double seedModifier = 1.0;
    String bibitUpper = jenisBibit.toUpperCase();
    if (bibitUpper.contains('DXB') || bibitUpper.contains('TOPAZ') || bibitUpper.contains('DXP') || bibitUpper.contains('MARIHAT')) {
      seedModifier = 1.0;
    } else {
      seedModifier = 0.85; // non-certified or local seed gets 85%
    }

    return luasHektar * hasilPerHektar * seedModifier;
  }

  // 4. Get recommended fertilizer program based on tree age (in Kg per tree per year)
  static Map<String, double> rekomendasiPupuk(int tahunTanam) {
    int currentYear = DateTime.now().year;
    int umur = currentYear - tahunTanam;

    if (umur < 3) {
      // For immature trees
      return {
        'Urea (Nitrogen)': 1.0,
        'SP-36 (Fosfat)': 0.75,
        'MOP/KCI (Kalium)': 1.0,
        'Kieserit (Magnesium)': 0.5,
      };
    } else if (umur <= 7) {
      // Young mature trees
      return {
        'Urea (Nitrogen)': 2.0,
        'SP-36 (Fosfat)': 1.5,
        'MOP/KCI (Kalium)': 2.25,
        'Kieserit (Magnesium)': 1.0,
      };
    } else {
      // Mature prime trees
      return {
        'Urea (Nitrogen)': 2.5,
        'SP-36 (Fosfat)': 1.5,
        'MOP/KCI (Kalium)': 2.75,
        'Kieserit (Magnesium)': 1.25,
      };
    }
  }
}
