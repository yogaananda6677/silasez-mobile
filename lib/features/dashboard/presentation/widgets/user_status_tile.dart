import 'package:flutter/material.dart';
import '../../../../core/constants/app_colors.dart';
import '../../domain/entities/activity_entity.dart';

/// Satu baris di kartu "Status Pengguna" pada Dashboard Admin.
class UserStatusTile extends StatelessWidget {
  final String name;
  final String statusLabel;
  final UserStatusLevel level;
  final VoidCallback? onActionTap;

  const UserStatusTile({
    super.key,
    required this.name,
    required this.statusLabel,
    required this.level,
    this.onActionTap,
  });

  bool get _isWarning => level == UserStatusLevel.warning;

  @override
  Widget build(BuildContext context) {
    final Color accentColor = _isWarning ? AppColors.error : AppColors.primary;

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Row(
        children: [
          CircleAvatar(
            radius: 20,
            backgroundColor: accentColor.withValues(alpha: 0.15),
            child: Text(
              name.isNotEmpty ? name[0].toUpperCase() : '?',
              style: TextStyle(color: accentColor, fontWeight: FontWeight.bold),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(name, style: const TextStyle(fontWeight: FontWeight.w600)),
                const SizedBox(height: 2),
                Text(
                  statusLabel,
                  style: TextStyle(
                    color: _isWarning
                        ? AppColors.error
                        : AppColors.textSecondary,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
          SizedBox(
            height: 32,
            child: OutlinedButton(
              onPressed: onActionTap,
              style: OutlinedButton.styleFrom(
                foregroundColor: _isWarning
                    ? AppColors.white
                    : AppColors.textPrimary,
                backgroundColor: _isWarning
                    ? AppColors.error
                    : AppColors.background,
                side: BorderSide.none,
                padding: const EdgeInsets.symmetric(horizontal: 14),
                textStyle: const TextStyle(fontSize: 12),
              ),
              child: Text(_isWarning ? 'Tinjau' : 'Lihat'),
            ),
          ),
        ],
      ),
    );
  }
}
