# Jurnal Praktikum Pemrograman IV - Modul 10

## 1. Identitas

| Keterangan | Isi |
| --- | --- |
| Nama | Richard Firmansyah |
| NPM | 714240047 |
| Kelas | [D4-TI-3C] |
| Modul | 10 - Pemanfaatan Fitur Perangkat |
| Tanggal | 2 Desember 2026 |

---

## 2. Tujuan Praktikum

1. Mengintegrasikan pemindai barcode/QR berbasis kamera menggunakan paket `mobile_scanner` untuk membaca kode barang beserta penanganan penolakan izin kamera tanpa menyebabkan aplikasi berhenti mendadak (*crash*).
2. Menghubungkan hasil pemindaian QR berformat `kode;nama` dengan penyimpanan lokal `StokRepository` (Sembast) sehingga stok barang pada gudang aktif bertambah otomatis atau dibuat baru apabila belum terdaftar.
3. Membangun layanan lokasi (`LayananLokasi`) di atas paket `geolocator` lengkap dengan pemeriksaan status layanan lokasi, permintaan izin bertahap, serta penanganan kondisi izin ditolak sementara maupun permanen (`LokasiDitolak`).
4. Memvisualisasikan peta interaktif OpenStreetMap menggunakan `flutter_map` dan `latlong2` pada halaman `PetaArmadaPage` untuk menampilkan titik acuan gudang utama, posisi perangkat beserta ketelitian dan jarak ke gudang, serta penanda pengiriman berstatus `Diterima`.
5. Mengimplementasikan fitur serah terima pada `DetailPengirimanPage` yang mencatat koordinat saat status diubah menjadi `Diterima` (dengan opsi cadangan tanpa koordinat apabila izin lokasi ditolak) serta pengambilan foto bukti serah terima melalui `image_picker` yang ditampilkan secara lintas platform menggunakan `Image.memory` (`Uint8List`).
6. Memverifikasi kesesuaian perilaku aplikasi pada peramban Google Chrome (`flutter run -d chrome`), mencatat perbandingan perilaku Browser vs Android dan penyesuaian API paket terbaru, serta memastikan seluruh pengujian otomatis (`flutter analyze` dan `flutter test`) lulus.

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

### 4.1 Persiapan Branch, Dependensi Fitur Perangkat, dan Deklarasi Izin Android

1. Membuat dan berpindah ke cabang baru `praktikum/modul-10` dari cabang `praktikum/modul-09` untuk mengisolasi pengembangan fitur perangkat Modul 10.
2. Menambahkan lima paket utama ke `pubspec.yaml`, yaitu `mobile_scanner: ^7.5.0`, `geolocator: ^14.1.2`, `flutter_map: ^8.4.0`, `latlong2: ^0.10.1`, dan `image_picker: ^1.2.4`, lalu menjalankan `flutter pub get`.
3. Menambahkan deklarasi izin pada berkas `android/app/src/main/AndroidManifest.xml` di atas tag `<application>`, meliputi `android.permission.CAMERA`, `android.permission.INTERNET`, `android.permission.ACCESS_FINE_LOCATION`, dan `android.permission.ACCESS_COARSE_LOCATION` agar aplikasi tetap siap dibangun ke target Android.

### 4.2 Pembuatan `PindaiPage` dan Integrasi Stok Gudang Aktif

