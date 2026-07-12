import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:file_picker/file_picker.dart';
import 'package:image_picker/image_picker.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/state/request_state.dart';
import '../../../../core/utils/date_label_helper.dart';
import '../../../../core/widgets/async_state_view.dart';
import '../../../auth/presentation/providers/session_notifier.dart';
import '../../data/datasources/chat_socket_service.dart';
import '../../domain/entities/chat_message_entity.dart';
import '../../domain/entities/chat_room_entity.dart';
import '../providers/chat_conversation_notifier.dart';
import '../widgets/chat_bubble.dart';

class ChatConversationPage extends ConsumerStatefulWidget {
  final ChatRoomEntity room;

  const ChatConversationPage({super.key, required this.room});

  @override
  ConsumerState<ChatConversationPage> createState() =>
      _ChatConversationPageState();
}

class _ChatConversationPageState extends ConsumerState<ChatConversationPage> {
  final _textController = TextEditingController();
  final _scrollController = ScrollController();

  /// Koneksi realtime khusus room ini. Backend sudah broadcast tiap ada
  /// pesan baru lewat `/ws/chat/{room_id}` (lihat `websocket/routes.py`
  /// & `chat_service.py`), tapi sebelumnya app tidak pernah connect ke
  /// situ sehingga chat terasa statis / harus keluar-masuk halaman.
  late final ChatSocketService _socketService;
  Timer? _readReceiptTimer;

