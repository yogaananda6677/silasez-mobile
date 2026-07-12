import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/state/request_state.dart';
import '../../../../core/widgets/custom_text_field.dart';
import '../../../../core/widgets/primary_button.dart';
import '../../../auth/domain/entities/user_entity.dart';
import '../providers/edit_profile_notifier.dart';
import '../providers/upload_photo_notifier.dart';
import '../widgets/profile_avatar.dart';

/// Halaman Edit Profil (Phase 3): ubah fullname, phone, dan foto profil.
///
/// Menerima [initialUser] lewat `extra` dari [ProfilePage] supaya form
/// bisa langsung terisi tanpa fetch ulang ke server.
class EditProfilePage extends ConsumerStatefulWidget {
  final UserEntity initialUser;

  const EditProfilePage({super.key, required this.initialUser});

  @override
  ConsumerState<EditProfilePage> createState() => _EditProfilePageState();
}

class _EditProfilePageState extends ConsumerState<EditProfilePage> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _fullnameController;
  late final TextEditingController _phoneController;

  @override
  void initState() {
    super.initState();
    _fullnameController = TextEditingController(
      text: widget.initialUser.fullname,
    );
    _phoneController = TextEditingController(
      text: widget.initialUser.phone ?? '',
    );
  }

  @override
  void dispose() {
    _fullnameController.dispose();
    _phoneController.dispose();
    super.dispose();
  }

  String? _validateFullname(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Nama lengkap wajib diisi';
    }
    return null;
  }

  Future<void> _pickAndUploadPhoto() async {
    final picker = ImagePicker();
    final picked = await picker.pickImage(
      source: ImageSource.gallery,
      imageQuality: 80,
    );
    if (picked == null) return;

    if (mounted) {
      await ref
          .read(uploadPhotoNotifierProvider.notifier)
          .upload(File(picked.path));
    }
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;

    final phone = _phoneController.text.trim();
    ref
        .read(editProfileNotifierProvider.notifier)
        .submit(
          fullname: _fullnameController.text.trim(),
          phone: phone.isEmpty ? null : phone,
        );
  }

  @override
  Widget build(BuildContext context) {
    ref.listen(editProfileNotifierProvider, (previous, next) {
      if (next is RequestSuccess<UserEntity>) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Profil berhasil diperbarui')),
        );
        Navigator.of(context).pop();
      } else if (next is RequestFailure<UserEntity>) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(next.message),
            backgroundColor: AppColors.error,
          ),
        );
      }
    });

    ref.listen(uploadPhotoNotifierProvider, (previous, next) {
      if (next is RequestFailure<UserEntity>) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(next.message),
            backgroundColor: AppColors.error,
          ),
        );
      }
    });

    final isSaving = ref.watch(editProfileNotifierProvider) is RequestLoading;
    final photoState = ref.watch(uploadPhotoNotifierProvider);
    final isUploadingPhoto = photoState is RequestLoading;

    // Foto terbaru: pakai hasil upload jika sudah sukses, kalau belum
    // pakai foto awal yang dikirim dari ProfilePage.
    final currentPhotoUrl = switch (photoState) {
      RequestSuccess(:final data) => data.photoUrl,
      _ => widget.initialUser.photoUrl,
    };

    return Scaffold(
      appBar: AppBar(title: const Text('Edit Profil')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              Center(
                child: ProfileAvatar(
                  photoUrl: currentPhotoUrl,
                  fallbackInitial: widget.initialUser.fullname.isNotEmpty
                      ? widget.initialUser.fullname[0]
                      : 'U',
                  radius: 48,
                  isLoading: isUploadingPhoto,
                  onEditTap: _pickAndUploadPhoto,
                ),
              ),
              const SizedBox(height: 28),
              CustomTextField(
                controller: _fullnameController,
                hintText: 'Nama Lengkap',
                prefixIcon: Icons.person_outline,
                validator: _validateFullname,
              ),
              const SizedBox(height: 15),
              CustomTextField(
                controller: _phoneController,
                hintText: 'Nomor Telepon',
                prefixIcon: Icons.phone_outlined,
                keyboardType: TextInputType.phone,
              ),
              const SizedBox(height: 28),
              SizedBox(
                width: double.infinity,
                child: PrimaryButton(
                  label: 'Simpan Perubahan',
                  isLoading: isSaving,
                  onPressed: _submit,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