1. Membuat berkas `lib/tampilan/pindai_page.dart` berisi `PindaiPage` dengan `MobileScannerController(detectionSpeed: DetectionSpeed.noDuplicates)`, tombol lampu kilat (`toggleTorch`) dan ganti kamera (`switchCamera`), peredam pengulangan (*debounce*) 800 ms agar satu QR tidak tercatat ganda dalam sekejap, daftar urutan bongkar muat, `errorBuilder` dua parameter `(context, error)` untuk menangani penolakan izin kamera tanpa *crash*, serta tombol **Selesai** yang mengembalikan `List<String>`.
2. Menambahkan metode statis `parseHasilPindai(String mentah)` dan metode asinkron `tambahDariPindai(List<String> hasilPindai, {required String kodeGudang})` pada `lib/data/stok_repository.dart`. Format `kode;nama` dipecah menjadi `kodeBarang` dan `namaBarang`; jika kode sudah ada pada gudang aktif (pencocokan *case-insensitive*), jumlah stok ditambah 1 unit, dan jika belum ada, rekaman `Stok` baru dibuat otomatis.
3. Menambahkan tombol ikon pemindai (`Icons.qr_code_scanner`, tooltip `'Pindai Kode Barang'`) pada `AppBar` `lib/tampilan/daftar_pengiriman_page.dart` dan `lib/tampilan/stok_page.dart`.
4. Menguji langsung di Google Chrome dengan mengarahkan QR berisi teks `B-1024;Sepatu Lari Pria` ke kamera, menekan **Selesai**, memverifikasi pertambahan stok pada gudang `GD-BDG`, serta menguji skenario pemblokiran izin kamera melalui pengaturan situs Chrome.

![Gambar 1. Hasil pemindaian QR B-1024;Sepatu Lari Pria pada halaman PindaiPage di Google Chrome](bukti_visual_modul10/01_pindai_qr_berhasil.jpg)

![Gambar 2. Stok barang Sepatu Lari Pria (B-1024) bertambah pada gudang aktif GD-BDG](bukti_visual_modul10/02_stok_bertambah_dari_pindai.png)

![Gambar 3. Penanganan penolakan izin kamera (permissionDenied) pada PindaiPage tanpa crash](bukti_visual_modul10/03_izin_kamera_ditolak.png)

### 4.3 Pembuatan `LayananLokasi`, `PetaArmadaPage`, dan Navigasi Posisi Armada

1. Membuat berkas `lib/data/layanan_lokasi.dart` berisi kelas pengecualian `LokasiDitolak` (`pesan`, `permanen`) dan kelas `LayananLokasi` dengan metode `posisiSekarang()`, `pantauPosisi()`, `jarakMeter()`, dan `bukaPengaturanAplikasi()` (mengembalikan `false` pada platform web `kIsWeb`).
2. Membuat berkas `lib/tampilan/peta_armada_page.dart` yang merender peta `FlutterMap` berpusat di titik acuan Gudang Utama Bandung (`LatLng(-6.8842, 107.5731)`), menampilkan `TileLayer` OpenStreetMap, `MarkerLayer` gudang (ikon `Icons.warehouse` coklat) dan posisi armada (`Icons.local_shipping` indigo), `PolylineLayer` penghubung gudang ke armada, `ExpandableAttributionLayer`, serta panel informasi koordinat, ketelitian (meter), dan jarak dari gudang (km).
3. Menambahkan tombol ikon peta (`Icons.map_outlined`, tooltip `'Posisi Armada'`) pada `AppBar` `DaftarPengirimanPage` dengan meneruskan `_daftar` pengiriman.
4. Menguji langsung di Google Chrome baik saat izin lokasi diblokir (memunculkan banner merah tanpa *crash*) maupun saat izin lokasi diberikan.

![Gambar 4. Penanganan penolakan izin lokasi permanen pada PetaArmadaPage tanpa crash](bukti_visual_modul10/04_izin_lokasi_ditolak.png)

![Gambar 5. Tampilan peta OpenStreetMap, marker gudang dan armada, garis polyline, serta koordinat (-6.873432, 107.575486), ketelitian 40 meter, dan jarak 1.23 km](bukti_visual_modul10/05_peta_armada_koordinat.jpg)

### 4.4 Pencatatan Koordinat Status `Diterima` dan Foto Bukti Serah Terima

