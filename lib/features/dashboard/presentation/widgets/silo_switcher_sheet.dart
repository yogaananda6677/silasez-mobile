import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/router/app_router.dart';
import '../../../silo/domain/entities/silo_entity.dart';
import 'start_fermentation_sheet.dart';

/// Dipanggil dari "Ganti Silo" di [FermentationProgressCard] — nampilin
/// semua silo milik peternakan ini, tap salah satu buka form Mulai
/// Fermentasi yang sudah ke-preselect ke silo itu.
Future<void> showSiloSwitcherSheet({
  required BuildContext context,
  required String peternakanId,
  required List<SiloEntity> silos,
}) {
  return showModalBottomSheet(
    context: context,
    backgroundColor: AppColors.white,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
    ),
    builder: (sheetContext) {
      return SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Silo Anda',
                style: Theme.of(
                  sheetContext,
                ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 4),
              const Text(
                'Pilih silo buat mulai fermentasi baru di sana.',
                style: TextStyle(color: AppColors.textSecondary, fontSize: 12),
              ),
              const SizedBox(height: 8),
              ...silos.map(
                (silo) => ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: const CircleAvatar(
                    backgroundColor: AppColors.background,
                    child: Icon(
                      Icons.propane_tank_outlined,
                      color: AppColors.primary,
                    ),
                  ),
                  title: Text(
                    silo.nama,
                    style: const TextStyle(fontWeight: FontWeight.w600),
                  ),
                  subtitle: Text('Kapasitas ${silo.kapasitas} kg'),
                  trailing: const Icon(
                    Icons.chevron_right,
                    color: AppColors.textSecondary,
                  ),
                  onTap: () {
                    Navigator.of(sheetContext).pop();
                    showStartFermentationSheet(
                      context: context,
                      peternakanId: peternakanId,
                      silos: silos,
                      preselectedSiloId: silo.id,
                    );
                  },
                ),
              ),
              const Divider(height: 20),
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: const Icon(
                  Icons.settings_outlined,
                  color: AppColors.textSecondary,
                ),
                title: const Text('Kelola Silo'),
                subtitle: const Text(
                  'Tambah, edit, atau hapus silo',
                  style: TextStyle(fontSize: 12),
                ),
                trailing: const Icon(
                  Icons.chevron_right,
                  color: AppColors.textSecondary,
                ),
                onTap: () {
                  Navigator.of(sheetContext).pop();
                  context.push(AppRouter.siloList);
                },
              ),
            ],
          ),
        ),
      );
    },
  );
}
