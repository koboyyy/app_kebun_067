import 'dart:convert';
import 'package:http/http.dart' as http;

import '../models/kebun_model.dart';

class KebunService {
  static const String baseUrl = 'http://127.0.0.1:8000/api';

  static Future<List<KebunModel>> getKebun() async {
    final response = await http.get(Uri.parse('$baseUrl/kebun'));

    if (response.statusCode == 200) {
      final jsonData = jsonDecode(response.body);
      final List data = jsonData['data'];

      return data.map((item) => KebunModel.fromJson(item)).toList();
    } else {
      throw Exception('Gagal mengambil data kebun');
    }
  }

  static Future<bool> tambahKebun(KebunModel kebun) async {
    try {
      final bodyData = jsonEncode(kebun.toJson());

      print('DATA DIKIRIM KE API:');
      print(bodyData);

      final response = await http.post(
        Uri.parse('$baseUrl/kebun'),
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
        body: bodyData,
      );

      print('STATUS CODE: ${response.statusCode}');
      print('RESPONSE BODY: ${response.body}');

      if (response.statusCode == 201) {
        return true;
      } else {
        return false;
      }
    } catch (e) {
      print('ERROR SIMPAN FLUTTER: $e');
      return false;
    }
  }

  static Future<bool> hapusKebun(int id) async {
    final response = await http.delete(
      Uri.parse('$baseUrl/kebun/$id'),
      headers: {'Accept': 'application/json'},
    );

    return response.statusCode == 200;
  }
}