1. Memperbarui model `lib/model/pengiriman.dart` untuk menyimpan kolom opsional `_latitudeDiterima`, `_longitudeDiterima`, `_ketelitianDiterima`, `_fotoBukti` (`Uint8List?`), dan `_namaFotoBukti`, serta menambahkan metode `tandaiDiterima({double? latitude, double? longitude, double? ketelitian})` dan `simpanFotoBukti(Uint8List bytes, {String? nama})`.
2. Memperbarui `lib/tampilan/detail_pengiriman_page.dart` dengan tombol **Tandai Diterima** yang membaca posisi perangkat lewat `LayananLokasi.posisiSekarang()`, menampilkan informasi `Koordinat Terima` dan `Ketelitian`, menyediakan tombol cadangan **Tandai Diterima Tanpa Koordinat** bila lokasi gagal dibaca, serta bagian **Bukti Serah Terima** dengan tombol **Kamera** dan **Galeri** (`ImagePicker`) yang menampilkan pratinjau foto via `Image.memory`.
3. Memperbarui `PetaArmadaPage` untuk menyaring pengiriman dengan `status == 'Diterima' && punyaKoordinatDiterima` dan menampilkannya sebagai marker hijau (`Icons.check_circle`) berlabel nomor resi beserta ringkasan jumlah titik serah terima.
4. Menguji langsung di Chrome pada pengiriman `SLG-2026-0001`: menandai `Diterima`, memeriksa munculnya marker hijau pada `PetaArmadaPage`, serta mengunggah foto bukti serah terima dan melihat pratinjau beserta nama berkasnya.

![Gambar 6. Perubahan status pengiriman SLG-2026-0001 menjadi Diterima disertai koordinat (-6.873455, 107.575502), ketelitian 40 meter, dan SnackBar konfirmasi](bukti_visual_modul10/06_detail_status_diterima.png)

![Gambar 7. Penanda titik hijau (check_circle) berlabel SLG-2026-0001 dan ringkasan 1 pengiriman Diterima pada PetaArmadaPage](bukti_visual_modul10/07_peta_titik_hijau_diterima.jpg)

![Gambar 8. Pratinjau foto bukti serah terima (scaled_IMG_0643.png) pada halaman DetailPengirimanPage](bukti_visual_modul10/08_foto_bukti_serah_terima.jpg)

### 4.5 Pengujian Otomatis (`flutter analyze` dan `flutter test`)

1. Menyusun tiga berkas pengujian khusus Modul 10:
   - `test/modul10_pindai_stok_test.dart`: menguji `parseHasilPindai`, `tambahDariPindai` (membuat baru dan menambah stok existing per gudang), `PindaiPage` (*debounce*, anti-duplikat, pengembalian daftar), dan keberadaan tombol QR.
   - `test/modul10_lokasi_peta_test.dart`: menguji `LayananLokasi` dengan `GeolocatorPlatform` palsu untuk kondisi layanan nonaktif, `denied`, `deniedForever`, pembacaan `Position` + perhitungan jarak, serta widget `PetaArmadaPage`.
   - `test/modul10_serah_terima_test.dart`: menguji metode model `tandaiDiterima` dan `simpanFotoBukti`, alur `DetailPengirimanPage` (dengan dan tanpa koordinat serta pratinjau foto), dan penyaringan marker hijau `Diterima` pada `PetaArmadaPage`.
2. Menjalankan `flutter analyze` dan `flutter test` untuk memastikan seluruh analisis statis bersih dan 44 skenario pengujian lulus.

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

Halaman pemindai barcode/QR berbasis `MobileScanner` yang dilengkapi peredam pengulangan, daftar urutan bongkar muat, tombol lampu kilat dan ganti kamera, serta penanganan error izin kamera.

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
  double? _latitudeDiterima;
  double? _longitudeDiterima;
  double? _ketelitianDiterima;
  Uint8List? _fotoBukti;
  String? _namaFotoBukti;
```

```dart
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

### 6.1 Alur Pemindaian QR dan Integrasi Stok Gudang