  @override
  void initState() {
    super.initState();

    _socketService = ChatSocketService()..connect(widget.room.id);
    _socketService.onNewMessage.listen((_) {
      if (!mounted) return;
      ref
          .read(chatConversationNotifierProvider(widget.room.id).notifier)
          .onRealtimeMessage();
    });
    _socketService.onTypingStart.listen((_) {
      if (!mounted) return;
      ref
          .read(chatConversationNotifierProvider(widget.room.id).notifier)
          .onTypingStart();
    });
    _socketService.onAiChunk.listen((delta) {
      if (!mounted) return;
      ref
          .read(chatConversationNotifierProvider(widget.room.id).notifier)
          .onAiChunk(delta);
    });
    _socketService.onTypingEnd.listen((_) {
      if (!mounted) return;
      ref
          .read(chatConversationNotifierProvider(widget.room.id).notifier)
          .onTypingEnd();
    });
    _socketService.onTypingError.listen((message) {
      if (!mounted) return;
      ref
          .read(chatConversationNotifierProvider(widget.room.id).notifier)
          .onTypingError(message);
    });

    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref
          .read(chatConversationNotifierProvider(widget.room.id).notifier)
          .loadMessages();
    });

    // Read receipt tidak selalu disertai pesan baru. Poll ringan selama
    // room terbuka agar status Terkirim -> Dibaca berubah otomatis.
    _readReceiptTimer = Timer.periodic(const Duration(seconds: 5), (_) {
      ref
          .read(chatConversationNotifierProvider(widget.room.id).notifier)
          .refreshSilently();
    });
  }

  @override
  void dispose() {
    _socketService.dispose();
    _readReceiptTimer?.cancel();
    _textController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _scrollToBottom() {
    if (!_scrollController.hasClients) return;
    _scrollController.animateTo(
      _scrollController.position.maxScrollExtent,
      duration: const Duration(milliseconds: 250),
      curve: Curves.easeOut,
    );
  }

  Future<void> _send() async {
    final text = _textController.text;
    if (text.trim().isEmpty) return;
    _textController.clear();
    await ref
        .read(chatConversationNotifierProvider(widget.room.id).notifier)
        .sendMessage(text);
    if (mounted) _scrollToBottom();
  }

  Future<void> _sendAttachment(String path, String name) async {
    await ref
        .read(chatConversationNotifierProvider(widget.room.id).notifier)
        .sendAttachment(filePath: path, fileName: name);
    if (mounted) _scrollToBottom();
  }

  Future<void> _pickPhoto() async {
    final file = await ImagePicker().pickImage(
      source: ImageSource.gallery,
      imageQuality: 85,
    );
    if (file != null) await _sendAttachment(file.path, file.name);
  }

  Future<void> _pickVideo() async {
    final file = await ImagePicker().pickVideo(
      source: ImageSource.gallery,
      maxDuration: const Duration(minutes: 3),
    );
    if (file != null) await _sendAttachment(file.path, file.name);
  }

  Future<void> _pickDocument() async {
    final result = await FilePicker.pickFiles(
      type: FileType.custom,
      allowedExtensions: const ['pdf', 'doc', 'docx', 'txt'],
    );
    final file = result?.files.single;
    if (file?.path != null) await _sendAttachment(file!.path!, file.name);
  }

  Future<void> _showAttachmentPicker() async {
    FocusScope.of(context).unfocus();
    await showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      builder: (context) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                'Kirim Lampiran',
                style: Theme.of(
                  context,
                ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 12),
              ListTile(
                leading: const CircleAvatar(child: Icon(Icons.image_outlined)),
                title: const Text('Foto'),
                subtitle: Text(
                  widget.room.isAi
                      ? 'Foto akan dianalisis oleh Gemini'
                      : 'JPG, PNG, atau WEBP • maks. 10MB',
                ),
                onTap: () {
                  Navigator.pop(context);
                  _pickPhoto();
                },
              ),
              if (!widget.room.isAi) ...[
                ListTile(
                  leading: const CircleAvatar(
                    child: Icon(Icons.video_library_outlined),
                  ),
                  title: const Text('Video'),
                  subtitle: const Text('MP4, MOV, atau WEBM • maks. 25MB'),
                  onTap: () {
                    Navigator.pop(context);
                    _pickVideo();
                  },
                ),
                ListTile(
                  leading: const CircleAvatar(
                    child: Icon(Icons.description_outlined),
                  ),
                  title: const Text('Dokumen'),
                  subtitle: const Text('PDF, DOC, DOCX, atau TXT • maks. 10MB'),
                  onTap: () {
                    Navigator.pop(context);
                    _pickDocument();
                  },
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final notifierProvider = chatConversationNotifierProvider(widget.room.id);
    final convState = ref.watch(notifierProvider);

    final sessionState = ref.watch(sessionNotifierProvider);
    final currentUserId = switch (sessionState) {
      RequestSuccess(:final data) => data?.id,
      _ => null,
    };
    final currentUserRole = switch (sessionState) {
      RequestSuccess(:final data) => data?.role,
      _ => null,
    };

    ref.listen(notifierProvider, (previous, next) {
      final prevCount = switch (previous?.messages) {
        RequestSuccess(:final data) => data.length,
        _ => 0,
      };
      final nextCount = switch (next.messages) {
        RequestSuccess(:final data) => data.length,
        _ => 0,
      };
      if (nextCount > prevCount) {
        WidgetsBinding.instance.addPostFrameCallback((_) => _scrollToBottom());
      }
      if (next.aiTypingText != previous?.aiTypingText) {
        WidgetsBinding.instance.addPostFrameCallback((_) => _scrollToBottom());
      }
      if (next.sendError != null) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(next.sendError!),
            backgroundColor: AppColors.error,
          ),
        );
      }
    });

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(title: Text(widget.room.displayTitleFor(currentUserRole))),
      body: Column(
        children: [
          if (widget.room.isClosed)
            Container(
              width: double.infinity,
              color: AppColors.errorBackground,
              padding: const EdgeInsets.all(10),
              child: const Text(
                'Room ini sudah ditutup.',
                textAlign: TextAlign.center,
                style: TextStyle(color: AppColors.error, fontSize: 12),
              ),
            ),
          Expanded(
            child: AsyncStateView<List<ChatMessageEntity>>(
              state: convState.messages,
              isEmpty: (data) => data.isEmpty,
              emptyWidget: const Center(
                child: Text(
                  'Belum ada pesan. Mulai percakapan!',
                  style: TextStyle(color: AppColors.textSecondary),
                ),
              ),
              onSuccess: (context, messages) {
                return ListView.builder(
                  controller: _scrollController,
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  itemCount: messages.length + (convState.isAiTyping ? 1 : 0),
                  itemBuilder: (context, index) {
                    if (index == messages.length) {
                      return _AiTypingBubble(text: convState.aiTypingText);
                    }
                    final message = messages[index];
                    final isMine =
                        message.senderId != null &&
                        message.senderId == currentUserId;

                    // Tampilkan separator tanggal ("Hari ini" / "Kemarin" /
                    // tanggal) tiap kali hari pesan berbeda dari pesan
                    // sebelumnya, termasuk sebelum pesan pertama.
                    final showDateSeparator =
                        index == 0 ||
                        !DateLabelHelper.isSameDay(
                          messages[index - 1].createdAt,
                          message.createdAt,
                        );

                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        if (showDateSeparator)
                          _DateSeparator(date: message.createdAt),
                        ChatBubble(message: message, isMine: isMine),
                      ],
                    );
                  },
                );
              },
            ),
          ),
          if (!widget.room.isClosed)
            _ChatInputBar(
              controller: _textController,
              isSending: convState.isSending,
              onAttach: _showAttachmentPicker,
              onSend: _send,
            ),
        ],
      ),
    );
  }
}

