import 'package:flutter/services.dart';
import 'package:flutter/foundation.dart';
import '../models/campus_info.dart';
import 'campus_parser.dart';

/// Membaca data dari file JSON lokal (asset).
class CampusLocalService {
  static const assetPath = 'assets/data/campus_info.json';

  final Duration delay;

  const CampusLocalService({
    this.delay = const Duration(milliseconds: 600),
  });

  Future<List<CampusInfo>> loadInfos() async {
    try {
      await Future<void>.delayed(delay);

      final text = await rootBundle.loadString(assetPath);

      return parseCampusInfos(text);
    } on DataLoadException {
      rethrow;
    } on FlutterError {
      throw const DataLoadException(
        'File JSON tidak ditemukan. Periksa path dan daftar asset di pubspec.yaml.',
      );
    }
  }
}
