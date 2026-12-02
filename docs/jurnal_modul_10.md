# Jurnal Praktikum Pemrograman IV - Modul 10

## 1. Identitas

| Keterangan | Isi |
| --- | --- |
| Nama | Richard Firmansyah |
| NPM | 714240047 |
| Kelas | D4-TI-3C |
| Modul | 10 - Pemanfaatan Fitur Perangkat |
| Tanggal | 2 Desember 2026 |

---

## 2. Tujuan Praktikum

1. Mengintegrasikan pemindai barcode/QR berbasis kamera (`mobile_scanner`) dan menangani penolakan izin kamera agar aplikasi tetap berjalan normal.
2. Menghubungkan hasil pindai berformat `kode;nama` dengan repositori stok lokal Sembast (`StokRepository`) pada gudang yang sedang aktif.
3. Menerapkan layanan lokasi (`geolocator`) melalui `LayananLokasi` untuk memeriksa status GPS, meminta izin secara bertahap, serta menangani status `denied` dan `deniedForever`.
4. Menampilkan peta OpenStreetMap (`flutter_map` + `latlong2`) pada `PetaArmadaPage` beserta posisi gudang acuan, posisi perangkat, jarak, dan titik pengiriman berstatus `Diterima`.
5. Menyimpan koordinat terima dan foto bukti serah terima (`image_picker`) pada `DetailPengirimanPage` memakai `Uint8List` dan `Image.memory` agar kompatibel dengan Flutter Web.
6. Menguji seluruh skenario langsung di Google Chrome (`flutter run -d chrome`), mencatat penyesuaian API paket terbaru serta perbedaan target Browser vs Android, dan memastikan `flutter analyze` serta `flutter test` lulus.

---

## 3. Alat dan Bahan

| Alat / Dependensi | Versi / Keterangan |
| --- | --- |
| Sistem Operasi | macOS (`macos_x64`) |
| Flutter SDK | `3.47.4` (channel `stable`, revision `9584c6713b`, DevTools `2.60.0`) |
| Dart SDK | `3.13.3` (`stable`) |
| `mobile_scanner` | `^7.5.0` |
| `geolocator` | `^14.1.2` |
| `flutter_map` | `^8.4.0` |
| `latlong2` | `^0.10.1` |
| `image_picker` | `^1.2.4` |
| `sembast` | `^3.10.1` |
| `sembast_web` | `^2.4.7` |
| `shared_preferences` | `^2.5.6` |
| `flutter_lints` | `^6.0.0` |
| Peramban Web | Google Chrome (`flutter run -d chrome`) |
| Layanan Peta | OpenStreetMap Tile Server (`https://tile.openstreetmap.org/{z}/{x}/{y}.png`) |
| Kontrol Versi | Git dan GitHub (`https://github.com/copetpasarsenin/silog-714240047/tree/praktikum/modul-10`) |

---

## 4. Langkah Kerja

### 4.1 Persiapan Branch, Dependensi, dan Izin Android

1. Membuat branch `praktikum/modul-10` dari `praktikum/modul-09`.
2. Menambahkan `mobile_scanner`, `geolocator`, `flutter_map`, `latlong2`, dan `image_picker` ke `pubspec.yaml`, lalu menjalankan `flutter pub get`.
3. Menambahkan izin `CAMERA`, `INTERNET`, `ACCESS_FINE_LOCATION`, dan `ACCESS_COARSE_LOCATION` pada `android/app/src/main/AndroidManifest.xml`.

### 4.2 Pemindai QR (`PindaiPage`) dan Integrasi Stok Gudang

1. Membuat `lib/tampilan/pindai_page.dart` memakai `MobileScannerController(detectionSpeed: DetectionSpeed.noDuplicates)`, peredam jeda 800 ms, tombol lampu kilat serta ganti kamera, daftar urutan bongkar muat, dan `errorBuilder` dua parameter untuk pesan error izin.
2. Menambahkan `parseHasilPindai` dan `tambahDariPindai` pada `lib/data/stok_repository.dart` untuk memecah string `kode;nama` dan menambah stok di gudang aktif.
3. Menambahkan ikon pindai (`Icons.qr_code_scanner`) di `AppBar` `lib/tampilan/daftar_pengiriman_page.dart` dan `lib/tampilan/stok_page.dart`.
4. Menguji di Chrome dengan QR `B-1024;Sepatu Lari Pria`, memeriksa pertambahan stok di `GD-BDG`, lalu menguji pemblokiran izin kamera di pengaturan situs Chrome.

![Gambar 1. Hasil pemindaian QR B-1024;Sepatu Lari Pria pada halaman PindaiPage di Google Chrome](bukti_visual_modul10/01_pindai_qr_berhasil.jpg)

![Gambar 2. Stok barang Sepatu Lari Pria (B-1024) pada gudang aktif GD-BDG menjadi 3 unit setelah penambahan](bukti_visual_modul10/02_stok_bertambah_dari_pindai.png)

![Gambar 3. Tampilan error izin kamera (permissionDenied) pada PindaiPage saat kamera diblokir di Chrome](bukti_visual_modul10/03_izin_kamera_ditolak.png)

### 4.3 Layanan Lokasi dan Peta Armada (`PetaArmadaPage`)

