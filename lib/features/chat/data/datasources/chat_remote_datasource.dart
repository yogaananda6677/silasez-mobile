import 'package:dio/dio.dart';

import '../../../../core/network/api_endpoints.dart';
import '../../../../core/network/dio_client.dart';
import '../models/chat_message_model.dart';
import '../models/chat_room_model.dart';
import '../models/pakar_model.dart';

class ChatRemoteDataSource {
  final Dio _dio;

  ChatRemoteDataSource(this._dio);

  /// `GET /chat/rooms`. Untuk role peternak, backend otomatis membuat
  /// room AI kalau belum ada — jadi list ini SELALU berisi minimal 1
  /// room (AI Assistant) untuk peternak.
  Future<List<ChatRoomModel>> getRooms() async {
    try {
      final response = await _dio.get(ApiEndpoints.chatRooms);
      final list = response.data as List<dynamic>;
      return list
          .map((json) => ChatRoomModel.fromJson(json as Map<String, dynamic>))
          .toList();
    } on DioException catch (e) {
      throw DioClient.mapDioException(e);
    }
  }

  /// `POST /chat/rooms`. Kalau room dengan `pakarId` itu sudah pernah
  /// dibuat sebelumnya, backend mengembalikan room yang sama (bukan
  /// duplikat) — lihat `ChatService.create_pakar_room`.
  Future<ChatRoomModel> createRoom({required String pakarId}) async {
    try {
      final response = await _dio.post(
        ApiEndpoints.chatRooms,
        data: {'pakar_id': pakarId, 'is_ai': false},
      );
      return ChatRoomModel.fromJson(response.data as Map<String, dynamic>);
    } on DioException catch (e) {
      throw DioClient.mapDioException(e);
    }
  }

  Future<List<ChatMessageModel>> getMessages(String roomId) async {
    try {
      final response = await _dio.get(ApiEndpoints.chatMessages(roomId));
      final list = response.data as List<dynamic>;
      return list
          .map(
            (json) => ChatMessageModel.fromJson(json as Map<String, dynamic>),
          )
          .toList();
    } on DioException catch (e) {
      throw DioClient.mapDioException(e);
    }
  }

  /// Response untuk room AI adalah BALASAN AI (bukan echo pesan kita),
  /// jadi request ini menunggu sampai AI selesai membalas. Untuk room
  /// pakar, response adalah pesan kita sendiri yang baru tersimpan.
  Future<ChatMessageModel> sendMessage({
    required String roomId,
    required String message,
  }) async {
    try {
      final response = await _dio.post(
        ApiEndpoints.chatMessages(roomId),
        data: {'message': message},
        options: Options(receiveTimeout: const Duration(seconds: 180)),
      );
      return ChatMessageModel.fromJson(response.data as Map<String, dynamic>);
    } on DioException catch (e) {
      throw DioClient.mapDioException(e);
    }
  }

  Future<ChatMessageModel> sendAttachment({
    required String roomId,
    required String filePath,
    required String fileName,
  }) async {
    try {
      final form = FormData.fromMap({
        'file': await MultipartFile.fromFile(filePath, filename: fileName),
      });
      final response = await _dio.post(
        ApiEndpoints.chatAttachments(roomId),
        data: form,
        options: Options(
          contentType: 'multipart/form-data',
          sendTimeout: const Duration(seconds: 60),
          receiveTimeout: const Duration(seconds: 120),
        ),
      );
      return ChatMessageModel.fromJson(response.data as Map<String, dynamic>);
    } on DioException catch (e) {
      throw DioClient.mapDioException(e);
    }
  }

  Future<void> closeRoom(String roomId) async {
    try {
      await _dio.patch(ApiEndpoints.chatRoomClose(roomId));
    } on DioException catch (e) {
      throw DioClient.mapDioException(e);
    }
  }

  Future<List<PakarModel>> getPakarList() async {
    try {
      final response = await _dio.get(ApiEndpoints.pakarList);
      final list = response.data as List<dynamic>;
      return list
          .map((json) => PakarModel.fromJson(json as Map<String, dynamic>))
          .toList();
    } on DioException catch (e) {
      throw DioClient.mapDioException(e);
    }
  }
}
