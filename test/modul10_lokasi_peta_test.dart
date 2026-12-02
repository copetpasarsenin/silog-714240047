import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:geolocator/geolocator.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:silog_app/data/layanan_lokasi.dart';
import 'package:silog_app/tampilan/daftar_pengiriman_page.dart';
import 'package:silog_app/tampilan/peta_armada_page.dart';

final _pngKosong = Uint8List.fromList([
  0x89, 0x50, 0x4E, 0x47, 0x0D, 0x0A, 0x1A, 0x0A,
  0x00, 0x00, 0x00, 0x0D, 0x49, 0x48, 0x44, 0x52,
  0x00, 0x00, 0x00, 0x01, 0x00, 0x00, 0x00, 0x01,
  0x08, 0x06, 0x00, 0x00, 0x00, 0x1F, 0x15, 0xC4,
  0x89, 0x00, 0x00, 0x00, 0x0A, 0x49, 0x44, 0x41,
  0x54, 0x78, 0x9C, 0x63, 0x00, 0x01, 0x00, 0x00,
  0x05, 0x00, 0x01, 0x0D, 0x0A, 0x2D, 0xB4, 0x00,
  0x00, 0x00, 0x00, 0x49, 0x45, 0x4E, 0x44, 0xAE,
  0x42, 0x60, 0x82,
]);

class _TileMemoriProvider extends TileProvider {
  @override
  ImageProvider getImage(TileCoordinates coordinates, TileLayer options) =>
      MemoryImage(_pngKosong);
}

class _FakeGeolocator extends GeolocatorPlatform {
  bool layananAktif = true;
  LocationPermission statusIzin = LocationPermission.whileInUse;
  LocationPermission hasilMintaIzin = LocationPermission.whileInUse;
  bool bukaPengaturanDipanggil = false;

  Position posisi = Position(
    latitude: -6.917500,
    longitude: 107.619100,
    timestamp: DateTime(2026, 12, 2, 10),
    accuracy: 18.0,
    altitude: 700.0,
    altitudeAccuracy: 5.0,
    heading: 0.0,
    headingAccuracy: 0.0,
    speed: 0.0,
    speedAccuracy: 0.0,
  );

  @override
  Future<bool> isLocationServiceEnabled() async => layananAktif;

  @override
  Future<LocationPermission> checkPermission() async => statusIzin;

  @override
  Future<LocationPermission> requestPermission() async => hasilMintaIzin;

  @override
  Future<Position> getCurrentPosition({
    LocationSettings? locationSettings,
  }) async => posisi;

  @override
  Future<bool> openAppSettings() async {
    bukaPengaturanDipanggil = true;
    return true;
  }
}

class _LayananLokasiPalsu extends LayananLokasi {
  Position? hasil;
  Object? error;
  bool pengaturanDibuka = false;

  @override
  Future<Position> posisiSekarang() async {
    if (error != null) throw error!;
    return hasil!;
  }

  @override
  Future<bool> bukaPengaturanAplikasi() async {
    pengaturanDibuka = true;
    return true;
  }
}