1. Membuat `lib/data/layanan_lokasi.dart` berisi pengecualian `LokasiDitolak` dan kelas `LayananLokasi` (`posisiSekarang()`, `pantauPosisi()`, `jarakMeter()`, `bukaPengaturanAplikasi()`).
2. Membuat `lib/tampilan/peta_armada_page.dart` dengan pusat awal Gudang Utama Bandung (`-6.8842, 107.5731`), `TileLayer` OpenStreetMap, marker gudang dan armada, `PolylineLayer`, `ExpandableAttributionLayer`, serta panel info koordinat, ketelitian, dan jarak.
3. Menambahkan tombol ikon peta (`Icons.map_outlined`) di `AppBar` `DaftarPengirimanPage` sambil meneruskan daftar `_daftar`.
4. Menguji kondisi izin lokasi diblokir dan diizinkan langsung di Google Chrome.

![Gambar 4. Banner penolakan izin lokasi permanen pada PetaArmadaPage saat lokasi diblokir di Chrome](bukti_visual_modul10/04_izin_lokasi_ditolak.png)

![Gambar 5. Peta OpenStreetMap menampilkan marker gudang, armada, polyline, koordinat (-6.873432, 107.575486), ketelitian 40 meter, dan jarak 1.23 km](bukti_visual_modul10/05_peta_armada_koordinat.jpg)

### 4.4 Pencatatan Koordinat `Diterima` dan Foto Bukti Serah Terima

1. Menambah field opsional koordinat terima dan `_fotoBukti` (`Uint8List?`) beserta metode `tandaiDiterima` dan `simpanFotoBukti` pada `lib/model/pengiriman.dart`.
2. Memperbarui `lib/tampilan/detail_pengiriman_page.dart` dengan tombol **Tandai Diterima**, opsi cadangan **Tandai Diterima Tanpa Koordinat**, serta tombol **Kamera** dan **Galeri** (`ImagePicker`) yang menampilkan pratinjau melalui `Image.memory`.
3. Memperbarui `PetaArmadaPage` agar pengiriman berstatus `Diterima` yang memiliki koordinat tampil sebagai marker hijau (`Icons.check_circle`) berlabel nomor resi.
4. Menguji pada resi `SLG-2026-0001` di Chrome: menandai `Diterima`, memeriksa marker hijau di peta, lalu memilih foto bukti serah terima.

![Gambar 6. Detail pengiriman SLG-2026-0001 setelah ditandai Diterima dengan koordinat (-6.873455, 107.575502) dan ketelitian 40 meter](bukti_visual_modul10/06_detail_status_diterima.png)

![Gambar 7. Marker hijau check_circle berlabel SLG-2026-0001 pada PetaArmadaPage beserta ringkasan 1 pengiriman Diterima](bukti_visual_modul10/07_peta_titik_hijau_diterima.jpg)

![Gambar 8. Pratinjau foto bukti serah terima (scaled_IMG_0643.png) pada DetailPengirimanPage](bukti_visual_modul10/08_foto_bukti_serah_terima.jpg)

### 4.5 Pengujian Otomatis

1. Menambahkan tiga berkas pengujian: `test/modul10_pindai_stok_test.dart`, `test/modul10_lokasi_peta_test.dart`, dan `test/modul10_serah_terima_test.dart`.
2. Menjalankan `flutter analyze` dan `flutter test` untuk memverifikasi analisis statis dan seluruh skenario unit serta widget test.

---

## 5. Kode Program

### 5.1 Potongan Deklarasi Izin di `android/app/src/main/AndroidManifest.xml`

Penambahan empat izin perangkat (`CAMERA`, `INTERNET`, `ACCESS_FINE_LOCATION`, dan `ACCESS_COARSE_LOCATION`) untuk dukungan target Android.

```xml
<manifest xmlns:android="http://schemas.android.com/apk/res/android">
    <uses-permission android:name="android.permission.CAMERA" />
    <uses-permission android:name="android.permission.INTERNET" />
    <uses-permission android:name="android.permission.ACCESS_FINE_LOCATION" />
    <uses-permission android:name="android.permission.ACCESS_COARSE_LOCATION" />
    <application
```

### 5.2 `lib/tampilan/pindai_page.dart`

Halaman pemindai barcode/QR berbasis `MobileScanner` dengan peredam pengulangan 800 ms, daftar urutan bongkar muat, tombol lampu kilat dan ganti kamera, serta penanganan error izin kamera.

