import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/network/api_endpoints.dart';
import '../../../../core/router/app_router.dart';
import '../../../../core/state/request_state.dart';
import '../../../../core/widgets/async_state_view.dart';
import '../../domain/entities/chat_room_entity.dart';
import '../../domain/entities/pakar_entity.dart';
import '../providers/create_room_notifier.dart';
import '../providers/pakar_list_notifier.dart';

/// Bottom sheet daftar pakar. Tap salah satu -> create/buka room lewat
/// `POST /chat/rooms`, lalu langsung pindah ke halaman percakapan.
///
/// Dipanggil lewat:
/// ```dart
/// showModalBottomSheet(
///   context: context,
///   isScrollControlled: true,
///   builder: (_) => const PakarPickerModal(),
/// );
/// ```
class PakarPickerModal extends ConsumerStatefulWidget {
  const PakarPickerModal({super.key});

  @override
  ConsumerState<PakarPickerModal> createState() => _PakarPickerModalState();
}

class _PakarPickerModalState extends ConsumerState<PakarPickerModal> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(pakarListNotifierProvider.notifier).loadPakarList();
    });
  }

  void _selectPakar(PakarEntity pakar) {
    ref.read(createRoomNotifierProvider.notifier).createRoomWithPakar(pakar.id);
  }

  @override
  Widget build(BuildContext context) {
    ref.listen(createRoomNotifierProvider, (previous, next) {
      if (next is RequestSuccess<ChatRoomEntity>) {
        final room = next.data;
        ref.read(createRoomNotifierProvider.notifier).reset();
        Navigator.of(context).pop(); // tutup modal
        context.push(AppRouter.chatConversation, extra: room);
      } else if (next is RequestFailure<ChatRoomEntity>) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(next.message),
            backgroundColor: AppColors.error,
          ),
        );
      }
    });

    final isCreating = ref.watch(createRoomNotifierProvider) is RequestLoading;
    final pakarState = ref.watch(pakarListNotifierProvider);

    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.only(top: 12),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: AppColors.border,
                borderRadius: BorderRadius.circular(4),
              ),
            ),
            const SizedBox(height: 16),
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 20),
              child: Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  'Pilih Pakar',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
              ),
            ),
            const SizedBox(height: 12),
            SizedBox(
              height: 400,
              child: IgnorePointer(
                ignoring: isCreating,
                child: Opacity(
                  opacity: isCreating ? 0.5 : 1,
                  child: AsyncStateView<List<PakarEntity>>(
                    state: pakarState,
                    isEmpty: (data) => data.isEmpty,
                    emptyWidget: const Center(
                      child: Text(
                        'Belum ada pakar yang tersedia.',
                        style: TextStyle(color: AppColors.textSecondary),
                      ),
                    ),
                    onSuccess: (context, pakarList) {
                      return ListView.separated(
                        padding: const EdgeInsets.symmetric(horizontal: 12),
                        itemCount: pakarList.length,
                        separatorBuilder: (_, _) => const Divider(height: 1),
                        itemBuilder: (context, index) {
                          final pakar = pakarList[index];
                          return ListTile(
                            leading: CircleAvatar(
                              backgroundColor: AppColors.primary.withValues(
                                alpha: 0.15,
                              ),
                              backgroundImage: pakar.photoUrl != null
                                  ? NetworkImage(
                                      ApiEndpoints.resolveMediaUrl(
                                        pakar.photoUrl!,
                                      ),
                                    )
                                  : null,
                              child: pakar.photoUrl == null
                                  ? Text(
                                      pakar.fullname.isNotEmpty
                                          ? pakar.fullname[0].toUpperCase()
                                          : '?',
                                      style: const TextStyle(
                                        color: AppColors.primary,
                                      ),
                                    )
                                  : null,
                            ),
                            title: Text(pakar.fullname),
                            subtitle: Text(pakar.email),
                            onTap: () => _selectPakar(pakar),
                          );
                        },
                      );
                    },
                  ),
                ),
              ),
            ),
            if (isCreating)
              const Padding(
                padding: EdgeInsets.all(12),
                child: SizedBox(
                  width: 20,
                  height: 20,
                  child: CircularProgressIndicator(strokeWidth: 2.5),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
