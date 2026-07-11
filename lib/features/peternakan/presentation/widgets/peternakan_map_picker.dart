import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';

import '../../../../core/constants/app_colors.dart';

/// Default titik tengah peta saat user belum pernah menandai lokasi
/// (Surabaya, Jawa Timur — kota terdekat dari basis pengguna SilaseZ).
const LatLng _defaultCenter = LatLng(-7.2575, 112.7521);

/// Widget peta OpenStreetMap reusable untuk menandai lokasi Peternakan.
///
/// Konsepnya: user tap di peta -> marker pindah ke titik yang ditap ->
/// [onLocationPicked] dipanggil dengan latitude/longitude titik tersebut.
/// Reusable dipakai oleh [PeternakanFormPage] baik untuk Tambah maupun
/// Edit (Phase 4), supaya logic peta tidak perlu ditulis ulang.
class PeternakanMapPicker extends StatefulWidget {
  final LatLng? initialPoint;
  final ValueChanged<LatLng> onLocationPicked;

  const PeternakanMapPicker({
    super.key,
    required this.onLocationPicked,
    this.initialPoint,
  });

  @override
  State<PeternakanMapPicker> createState() => _PeternakanMapPickerState();
}

class _PeternakanMapPickerState extends State<PeternakanMapPicker> {
  LatLng? _marker;
  final MapController _mapController = MapController();

  @override
  void initState() {
    super.initState();
    // Diisi di initState (bukan field initializer) karena `widget` belum
    // pasti terhubung saat field initializer instance dijalankan.
    _marker = widget.initialPoint;
  }

  void _handleTap(LatLng point) {
    setState(() => _marker = point);
    widget.onLocationPicked(point);
  }

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(14),
      child: Container(
        decoration: BoxDecoration(
          border: Border.all(color: AppColors.border),
          borderRadius: BorderRadius.circular(14),
        ),
        child: FlutterMap(
          mapController: _mapController,
          options: MapOptions(
            initialCenter: widget.initialPoint ?? _defaultCenter,
            initialZoom: widget.initialPoint != null ? 16 : 12,
            onTap: (tapPosition, point) => _handleTap(point),
          ),
          children: [
            TileLayer(
              urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
              userAgentPackageName: 'com.silasez.mobile',
            ),
            if (_marker != null)
              MarkerLayer(
                markers: [
                  Marker(
                    point: _marker!,
                    width: 44,
                    height: 44,
                    alignment: Alignment.topCenter,
                    child: const Icon(
                      Icons.location_on,
                      color: AppColors.error,
                      size: 44,
                    ),
                  ),
                ],
              ),
            const _MapAttribution(),
          ],
        ),
      ),
    );
  }
}

/// Atribusi OpenStreetMap wajib ditampilkan sesuai lisensi data peta
/// (https://www.openstreetmap.org/copyright).
class _MapAttribution extends StatelessWidget {
  const _MapAttribution();

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.bottomRight,
      child: Container(
        color: AppColors.white.withValues(alpha: 0.7),
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
        child: const Text(
          '© OpenStreetMap contributors',
          style: TextStyle(fontSize: 9, color: AppColors.textSecondary),
        ),
      ),
    );
  }
}
