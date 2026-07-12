import 'package:flutter/material.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/network/api_endpoints.dart';

/// Avatar profil reusable: menampilkan foto (jika ada `photoUrl`) atau
/// inisial nama sebagai fallback, dengan tombol kamera kecil di pojok
/// untuk memicu ganti foto (Upload Foto).
///
/// Dipakai di [ProfilePage] & [EditProfilePage] supaya tidak duplicate
/// widget avatar yang sama.
class ProfileAvatar extends StatelessWidget {
  /// Path foto dari backend. Backend menyimpan ini sebagai path relatif
  /// (mis. `/static/photos/xxx.jpg`, lihat `user_service.py`), jadi
  /// widget ini yang bertanggung jawab mengubahnya jadi URL penuh lewat
  /// [ApiEndpoints.resolveMediaUrl].
  final String? photoUrl;
  final String fallbackInitial;
  final double radius;
  final bool isLoading;
  final VoidCallback? onEditTap;

  const ProfileAvatar({
    super.key,
    required this.photoUrl,
    required this.fallbackInitial,
    this.radius = 48,
    this.isLoading = false,
    this.onEditTap,
  });

  @override
  Widget build(BuildContext context) {
    final hasPhoto = photoUrl != null && photoUrl!.isNotEmpty;
    final resolvedUrl = hasPhoto
        ? ApiEndpoints.resolveMediaUrl(photoUrl!)
        : null;

    return SizedBox(
      width: radius * 2 + 8,
      height: radius * 2 + 8,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          CircleAvatar(
            radius: radius,
            backgroundColor: AppColors.secondary.withValues(alpha: 0.3),
            backgroundImage: resolvedUrl != null
                ? NetworkImage(resolvedUrl)
                : null,
            child: resolvedUrl == null
                ? Text(
                    fallbackInitial.toUpperCase(),
                    style: TextStyle(
                      fontSize: radius * 0.6,
                      fontWeight: FontWeight.bold,
                      color: AppColors.darkGreen,
                    ),
                  )
                : null,
          ),
          if (isLoading)
            Positioned.fill(
              child: CircleAvatar(
                backgroundColor: AppColors.black.withValues(alpha: 0.35),
                child: const CircularProgressIndicator(
                  strokeWidth: 2.5,
                  color: AppColors.white,
                ),
              ),
            ),
          if (onEditTap != null)
            Positioned(
              bottom: 0,
              right: 0,
              child: GestureDetector(
                onTap: isLoading ? null : onEditTap,
                child: Container(
                  padding: const EdgeInsets.all(6),
                  decoration: const BoxDecoration(
                    color: AppColors.primary,
                    shape: BoxShape.circle,
                    border: Border.fromBorderSide(
                      BorderSide(color: AppColors.white, width: 2),
                    ),
                  ),
                  child: const Icon(
                    Icons.camera_alt_rounded,
                    size: 16,
                    color: AppColors.white,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
