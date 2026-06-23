class TitikModel {
  final double lat;
  final double lng;

  TitikModel({required this.lat, required this.lng});

  factory TitikModel.fromJson(Map<String, dynamic> json) {
    return TitikModel(
      lat: double.parse(json['lat'].toString()),
      lng: double.parse(json['lng'].toString()),
    );
  }

  Map<String, dynamic> toJson() {
    return {'lat': lat, 'lng': lng};
  }
}