```dart
import 'package:flutter/material.dart';
import 'package:mobile_scanner/mobile_scanner.dart';

class PindaiPage extends StatefulWidget {
  const PindaiPage({super.key, @visibleForTesting this.scannerBuilder});

  final Widget Function(
    BuildContext context,
    void Function(BarcodeCapture capture) onDetect,
  )?
  scannerBuilder;

  @override
  State<PindaiPage> createState() => _PindaiPageState();
}

class _PindaiPageState extends State<PindaiPage> {
  MobileScannerController? _kontrol;
  final List<String> _hasilPindai = [];
  DateTime _terakhir = DateTime.fromMillisecondsSinceEpoch(0);

  @override
  void initState() {
    super.initState();
    if (widget.scannerBuilder == null) {
      _kontrol = MobileScannerController(
        detectionSpeed: DetectionSpeed.noDuplicates,
      );
    }
  }

  @override
  void dispose() {
    _kontrol?.dispose();
    super.dispose();
  }

  void _onDeteksi(BarcodeCapture capture) {
    final sekarang = DateTime.now();
    if (sekarang.difference(_terakhir) < const Duration(milliseconds: 800)) {
      return; // peredam pengulangan
    }
    _terakhir = sekarang;

    for (final kode in capture.barcodes) {
      final nilai = kode.rawValue?.trim();
      if (nilai == null || nilai.isEmpty || _hasilPindai.contains(nilai)) {
        continue;
      }
      setState(() => _hasilPindai.insert(0, nilai));
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Kode terbaca: $nilai')));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        centerTitle: false,
        title: const Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('Pindai Kode Barang'),
            Text(
              'Richard Firmansyah - 714240047',
              style: TextStyle(fontSize: 12),
            ),
          ],
        ),
        actions: [
          IconButton(
            tooltip: 'Lampu kilat',
            icon: const Icon(Icons.flash_on),
            onPressed: () => _kontrol?.toggleTorch(),
          ),
          IconButton(
            tooltip: 'Ganti kamera',
            icon: const Icon(Icons.cameraswitch),
            onPressed: () => _kontrol?.switchCamera(),
          ),
        ],
      ),
      body: Column(
        children: [
          SizedBox(
            height: 280,
            child:
                widget.scannerBuilder?.call(context, _onDeteksi) ??
                MobileScanner(
                  controller: _kontrol,
                  onDetect: _onDeteksi,
                  errorBuilder: (context, error) => Center(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Text(
                        'Kamera tidak dapat diakses.\n'
                        'Pastikan izin kamera telah diberikan pada browser atau pengaturan perangkat.\n'
                        '(${error.errorCode.name})',
                        textAlign: TextAlign.center,
                      ),
                    ),
                  ),
                ),
          ),
          const Divider(height: 1),
          Padding(
            padding: const EdgeInsets.all(12),
            child: Text('Barang terpindai: ${_hasilPindai.length}'),
          ),
          Expanded(
            child: ListView.builder(
              itemCount: _hasilPindai.length,
              itemBuilder: (context, i) => ListTile(
                leading: const Icon(Icons.qr_code_2),
                title: Text(_hasilPindai[i]),
                subtitle: Text(
                  'Urutan bongkar muat ke-${_hasilPindai.length - i}',
                ),
              ),
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => Navigator.pop(context, _hasilPindai),
        icon: const Icon(Icons.check),
        label: const Text('Selesai'),
      ),
    );
  }
}
```

### 5.3 Potongan Integrasi Pindai ke Stok di `lib/data/stok_repository.dart`

Metode `parseHasilPindai` dan `tambahDariPindai` untuk memetakan string hasil pemindaian berformat `kode;nama` ke repositori stok Sembast gudang aktif.

```dart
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
```

### 5.4 `lib/data/layanan_lokasi.dart`

Layanan pembungkus `Geolocator` yang memeriksa status layanan lokasi, mengelola permintaan izin, melempar `LokasiDitolak`, menghitung jarak antar-koordinat, dan menjaga kompatibilitas Web pada `bukaPengaturanAplikasi()`.

```dart
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:geolocator/geolocator.dart';

class LokasiDitolak implements Exception {
  final String pesan;
  final bool permanen;

  LokasiDitolak(this.pesan, {this.permanen = false});

  @override
  String toString() => pesan;
}

class LayananLokasi {
  Future<Position> posisiSekarang() async {
    final aktif = await Geolocator.isLocationServiceEnabled();
    if (!aktif) {
      throw LokasiDitolak('Layanan lokasi pada perangkat belum diaktifkan.');
    }

    var izin = await Geolocator.checkPermission();
    if (izin == LocationPermission.denied) {
      izin = await Geolocator.requestPermission();
    }

    if (izin == LocationPermission.denied) {
      throw LokasiDitolak(
        'Izin lokasi ditolak. Fitur pelacakan tidak dapat digunakan.',
      );
    }
    if (izin == LocationPermission.deniedForever) {
      throw LokasiDitolak(
        'Izin lokasi ditolak permanen. Aktifkan kembali melalui pengaturan perangkat.',
        permanen: true,
      );
    }

    return Geolocator.getCurrentPosition(
      locationSettings: const LocationSettings(
        accuracy: LocationAccuracy.high,
      ),
    );
  }

  Stream<Position> pantauPosisi() => Geolocator.getPositionStream(
    locationSettings: const LocationSettings(
      accuracy: LocationAccuracy.high,
      distanceFilter: 25, // perbarui setiap perpindahan 25 meter
    ),
  );

  double jarakMeter(double lat1, double lon1, double lat2, double lon2) =>
      Geolocator.distanceBetween(lat1, lon1, lat2, lon2);

  Future<bool> bukaPengaturanAplikasi() async {
    if (kIsWeb) return false;
    return Geolocator.openAppSettings();
  }
}
```

### 5.5 `lib/tampilan/peta_armada_page.dart`

