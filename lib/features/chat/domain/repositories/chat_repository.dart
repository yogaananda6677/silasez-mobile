import '../entities/chat_message_entity.dart';
import '../entities/chat_room_entity.dart';
import '../entities/pakar_entity.dart';

abstract class ChatRepository {
  Future<List<ChatRoomEntity>> getRooms();
  Future<ChatRoomEntity> createRoomWithPakar(String pakarId);
  Future<List<ChatMessageEntity>> getMessages(String roomId);
  Future<ChatMessageEntity> sendMessage({
    required String roomId,
    required String message,
  });
  Future<ChatMessageEntity> sendAttachment({
    required String roomId,
    required String filePath,
    required String fileName,
  });
  Future<void> closeRoom(String roomId);
  Future<List<PakarEntity>> getPakarList();
}
