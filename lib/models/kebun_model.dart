import 'titik_model.dart';

class KebunModel {
  final int? id;
  final String pemilikKebun;
  final String jenisBibit;
  final String tahunPenanaman;
  final String tahunProduksi;
  final List<TitikModel> polygon;
  final String? keterangan;

  KebunModel({
    this.id,
    required this.pemilikKebun,
    required this.jenisBibit,
    required this.tahunPenanaman,
    required this.tahunProduksi,
    required this.polygon,
    this.keterangan,
  });

  factory KebunModel.fromJson(Map<String, dynamic> json) {
    return KebunModel(
      id: json['id'],
      pemilikKebun: json['pemilik_kebun'],
      jenisBibit: json['jenis_bibit'],
      tahunPenanaman: json['tahun_penanaman'].toString(),
      tahunProduksi: json['tahun_produksi'].toString(),
      polygon: (json['polygon'] as List)
          .map((item) => TitikModel.fromJson(item))
          .toList(),
      keterangan: json['keterangan'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'pemilik_kebun': pemilikKebun,
      'jenis_bibit': jenisBibit,
      'tahun_penanaman': tahunPenanaman,
      'tahun_produksi': tahunProduksi,
      'polygon': polygon.map((item) => item.toJson()).toList(),
      'keterangan': keterangan,
    };
  }
}
