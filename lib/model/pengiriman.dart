import 'dart:typed_data';

import 'barang.dart';
import 'gudang.dart';
import 'pelanggan.dart';

class Pengiriman {
  static const List<String> _urutanStatus = [
    'Draft',
    'Menunggu Pickup',
    'Dalam Perjalanan',
    'Tiba di Kota Tujuan',
    'Diterima',
  ];

  final String resi;
  final Gudang asal;
  final String kotaTujuan;
  final Barang barang;
  final int jumlah;
  final DateTime tanggalKirim;
  final Pelanggan pelanggan;
  String _status;
  double? _latitudeDiterima;
  double? _longitudeDiterima;
  double? _ketelitianDiterima;
  Uint8List? _fotoBukti;
  String? _namaFotoBukti;

  Pengiriman({
    required this.resi,
    required this.asal,
    required this.kotaTujuan,
    required this.barang,
    required this.jumlah,
    required this.tanggalKirim,
    required this.pelanggan,
    String status = 'Draft',
    double? latitudeDiterima,
    double? longitudeDiterima,
    double? ketelitianDiterima,
    Uint8List? fotoBukti,
    String? namaFotoBukti,
  }) : _status = _statusAwal(status) {
    _latitudeDiterima = latitudeDiterima;
    _longitudeDiterima = longitudeDiterima;
    _ketelitianDiterima = ketelitianDiterima;
    _fotoBukti = fotoBukti;
    _namaFotoBukti = namaFotoBukti;
    if (jumlah <= 0) {
      throw ArgumentError('Jumlah barang harus lebih besar dari nol');
    }
  }

  Pengiriman.baru({
    required this.resi,
    required this.asal,
    required this.kotaTujuan,
    required this.barang,
    required this.jumlah,
    required this.pelanggan,
  }) : tanggalKirim = DateTime.now(),
       _status = 'Menunggu Pickup' {
    if (jumlah <= 0) {
      throw ArgumentError('Jumlah barang harus lebih besar dari nol');
    }
  }

  String get status => _status;

  double? get latitudeDiterima => _latitudeDiterima;
  double? get longitudeDiterima => _longitudeDiterima;
  double? get ketelitianDiterima => _ketelitianDiterima;
  bool get punyaKoordinatDiterima =>
      _latitudeDiterima != null && _longitudeDiterima != null;
  Uint8List? get fotoBukti => _fotoBukti;
  String? get namaFotoBukti => _namaFotoBukti;

  double get nilaiBarang => barang.nilaiTotal(jumlah);

  void tandaiDiterima({
    double? latitude,
    double? longitude,
    double? ketelitian,
  }) {
    ubahStatus('Diterima');
    if (latitude != null && longitude != null) {
      _latitudeDiterima = latitude;
      _longitudeDiterima = longitude;
      _ketelitianDiterima = ketelitian;
    }
  }

  void simpanFotoBukti(Uint8List bytes, {String? nama}) {
    if (bytes.isEmpty) {
      throw ArgumentError('Data foto bukti tidak boleh kosong');
    }
    _fotoBukti = bytes;
    _namaFotoBukti = nama;
  }

  void ubahStatus(String statusBaru) {
    final indeksSaatIni = _urutanStatus.indexOf(_status);
    final indeksBaru = _urutanStatus.indexOf(statusBaru);
    if (indeksBaru == -1) {
      throw ArgumentError('Status $statusBaru tidak dikenal');
    }
    if (indeksBaru < indeksSaatIni) {
      throw StateError(
        'Status tidak dapat mundur dari $_status ke $statusBaru',
      );
    }
    _status = statusBaru;
  }

  static String _statusAwal(String status) {
    if (!_urutanStatus.contains(status)) {
      throw ArgumentError('Status $status tidak dikenal');
    }
    return status;
  }

  @override
  String toString() =>
      '$resi | ${barang.nama} x$jumlah | ${asal.kota} -> $kotaTujuan | '
      '${pelanggan.nama} | $_status';
}