Saat QR code berisi `B-1024;Sepatu Lari Pria` diarahkan ke webcam pada `PindaiPage` di Google Chrome, `MobileScannerController` dengan mode `DetectionSpeed.noDuplicates` dan peredam 800 ms mendeteksi kode satu kali, menampilkan `Barang terpindai: 1` dan entri `B-1024;Sepatu Lari Pria` (`Urutan bongkar muat ke-1`) pada daftar hasil pindai (Gambar 1). Ketika tombol **Selesai** ditekan, `StokRepository.parseHasilPindai` memecah string pada pemisah `;` menjadi `kodeBarang: 'B-1024'` dan `namaBarang: 'Sepatu Lari Pria'`, kemudian `tambahDariPindai` memperbarui jumlah stok pada gudang aktif `GD-BDG` di IndexedDB Sembast menjadi `B-1024 - 3 unit` (Gambar 2).

### 6.2 Penanganan Penolakan Izin Kamera dan Lokasi

1. **Penolakan Izin Kamera**: ketika izin kamera diblokir di pengaturan situs Chrome, `MobileScanner` memanggil `errorBuilder` dan menampilkan pesan informatif berbahasa Indonesia disertai kode galat `(permissionDenied)` tanpa menghentikan aplikasi (Gambar 3).
2. **Penolakan Izin Lokasi**: ketika izin lokasi diblokir permanen di Chrome, `LayananLokasi.posisiSekarang()` melempar `LokasiDitolak(..., permanen: true)` yang ditangkap `PetaArmadaPage` untuk memunculkan banner merah `'Izin lokasi ditolak permanen. Aktifkan kembali melalui pengaturan perangkat.'` tanpa tombol `Buka Pengaturan` karena pengecekan `!kIsWeb` (Gambar 4). Pada `DetailPengirimanPage`, kondisi gagal lokasi juga menyediakan tombol alternatif **Tandai Diterima Tanpa Koordinat** agar operasional kurir tidak terhambat.

### 6.3 Pembacaan Koordinat, Ketelitian, Peta OpenStreetMap, dan Titik `Diterima`

Saat izin lokasi diberikan pada Chrome, menekan tombol **Baca Posisi Saya** di `PetaArmadaPage` memindahkan pusat peta ke lokasi perangkat pada zoom 14 dengan hasil terbaca `Koordinat: -6.873432, 107.575486`, `Ketelitian: 40 meter`, dan `Jarak dari gudang: 1.23 km` dari Gudang Utama Bandung (`-6.8842, 107.5731`) yang dihubungkan garis polyline indigo (Gambar 5). Selanjutnya, pada halaman detail `SLG-2026-0001`, menekan **Tandai Diterima** mengubah status menjadi `Diterima` dengan `Koordinat Terima: -6.873455, 107.575502`, `Ketelitian: 40 meter`, dan `SnackBar` konfirmasi (Gambar 6). Ketika kembali membuka `PetaArmadaPage`, titik hijau `check_circle` berlabel `SLG-2026-0001` beserta ringkasan `Titik serah terima (Diterima): 1 pengiriman` langsung tergambar pada peta (Gambar 7).

### 6.4 Foto Bukti Serah Terima Berbasis `Uint8List`

Pemilihan foto melalui tombol **Galeri** atau **Kamera** pada `DetailPengirimanPage` membaca hasil `XFile` menjadi `Uint8List` menggunakan `berkas.readAsBytes()` lalu merendernya lewat `Image.memory`. Pendekatan berbasis byte ini membuat pratinjau foto (`scaled_IMG_0643.png`) tampil identik baik di Google Chrome maupun Android tanpa memerlukan `dart:io` `File` (Gambar 8).

### 6.5 Catatan Penyesuaian API Paket Terbaru

