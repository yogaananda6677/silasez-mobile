import 'package:flutter/material.dart';
import '../constants/app_colors.dart';

/// Container kartu reusable (background putih, border radius 14,
/// border tipis [AppColors.border]).
///
/// Beberapa widget di fitur Dashboard (`SensorInfoCard`,
/// `FermentationProgressCard`, dll) sebelumnya menulis ulang
/// `BoxDecoration` yang sama persis. Widget baru (mis. fitur Profile)
/// sebaiknya pakai [AppCard] ini supaya style kartu konsisten di satu
/// tempat dan mudah diubah global.
class AppCard extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry padding;

  const AppCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(16),
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: padding,
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.border),
      ),
      child: child,
    );
  }
}
