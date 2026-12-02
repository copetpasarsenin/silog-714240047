import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:sembast/sembast_memory.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:silog_app/data/stok_repository.dart';
import 'package:silog_app/model/stok.dart';
import 'package:silog_app/tampilan/daftar_pengiriman_page.dart';
import 'package:silog_app/tampilan/pindai_page.dart';
import 'package:silog_app/tampilan/stok_page.dart';

Future<StokRepository> _repoMemori(String namaDb) async =>
    StokRepository.denganDatabase(
      await newDatabaseFactoryMemory().openDatabase(namaDb),
    );

void main() {
  test('parseHasilPindai memecah format kode;nama dan menangani fallback', () {
    expect(
      StokRepository.parseHasilPindai('B-1024;Sepatu Lari Pria'),
      (kodeBarang: 'B-1024', namaBarang: 'Sepatu Lari Pria'),
    );
    expect(
      StokRepository.parseHasilPindai('  B-9999  '),
      (kodeBarang: 'B-9999', namaBarang: 'B-9999'),
    );
    expect(
      StokRepository.parseHasilPindai('B-1024;'),
      (kodeBarang: 'B-1024', namaBarang: 'B-1024'),
    );
    expect(StokRepository.parseHasilPindai(''), isNull);
    expect(StokRepository.parseHasilPindai('   '), isNull);
    expect(StokRepository.parseHasilPindai(';TanpaKode'), isNull);
  });

  test('tambahDariPindai membuat stok baru dan menambah unit kode existing', () async {
    final repo = await _repoMemori('pindai_stok.db');
    await repo.simpan(
      Stok(
        kodeBarang: 'B-1024',
        namaBarang: 'Sepatu Lari Pria',
        kodeGudang: 'GD-BDG',
        jumlah: 4,
        diperbaruiPada: DateTime(2026, 12, 1),
      ),
    );
    await repo.simpan(
      Stok(
        kodeBarang: 'B-1024',
        namaBarang: 'Sepatu Lari Pria',
        kodeGudang: 'GD-JKT',
        jumlah: 9,
        diperbaruiPada: DateTime(2026, 12, 1),
      ),
    );

    final jumlahProses = await repo.tambahDariPindai([
      'b-1024;Sepatu Lari Pria',
      'B-5500;Jaket Kurir',
      '',
    ], kodeGudang: 'GD-BDG');

    expect(jumlahProses, 2);

    final bdg = await repo.ambilSemua(kodeGudang: 'GD-BDG');
    expect(bdg.length, 2);
    final sepatu = bdg.firstWhere((s) => s.kodeBarang == 'B-1024');
    final jaket = bdg.firstWhere((s) => s.kodeBarang == 'B-5500');
    expect(sepatu.jumlah, 5);
    expect(jaket.namaBarang, 'Jaket Kurir');
    expect(jaket.jumlah, 1);

    final jkt = await repo.ambilSemua(kodeGudang: 'GD-JKT');
    expect(jkt.single.jumlah, 9);
  });

  testWidgets('PindaiPage mencatat kode, menerapkan debounce/duplikat, dan mengembalikan hasil', (
    tester,
  ) async {
    List<String>? hasilDikembalikan;

    await tester.pumpWidget(
      MaterialApp(
        home: Builder(
          builder: (context) => Scaffold(
            body: Center(
              child: ElevatedButton(
                onPressed: () async {
                  hasilDikembalikan = await Navigator.push<List<String>>(
                    context,
                    MaterialPageRoute(
                      builder: (_) => PindaiPage(
                        scannerBuilder: (context, onDetect) => Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            ElevatedButton(
                              onPressed: () => onDetect(
                                const BarcodeCapture(
                                  barcodes: [
                                    Barcode(rawValue: 'B-1024;Sepatu Lari Pria'),
                                  ],
                                ),
                              ),
                              child: const Text('Simulasi Kode 1'),
                            ),
                            ElevatedButton(
                              onPressed: () => onDetect(
                                const BarcodeCapture(
                                  barcodes: [
                                    Barcode(rawValue: 'B-2048;Kaos Katun'),
                                  ],
                                ),
                              ),
                              child: const Text('Simulasi Kode 2'),
                            ),
                          ],
                        ),
                      ),
                    ),
                  );
                },
                child: const Text('Buka Pindai'),
              ),
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.text('Buka Pindai'));
    await tester.pumpAndSettle();

    expect(find.text('Pindai Kode Barang'), findsOneWidget);
    expect(find.text('Richard Firmansyah - 714240047'), findsOneWidget);
    expect(find.text('Barang terpindai: 0'), findsOneWidget);

    await tester.tap(find.text('Simulasi Kode 1'));
    await tester.pumpAndSettle();
    expect(find.text('Barang terpindai: 1'), findsOneWidget);
    expect(find.text('B-1024;Sepatu Lari Pria'), findsOneWidget);
    expect(find.text('Urutan bongkar muat ke-1'), findsOneWidget);
    expect(
      find.text('Kode terbaca: B-1024;Sepatu Lari Pria'),
      findsOneWidget,
    );

    // Dalam < 800ms harus teredam oleh debounce.
    await tester.tap(find.text('Simulasi Kode 2'));
    await tester.pump();
    expect(find.text('Barang terpindai: 1'), findsOneWidget);

    // Tunggu melewati batas debounce 800ms.
    await tester.runAsync(
      () => Future.delayed(const Duration(milliseconds: 850)),
    );

    // Kode duplikat diabaikan.
    await tester.tap(find.text('Simulasi Kode 1'));
    await tester.pump();
    expect(find.text('Barang terpindai: 1'), findsOneWidget);

    // Tunggu melewati batas debounce 800ms setelah deteksi sebelumnya.
    await tester.runAsync(
      () => Future.delayed(const Duration(milliseconds: 850)),
    );

    // Kode baru tercatat setelah melewati jeda debounce.
    await tester.tap(find.text('Simulasi Kode 2'));
    await tester.pumpAndSettle();
    expect(find.text('Barang terpindai: 2'), findsOneWidget);
    expect(find.text('B-2048;Kaos Katun'), findsOneWidget);
    expect(find.text('Urutan bongkar muat ke-2'), findsOneWidget);

    await tester.tap(find.text('Selesai'));
    await tester.pumpAndSettle();
    expect(hasilDikembalikan, ['B-2048;Kaos Katun', 'B-1024;Sepatu Lari Pria']);
  });

  testWidgets('Tombol Pindai Kode Barang tampil di DaftarPengirimanPage dan StokPage', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    await tester.pumpWidget(const MaterialApp(home: DaftarPengirimanPage()));
    expect(find.byTooltip('Pindai Kode Barang'), findsOneWidget);

    final repo = await tester.runAsync(() => _repoMemori('stok_ui_pindai.db'));
    await tester.pumpWidget(MaterialApp(home: StokPage(repository: repo)));
    await tester.runAsync(
      () => Future.delayed(const Duration(milliseconds: 50)),
    );
    await tester.pumpAndSettle();
    expect(find.byTooltip('Pindai Kode Barang'), findsOneWidget);
  });
}