1. **`mobile_scanner 7.5.0`**:
   - Properti `errorBuilder` pada `MobileScanner` menggunakan tanda tangan dua parameter `(BuildContext context, MobileScannerException error)` menggantikan tiga parameter lama `(context, error, child)`.
   - Rincian alasan kegagalan dibaca melalui `error.errorCode.name` (contoh aktual di Chrome: `permissionDenied`), sedangkan pencegahan deteksi berulang diaktifkan melalui `MobileScannerController(detectionSpeed: DetectionSpeed.noDuplicates)`.
2. **`geolocator 14.1.2`**:
   - Metode `Geolocator.getCurrentPosition` dan `Geolocator.getPositionStream` kini menerima parameter `locationSettings: const LocationSettings(accuracy: LocationAccuracy.high, ...)` karena parameter lama `desiredAccuracy` telah dihapus pada versi mayor terbaru.
   - Pemanggilan `Geolocator.openAppSettings()` dibungkus dengan pengecekan `if (kIsWeb) return false;` pada `LayananLokasi.bukaPengaturanAplikasi()` karena peramban web tidak mengizinkan aplikasi membuka pengaturan sistem secara terprogram.
3. **`flutter_map 8.4.0` dan `latlong2 0.10.1`**:
   - `MapOptions` menggunakan `initialCenter` dan `initialZoom` (menggantikan `center` dan `zoom` pada versi lawas), serta `Marker` menggunakan parameter `child:` (menggantikan `builder:`).
   - Lapisan atribusi peta memakai `ExpandableAttributionLayer` dengan `initialExpansionDuration: null` dan `forceInitialExpansionDurationElapse: false` agar tidak meninggalkan timer aktif yang memicu kegagalan asersi saat `flutter test`.
   - Pewarnaan semi-transparan pada label marker menggunakan `Colors.white.withValues(alpha: 0.85)` sesuai API Flutter terbaru, serta `TileLayer` menyertakan `userAgentPackageName: 'id.ac.ulbi.silog'` dan `tileProvider` opsional untuk pengujian widget.
4. **`image_picker 1.2.4`**:
   - Berkas foto dibaca sebagai byte memori (`await berkas.readAsBytes()`) bersama `berkas.name`, sehingga komponen tampilan cukup memakai `Image.memory` tanpa percabangan kode `dart:io`.

### 6.6 Tabel Perbandingan Perilaku Browser (Google Chrome) vs Android

| Aspek | Browser (Google Chrome / Flutter Web) | Android (Perangkat / Emulator) |
| --- | --- | --- |
| Konteks Keamanan & Izin | Berjalan melalui Web API pada konteks aman (`localhost` atau HTTPS); izin dikelola per situs di address bar Chrome dan tidak memakai `AndroidManifest.xml`. | Menggunakan izin runtime Android yang dideklarasikan pada `AndroidManifest.xml` (`CAMERA`, `INTERNET`, `ACCESS_FINE_LOCATION`, `ACCESS_COARSE_LOCATION`). |
| Pemindai Kamera (`mobile_scanner`) | Memakai WebRTC `getUserMedia` + pustaka JS pemindai browser; memakai webcam laptop/PC sehingga fokus pada jarak dekat sangat bergantung kualitas webcam. | Memakai CameraX/ML Kit native dengan autofokus kamera ponsel sehingga deteksi QR/barcode jauh lebih cepat dan stabil. |
| Lampu Kilat & Ganti Kamera | Tombol ikon tetap tampil di `AppBar`, tetapi kontrol lampu kilat umumnya tidak aktif pada webcam laptop dan ganti kamera bergantung jumlah kamera terpasang. | Mengontrol LED flash perangkat dan beralih antara kamera belakang dan depan secara native. |
| Sumber Lokasi & Ketelitian (`geolocator`) | Menggunakan W3C Geolocation API peramban (Wi-Fi/IP triangulation); pada pengujian di Chrome menghasilkan ketelitian `40 meter`. | Menggunakan GPS/GNSS + sensor jaringan perangkat (`FusedLocationProvider`) dengan ketelitian yang dapat mencapai satuan meter di ruang terbuka. |
| Tombol `Buka Pengaturan` saat `deniedForever` | Disembunyikan (`!kIsWeb`), pengguna mengubah izin langsung dari ikon pengaturan situs di bilah alamat Chrome lalu memuat ulang halaman. | Ditampilkan di banner error dan memanggil `Geolocator.openAppSettings()` untuk membuka menu App Info Android. |
| Peta OpenStreetMap (`flutter_map`) | Mengunduh tile `tile.openstreetmap.org` melalui jaringan browser (memerlukan koneksi aktif serta mengandalkan aturan CORS server tile). | Mengunduh tile melalui klien HTTP native Flutter dengan izin `INTERNET` pada `AndroidManifest.xml`. |
| Pengambilan Foto (`image_picker`) | Tombol **Kamera** maupun **Galeri** sama-sama membuka dialog pemilih berkas (*file picker*) sistem operasi komputer. | Tombol **Kamera** membuka aplikasi kamera perangkat, sedangkan tombol **Galeri** membuka pemilih media Android. |
| Persistensi Data (`Stok` & `Pengiriman`) | `StokRepository` persisten di IndexedDB (`silog.db`), sedangkan daftar `Pengiriman` (status `Diterima`, koordinat, foto bukti) masih di memori dan hilang bila tab di-reload. | `StokRepository` persisten di berkas `silog.db` lokal (`path_provider`), sedangkan daftar `Pengiriman` tetap di memori selama proses aplikasi berjalan. |

