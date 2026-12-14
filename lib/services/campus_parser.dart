import 'dart:convert';
import '../models/campus_info.dart';

/// Error yang pesannya aman ditampilkan langsung ke pengguna.
class DataLoadException implements Exception {
  final String message;
  const DataLoadException(this.message);

  @override
  String toString() => message;
}

/// Mengubah teks JSON menjadi daftar [CampusInfo].
///
/// Menerima dua bentuk:
/// - List langsung            : [ {...}, {...} ]
/// - Objek pembungkus "data"  : { "data": [ {...}, {...} ] }
/// Format lain akan memunculkan [DataLoadException].
List<CampusInfo> parseCampusInfos(String body, {int? limit}) {
  try {
    final decoded = jsonDecode(body);
    final list =
        decoded is Map && decoded['data'] is List ? decoded['data'] : decoded;

    if (list is! List) {
      throw const DataLoadException(
          'Format data tidak sesuai. Response bukan List.');
    }

    return (limit == null ? list : list.take(limit))
        .map((e) => CampusInfo.fromJson(e as Map<String, dynamic>))
        .toList();
  } on DataLoadException {
    rethrow;
  } on FormatException {
    throw const DataLoadException('Data bukan JSON yang valid.');
  } on TypeError {
    throw const DataLoadException(
        'Struktur data tidak sesuai dengan model.');
  }
}
