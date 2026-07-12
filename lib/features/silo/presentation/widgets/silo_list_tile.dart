import 'package:flutter/material.dart';

import '../../../../core/constants/app_colors.dart';
import '../../domain/entities/silo_entity.dart';

class SiloListTile extends StatelessWidget {
  final SiloEntity silo;
  final VoidCallback onTap;
  final VoidCallback onDelete;

  const SiloListTile({
    super.key,
    required this.silo,
    required this.onTap,
    required this.onDelete,
  });

  ({Color color, String label}) get _statusMeta => switch (silo.status) {
    'active' => (color: AppColors.success, label: 'Aktif'),
    'maintenance' => (color: AppColors.warning, label: 'Maintenance'),
    'offline' => (color: AppColors.textSecondary, label: 'Offline'),
    _ => (color: AppColors.textSecondary, label: silo.status),
  };

  @override
  Widget build(BuildContext context) {
    final status = _statusMeta;

    return Container(
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.border),
      ),
      child: ListTile(
        onTap: onTap,
        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
        leading: CircleAvatar(
          backgroundColor: AppColors.primary.withValues(alpha: 0.12),
          child: const Icon(
            Icons.propane_tank_outlined,
            color: AppColors.primary,
          ),
        ),
        title: Text(
          silo.nama,
          style: const TextStyle(fontWeight: FontWeight.w600),
        ),
        subtitle: Padding(
          padding: const EdgeInsets.only(top: 4),
          child: Row(
            children: [
              Text(
                'Kapasitas ${silo.kapasitas} kg',
                style: const TextStyle(fontSize: 12),
              ),
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                decoration: BoxDecoration(
                  color: status.color.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  status.label,
                  style: TextStyle(
                    fontSize: 11,
                    color: status.color,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
        ),
        trailing: IconButton(
          icon: const Icon(Icons.delete_outline, color: AppColors.error),
          onPressed: onDelete,
        ),
      ),
    );
  }
}
