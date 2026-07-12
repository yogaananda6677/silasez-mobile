import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/state/request_state.dart';
import '../../../../core/widgets/custom_text_field.dart';
import '../../../../core/widgets/primary_button.dart';
import '../../domain/entities/silo_entity.dart';
import '../providers/silo_form_notifier.dart';

/// Halaman Tambah/Edit Silo. Dibuka via `context.push(AppRouter.siloForm,
/// extra: (peternakanId: ..., silo: SiloEntity? ))`.
class SiloFormPage extends ConsumerStatefulWidget {
  final String peternakanId;
  final SiloEntity? initialData;

  const SiloFormPage({super.key, required this.peternakanId, this.initialData});

  @override
  ConsumerState<SiloFormPage> createState() => _SiloFormPageState();
}

class _SiloFormPageState extends ConsumerState<SiloFormPage> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _namaController;
  late final TextEditingController _kapasitasController;

  bool get _isEditing => widget.initialData != null;

  @override
  void initState() {
    super.initState();
    _namaController = TextEditingController(
      text: widget.initialData?.nama ?? '',
    );
    _kapasitasController = TextEditingController(
      text: widget.initialData?.kapasitas.toString() ?? '',
    );
  }

  @override
  void dispose() {
    _namaController.dispose();
    _kapasitasController.dispose();
    super.dispose();
  }

  String? _validateNama(String? value) {
    if (value == null || value.trim().isEmpty) return 'Nama silo wajib diisi';
    return null;
  }

  String? _validateKapasitas(String? value) {
    final parsed = int.tryParse(value?.trim() ?? '');
    if (parsed == null || parsed <= 0) return 'Kapasitas harus angka > 0';
    return null;
  }

  void _submit() {
    if (!(_formKey.currentState?.validate() ?? false)) return;

    ref
        .read(siloFormNotifierProvider.notifier)
        .submit(
          peternakanId: widget.peternakanId,
          existingId: widget.initialData?.id,
          nama: _namaController.text.trim(),
          kapasitas: int.parse(_kapasitasController.text.trim()),
        );
  }

  @override
  Widget build(BuildContext context) {
    ref.listen(siloFormNotifierProvider, (previous, next) {
      if (next is RequestSuccess<SiloEntity>) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              _isEditing
                  ? 'Silo berhasil diperbarui'
                  : 'Silo berhasil ditambahkan',
            ),
            backgroundColor: AppColors.success,
          ),
        );
        context.pop(true);
      } else if (next is RequestFailure<SiloEntity>) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(next.message),
            backgroundColor: AppColors.error,
          ),
        );
      }
    });

    final isSubmitting = ref.watch(siloFormNotifierProvider) is RequestLoading;

    return Scaffold(
      appBar: AppBar(title: Text(_isEditing ? 'Edit Silo' : 'Tambah Silo')),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                CustomTextField(
                  controller: _namaController,
                  hintText: 'Nama Silo (mis. Silo A)',
                  prefixIcon: Icons.propane_tank_outlined,
                  validator: _validateNama,
                ),
                const SizedBox(height: 15),
                CustomTextField(
                  controller: _kapasitasController,
                  hintText: 'Kapasitas (kg)',
                  prefixIcon: Icons.scale_outlined,
                  keyboardType: TextInputType.number,
                  validator: _validateKapasitas,
                ),
                const SizedBox(height: 28),
                SizedBox(
                  width: double.infinity,
                  child: PrimaryButton(
                    label: _isEditing ? 'Simpan Perubahan' : 'Simpan Silo',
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
