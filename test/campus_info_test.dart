import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_application_1/models/campus_info.dart';
import 'package:flutter_application_1/screens/campus_info_screen.dart';
import 'package:flutter_application_1/services/campus_parser.dart';

void main() {
  const apiData = [CampusInfo(id: 1, title: 'Judul API', description: 'Isi API')];
  const localData = [
    CampusInfo(id: 1, title: 'Judul Lokal', description: 'Isi lokal')
  ];

  void setBigScreen(WidgetTester tester) {
    tester.view.physicalSize = const Size(800, 1600);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
  }

  Widget wrap({InfoLoader? api, InfoLoader? local}) => MaterialApp(
        home: CampusInfoScreen(
          apiLoader: api ?? () async => apiData,
          localLoader: local ?? () async => localData,
        ),
      );

  group('BAB 8: parsing JSON', () {
    test('local JSON memakai field description', () {
      final list = parseCampusInfos(
          '[{"id":1,"category":"Tips","title":"A","description":"B"}]');
      expect(list.single.title, 'A');
      expect(list.single.description, 'B');
      expect(list.single.category, 'Tips');
    });

    test('JSONPlaceholder memakai field body', () {
      final list = parseCampusInfos(
          '[{"userId":1,"id":7,"title":"T","body":"baris1\\nbaris2"}]');
      expect(list.single.id, 7);
      expect(list.single.description, 'baris1 baris2');
      expect(list.single.category, 'Umum');
    });

    test('objek pembungkus data didukung dan limit berlaku', () {
      final list = parseCampusInfos(
          '{"data":[{"id":1,"title":"A"},{"id":2,"title":"B"}]}',
          limit: 1);
      expect(list.length, 1);
    });

    test('JSON tidak valid -> DataLoadException', () {
      expect(() => parseCampusInfos('bukan json'),
          throwsA(isA<DataLoadException>()));
    });

    test('bukan List -> DataLoadException', () {
      expect(() => parseCampusInfos('{"id":1}'),
          throwsA(isA<DataLoadException>()));
    });
  });

  group('BAB 8: state tampilan', () {
    testWidgets('loading lalu data tampil', (tester) async {
      setBigScreen(tester);
      final completer = Completer<List<CampusInfo>>();
      await tester.pumpWidget(wrap(api: () => completer.future));

      expect(find.byType(CircularProgressIndicator), findsOneWidget);
      expect(find.text('Memuat data...'), findsOneWidget);

      completer.complete(apiData);
      await tester.pumpAndSettle();

      expect(find.text('Judul API'), findsOneWidget);
      expect(find.byType(CircularProgressIndicator), findsNothing);
    });

    testWidgets('error lalu Coba Lagi berhasil', (tester) async {
      setBigScreen(tester);
      var calls = 0;
      await tester.pumpWidget(wrap(api: () async {
        calls++;
        if (calls == 1) {
          throw const DataLoadException('Tidak dapat terhubung ke server.');
        }
        return apiData;
      }));
      await tester.pumpAndSettle();

      expect(find.text('Data gagal dimuat'), findsOneWidget);
      expect(find.text('Tidak dapat terhubung ke server.'), findsOneWidget);

      await tester.tap(find.text('Coba Lagi'));
      await tester.pumpAndSettle();

      expect(find.text('Judul API'), findsOneWidget);
    });

    testWidgets('data kosong menampilkan empty state', (tester) async {
      setBigScreen(tester);
      await tester.pumpWidget(wrap(api: () async => const <CampusInfo>[]));
      await tester.pumpAndSettle();

      expect(find.text('Belum ada data tersedia.'), findsOneWidget);
    });

    testWidgets('pindah sumber ke Local JSON', (tester) async {
      setBigScreen(tester);
      await tester.pumpWidget(wrap());
      await tester.pumpAndSettle();
      expect(find.text('Judul API'), findsOneWidget);

      await tester.tap(find.text('Local JSON'));
      await tester.pumpAndSettle();

      expect(find.text('Judul Lokal'), findsOneWidget);
      expect(find.text('Judul API'), findsNothing);
    });
  });
}
