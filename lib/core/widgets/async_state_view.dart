import 'package:flutter/material.dart';
import '../constants/app_colors.dart';
import '../state/request_state.dart';

/// Widget generik untuk merender [RequestState] jadi UI Loading / Error /
/// Success secara konsisten di seluruh aplikasi.
///
/// Reusable supaya setiap halaman (Dashboard, Profile, Peternakan, dst)
/// tidak menulis ulang if/else Loading-Error-Success masing-masing.
class AsyncStateView<T> extends StatelessWidget {
  final RequestState<T> state;
  final Widget Function(BuildContext context, T data) onSuccess;

  /// Dipanggil untuk cek apakah data yang sukses tetap dianggap "Empty".
  /// Contoh: List kosong. Default: tidak pernah empty.
  final bool Function(T data)? isEmpty;

  final Widget? loadingWidget;
  final Widget? emptyWidget;
  final VoidCallback? onRetry;

  const AsyncStateView({
    super.key,
    required this.state,
    required this.onSuccess,
    this.isEmpty,
    this.loadingWidget,
    this.emptyWidget,
    this.onRetry,
  });

  @override
  Widget build(BuildContext context) {
    return switch (state) {
      RequestInitial() ||
      RequestLoading() => loadingWidget ?? const _DefaultLoading(),
      RequestFailure(:final message) => _DefaultError(
        message: message,
        onRetry: onRetry,
      ),
      RequestSuccess(:final data) =>
        (isEmpty?.call(data) ?? false)
            ? (emptyWidget ?? const _DefaultEmpty())
            : onSuccess(context, data),
    };
  }
}

class _DefaultLoading extends StatelessWidget {
  const _DefaultLoading();

  @override
  Widget build(BuildContext context) {
    return const Center(
      child: Padding(
        padding: EdgeInsets.all(32),
        child: CircularProgressIndicator(),
      ),
    );
  }
}

class _DefaultEmpty extends StatelessWidget {
  const _DefaultEmpty();

  @override
  Widget build(BuildContext context) {
    return const Center(
      child: Padding(
        padding: EdgeInsets.all(32),
        child: Text(
          'Belum ada data.',
          style: TextStyle(color: AppColors.textSecondary),
        ),
      ),
    );
  }
}

class _DefaultError extends StatelessWidget {
  final String message;
  final VoidCallback? onRetry;

  const _DefaultError({required this.message, this.onRetry});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.error_outline, color: AppColors.error, size: 40),
            const SizedBox(height: 12),
            Text(
              message,
              textAlign: TextAlign.center,
              style: const TextStyle(color: AppColors.textSecondary),
            ),
            if (onRetry != null) ...[
              const SizedBox(height: 16),
              OutlinedButton(
                onPressed: onRetry,
                child: const Text('Coba Lagi'),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