Halaman peta interaktif `FlutterMap` yang menampilkan gudang acuan, posisi armada, garis jarak, titik hijau pengiriman berstatus `Diterima`, informasi koordinat/ketelitian/jarak, serta banner error izin lokasi.

```dart
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:geolocator/geolocator.dart';
import 'package:latlong2/latlong.dart';

import '../data/layanan_lokasi.dart';
import '../model/pengiriman.dart';

class PetaArmadaPage extends StatefulWidget {
  const PetaArmadaPage({
    super.key,
    this.layanan,
    this.daftarPengiriman = const [],
    @visibleForTesting this.tileProvider,
  });

  final LayananLokasi? layanan;
  final List<Pengiriman> daftarPengiriman;
  final TileProvider? tileProvider;

  @override
  State<PetaArmadaPage> createState() => _PetaArmadaPageState();
}

class _PetaArmadaPageState extends State<PetaArmadaPage> {
  late final LayananLokasi _layanan = widget.layanan ?? LayananLokasi();
  final _peta = MapController();

  // Titik acuan: Gudang Utama Bandung
  static const _gudang = LatLng(-6.8842, 107.5731);

  LatLng? _posisiSaya;
  String? _pesanError;
  bool _izinPermanen = false;
  double? _ketelitian;
  bool _memuat = false;

  Future<void> _bacaPosisi() async {
    setState(() {
      _pesanError = null;
      _izinPermanen = false;
      _memuat = true;
    });
    try {
      final Position p = await _layanan.posisiSekarang();
      if (!mounted) return;
      final titik = LatLng(p.latitude, p.longitude);
      setState(() {
        _posisiSaya = titik;
        _ketelitian = p.accuracy;
        _memuat = false;
      });
      _peta.move(titik, 14);
    } on LokasiDitolak catch (e) {
      if (!mounted) return;
      setState(() {
        _pesanError = e.pesan;
        _izinPermanen = e.permanen;
        _memuat = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _pesanError = 'Gagal membaca lokasi: $e';
        _memuat = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final jarak = _posisiSaya == null
        ? null
        : _layanan.jarakMeter(
            _gudang.latitude,
            _gudang.longitude,
            _posisiSaya!.latitude,
            _posisiSaya!.longitude,
          );
    final titikDiterima = widget.daftarPengiriman
        .where((p) => p.status == 'Diterima' && p.punyaKoordinatDiterima)
        .toList();

    return Scaffold(
      appBar: AppBar(
        centerTitle: false,
        title: const Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('Posisi Armada'),
            Text(
              'Richard Firmansyah - 714240047',
              style: TextStyle(fontSize: 12),
            ),
          ],
        ),
      ),
      body: Column(
        children: [
          if (_pesanError != null)
            Container(
              width: double.infinity,
              color: Colors.red.shade50,
              padding: const EdgeInsets.all(12),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      _pesanError!,
                      style: TextStyle(color: Colors.red.shade900),
                    ),
                  ),
                  if (_izinPermanen && !kIsWeb)
                    TextButton(
                      onPressed: _layanan.bukaPengaturanAplikasi,
                      child: const Text('Buka Pengaturan'),
                    ),
                ],
              ),
            ),
          Expanded(
            child: FlutterMap(
              mapController: _peta,
              options: const MapOptions(
                initialCenter: _gudang,
                initialZoom: 12,
              ),
              children: [
                TileLayer(
                  urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                  userAgentPackageName: 'id.ac.ulbi.silog',
                  tileProvider: widget.tileProvider,
                ),
                MarkerLayer(
                  markers: [
                    const Marker(
                      point: _gudang,
                      width: 44,
                      height: 44,
                      child: Icon(
                        Icons.warehouse,
                        size: 36,
                        color: Colors.brown,
                      ),
                    ),
                    if (_posisiSaya != null)
                      Marker(
                        point: _posisiSaya!,
                        width: 44,
                        height: 44,
                        child: const Icon(
                          Icons.local_shipping,
                          size: 36,
                          color: Colors.indigo,
                        ),
                      ),
                    for (final p in titikDiterima)
                      Marker(
                        point: LatLng(p.latitudeDiterima!, p.longitudeDiterima!),
                        width: 110,
                        height: 56,
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(
                              Icons.check_circle,
                              size: 30,
                              color: Colors.green,
                            ),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 4,
                                vertical: 1,
                              ),
                              color: Colors.white.withValues(alpha: 0.85),
                              child: Text(
                                p.resi,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  fontSize: 10,
                                  fontWeight: FontWeight.w600,
                                  color: Colors.black87,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                  ],
                ),
                if (_posisiSaya != null)
                  PolylineLayer(
                    polylines: [
                      Polyline(
                        points: [_gudang, _posisiSaya!],
                        strokeWidth: 3,
                        color: Colors.indigo,
                      ),
                    ],
                  ),
                ExpandableAttributionLayer(
                  initialExpansionDuration: null,
                  forceInitialExpansionDurationElapse: false,
                  expandedBuilder: (_) =>
                      const Text('OpenStreetMap contributors'),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              children: [
                if (_posisiSaya != null) ...[
                  Text(
                    'Koordinat: ${_posisiSaya!.latitude.toStringAsFixed(6)}, '
                    '${_posisiSaya!.longitude.toStringAsFixed(6)}',
                  ),
                  Text('Ketelitian: ${_ketelitian?.toStringAsFixed(0)} meter'),
                  Text(
                    'Jarak dari gudang: '
                    '${(jarak! / 1000).toStringAsFixed(2)} km',
                  ),
                  const SizedBox(height: 8),
                ],
                if (titikDiterima.isNotEmpty) ...[
                  Text(
                    'Titik serah terima (Diterima): '
                    '${titikDiterima.length} pengiriman',
                  ),
                  const SizedBox(height: 8),
                ],
                SizedBox(
                  width: double.infinity,
                  child: FilledButton.icon(
                    onPressed: _memuat ? null : _bacaPosisi,
                    icon: const Icon(Icons.my_location),
                    label: Text(
                      _memuat ? 'Membaca Posisi...' : 'Baca Posisi Saya',
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
```

