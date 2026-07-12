import '../../domain/entities/chat_message_entity.dart';
import '../../domain/entities/chat_room_entity.dart';
import '../../domain/entities/pakar_entity.dart';
import '../../domain/repositories/chat_repository.dart';
import '../datasources/chat_remote_datasource.dart';

class ChatRepositoryImpl implements ChatRepository {
  final ChatRemoteDataSource _remoteDataSource;

  ChatRepositoryImpl(this._remoteDataSource);

  @override
  Future<List<ChatRoomEntity>> getRooms() async {
    final list = await _remoteDataSource.getRooms();
    return list.map((m) => m.toEntity()).toList();
  }

  @override
  Future<ChatRoomEntity> createRoomWithPakar(String pakarId) async {
    final model = await _remoteDataSource.createRoom(pakarId: pakarId);
    return model.toEntity();
  }

  @override
  Future<List<ChatMessageEntity>> getMessages(String roomId) async {
    final list = await _remoteDataSource.getMessages(roomId);
    return list.map((m) => m.toEntity()).toList();
  }

  @override
  Future<ChatMessageEntity> sendMessage({
    required String roomId,
    required String message,
  }) async {
    final model = await _remoteDataSource.sendMessage(
      roomId: roomId,
      message: message,
    );
    return model.toEntity();
  }

  @override
  Future<ChatMessageEntity> sendAttachment({
    required String roomId,
    required String filePath,
    required String fileName,
  }) async {
    final model = await _remoteDataSource.sendAttachment(
      roomId: roomId,
      filePath: filePath,
      fileName: fileName,
    );
    return model.toEntity();
  }

  @override
  Future<void> closeRoom(String roomId) {
    return _remoteDataSource.closeRoom(roomId);
  }

  @override
  Future<List<PakarEntity>> getPakarList() async {
    final list = await _remoteDataSource.getPakarList();
    return list.map((m) => m.toEntity()).toList();
  }
}
