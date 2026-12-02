import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import '../data/layanan_lokasi.dart';
import '../model/pengiriman.dart';

class DetailPengirimanPage extends StatefulWidget {
  final Pengiriman pengiriman;
  final LayananLokasi? layananLokasi;
  final Future<({Uint8List bytes, String? nama})?> Function(
    ImageSource sumber,
  )?
  ambilFoto;

  const DetailPengirimanPage({
    super.key,
    required this.pengiriman,
    this.layananLokasi,
    @visibleForTesting this.ambilFoto,
  });

  @override
  State<DetailPengirimanPage> createState() => _DetailPengirimanPageState();
}

class _DetailPengirimanPageState extends State<DetailPengirimanPage> {
  late final LayananLokasi _layananLokasi =
      widget.layananLokasi ?? LayananLokasi();
  final _picker = ImagePicker();

  bool _membacaLokasi = false;
  bool _mengambilFoto = false;
  String? _pesanLokasiError;

  Pengiriman get _p => widget.pengiriman;

  Widget _baris(String label, String nilai) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 130,
            child: Text(label, style: const TextStyle(color: Colors.grey)),
          ),
          const Text(': '),
          Expanded(child: Text(nilai)),
        ],
      ),
    );
  }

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

  Future<void> _konfirmasiHapus(BuildContext context) async {
    final setuju = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Hapus pengiriman?'),
        content: Text('Pengiriman ${_p.resi} akan dihapus dari daftar.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Batal'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );
    if (setuju == true && context.mounted) Navigator.pop(context, true);
  }

  @override
  Widget build(BuildContext context) {
    final tanggal = _p.tanggalKirim;
    return Scaffold(
      appBar: AppBar(
        centerTitle: false,
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(_p.resi),
            const Text(
              'Richard Firmansyah - 714240047',
              style: TextStyle(fontSize: 12),
            ),
          ],
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Informasi Pengiriman',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const Divider(height: 24),
            _baris('Nomor Resi', _p.resi),
            _baris('Status', _p.status),
            _baris('Gudang Asal', _p.asal.nama),
            _baris('Kota Tujuan', _p.kotaTujuan),
            _baris(
              'Tanggal Kirim',
              '${tanggal.day}/${tanggal.month}/${tanggal.year}',
            ),
            if (_p.punyaKoordinatDiterima) ...[
              _baris(
                'Koordinat Terima',
                '${_p.latitudeDiterima!.toStringAsFixed(6)}, '
                    '${_p.longitudeDiterima!.toStringAsFixed(6)}',
              ),
              if (_p.ketelitianDiterima != null)
                _baris(
                  'Ketelitian',
                  '${_p.ketelitianDiterima!.toStringAsFixed(0)} meter',
                ),
            ],
            if (_p.status != 'Diterima') ...[
              const SizedBox(height: 12),
              if (_pesanLokasiError != null)
                Container(
                  width: double.infinity,
                  margin: const EdgeInsets.only(bottom: 8),
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.red.shade50,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        _pesanLokasiError!,
                        style: TextStyle(color: Colors.red.shade900),
                      ),
                      const SizedBox(height: 6),
                      TextButton(
                        onPressed: _tandaiDiterimaTanpaKoordinat,
                        child: const Text('Tandai Diterima Tanpa Koordinat'),
                      ),
                    ],
                  ),
                ),
              SizedBox(
                width: double.infinity,
                child: FilledButton.icon(
                  onPressed: _membacaLokasi ? null : _tandaiDiterima,
                  icon: const Icon(Icons.check_circle_outline),
                  label: Text(
                    _membacaLokasi ? 'Membaca Lokasi...' : 'Tandai Diterima',
                  ),
                ),
              ),
            ],
            const SizedBox(height: 16),
            Text(
              'Rincian Barang',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const Divider(height: 24),
            _baris('Kode Barang', _p.barang.kode),
            _baris('Nama Barang', _p.barang.nama),
            _baris('Berat Barang', '${_p.barang.beratKg} kg'),
            _baris('Jumlah', '${_p.jumlah} ${_p.barang.satuan}'),
            _baris('Nilai Barang', 'Rp${_p.nilaiBarang.toStringAsFixed(0)}'),
            const SizedBox(height: 16),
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
            const SizedBox(height: 24),
            SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                onPressed: () => _konfirmasiHapus(context),
                icon: const Icon(Icons.delete_outline),
                label: const Text('Hapus Pengiriman'),
              ),
            ),
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              child: FilledButton.icon(
                onPressed: () => Navigator.pop(context),
                icon: const Icon(Icons.arrow_back),
                label: const Text('Kembali ke Daftar'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