class _AiTypingBubble extends StatelessWidget {
  final String text;

  const _AiTypingBubble({required this.text});

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.centerLeft,
      child: Container(
        margin: const EdgeInsets.symmetric(vertical: 4, horizontal: 12),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
        constraints: BoxConstraints(
          maxWidth: MediaQuery.sizeOf(context).width * .82,
        ),
        decoration: BoxDecoration(
          color: AppColors.white,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: AppColors.border),
        ),
        child: text.isEmpty
            ? const Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  SizedBox.square(
                    dimension: 14,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  ),
                  SizedBox(width: 9),
                  Text(
                    'SilaseZ AI sedang mengetik...',
                    style: TextStyle(
                      color: AppColors.textSecondary,
                      fontSize: 12,
                    ),
                  ),
                ],
              )
            : Text(text, style: const TextStyle(fontSize: 14)),
      ),
    );
  }
}

class _DateSeparator extends StatelessWidget {
  final DateTime date;

  const _DateSeparator({required this.date});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Center(
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
          decoration: BoxDecoration(
            color: AppColors.border.withValues(alpha: 0.6),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Text(
            DateLabelHelper.label(date),
            style: const TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w600,
              color: AppColors.textSecondary,
            ),
          ),
        ),
      ),
    );
  }
}

class _ChatInputBar extends StatelessWidget {
  final TextEditingController controller;
  final bool isSending;
  final VoidCallback onAttach;
  final VoidCallback onSend;

  const _ChatInputBar({
    required this.controller,
    required this.isSending,
    required this.onAttach,
    required this.onSend,
  });

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: const BoxDecoration(
          color: AppColors.white,
          border: Border(top: BorderSide(color: AppColors.border)),
        ),
        child: Row(
          children: [
            IconButton(
              onPressed: isSending ? null : onAttach,
              icon: const Icon(Icons.add_circle_outline_rounded),
              color: AppColors.primary,
              tooltip: 'Kirim lampiran',
            ),
            Expanded(
              child: TextField(
                controller: controller,
                minLines: 1,
                maxLines: 4,
                enabled: !isSending,
                textInputAction: TextInputAction.send,
                onSubmitted: (_) => onSend(),
                decoration: InputDecoration(
                  hintText: 'Tulis pesan...',
                  filled: true,
                  fillColor: AppColors.background,
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 10,
                  ),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(24),
                    borderSide: BorderSide.none,
                  ),
                ),
              ),
            ),
            const SizedBox(width: 8),
            isSending
                ? const Padding(
                    padding: EdgeInsets.all(8),
                    child: SizedBox(
                      width: 22,
                      height: 22,
                      child: CircularProgressIndicator(strokeWidth: 2.5),
                    ),
                  )
                : IconButton(
                    onPressed: onSend,
                    icon: const Icon(Icons.send_rounded),
                    color: AppColors.primary,
                  ),
          ],
        ),
      ),
    );
  }
}
