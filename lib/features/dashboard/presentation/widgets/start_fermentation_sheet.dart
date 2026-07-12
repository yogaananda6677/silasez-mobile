import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/errors/app_exception.dart';
import '../../../silo/domain/entities/silo_entity.dart';
import '../../../silo/presentation/providers/silo_providers.dart';
import '../providers/peternak_dashboard_notifier.dart';

/// Buka bottom sheet buat mulai siklus fermentasi baru. Kalau peternak
/// belum punya silo sama sekali, sheet ini juga jadi tempat bikin silo
/// pertamanya sekalian (biar gak perlu keluar-masuk halaman lain dulu).
Future<void> showStartFermentationSheet({
  required BuildContext context,
  required String peternakanId,
  required List<SiloEntity> silos,
  String? preselectedSiloId,
}) {
  return showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (_) => _StartFermentationSheet(
      peternakanId: peternakanId,
      silos: silos,
      preselectedSiloId: preselectedSiloId,
    ),
  );
}

const _newSiloSentinel = '__new_silo__';

class _StartFermentationSheet extends ConsumerStatefulWidget {
  final String peternakanId;
  final List<SiloEntity> silos;
  final String? preselectedSiloId;

  const _StartFermentationSheet({
    required this.peternakanId,
    required this.silos,
    required this.preselectedSiloId,
  });

  @override
  ConsumerState<_StartFermentationSheet> createState() =>
      _StartFermentationSheetState();
}

