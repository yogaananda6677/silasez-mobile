import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/errors/app_exception.dart';
import '../providers/peternak_dashboard_notifier.dart';

/// Dialog buat menutup manual siklus fermentasi yang lagi berjalan —
/// dipilih apakah dianggap `completed` (berhasil) atau `cancelled`
/// (dibatalkan), sesuai `CompleteFermentationRequest` di backend.
Future<void> showFinishFermentationDialog({
  required BuildContext context,
  required String cycleId,
}) {
  return showDialog(
    context: context,
    builder: (_) => _FinishFermentationDialog(cycleId: cycleId),
  );
}

class _FinishFermentationDialog extends ConsumerStatefulWidget {
  final String cycleId;

  const _FinishFermentationDialog({required this.cycleId});

  @override
  ConsumerState<_FinishFermentationDialog> createState() =>
      _FinishFermentationDialogState();
}

class _FinishFermentationDialogState
    extends ConsumerState<_FinishFermentationDialog> {
  final _catatanController = TextEditingController();
  String _status = 'completed';
  bool _isSubmitting = false;
  String? _errorMessage;

  @override
  void dispose() {
    _catatanController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    setState(() {
      _isSubmitting = true;
      _errorMessage = null;
    });

    try {
      await ref
          .read(peternakDashboardNotifierProvider.notifier)
          .finishFermentation(
            cycleId: widget.cycleId,
            status: _status,
            catatan: _catatanController.text.trim().isEmpty
                ? null
                : _catatanController.text.trim(),
          );
      if (mounted) Navigator.of(context).pop();
    } on AppException catch (e) {
      setState(() => _errorMessage = e.message);
    } catch (_) {
      setState(
        () => _errorMessage = 'Gagal menutup siklus fermentasi. Coba lagi.',
      );
    } finally {
      if (mounted) setState(() => _isSubmitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Tutup Siklus Fermentasi'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          RadioListTile<String>(
            contentPadding: EdgeInsets.zero,
            title: const Text('Selesai'),
            subtitle: const Text('Fermentasi berhasil diselesaikan'),
            value: 'completed',
            groupValue: _status,
            onChanged: (v) => setState(() => _status = v!),
          ),
          RadioListTile<String>(
            contentPadding: EdgeInsets.zero,
            title: const Text('Dibatalkan'),
            subtitle: const Text('Fermentasi dihentikan/gagal'),
            value: 'cancelled',
            groupValue: _status,
            onChanged: (v) => setState(() => _status = v!),
          ),
          const SizedBox(height: 8),
          TextField(
            controller: _catatanController,
            maxLines: 2,
            decoration: InputDecoration(
              hintText: 'Catatan (opsional)',
              filled: true,
              fillColor: AppColors.background,
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 12,
                vertical: 10,
              ),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10),
                borderSide: BorderSide.none,
              ),
            ),
          ),
          if (_errorMessage != null) ...[
            const SizedBox(height: 10),
            Text(
              _errorMessage!,
              style: const TextStyle(color: AppColors.error, fontSize: 13),
            ),
          ],
        ],
      ),
      actions: [
        TextButton(
          onPressed: _isSubmitting ? null : () => Navigator.of(context).pop(),
          child: const Text('Batal'),
        ),
        ElevatedButton(
          onPressed: _isSubmitting ? null : _submit,
          style: ElevatedButton.styleFrom(
            backgroundColor: AppColors.primary,
            foregroundColor: AppColors.white,
          ),
          child: _isSubmitting
              ? const SizedBox(
                  width: 18,
                  height: 18,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: AppColors.white,
                  ),
                )
              : const Text('Simpan'),
        ),
      ],
    );
  }
}
