import 'package:flutter/foundation.dart' show kIsWeb, visibleForTesting;
import 'package:path_provider/path_provider.dart';
import 'package:sembast/sembast_io.dart';
import 'package:sembast_web/sembast_web.dart';

import '../model/stok.dart';

class StokRepository {
  static final StokRepository instance = StokRepository._();
  StokRepository._();

  /// Dipakai pengujian dengan basis data memori agar repositori diuji mandiri.
  @visibleForTesting
  StokRepository.denganDatabase(Database db) : _db = db;

  Database? _db;
  final _store = intMapStoreFactory.store('stok');

  Future<Database> get _database async {
    if (_db != null) return _db!;
    if (kIsWeb) {
      _db = await databaseFactoryWeb.openDatabase('silog.db');
    } else {
      final dir = await getApplicationDocumentsDirectory();
      _db = await databaseFactoryIo.openDatabase('${dir.path}/silog.db');
    }
    return _db!;
  }

  List<Stok> _keStok(List<RecordSnapshot<int, Map<String, Object?>>> rekaman) =>
      rekaman.map((r) => Stok.fromMap(r.key, r.value)).toList();

  /// CREATE
  Future<int> simpan(Stok stok) async {
    final db = await _database;
    return _store.add(db, stok.toMap());
  }

  /// READ - seluruh data, diurutkan berdasarkan nama barang
  Future<List<Stok>> ambilSemua({String? kodeGudang}) async {
    final db = await _database;
    final finder = Finder(
      filter: kodeGudang == null
          ? null
          : Filter.equals('kodeGudang', kodeGudang),
      sortOrders: [SortOrder('namaBarang')],
    );
    return _keStok(await _store.find(db, finder: finder));
  }

  /// READ - pencarian nama barang (tidak peka huruf besar/kecil)
  Future<List<Stok>> cari(String kata, {String? kodeGudang}) async {
    final db = await _database;
    final filterNama = Filter.matchesRegExp(
      'namaBarang',
      RegExp(RegExp.escape(kata.trim()), caseSensitive: false),
    );
    final finder = Finder(
      filter: kodeGudang == null
          ? filterNama
          : Filter.and([Filter.equals('kodeGudang', kodeGudang), filterNama]),
      sortOrders: [SortOrder('namaBarang')],
    );
    return _keStok(await _store.find(db, finder: finder));
  }

  /// READ - satu data
  Future<Stok?> ambilSatu(int id) async {
    final db = await _database;
    final nilai = await _store.record(id).get(db);
    return nilai == null ? null : Stok.fromMap(id, nilai);
  }

  /// UPDATE
  Future<void> perbarui(Stok stok) async {
    if (stok.id == null) {
      throw ArgumentError('Data tanpa id tidak dapat diperbarui');
    }
    final db = await _database;
    await _store.record(stok.id!).update(db, stok.toMap());
  }

  /// DELETE
  Future<void> hapus(int id) async {
    final db = await _database;
    await _store.record(id).delete(db);
  }

  Future<int> totalStokGudang(String kodeGudang) async {
    final daftar = await ambilSemua(kodeGudang: kodeGudang);
    return daftar.fold<int>(0, (a, s) => a + s.jumlah);
  }

  /// Memecah hasil pindai berformat `kode;nama` (fallback kode saja jika tanpa `;`).
  static ({String kodeBarang, String namaBarang})? parseHasilPindai(
    String mentah,
  ) {
    final teks = mentah.trim();
    if (teks.isEmpty) return null;
    final pemisah = teks.indexOf(';');
    if (pemisah == -1) {
      return (kodeBarang: teks, namaBarang: teks);
    }
    final kode = teks.substring(0, pemisah).trim();
    if (kode.isEmpty) return null;
    final nama = teks.substring(pemisah + 1).trim();
    return (kodeBarang: kode, namaBarang: nama.isEmpty ? kode : nama);
  }

  /// Menambah 1 unit stok untuk setiap kode terpindai pada gudang aktif.
  Future<int> tambahDariPindai(
    List<String> hasilPindai, {
    required String kodeGudang,
  }) async {
    var terproses = 0;
    for (final mentah in hasilPindai) {
      final parsed = parseHasilPindai(mentah);
      if (parsed == null) continue;
      final semua = await ambilSemua(kodeGudang: kodeGudang);
      final kodeAtas = parsed.kodeBarang.toUpperCase();
      Stok? ada;
      for (final item in semua) {
        if (item.kodeBarang.toUpperCase() == kodeAtas) {
          ada = item;
          break;
        }
      }
      if (ada != null) {
        await perbarui(ada.salinDengan(jumlah: ada.jumlah + 1));
      } else {
        await simpan(
          Stok(
            kodeBarang: parsed.kodeBarang,
            namaBarang: parsed.namaBarang,
            kodeGudang: kodeGudang,
            jumlah: 1,
            diperbaruiPada: DateTime.now(),
          ),
        );
      }
      terproses++;
    }
    return terproses;
  }

  Future<void> kosongkan() async {
    final db = await _database;
    await _store.delete(db);
  }
}