### 5.6 Potongan Serah Terima dan Bukti Foto pada `lib/model/pengiriman.dart` dan `lib/tampilan/detail_pengiriman_page.dart`

Penambahan atribut koordinat terima serta foto bukti (`Uint8List?`) pada `Pengiriman`, diikuti logika pengambilan lokasi, opsi tanpa koordinat, dan pengambilan foto di `DetailPengirimanPage`.

```dart
// lib/model/pengiriman.dart
  double? _latitudeDiterima;
  double? _longitudeDiterima;
  double? _ketelitianDiterima;
  Uint8List? _fotoBukti;
  String? _namaFotoBukti;
```

```dart
// lib/model/pengiriman.dart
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
```

```dart
// lib/tampilan/detail_pengiriman_page.dart
  Future<void> _tandaiDiterima() async {
    setState(() {
      _membacaLokasi = true;
      _pesanLokasiError = null;
    });
    try {
      final pos = await _layananLokasi.posisiSekarang();
      if (!mounted) return;
      setState(() {
        _p.tandaiDiterima(
          latitude: pos.latitude,
          longitude: pos.longitude,
          ketelitian: pos.accuracy,
        );
        _membacaLokasi = false;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Status diubah ke Diterima '
            '(${pos.latitude.toStringAsFixed(5)}, ${pos.longitude.toStringAsFixed(5)})',
          ),
        ),
      );
    } on LokasiDitolak catch (e) {
      if (!mounted) return;
      setState(() {
        _pesanLokasiError = e.pesan;
        _membacaLokasi = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _pesanLokasiError = 'Gagal membaca lokasi: $e';
        _membacaLokasi = false;
      });
    }
  }

  void _tandaiDiterimaTanpaKoordinat() {
    setState(() {
      _p.tandaiDiterima();
      _pesanLokasiError = null;
    });
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Status diubah ke Diterima tanpa koordinat')),
    );
  }

  Future<void> _ambilFotoBukti(ImageSource sumber) async {
    setState(() => _mengambilFoto = true);
    try {
      ({Uint8List bytes, String? nama})? hasil;
      if (widget.ambilFoto != null) {
        hasil = await widget.ambilFoto!(sumber);
      } else {
        final berkas = await _picker.pickImage(
          source: sumber,
          maxWidth: 1280,
          imageQuality: 80,
        );
        if (berkas != null) {
          hasil = (bytes: await berkas.readAsBytes(), nama: berkas.name);
        }
      }
      if (!mounted || hasil == null) return;
      setState(() {
        _p.simpanFotoBukti(hasil!.bytes, nama: hasil.nama);
      });
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Foto bukti serah terima tersimpan')),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Gagal mengambil foto: $e')));
    } finally {
      if (mounted) setState(() => _mengambilFoto = false);
    }
  }
```

```dart
// lib/tampilan/detail_pengiriman_page.dart
            Text(
              'Bukti Serah Terima',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const Divider(height: 24),
            if (_p.fotoBukti != null) ...[
              ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: Image.memory(
                  _p.fotoBukti!,
                  height: 220,
                  width: double.infinity,
                  fit: BoxFit.cover,
                ),
              ),
              if (_p.namaFotoBukti != null && _p.namaFotoBukti!.isNotEmpty)
                Padding(
                  padding: const EdgeInsets.only(top: 6),
                  child: Text(
                    _p.namaFotoBukti!,
                    style: const TextStyle(color: Colors.grey),
                  ),
                ),
            ] else
              const Text('Belum ada foto bukti serah terima.'),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: _mengambilFoto
                        ? null
                        : () => _ambilFotoBukti(ImageSource.camera),
                    icon: const Icon(Icons.camera_alt_outlined),
                    label: const Text('Kamera'),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: _mengambilFoto
                        ? null
                        : () => _ambilFotoBukti(ImageSource.gallery),
                    icon: const Icon(Icons.photo_library_outlined),
                    label: const Text('Galeri'),
                  ),
                ),
              ],
            ),
```

### 5.7 Potongan Navigasi Pindai & Peta di `lib/tampilan/daftar_pengiriman_page.dart` dan `lib/tampilan/stok_page.dart`

Penambahan aksi pemindai QR dan peta armada pada `DaftarPengirimanPage`, serta aksi pemindai QR yang langsung menyegarkan daftar stok gudang aktif pada `StokPage`.

