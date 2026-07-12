import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:latlong2/latlong.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/router/app_router.dart';
import '../../../../core/state/request_state.dart';
import '../../../../core/widgets/custom_text_field.dart';
import '../../../../core/widgets/primary_button.dart';
import '../../domain/entities/peternakan_entity.dart';
import '../providers/peternakan_form_notifier.dart';
import '../widgets/peternakan_map_picker.dart';

/// Halaman Isi/Tambah/Edit Peternakan (Phase 4).
///
/// Konsep: user membuka peta, men-tap satu titik untuk menandai lokasi
/// peternakan (marker), lalu mengisi nama & alamat secara manual.
/// Latitude/longitude TIDAK diketik manual, selalu diambil dari titik
/// marker di peta.
///
/// Dipakai untuk 2 skenario berbeda lewat [isOnboarding]:
/// - `true`  -> dipanggil dari [PeternakanGatePage] saat user belum
///   punya peternakan sama sekali. Dashboard terkunci sampai form ini
///   berhasil disubmit, jadi AppBar tidak punya tombol back dan setelah
///   sukses langsung diarahkan ke Dashboard (bukan pop).
/// - `false` -> dipanggil dari [PeternakanListPage] untuk Tambah (data
///   awal null) atau Edit (data awal terisi). Perilaku normal: bisa
///   di-pop, dan pop dengan hasil `true` setelah sukses supaya list bisa
///   di-refresh oleh pemanggilnya.
class PeternakanFormPage extends ConsumerStatefulWidget {
  final PeternakanEntity? initialData;
  final bool isOnboarding;

  const PeternakanFormPage({
    super.key,
    this.initialData,
    this.isOnboarding = false,
  });

  @override
  ConsumerState<PeternakanFormPage> createState() => _PeternakanFormPageState();
}