### 6.7 Ringkasan Hasil Verifikasi Otomatis

1. **`flutter analyze`**: berjalan bersih tanpa peringatan maupun galat (`No issues found!`).
2. **`flutter test`**: seluruh **44 dari 44** skenario pengujian pada proyek lulus tanpa kegagalan, mencakup:
   - `test/modul10_pindai_stok_test.dart` (4 pengujian): pemecahan format `kode;nama`, penambahan stok gudang aktif, perilaku `PindaiPage`, dan navigasi tombol QR.
   - `test/modul10_lokasi_peta_test.dart` (6 pengujian): seluruh skenario `LayananLokasi` (`nonaktif`, `denied`, `deniedForever`, `Position` + jarak), tampilan `PetaArmadaPage`, dan tombol navigasi `Posisi Armada`.
   - `test/modul10_serah_terima_test.dart` (6 pengujian): metode `tandaiDiterima` dan `simpanFotoBukti`, serah terima di `DetailPengirimanPage` dengan dan tanpa koordinat, pratinjau foto bukti, dan penanda titik hijau `Diterima` pada `PetaArmadaPage`.
   - Pengujian modul sebelumnya (`modul04_models_test.dart`, `modul05_layanan_test.dart`, `modul08_penyimpanan_test.dart`, `modul09_order_api_test.dart`, dan `widget_test.dart`) tetap lulus seluruhnya.

---

## 7. Jawaban Tugas Praktikum

### 7.1 Integrasi Hasil Pemindaian QR ke Stok Gudang Aktif

Hasil pemindaian pada `PindaiPage` dikembalikan sebagai `List<String>` saat pengguna menekan **Selesai**, kemudian diteruskan ke `StokRepository.tambahDariPindai(..., kodeGudang: ...)`. Setiap entri diurai oleh `parseHasilPindai`: apabila berformat `kode;nama` (misalnya `B-1024;Sepatu Lari Pria`), kode dan nama barang dipisahkan di sekitar titik koma; apabila tanpa titik koma, nama disamakan dengan kode. Selanjutnya sistem mencocokkan `kodeBarang` secara *case-insensitive* di gudang aktif (`GD-BDG`, `GD-JKT`, atau `GD-SBY`). Jika barang sudah ada, jumlah stoknya bertambah 1 unit; jika belum ada, rekaman `Stok` baru langsung disimpan ke Sembast.

### 7.2 Pencatatan Koordinat Status `Diterima` dan Penanda Hijau pada `PetaArmadaPage`

