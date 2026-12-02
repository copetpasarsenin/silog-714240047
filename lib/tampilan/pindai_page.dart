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