```dart
// lib/tampilan/daftar_pengiriman_page.dart
  Future<void> _bukaPindai() async {
    final hasil = await Navigator.push<List<String>>(
      context,
      MaterialPageRoute(builder: (_) => const PindaiPage()),
    );
    if (hasil == null || hasil.isEmpty) return;
    final gudang = await Preferensi().ambilGudangTerakhir();
    final jumlah = await StokRepository.instance.tambahDariPindai(
      hasil,
      kodeGudang: gudang,
    );
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('$jumlah kode barang ditambahkan ke stok $gudang')),
    );
  }
```

```dart
// AppBar.actions pada lib/tampilan/daftar_pengiriman_page.dart
          IconButton(
            tooltip: 'Pindai Kode Barang',
            icon: const Icon(Icons.qr_code_scanner),
            onPressed: _bukaPindai,
          ),
          IconButton(
            tooltip: 'Posisi Armada',
            icon: const Icon(Icons.map_outlined),
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => PetaArmadaPage(daftarPengiriman: _daftar),
              ),
            ),
          ),
```

```dart
// lib/tampilan/stok_page.dart
  Future<void> _bukaPindai() async {
    final hasil = await Navigator.push<List<String>>(
      context,
      MaterialPageRoute(builder: (_) => const PindaiPage()),
    );
    if (hasil == null || hasil.isEmpty) return;
    final jumlah = await _repo.tambahDariPindai(hasil, kodeGudang: _gudang);
    await _muat();
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('$jumlah kode barang ditambahkan ke stok $_gudang')),
    );
  }
```

---

## 6. Hasil Eksekusi dan Analisis

### 6.1 Pemindaian QR dan Penambahan Stok Gudang

Saat QR `B-1024;Sepatu Lari Pria` diarahkan ke webcam pada `PindaiPage` di Chrome, daftar hasil langsung mencatat 1 item (`Urutan bongkar muat ke-1`) dan menahan pemindaian berulang selama 800 ms (Gambar 1). Setelah tombol **Selesai** ditekan, `StokRepository.tambahDariPindai` mencocokkan kode `B-1024` secara *case-insensitive* di gudang `GD-BDG`. Pada Gambar 2, jumlah `Sepatu Lari Pria` tercatat `3 unit` karena sebelumnya sudah ada 2 unit dari sesi uji coba terdahulu di IndexedDB Chrome, lalu bertambah 1 unit dari pemindaian terakhir.

### 6.2 Penanganan Penolakan Izin Kamera dan Lokasi

1. Saat izin kamera diblokir di pengaturan situs Chrome, `MobileScanner` tetap terpasang dan `errorBuilder` menampilkan pesan berbahasa Indonesia dengan kode `(permissionDenied)` (Gambar 3).
2. Saat izin lokasi diblokir permanen di Chrome, `LayananLokasi.posisiSekarang()` melempar `LokasiDitolak(..., permanen: true)`. Banner merah di bagian atas `PetaArmadaPage` menampilkan pesan galat tanpa tombol `Buka Pengaturan` karena cabang `!kIsWeb` aktif pada target browser (Gambar 4). Pada `DetailPengirimanPage`, kurir tetap dapat mengubah status menggunakan tombol **Tandai Diterima Tanpa Koordinat**.

### 6.3 Pembacaan Koordinat, Peta OpenStreetMap, dan Titik `Diterima`

Setelah izin lokasi diaktifkan di Chrome, tombol **Baca Posisi Saya** menggeser pusat peta ke koordinat perangkat `-6.873432, 107.575486` (zoom 14) dengan ketelitian `40 meter` dan jarak `1.23 km` dari Gudang Utama Bandung (`-6.8842, 107.5731`) (Gambar 5). Pada uji serah terima `SLG-2026-0001`, menekan **Tandai Diterima** merekam koordinat `-6.873455, 107.575502` dan ketelitian `40 meter` (Gambar 6). Saat `PetaArmadaPage` dibuka kembali, filter pengiriman berstatus `Diterima` memunculkan marker hijau `check_circle` berlabel `SLG-2026-0001` serta keterangan `Titik serah terima (Diterima): 1 pengiriman` (Gambar 7).

### 6.4 Pratinjau Foto Bukti Serah Terima

Pengujian langsung pada tahap ini dijalankan di Google Chrome (`flutter run -d chrome`). Berkas foto yang dipilih dari dialog browser dibaca melalui `XFile.readAsBytes()` menjadi `Uint8List` sehingga `Image.memory` bisa menampilkan pratinjau beserta nama berkas (`scaled_IMG_0643.png`) tanpa memakai tipe `File` dari `dart:io` (Gambar 8).

### 6.5 Catatan Penyesuaian API Paket Terbaru

1. **`mobile_scanner 7.5.0`**:
   - Properti `errorBuilder` pada `MobileScanner` memakai dua parameter `(BuildContext context, MobileScannerException error)` menggantikan tiga parameter lama `(context, error, child)`.
   - Jenis kesalahan dibaca melalui `error.errorCode.name`, sedangkan pencegahan baca berulang menggunakan `MobileScannerController(detectionSpeed: DetectionSpeed.noDuplicates)`.