Ketika tombol **Tandai Diterima** ditekan di `DetailPengirimanPage`, aplikasi memanggil `LayananLokasi.posisiSekarang()` untuk memperoleh `latitude`, `longitude`, dan `accuracy`, lalu menyimpannya melalui `Pengiriman.tandaiDiterima(...)`. Nilai `Koordinat Terima` dan `Ketelitian` langsung muncul di bagian `Informasi Pengiriman`. Saat pengguna membuka `PetaArmadaPage`, daftar pengiriman disaring dengan syarat `p.status == 'Diterima' && p.punyaKoordinatDiterima` dan dirender sebagai marker hijau (`Icons.check_circle`) disertai label nomor resi (misalnya `SLG-2026-0001`). Apabila izin lokasi ditolak, tombol cadangan **Tandai Diterima Tanpa Koordinat** tetap memungkinkan perubahan status tanpa *crash*.

### 7.3 Pengambilan Foto Bukti Serah Terima (`image_picker` + `Image.memory`)

Pada bagian **Bukti Serah Terima** di `DetailPengirimanPage`, tersedia tombol **Kamera** (`ImageSource.camera`) dan **Galeri** (`ImageSource.gallery`). Berkas yang dipilih dibatasi resolusinya (`maxWidth: 1280`, `imageQuality: 80`), dibaca menjadi `Uint8List` melalui `berkas.readAsBytes()`, dan disimpan bersama nama berkas lewat `Pengiriman.simpanFotoBukti(...)`. Widget `Image.memory` menampilkan pratinjau gambar setinggi 220 px disertai nama berkas di bawahnya, sehingga tidak bergantung pada tipe `File` dari `dart:io`.

### 7.4 Tabel Ringkasan Skenario Pengujian Langsung di Google Chrome

| No | Skenario Pengujian | Aksi / Masukan di Chrome | Hasil Aktual Teramati | Bukti Visual |
| --- | --- | --- | --- | --- |
| 1 | Pindai QR barang | Arahkan QR `B-1024;Sepatu Lari Pria` ke webcam di `PindaiPage` | `Barang terpindai: 1`, muncul item `B-1024;Sepatu Lari Pria` (`Urutan bongkar muat ke-1`) | `01_pindai_qr_berhasil.jpg` |
| 2 | Penambahan stok gudang aktif | Tekan **Selesai** lalu buka `Stok Gudang GD-BDG` | `Sepatu Lari Pria` (`B-1024 - 3 unit`) tercatat pada gudang aktif `GD-BDG` | `02_stok_bertambah_dari_pindai.png` |
| 3 | Penolakan izin kamera | Blokir **Camera** di pengaturan situs Chrome lalu buka `PindaiPage` | Tidak *crash*; tampil pesan akses kamera ditolak dengan kode `(permissionDenied)` | `03_izin_kamera_ditolak.png` |
| 4 | Penolakan izin lokasi | Blokir **Location** di pengaturan situs Chrome lalu klik **Baca Posisi Saya** | Tidak *crash*; tampil banner merah `Izin lokasi ditolak permanen...` tanpa tombol `Buka Pengaturan` | `04_izin_lokasi_ditolak.png` |
| 5 | Baca koordinat & peta armada | Izinkan lokasi lalu klik **Baca Posisi Saya** di `PetaArmadaPage` | Peta OSM menampilkan marker gudang, armada, polyline, koordinat `-6.873432, 107.575486`, ketelitian `40 meter`, jarak `1.23 km` | `05_peta_armada_koordinat.jpg` |
| 6 | Ubah status `Diterima` berkoordinat | Buka `SLG-2026-0001` lalu klik **Tandai Diterima** | Status menjadi `Diterima`, tampil `Koordinat Terima: -6.873455, 107.575502`, `Ketelitian: 40 meter`, dan `SnackBar` | `06_detail_status_diterima.png` |
| 7 | Titik hijau `Diterima` di peta | Kembali ke daftar lalu buka **Posisi Armada** | Muncul marker hijau `check_circle` berlabel `SLG-2026-0001` dan teks `Titik serah terima (Diterima): 1 pengiriman` | `07_peta_titik_hijau_diterima.jpg` |
| 8 | Foto bukti serah terima | Buka `SLG-2026-0001`, pilih foto melalui tombol **Galeri** (`scaled_IMG_0643.png`) | Pratinjau foto tampil pada bagian `Bukti Serah Terima` beserta nama file `scaled_IMG_0643.png` | `08_foto_bukti_serah_terima.jpg` |

