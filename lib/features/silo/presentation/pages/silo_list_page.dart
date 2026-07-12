import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/router/app_router.dart';
import '../../../../core/state/request_state.dart';
import '../../../../core/widgets/async_state_view.dart';
import '../../../peternakan/domain/entities/peternakan_entity.dart';
import '../../../peternakan/presentation/providers/peternakan_list_notifier.dart';
import '../../domain/entities/silo_entity.dart';
import '../providers/silo_list_notifier.dart';
import '../widgets/silo_list_tile.dart';

/// Halaman "Kelola Silo", diakses dari menu Profile.
///
/// Sama seperti Dashboard, halaman ini fokus ke peternakan PERTAMA milik
/// user (belum ada UI pemilih multi-peternakan) — begitu peternak resmi
/// bisa punya banyak peternakan sekaligus, halaman ini yang perlu
/// diperluas duluan buat terima `peternakanId` dari luar.
class SiloListPage extends ConsumerWidget {
  const SiloListPage({super.key});

  Future<void> _openForm(
    BuildContext context,
    WidgetRef ref,
    String peternakanId, {
    SiloEntity? initialData,
  }) async {
    final saved = await context.push<bool>(
      AppRouter.siloForm,
      extra: (peternakanId: peternakanId, silo: initialData),
    );
    if (saved == true) {
      ref.read(siloListNotifierProvider(peternakanId).notifier).refresh();
    }
  }

  Future<void> _confirmDelete(
    BuildContext context,
    WidgetRef ref,
    String peternakanId,
    SiloEntity silo,
  ) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Hapus Silo'),
        content: Text(
          'Yakin ingin menghapus "${silo.nama}"? Riwayat fermentasi di silo ini tidak ikut terhapus.',
        ),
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
        .read(siloListNotifierProvider(peternakanId).notifier)
        .delete(silo.id);

    if (!context.mounted) return;

    if (errorMessage != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(errorMessage), backgroundColor: AppColors.error),
      );
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final peternakanState = ref.watch(peternakanListNotifierProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Kelola Silo')),
      body: AsyncStateView<List<PeternakanEntity>>(
        state: peternakanState,
        onRetry: () => ref.read(peternakanListNotifierProvider.notifier).load(),
        onSuccess: (context, peternakanList) {
          if (peternakanList.isEmpty) {
            return const Center(
              child: Padding(
                padding: EdgeInsets.all(32),
                child: Text(
                  'Lengkapi data peternakan Anda terlebih dahulu di menu "Peternakan Saya".',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: AppColors.textSecondary),
                ),
              ),
            );
          }

          final peternakanId = peternakanList.first.id;
          return _SiloListBody(
            peternakanId: peternakanId,
            onAdd: () => _openForm(context, ref, peternakanId),
            onEdit: (silo) =>
                _openForm(context, ref, peternakanId, initialData: silo),
            onDelete: (silo) =>
                _confirmDelete(context, ref, peternakanId, silo),
          );
        },
      ),
    );
  }
}

class _SiloListBody extends ConsumerWidget {
  final String peternakanId;
  final VoidCallback onAdd;
  final void Function(SiloEntity) onEdit;
  final void Function(SiloEntity) onDelete;

  const _SiloListBody({
    required this.peternakanId,
    required this.onAdd,
    required this.onEdit,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(siloListNotifierProvider(peternakanId));

    return Scaffold(
      floatingActionButton: FloatingActionButton(
        onPressed: onAdd,
        child: const Icon(Icons.add),
      ),
      body: RefreshIndicator(
        onRefresh: () =>
            ref.read(siloListNotifierProvider(peternakanId).notifier).refresh(),
        child: AsyncStateView<List<SiloEntity>>(
          state: state,
          isEmpty: (data) => data.isEmpty,
          onRetry: () =>
              ref.read(siloListNotifierProvider(peternakanId).notifier).load(),
          emptyWidget: _EmptyState(onAdd: onAdd),
          onSuccess: (context, list) {
            return ListView.separated(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 96),
              itemCount: list.length,
              separatorBuilder: (_, __) => const SizedBox(height: 10),
              itemBuilder: (context, index) {
                final silo = list[index];
                return SiloListTile(
                  silo: silo,
                  onTap: () => onEdit(silo),
                  onDelete: () => onDelete(silo),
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
              Icons.propane_tank_outlined,
              size: 56,
              color: AppColors.textSecondary,
            ),
            const SizedBox(height: 16),
            const Text(
              'Belum ada silo',
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
            ),
            const SizedBox(height: 8),
            const Text(
              'Tambahkan silo pertama Anda untuk mulai mencatat siklus fermentasi.',
              textAlign: TextAlign.center,
              style: TextStyle(color: AppColors.textSecondary),
            ),
            const SizedBox(height: 20),
            ElevatedButton.icon(
              onPressed: onAdd,
              icon: const Icon(Icons.add),
              label: const Text('Tambah Silo'),
            ),
          ],
        ),
      ),
    );
  }
}