class _StartFermentationSheetState
    extends ConsumerState<_StartFermentationSheet> {
  final _formKey = GlobalKey<FormState>();
  final _durationController = TextEditingController(text: '21');
  final _catatanController = TextEditingController();
  final _siloNamaController = TextEditingController();
  final _siloKapasitasController = TextEditingController();

  late String _selectedSiloId;
  DateTime _startDate = DateTime.now();
  bool _isSubmitting = false;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _selectedSiloId =
        widget.preselectedSiloId ??
        (widget.silos.isNotEmpty ? widget.silos.first.id : _newSiloSentinel);
  }

  @override
  void dispose() {
    _durationController.dispose();
    _catatanController.dispose();
    _siloNamaController.dispose();
    _siloKapasitasController.dispose();
    super.dispose();
  }

  bool get _isCreatingNewSilo => _selectedSiloId == _newSiloSentinel;

  Future<void> _pickStartDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _startDate,
      firstDate: DateTime.now().subtract(const Duration(days: 60)),
      lastDate: DateTime.now(),
    );
    if (picked != null) setState(() => _startDate = picked);
  }

  Future<void> _submit() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;

    setState(() {
      _isSubmitting = true;
      _errorMessage = null;
    });

    try {
      String siloId = _selectedSiloId;

      if (_isCreatingNewSilo) {
        final siloRepository = ref.read(siloRepositoryProvider);
        final newSilo = await siloRepository.createSilo(
          peternakanId: widget.peternakanId,
          nama: _siloNamaController.text.trim(),
          kapasitas: int.parse(_siloKapasitasController.text.trim()),
        );
        siloId = newSilo.id;
      }

      await ref
          .read(peternakDashboardNotifierProvider.notifier)
          .startFermentation(
            siloId: siloId,
            startDate: _startDate,
            plannedDurationDays: int.parse(_durationController.text.trim()),
            catatan: _catatanController.text.trim().isEmpty
                ? null
                : _catatanController.text.trim(),
          );

      if (mounted) Navigator.of(context).pop();
    } on AppException catch (e) {
      setState(() => _errorMessage = e.message);
    } catch (_) {
      setState(() => _errorMessage = 'Gagal memulai fermentasi. Coba lagi.');
    } finally {
      if (mounted) setState(() => _isSubmitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).viewInsets.bottom,
      ),
      child: Container(
        decoration: const BoxDecoration(
          color: AppColors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
        ),
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
        child: SingleChildScrollView(
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Center(
                  child: Container(
                    width: 40,
                    height: 4,
                    margin: const EdgeInsets.only(bottom: 16),
                    decoration: BoxDecoration(
                      color: AppColors.border,
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),
                Text(
                  'Mulai Fermentasi',
                  style: Theme.of(
                    context,
                  ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 16),

                if (widget.silos.isNotEmpty) ...[
                  const Text(
                    'Silo',
                    style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13),
                  ),
                  const SizedBox(height: 6),
                  DropdownButtonFormField<String>(
                    initialValue: _selectedSiloId,
                    decoration: _inputDecoration(),
                    items: [
                      ...widget.silos.map(
                        (silo) => DropdownMenuItem(
                          value: silo.id,
                          child: Text(silo.nama),
                        ),
                      ),
                      const DropdownMenuItem(
                        value: _newSiloSentinel,
                        child: Text('+ Buat Silo Baru'),
                      ),
                    ],
                    onChanged: (value) =>
                        setState(() => _selectedSiloId = value!),
                  ),
                  const SizedBox(height: 14),
                ],

                if (_isCreatingNewSilo) ...[
                  if (widget.silos.isEmpty)
                    const Padding(
                      padding: EdgeInsets.only(bottom: 10),
                      child: Text(
                        'Anda belum punya silo. Buat dulu silo pertama Anda:',
                        style: TextStyle(
                          color: AppColors.textSecondary,
                          fontSize: 13,
                        ),
                      ),
                    ),
                  const Text(
                    'Nama Silo',
                    style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13),
                  ),
                  const SizedBox(height: 6),
                  TextFormField(
                    controller: _siloNamaController,
                    decoration: _inputDecoration(hint: 'mis. Silo A'),
                    validator: (v) => (v == null || v.trim().isEmpty)
                        ? 'Nama silo wajib diisi'
                        : null,
                  ),
                  const SizedBox(height: 14),
                  const Text(
                    'Kapasitas (kg)',
                    style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13),
                  ),
                  const SizedBox(height: 6),
                  TextFormField(
                    controller: _siloKapasitasController,
                    keyboardType: TextInputType.number,
                    decoration: _inputDecoration(hint: 'mis. 500'),
                    validator: (v) {
                      final n = int.tryParse(v?.trim() ?? '');
                      if (n == null || n <= 0)
                        return 'Kapasitas harus angka > 0';
                      return null;
                    },
                  ),
                  const SizedBox(height: 14),
                ],

                const Text(
                  'Durasi Rencana (hari)',
                  style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13),
                ),
                const SizedBox(height: 6),
                TextFormField(
                  controller: _durationController,
                  readOnly: true,
                  decoration: _inputDecoration(hint: '21').copyWith(
                    helperText: 'Periode fermentasi ditetapkan selama 21 hari.',
                  ),
                  validator: (v) {
                    final n = int.tryParse(v?.trim() ?? '');
                    if (n != 21) return 'Durasi fermentasi harus 21 hari';
                    return null;
                  },
                ),
                const SizedBox(height: 14),

                const Text(
                  'Tanggal Mulai',
                  style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13),
                ),
                const SizedBox(height: 6),
                InkWell(
                  onTap: _pickStartDate,
                  borderRadius: BorderRadius.circular(10),
                  child: InputDecorator(
                    decoration: _inputDecoration(),
                    child: Row(
                      children: [
                        const Icon(
                          Icons.calendar_today_outlined,
                          size: 16,
                          color: AppColors.textSecondary,
                        ),
                        const SizedBox(width: 8),
                        Text(_formatDate(_startDate)),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 14),

                const Text(
                  'Catatan (opsional)',
                  style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13),
                ),
                const SizedBox(height: 6),
                TextFormField(
                  controller: _catatanController,
                  maxLines: 2,
                  decoration: _inputDecoration(
                    hint: 'mis. Jerami padi + probiotik',
                  ),
                ),

                if (_errorMessage != null) ...[
                  const SizedBox(height: 14),
                  Text(
                    _errorMessage!,
                    style: const TextStyle(
                      color: AppColors.error,
                      fontSize: 13,
                    ),
                  ),
                ],

                const SizedBox(height: 20),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: _isSubmitting ? null : _submit,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primary,
                      foregroundColor: AppColors.white,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: _isSubmitting
                        ? const SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: AppColors.white,
                            ),
                          )
                        : const Text('Mulai Fermentasi'),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  InputDecoration _inputDecoration({String? hint}) {
    return InputDecoration(
      hintText: hint,
      filled: true,
      fillColor: AppColors.background,
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: BorderSide.none,
      ),
    );
  }

  static const _bulan = [
    'Jan',
    'Feb',
    'Mar',
    'Apr',
    'Mei',
    'Jun',
    'Jul',
    'Agu',
    'Sep',
    'Okt',
    'Nov',
    'Des',
  ];

  String _formatDate(DateTime date) =>
      '${date.day} ${_bulan[date.month - 1]} ${date.year}';
}
