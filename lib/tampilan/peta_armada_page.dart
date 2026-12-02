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
