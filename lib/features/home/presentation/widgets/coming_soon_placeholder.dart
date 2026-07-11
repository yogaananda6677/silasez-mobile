import 'package:flutter/material.dart';
import '../../../../core/constants/app_colors.dart';

/// Placeholder reusable untuk tab yang phase-nya belum dikerjakan
/// (History = Phase 6, Chat = belum ada di roadmap, Profile = Phase 3).
///
/// Dipakai supaya bottom navigation bar sudah lengkap sesuai desain
/// sekarang, tanpa harus membangun fitur yang belum waktunya.
class ComingSoonPlaceholder extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final Widget? action;

  const ComingSoonPlaceholder({
    super.key,
    required this.icon,
    required this.title,
    required this.subtitle,
    this.action,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 56, color: AppColors.textSecondary),
            const SizedBox(height: 16),
            Text(
              title,
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
            ),
            const SizedBox(height: 8),
            Text(
              subtitle,
              textAlign: TextAlign.center,
              style: const TextStyle(color: AppColors.textSecondary),
            ),
            if (action != null) ...[
              const SizedBox(height: 20),
              action!,
            ],
          ],
        ),
      ),
    );
  }
}