2. **`geolocator 14.1.2`**:
   - `Geolocator.getCurrentPosition` dan `Geolocator.getPositionStream` menggunakan `locationSettings: const LocationSettings(accuracy: LocationAccuracy.high, ...)` karena parameter `desiredAccuracy` sudah dihapus.
   - `Geolocator.openAppSettings()` dijaga dengan `if (kIsWeb) return false;` pada `LayananLokasi.bukaPengaturanAplikasi()` karena browser tidak mengizinkan aplikasi membuka pengaturan sistem secara terprogram.
3. **`flutter_map 8.4.0` dan `latlong2 0.10.1`**:
   - `MapOptions` memakai `initialCenter` dan `initialZoom`, sedangkan `Marker` memakai parameter `child:`.
   - `ExpandableAttributionLayer` disetel dengan `initialExpansionDuration: null` dan `forceInitialExpansionDurationElapse: false` agar tidak meninggalkan timer aktif saat widget test selesai.
   - Transparansi warna memakai `Colors.white.withValues(alpha: 0.85)`, dan `TileLayer` menyertakan `userAgentPackageName: 'id.ac.ulbi.silog'` serta `tileProvider` opsional untuk pengujian.
4. **`image_picker 1.2.4`**:
   - Hasil pemilihan foto dibaca langsung ke `Uint8List` melalui `berkas.readAsBytes()` sehingga tampilan tidak memerlukan percabangan `dart:io`.

### 6.6 Tabel Perbandingan Perilaku Browser (Google Chrome) vs Android

Kolom Browser di bawah merupakan hasil pengamatan langsung di Google Chrome, sedangkan kolom Android dirangkum berdasarkan konfigurasi `AndroidManifest.xml` dan dokumentasi masing-masing plugin (belum diuji di perangkat Android fisik).

| Aspek | Browser (Google Chrome / Flutter Web) | Android (Berdasarkan `AndroidManifest.xml` & Dokumentasi Plugin) |
| --- | --- | --- |
| Konteks Keamanan & Izin | Berjalan di konteks aman (`localhost` atau HTTPS); izin dikelola per situs di address bar Chrome dan tidak memakai `AndroidManifest.xml`. | Menggunakan izin runtime Android yang dideklarasikan pada `AndroidManifest.xml` (`CAMERA`, `INTERNET`, `ACCESS_FINE_LOCATION`, `ACCESS_COARSE_LOCATION`). |
| Pemindai Kamera (`mobile_scanner`) | Memakai WebRTC `getUserMedia` + pustaka pemindai JS melalui webcam laptop; fokus jarak dekat bergantung pada kualitas webcam. | Memakai CameraX/ML Kit native dengan autofokus kamera ponsel sehingga pembacaan QR/barcode lebih stabil. |
| Lampu Kilat & Ganti Kamera | Tombol ikon tampil di `AppBar`, tetapi kontrol lampu kilat tidak berpengaruh pada webcam laptop dan ganti kamera bergantung jumlah kamera terpasang. | Mengontrol LED flash perangkat dan beralih antara kamera belakang dan depan secara native. |
| Sumber Lokasi & Ketelitian (`geolocator`) | Memakai Geolocation API browser (Wi-Fi/IP triangulation); pada uji di Chrome terbaca ketelitian `40 meter`. | Memakai GPS/GNSS + sensor jaringan perangkat (`FusedLocationProvider`) dengan potensi ketelitian lebih tinggi di ruang terbuka. |
| Tombol `Buka Pengaturan` saat `deniedForever` | Disembunyikan (`!kIsWeb`); pengguna mengubah izin dari ikon pengaturan situs di bilah alamat Chrome lalu me-reload halaman. | Ditampilkan di banner error dan memanggil `Geolocator.openAppSettings()` untuk membuka menu App Info Android. |
| Peta OpenStreetMap (`flutter_map`) | Mengunduh tile `tile.openstreetmap.org` lewat jaringan browser dan bergantung pada kecepatan muat serta header CORS server tile. | Mengunduh tile lewat klien HTTP native dengan izin `INTERNET` di `AndroidManifest.xml`. |
| Pengambilan Foto (`image_picker`) | Tombol **Kamera** dan **Galeri** sama-sama membuka dialog pemilih berkas (*file picker*) sistem operasi. | Tombol **Kamera** memanggil aplikasi kamera perangkat, sedangkan **Galeri** membuka pemilih media Android. |
| Persistensi Data (`Stok` & `Pengiriman`) | `StokRepository` tersimpan di IndexedDB (`silog.db`), sedangkan status `Diterima`, koordinat, dan foto bukti di `Pengiriman` tersimpan di memori dan reset saat tab di-reload. | `StokRepository` tersimpan di berkas lokal `silog.db` (`path_provider`), sedangkan daftar `Pengiriman` tetap di memori selama proses aplikasi hidup. |

### 6.7 Verifikasi Otomatis

1. **`flutter analyze`**: tidak ditemukan issue (`No issues found!`).
2. **`flutter test`**: **44 dari 44** skenario pengujian lulus, terdiri atas `test/modul10_pindai_stok_test.dart` (4 pengujian), `test/modul10_lokasi_peta_test.dart` (6 pengujian), `test/modul10_serah_terima_test.dart` (6 pengujian), serta seluruh pengujian modul 04–09 dan `widget_test.dart`.

