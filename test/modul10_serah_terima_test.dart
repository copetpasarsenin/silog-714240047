import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:geolocator/geolocator.dart';
import 'package:silog_app/data/layanan_lokasi.dart';
import 'package:silog_app/model/barang.dart';
import 'package:silog_app/model/gudang.dart';
import 'package:silog_app/model/pelanggan.dart';
import 'package:silog_app/model/pengiriman.dart';
import 'package:silog_app/tampilan/detail_pengiriman_page.dart';
import 'package:silog_app/tampilan/peta_armada_page.dart';

final _pngValid = Uint8List.fromList([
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
      MemoryImage(_pngValid);
}

class _LayananLokasiStub extends LayananLokasi {
  Position? hasil;
  Object? error;

  @override
  Future<Position> posisiSekarang() async {
    if (error != null) throw error!;
    return hasil!;
  }
}

Pengiriman _buatPengiriman({
  String resi = 'SLG-2026-0010',
  String status = 'Dalam Perjalanan',
  double? lat,
  double? lon,
}) => Pengiriman(
  resi: resi,
  asal: Gudang(kode: 'GD-BDG', nama: 'Gudang Utama Bandung', kota: 'Bandung'),
  kotaTujuan: 'Surabaya',
  barang: Barang(
    kode: 'B-1024',
    nama: 'Sepatu Lari Pria',
    hargaSatuan: 450000,
  ),
  jumlah: 5,
  tanggalKirim: DateTime(2026, 12, 2),
  pelanggan: Pelanggan(
    kode: 'PLG-001',
    nama: 'Toko Nusantara',
    nomorTelepon: '081234567890',
    alamat: 'Jl. Asia Afrika No. 12, Bandung',
  ),
  status: status,
  latitudeDiterima: lat,
  longitudeDiterima: lon,
);

void main() {
  group('Model Pengiriman serah terima & bukti foto', () {
    test('tandaiDiterima menyimpan status dan koordinat opsional', () {
      final p1 = _buatPengiriman();
      p1.tandaiDiterima(latitude: -6.9175, longitude: 107.6191, ketelitian: 15);
      expect(p1.status, 'Diterima');
      expect(p1.punyaKoordinatDiterima, isTrue);
      expect(p1.latitudeDiterima, -6.9175);
      expect(p1.longitudeDiterima, 107.6191);
      expect(p1.ketelitianDiterima, 15);

      final p2 = _buatPengiriman(resi: 'SLG-2026-0011');
      p2.tandaiDiterima();
      expect(p2.status, 'Diterima');
      expect(p2.punyaKoordinatDiterima, isFalse);
    });

    test('simpanFotoBukti menyimpan bytes dan menolak bytes kosong', () {
      final p = _buatPengiriman();
      expect(() => p.simpanFotoBukti(Uint8List(0)), throwsArgumentError);

      p.simpanFotoBukti(_pngValid, nama: 'bukti_serah.png');
      expect(p.fotoBukti, _pngValid);
      expect(p.namaFotoBukti, 'bukti_serah.png');
    });
  });

  group('DetailPengirimanPage serah terima & foto bukti', () {
    testWidgets('menandai Diterima dengan koordinat saat lokasi tersedia', (
      tester,
    ) async {
      final pengiriman = _buatPengiriman();
      final lokasi = _LayananLokasiStub()
        ..hasil = Position(
          latitude: -6.914744,
          longitude: 107.609810,
          timestamp: DateTime(2026, 12, 2, 12),
          accuracy: 14.0,
          altitude: 0,
          altitudeAccuracy: 0,
          heading: 0,
          headingAccuracy: 0,
          speed: 0,
          speedAccuracy: 0,
        );

      await tester.pumpWidget(
        MaterialApp(
          home: DetailPengirimanPage(
            pengiriman: pengiriman,
            layananLokasi: lokasi,
          ),
        ),
      );

      final tombolTerima = find.text('Tandai Diterima');
      await tester.ensureVisible(tombolTerima);
      await tester.tap(tombolTerima);
      await tester.pumpAndSettle();

      expect(pengiriman.status, 'Diterima');
      expect(find.text('Diterima'), findsOneWidget);
      expect(find.text('-6.914744, 107.609810'), findsOneWidget);
      expect(find.text('14 meter'), findsOneWidget);
      expect(find.text('Tandai Diterima'), findsNothing);
    });

    testWidgets('tetap bisa Tandai Diterima Tanpa Koordinat saat izin ditolak', (
      tester,
    ) async {
      final pengiriman = _buatPengiriman();
      final lokasi = _LayananLokasiStub()
        ..error = LokasiDitolak(
          'Izin lokasi ditolak. Fitur pelacakan tidak dapat digunakan.',
        );

      await tester.pumpWidget(
        MaterialApp(
          home: DetailPengirimanPage(
            pengiriman: pengiriman,
            layananLokasi: lokasi,
          ),
        ),
      );

      await tester.ensureVisible(find.text('Tandai Diterima'));
      await tester.tap(find.text('Tandai Diterima'));
      await tester.pumpAndSettle();

      expect(
        find.text('Izin lokasi ditolak. Fitur pelacakan tidak dapat digunakan.'),
        findsOneWidget,
      );
      final tanpaKoordinat = find.text('Tandai Diterima Tanpa Koordinat');
      expect(tanpaKoordinat, findsOneWidget);

      await tester.ensureVisible(tanpaKoordinat);
      await tester.tap(tanpaKoordinat);
      await tester.pumpAndSettle();

      expect(pengiriman.status, 'Diterima');
      expect(pengiriman.punyaKoordinatDiterima, isFalse);
    });

    testWidgets('menampilkan preview foto bukti dan menangani batal/error', (
      tester,
    ) async {
      final pengiriman = _buatPengiriman();
      var mode = 'sukses';

      await tester.pumpWidget(
        MaterialApp(
          home: DetailPengirimanPage(
            pengiriman: pengiriman,
            ambilFoto: (_) async {
              if (mode == 'batal') return null;
              if (mode == 'error') throw Exception('Kamera tidak tersedia');
              return (bytes: _pngValid, nama: 'foto_bukti.png');
            },
          ),
        ),
      );

      expect(find.text('Belum ada foto bukti serah terima.'), findsOneWidget);

      await tester.ensureVisible(find.text('Kamera'));
      await tester.tap(find.text('Kamera'));
      await tester.pumpAndSettle();

      expect(find.byType(Image), findsOneWidget);
      expect(find.text('foto_bukti.png'), findsOneWidget);

      mode = 'batal';
      await tester.ensureVisible(find.text('Galeri'));
      await tester.tap(find.text('Galeri'));
      await tester.pumpAndSettle();
      expect(find.byType(Image), findsOneWidget);

      ScaffoldMessenger.of(
        tester.element(find.byType(Scaffold)),
      ).clearSnackBars();
      await tester.pumpAndSettle();

      mode = 'error';
      await tester.ensureVisible(find.text('Kamera'));
      await tester.tap(find.text('Kamera'));
      await tester.pumpAndSettle();
      expect(find.textContaining('Gagal mengambil foto:'), findsOneWidget);
    });
  });

  group('PetaArmadaPage titik pengiriman Diterima', () {
    testWidgets('hanya menampilkan marker hijau untuk pengiriman Diterima berkoordinat', (
      tester,
    ) async {
      final daftar = [
        _buatPengiriman(
          resi: 'SLG-TERIMA-1',
          status: 'Diterima',
          lat: -6.9000,
          lon: 107.6100,
        ),
        _buatPengiriman(
          resi: 'SLG-TERIMA-TANPA-KOORD',
          status: 'Diterima',
        ),
        _buatPengiriman(
          resi: 'SLG-JALAN',
          status: 'Dalam Perjalanan',
          lat: -6.9100,
          lon: 107.6200,
        ),
      ];

      await tester.pumpWidget(
        MaterialApp(
          home: PetaArmadaPage(
            daftarPengiriman: daftar,
            tileProvider: _TileMemoriProvider(),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byIcon(Icons.check_circle), findsOneWidget);
      expect(find.text('SLG-TERIMA-1'), findsOneWidget);
      expect(find.text('SLG-TERIMA-TANPA-KOORD'), findsNothing);
      expect(find.text('SLG-JALAN'), findsNothing);
      expect(
        find.text('Titik serah terima (Diterima): 1 pengiriman'),
        findsOneWidget,
      );
    });
  });
}
