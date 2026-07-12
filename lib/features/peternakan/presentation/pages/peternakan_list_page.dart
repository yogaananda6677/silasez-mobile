import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/router/app_router.dart';
import '../../../../core/state/request_state.dart';
import '../../../../core/widgets/async_state_view.dart';
import '../../domain/entities/peternakan_entity.dart';
import '../providers/peternakan_list_notifier.dart';
import '../widgets/peternakan_list_tile.dart';

/// Halaman "Peternakan Saya" (Phase 4), diakses dari menu Profile.
///
/// Menampilkan seluruh peternakan milik user (List), dengan aksi Tambah
/// (FAB), Edit (tap item -> [PeternakanFormPage]), dan Delete (tombol
/// hapus per item).
class PeternakanListPage extends ConsumerWidget {
  const PeternakanListPage({super.key});

  Future<void> _openForm(
    BuildContext context,
    WidgetRef ref, {
    PeternakanEntity? initialData,
  }) async {
    final saved = await context.push<bool>(
      AppRouter.peternakanForm,
      extra: initialData,
    );
    if (saved == true) {
      ref.read(peternakanListNotifierProvider.notifier).refresh();
    }
  }

  Future<void> _confirmDelete(
    BuildContext context,
    WidgetRef ref,
    PeternakanEntity peternakan,
  ) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Hapus Peternakan'),
        content: Text('Yakin ingin menghapus "${peternakan.nama}"?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Batal'),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            style: TextButton.styleFrom(foregroundColor: AppColors.error),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );

    if (confirmed != true || !context.mounted) return;

    final errorMessage = await ref
        .read(peternakanListNotifierProvider.notifier)
        .delete(peternakan.id);

    if (!context.mounted) return;

    if (errorMessage != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(errorMessage), backgroundColor: AppColors.error),
      );
      return;
    }

    // Kalau peternakan yang tersisa jadi kosong, Dashboard harus terkunci
    // lagi -> arahkan ke gate supaya user wajib mengisi peternakan baru.
    final currentState = ref.read(peternakanListNotifierProvider);
    final list = currentState is RequestSuccess<List<PeternakanEntity>>
        ? currentState.data
        : const <PeternakanEntity>[];
    if (list.isEmpty && context.mounted) {
      context.go(AppRouter.peternakanGate);
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(peternakanListNotifierProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Peternakan Saya')),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _openForm(context, ref),
        child: const Icon(Icons.add),
      ),
      body: RefreshIndicator(
        onRefresh: () =>
            ref.read(peternakanListNotifierProvider.notifier).refresh(),
        child: AsyncStateView<List<PeternakanEntity>>(
          state: state,
          isEmpty: (data) => data.isEmpty,
          onRetry: () =>
              ref.read(peternakanListNotifierProvider.notifier).load(),
          emptyWidget: _EmptyState(onAdd: () => _openForm(context, ref)),
          onSuccess: (context, list) {
            return ListView.separated(
              padding: const EdgeInsets.all(16),
              itemCount: list.length,
              separatorBuilder: (_, __) => const SizedBox(height: 12),
              itemBuilder: (context, index) {
                final item = list[index];
                return PeternakanListTile(
                  peternakan: item,
                  onTap: () => _openForm(context, ref, initialData: item),
                  onDelete: () => _confirmDelete(context, ref, item),
                );
              },
            );
          },
        ),
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  final VoidCallback onAdd;

  const _EmptyState({required this.onAdd});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.home_work_outlined,
              size: 56,
              color: AppColors.textSecondary,
            ),
            const SizedBox(height: 16),
            const Text(
              'Belum ada peternakan',
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
            ),
            const SizedBox(height: 8),
            const Text(
              'Tambahkan peternakan pertama Anda untuk mulai memakai Dashboard.',
              textAlign: TextAlign.center,
              style: TextStyle(color: AppColors.textSecondary),
            ),
            const SizedBox(height: 20),
            ElevatedButton.icon(
              onPressed: onAdd,
              icon: const Icon(Icons.add),
              label: const Text('Tambah Peternakan'),
            ),
          ],
        ),
      ),
    );
  }
}