---

## 7. Jawaban Tugas Praktikum

### 7.1 Mengapa Hasil Pindai Diurai dengan Format `kode;nama` dan Dicocokkan per Gudang?

Pada QR logistik sederhana, membawa kode sekaligus nama (`B-1024;Sepatu Lari Pria`) memungkinkan barang baru langsung masuk ke Sembast tanpa harus mengisi formulir stok secara manual. Pencocokan di `StokRepository.tambahDariPindai` membatasi pencarian pada `kodeGudang` yang aktif dengan perbandingan huruf kapital (`toUpperCase()`), sehingga pemindaian barang yang sama di `GD-BDG` tidak menimpa stok `GD-JKT`, dan QR yang hanya berisi kode tetap terbaca melalui fallback `namaBarang = kodeBarang`.

### 7.2 Bagaimana Alur Pencatatan Koordinat `Diterima` dan Penanganannya Saat Lokasi Gagal?

`Pengiriman.tandaiDiterima` menerima parameter koordinat bersifat opsional (`latitude`, `longitude`, `ketelitian`). Jika `LayananLokasi.posisiSekarang()` berhasil, koordinat tersimpan pada objek pengiriman dan otomatis ikut dirender oleh `PetaArmadaPage` saat `status == 'Diterima' && punyaKoordinatDiterima`. Jika izin lokasi ditolak, pesan error ditampilkan pada kartu peringatan disertai tombol **Tandai Diterima Tanpa Koordinat** sehingga proses serah terima tetap bisa diselesaikan.

### 7.3 Mengapa Bukti Foto Disimpan sebagai `Uint8List` dan Ditampilkan dengan `Image.memory`?

Flutter Web tidak mendukung konstruktor `File` dari `dart:io` maupun widget `Image.file`. Dengan membaca `XFile.readAsBytes()` menjadi `Uint8List` dan menampilkannya lewat `Image.memory`, komponen `DetailPengirimanPage` maupun model `Pengiriman` tetap satu jalur kode lintas platform tanpa perlu impor bersyarat (`conditional import`).

---

## 8. Kesimpulan dan Kendala

### 8.1 Kesimpulan

Seluruh fitur perangkat Modul 10—pemindaian QR ke stok gudang (`mobile_scanner`), layanan lokasi dan penanganan izin (`geolocator`), peta armada serta penanda `Diterima` (`flutter_map` + `latlong2`), dan foto bukti serah terima (`image_picker` + `Image.memory`)—telah berjalan pada aplikasi SiLog di Google Chrome, bersih pada `flutter analyze`, dan lulus 44 skenario `flutter test`.

### 8.2 Kendala dan Penyesuaian Teknis

1. **Perubahan API pada versi paket terbaru**: `geolocator 14.1.2` menghapus parameter `desiredAccuracy`, `mobile_scanner 7.5.0` mengubah tanda tangan `errorBuilder` menjadi dua parameter, dan `flutter_map 8.4.0` mengganti properti `center`/`zoom`/`builder` pada `MapOptions` dan `Marker`. Seluruh pemanggilan disesuaikan ke API terbaru masing-masing paket.
2. **Timer tertunda di widget test `PetaArmadaPage`**: `ExpandableAttributionLayer` secara bawaan menyalakan timer animasi yang memicu kegagalan test saat widget dibongkar. Hal ini dihindari dengan menyetel `initialExpansionDuration: null` dan `forceInitialExpansionDurationElapse: false`.
3. **Keterbatasan platform Web saat pengujian**: `Geolocator.openAppSettings()` tidak bisa dipanggil di browser sehingga tombol `Buka Pengaturan` disembunyikan lewat `!kIsWeb`, sedangkan tombol `Kamera` dan `Galeri` dari `image_picker` di Chrome sama-sama membuka pemilih berkas sistem operasi.
4. **Data `Pengiriman` masih in-memory**: saat menguji pergantian izin situs Chrome yang memicu reload halaman, status `Diterima` dan foto bukti kembali ke nilai awal `dataPengiriman`. Oleh sebab itu, skenario penolakan izin dijalankan terlebih dahulu sebelum skenario serah terima.

---

## 9. Tautan Repositori dan Bukti Riwayat Commit

- **Tautan Repositori GitHub:** `https://github.com/copetpasarsenin/silog-714240047/tree/praktikum/modul-10`
- **Riwayat Commit (`git log --oneline -n 6`):**

```text
877a389 docs(modul-10): lengkapi bukti visual, jurnal, dan PDF modul 10
f69a415 feat(modul-10): catat koordinat Diterima di peta dan foto bukti serah terima
32c924f feat(modul-10): tambah LayananLokasi, PetaArmadaPage, dan navigasi peta
ad1e4fa feat(modul-10): tambah PindaiPage dan integrasi stok gudang aktif
4031197 chore(modul-10): setup branch, dependensi fitur perangkat, dan izin AndroidManifest
7a0b465 chore: pindahkan seluruh dokumen praktikum ke folder docs
```