void main() {
  group('LayananLokasi', () {
    late GeolocatorPlatform asli;
    late _FakeGeolocator palsu;

    setUp(() {
      asli = GeolocatorPlatform.instance;
      palsu = _FakeGeolocator();
      GeolocatorPlatform.instance = palsu;
    });

    tearDown(() {
      GeolocatorPlatform.instance = asli;
    });

    test('melempar LokasiDitolak jika layanan lokasi nonaktif', () async {
      palsu.layananAktif = false;
      final layanan = LayananLokasi();
      await expectLater(
        layanan.posisiSekarang(),
        throwsA(
          isA<LokasiDitolak>().having(
            (e) => e.pesan,
            'pesan',
            contains('belum diaktifkan'),
          ),
        ),
      );
    });

    test('melempar LokasiDitolak sementara jika izin ditolak', () async {
      palsu.statusIzin = LocationPermission.denied;
      palsu.hasilMintaIzin = LocationPermission.denied;
      final layanan = LayananLokasi();
      await expectLater(
        layanan.posisiSekarang(),
        throwsA(
          isA<LokasiDitolak>().having((e) => e.permanen, 'permanen', isFalse),
        ),
      );
    });

    test('melempar LokasiDitolak permanen jika izin deniedForever', () async {
      palsu.statusIzin = LocationPermission.deniedForever;
      final layanan = LayananLokasi();
      await expectLater(
        layanan.posisiSekarang(),
        throwsA(
          isA<LokasiDitolak>().having((e) => e.permanen, 'permanen', isTrue),
        ),
      );
    });

    test('mengembalikan Position saat izin diberikan dan menghitung jarak', () async {
      final layanan = LayananLokasi();
      final pos = await layanan.posisiSekarang();
      expect(pos.latitude, closeTo(-6.9175, 0.0001));
      expect(pos.longitude, closeTo(107.6191, 0.0001));
      expect(pos.accuracy, 18.0);

      final jarak = layanan.jarakMeter(-6.8842, 107.5731, -6.9175, 107.6191);
      expect(jarak, greaterThan(5000));
    });
  });

  group('PetaArmadaPage', () {
    testWidgets('menampilkan peta, marker gudang, posisi armada, dan error izin', (
      tester,
    ) async {
      final layanan = _LayananLokasiPalsu()
        ..hasil = Position(
          latitude: -6.917500,
          longitude: 107.619100,
          timestamp: DateTime(2026, 12, 2, 10),
          accuracy: 22.0,
          altitude: 0,
          altitudeAccuracy: 0,
          heading: 0,
          headingAccuracy: 0,
          speed: 0,
          speedAccuracy: 0,
        );

      await tester.pumpWidget(
        MaterialApp(
          home: PetaArmadaPage(
            layanan: layanan,
            tileProvider: _TileMemoriProvider(),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Posisi Armada'), findsOneWidget);
      expect(find.text('Richard Firmansyah - 714240047'), findsOneWidget);
      expect(find.byIcon(Icons.warehouse), findsOneWidget);
      expect(find.text('OpenStreetMap contributors'), findsOneWidget);
      expect(find.text('Baca Posisi Saya'), findsOneWidget);

      await tester.tap(find.text('Baca Posisi Saya'));
      await tester.pumpAndSettle();

      expect(find.text('Koordinat: -6.917500, 107.619100'), findsOneWidget);
      expect(find.text('Ketelitian: 22 meter'), findsOneWidget);
      expect(find.textContaining('Jarak dari gudang:'), findsOneWidget);
      expect(find.byIcon(Icons.local_shipping), findsOneWidget);
      expect(find.byType(PolylineLayer), findsOneWidget);

      layanan.error = LokasiDitolak(
        'Izin lokasi ditolak. Fitur pelacakan tidak dapat digunakan.',
      );
      await tester.tap(find.text('Baca Posisi Saya'));
      await tester.pumpAndSettle();
      expect(
        find.text('Izin lokasi ditolak. Fitur pelacakan tidak dapat digunakan.'),
        findsOneWidget,
      );
      expect(find.text('Buka Pengaturan'), findsNothing);

      layanan.error = LokasiDitolak(
        'Izin lokasi ditolak permanen. Aktifkan kembali melalui pengaturan perangkat.',
        permanen: true,
      );
      await tester.tap(find.text('Baca Posisi Saya'));
      await tester.pumpAndSettle();
      expect(find.textContaining('ditolak permanen'), findsOneWidget);
      expect(find.text('Buka Pengaturan'), findsOneWidget);
      await tester.tap(find.text('Buka Pengaturan'));
      await tester.pump();
      expect(layanan.pengaturanDibuka, isTrue);
    });

    testWidgets('Tombol Posisi Armada tampil di AppBar DaftarPengirimanPage', (
      tester,
    ) async {
      SharedPreferences.setMockInitialValues({});
      await tester.pumpWidget(const MaterialApp(home: DaftarPengirimanPage()));
      expect(find.byTooltip('Posisi Armada'), findsOneWidget);
    });
  });
}
