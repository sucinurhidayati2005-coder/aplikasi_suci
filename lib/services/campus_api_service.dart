import 'dart:async';
import 'package:http/http.dart' as http;
import '../models/campus_info.dart';
import 'campus_parser.dart';

/// Mengambil data dari REST API publik (method GET).
///
/// Endpoint latihan: JSONPlaceholder /posts (data dummy, tanpa API key).
class CampusApiService {
  static const defaultUrl = 'https://jsonplaceholder.typicode.com/posts';
  static const _timeout = Duration(seconds: 10);

  final String url;
  final http.Client _client;

  CampusApiService({String? url, http.Client? client})
      : url = url ?? defaultUrl,
        _client = client ?? http.Client();

  Future<List<CampusInfo>> fetchInfos() async {
    try {
      final response = await _client.get(Uri.parse(url)).timeout(_timeout);

      if (response.statusCode != 200) {
        throw DataLoadException(
            'Server mengembalikan status ${response.statusCode}.');
      }
      // Dibatasi 10 data agar ringan saat praktikum.
      return parseCampusInfos(response.body, limit: 10);
    } on DataLoadException {
      rethrow;
    } on TimeoutException {
      throw const DataLoadException(
          'Server tidak merespons dalam 10 detik. Coba lagi nanti.');
    } on http.ClientException {
      throw const DataLoadException(
          'Tidak dapat terhubung ke server. Periksa koneksi internet.');
    }
  }
}
