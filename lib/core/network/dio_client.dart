import 'dart:ui';

import 'package:dio/dio.dart';
import '../errors/app_exception.dart';
import '../router/app_router.dart';
import '../storage/secure_storage_service.dart';
import '../utils/app_logger.dart';
import '../utils/app_messenger.dart';
import 'api_endpoints.dart';

/// Factory untuk instance [Dio] yang sudah dikonfigurasi:
/// - base URL & timeout
/// - interceptor untuk menyisipkan Bearer token otomatis
/// - interceptor logging (lewat AppLogger, bukan print())
/// - interceptor auto-logout: kalau server balas 401 di luar proses
///   login/register (artinya token tersimpan sudah invalid/kadaluarsa),
///   sesi dihapus & user dilempar paksa ke halaman Login.
///
/// Repository TIDAK boleh membuat Dio() sendiri-sendiri, selalu pakai
/// instance yang disediakan lewat providers agar konfigurasi konsisten.
class DioClient {
  final SecureStorageService _secureStorageService;
  late final Dio dio;

  DioClient(this._secureStorageService) {
    dio = Dio(
      BaseOptions(
        baseUrl: ApiEndpoints.baseUrl,
        connectTimeout: const Duration(seconds: 15),
        receiveTimeout: const Duration(seconds: 15),
        headers: {'Content-Type': 'application/json'},
      ),
    );

    dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) async {
          final token = await _secureStorageService.getAccessToken();
          if (token != null && token.isNotEmpty) {
            options.headers['Authorization'] = 'Bearer $token';
          }
          AppLogger.d('REQUEST[${options.method}] -> ${options.uri}');
          return handler.next(options);
        },
        onResponse: (response, handler) {
          AppLogger.d(
            'RESPONSE[${response.statusCode}] <- ${response.requestOptions.uri}',
          );
          return handler.next(response);
        },
        onError: (error, handler) async {
          AppLogger.e(
            'ERROR[${error.response?.statusCode}] <- ${error.requestOptions.uri}',
            error,
          );

          final statusCode = error.response?.statusCode;
          final path = error.requestOptions.path;

          // 401 di endpoint login/register = kredensial salah, BUKAN
          // sesi habis. Jangan dianggap auto-logout.
          final isAuthEndpoint =
              path == ApiEndpoints.login || path == ApiEndpoints.register;

          if (statusCode == 401 && !isAuthEndpoint) {
            await _secureStorageService.clearSession();
            // AppRouter.router bersifat static & global, jadi bisa
            // dipanggil langsung dari sini tanpa butuh BuildContext.
            showGlobalSnackBar(
              'Sesi Anda telah berakhir, silakan masuk kembali.',
              backgroundColor: const Color(
                0xFFE53935,
              ), // atau pakai AppColors.error
            );
            AppRouter.router.go(AppRouter.login);
          }

          return handler.next(error);
        },
      ),
    );
  }

  /// Mengubah [DioException] mentah menjadi [AppException] yang punya
  /// pesan siap tampil ke user. Dipanggil dari setiap remote datasource
  /// di dalam blok try-catch.
  static AppException mapDioException(DioException e) {
    switch (e.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
      case DioExceptionType.connectionError:
        return const NetworkException();
      case DioExceptionType.badResponse:
        final statusCode = e.response?.statusCode;
        final data = e.response?.data;
        final message = (data is Map && data['detail'] != null)
            ? data['detail'].toString()
            : 'Terjadi kesalahan pada server.';

        if (statusCode == 401) {
          return UnauthorizedException(message);
        }
        return ServerException(message, statusCode: statusCode);
      case DioExceptionType.cancel:
        return const UnknownException('Permintaan dibatalkan.');
      default:
        return const NetworkException();
    }
  }
}