class _PeternakanFormPageState extends ConsumerState<PeternakanFormPage> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _namaController;
  late final TextEditingController _alamatController;
  late final TextEditingController _jenisTernakController;
  late final TextEditingController _jumlahTernakController;
  late final TextEditingController _jenisPakanController;
  LatLng? _pickedLocation;

  bool get _isEditing => widget.initialData != null;

  @override
  void initState() {
    super.initState();
    _namaController = TextEditingController(
      text: widget.initialData?.nama ?? '',
    );
    _alamatController = TextEditingController(
      text: widget.initialData?.alamat ?? '',
    );
    _jenisTernakController = TextEditingController(
      text: widget.initialData?.jenisTernak ?? '',
    );
    _jumlahTernakController = TextEditingController(
      text: widget.initialData?.jumlahTernak.toString() ?? '',
    );
    _jenisPakanController = TextEditingController(
      text: widget.initialData?.jenisPakan ?? '',
    );
    if (widget.initialData != null) {
      _pickedLocation = LatLng(
        widget.initialData!.latitude,
        widget.initialData!.longitude,
      );
    }
  }

  @override
  void dispose() {
    _namaController.dispose();
    _alamatController.dispose();
    _jenisTernakController.dispose();
    _jumlahTernakController.dispose();
    _jenisPakanController.dispose();
    super.dispose();
  }

  String? _validateNama(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Nama peternakan wajib diisi';
    }
    return null;
  }

  String? _validateAlamat(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Alamat wajib diisi';
    }
    return null;
  }

  String? _validateJenisTernak(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Jenis ternak wajib diisi';
    }
    return null;
  }

  String? _validateJumlahTernak(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Jumlah ternak wajib diisi';
    }
    final parsed = int.tryParse(value.trim());
    if (parsed == null || parsed < 0) {
      return 'Jumlah ternak harus berupa angka';
    }
    return null;
  }

  String? _validateJenisPakan(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Jenis pakan wajib diisi';
    }
    return null;
  }

  void _submit() {
    final isFormValid = _formKey.currentState?.validate() ?? false;
    if (!isFormValid) return;

    if (_pickedLocation == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Tandai lokasi peternakan di peta terlebih dahulu'),
          backgroundColor: AppColors.error,
        ),
      );
      return;
    }

    ref
        .read(peternakanFormNotifierProvider.notifier)
        .submit(
          existingId: widget.initialData?.id,
          nama: _namaController.text.trim(),
          alamat: _alamatController.text.trim(),
          jenisTernak: _jenisTernakController.text.trim(),
          jumlahTernak: int.parse(_jumlahTernakController.text.trim()),
          jenisPakan: _jenisPakanController.text.trim(),
          latitude: _pickedLocation!.latitude,
          longitude: _pickedLocation!.longitude,
        );
  }

  @override
  Widget build(BuildContext context) {
    ref.listen(peternakanFormNotifierProvider, (previous, next) {
      if (next is RequestSuccess<PeternakanEntity>) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              _isEditing
                  ? 'Data peternakan berhasil diperbarui'
                  : 'Peternakan berhasil ditambahkan',
            ),
            backgroundColor: AppColors.success,
          ),
        );
        if (widget.isOnboarding) {
          context.go(AppRouter.home);
        } else {
          context.pop(true);
        }
      } else if (next is RequestFailure<PeternakanEntity>) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(next.message),
            backgroundColor: AppColors.error,
          ),
        );
      }
    });

    final isSubmitting =
        ref.watch(peternakanFormNotifierProvider) is RequestLoading;

    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: !widget.isOnboarding,
        title: Text(_isEditing ? 'Edit Peternakan' : 'Isi Data Peternakan'),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (widget.isOnboarding) ...[
                  const _OnboardingBanner(),
                  const SizedBox(height: 20),
                ],
                Text(
                  'Lokasi Peternakan',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 4),
                const Text(
                  'Tap di peta untuk menandai titik lokasi peternakan Anda.',
                  style: TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 13,
                  ),
                ),
                const SizedBox(height: 12),
                SizedBox(
                  height: 280,
                  width: double.infinity,
                  child: PeternakanMapPicker(
                    initialPoint: _pickedLocation,
                    onLocationPicked: (point) {
                      setState(() => _pickedLocation = point);
                    },
                  ),
                ),
                const SizedBox(height: 8),
                _CoordinateDisplay(location: _pickedLocation),
                const SizedBox(height: 24),
                Text(
                  'Detail Peternakan',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 12),
                CustomTextField(
                  controller: _namaController,
                  hintText: 'Nama Peternakan',
                  prefixIcon: Icons.home_work_outlined,
                  validator: _validateNama,
                ),
                const SizedBox(height: 15),
                CustomTextField(
                  controller: _alamatController,
                  hintText: 'Alamat Lengkap',
                  prefixIcon: Icons.location_city_outlined,
                  validator: _validateAlamat,
                ),
                const SizedBox(height: 15),
                CustomTextField(
                  controller: _jenisTernakController,
                  hintText: 'Jenis Ternak (mis. Sapi Perah)',
                  prefixIcon: Icons.pets_outlined,
                  validator: _validateJenisTernak,
                ),
                const SizedBox(height: 15),
                CustomTextField(
                  controller: _jumlahTernakController,
                  hintText: 'Jumlah Ternak (ekor)',
                  prefixIcon: Icons.numbers_outlined,
                  keyboardType: TextInputType.number,
                  validator: _validateJumlahTernak,
                ),
                const SizedBox(height: 15),
                CustomTextField(
                  controller: _jenisPakanController,
                  hintText: 'Jenis Pakan',
                  prefixIcon: Icons.grass_outlined,
                  validator: _validateJenisPakan,
                ),
                const SizedBox(height: 28),
                SizedBox(
                  width: double.infinity,
                  child: PrimaryButton(
                    label: _isEditing
                        ? 'Simpan Perubahan'
                        : 'Simpan Peternakan',
                    isLoading: isSubmitting,
                    onPressed: _submit,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _OnboardingBanner extends StatelessWidget {
  const _OnboardingBanner();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.secondary.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.secondary.withValues(alpha: 0.4)),
      ),
      child: const Row(
        children: [
          Icon(Icons.info_outline_rounded, color: AppColors.primary),
          SizedBox(width: 10),
          Expanded(
            child: Text(
              'Lengkapi data peternakan Anda terlebih dahulu untuk membuka Dashboard.',
              style: TextStyle(color: AppColors.textPrimary, fontSize: 13),
            ),
          ),
        ],
      ),
    );
  }
}

class _CoordinateDisplay extends StatelessWidget {
  final LatLng? location;

  const _CoordinateDisplay({required this.location});

  @override
  Widget build(BuildContext context) {
    final hasLocation = location != null;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        children: [
          Icon(
            Icons.my_location_rounded,
            size: 18,
            color: hasLocation ? AppColors.primary : AppColors.textSecondary,
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              hasLocation
                  ? 'Lat: ${location!.latitude.toStringAsFixed(6)}, '
                        'Long: ${location!.longitude.toStringAsFixed(6)}'
                  : 'Belum ada titik lokasi dipilih',
              style: const TextStyle(
                fontSize: 13,
                color: AppColors.textSecondary,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