---

## 8. Kesimpulan dan Kendala

### 8.1 Kesimpulan

Pemanfaatan fitur perangkat pada aplikasi SiLog (Modul 10) telah berhasil diimplementasikan dan diuji pada cabang `praktikum/modul-10`. Fitur pemindaian QR (`mobile_scanner`), layanan lokasi dan penanganan izin (`geolocator`), peta interaktif OpenStreetMap (`flutter_map` + `latlong2`), pencatatan koordinat serah terima status `Diterima`, serta pratinjau foto bukti (`image_picker` + `Image.memory`) berjalan lancar di Google Chrome tanpa *crash* meskipun izin kamera atau lokasi ditolak. Seluruh kode lolos pemeriksaan `flutter analyze` dan lulus 44 skenario pengujian `flutter test`.

### 8.2 Kendala dan Penyelesaian

1. **Perubahan Breaking API Paket Terbaru**: parameter `desiredAccuracy` pada `geolocator 14.1.2`, tanda tangan 3 parameter pada `errorBuilder` `mobile_scanner 7.5.0`, serta properti `builder`/`center`/`zoom` pada `flutter_map 8.4.0` sudah diganti. Masalah diselesaikan dengan menyesuaikan ke `LocationSettings`, `errorBuilder: (context, error)`, `initialCenter`/`initialZoom`, dan `Marker(child: ...)`.
2. **Timer Aktif `ExpandableAttributionLayer` pada Widget Test**: konfigurasi bawaan `ExpandableAttributionLayer` memicu error timer tertunda saat pengujian widget selesai. Masalah diselesaikan dengan menetapkan `initialExpansionDuration: null` dan `forceInitialExpansionDurationElapse: false`.
3. **Perbedaan Perilaku Web saat Pengujian di Chrome**: fungsi `Geolocator.openAppSettings()` tidak tersedia di peramban dan `ImageSource.camera` pada `image_picker` membuka pemilih berkas desktop. Penanganan dilakukan dengan penjagaan `kIsWeb` di `LayananLokasi` serta penyimpanan foto berbasis byte memori `Uint8List`.
4. **Status `Pengiriman` Bersifat In-Memory saat Reload Browser**: memuat ulang halaman Chrome saat mengganti izin lokasi mengembalikan daftar `Pengiriman` ke `dataPengiriman` awal. Urutan pengujian disusun agar verifikasi penolakan izin dijalankan terlebih dahulu sebelum skenario pencatatan `Diterima` dan foto bukti.

---

## 9. Tautan Repositori dan Bukti Riwayat Commit

- **Tautan Repositori GitHub:** `https://github.com/copetpasarsenin/silog-714240047/tree/praktikum/modul-10`
- **Riwayat Commit (`git log --oneline -n 6`):**

```text
f69a415 feat(modul-10): catat koordinat Diterima di peta dan foto bukti serah terima
32c924f feat(modul-10): tambah LayananLokasi, PetaArmadaPage, dan navigasi peta
ad1e4fa feat(modul-10): tambah PindaiPage dan integrasi stok gudang aktif
4031197 chore(modul-10): setup branch, dependensi fitur perangkat, dan izin AndroidManifest
7a0b465 chore: pindahkan seluruh dokumen praktikum ke folder docs
867f84c docs(modul-09): lengkapi bukti visual dan ekspor PDF jurnal modul 09
```
