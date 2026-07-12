/// Exception dasar untuk seluruh error yang berasal dari layer data
/// (network, server, parsing, dsb).
///
/// Dipakai supaya presentation layer (UI) tidak perlu tahu detail Dio,
/// cukup tangkap [AppException] dan tampilkan `message`-nya.
sealed class AppException implements Exception {
  final String message;

  const AppException(this.message);

  @override
  String toString() => message;
}

/// Tidak ada koneksi internet / request timeout.
class NetworkException extends AppException {
  const NetworkException([
    super.message =
        'Tidak dapat terhubung ke server. Periksa koneksi internet Anda.',
  ]);
}

/// Server merespon dengan error (4xx / 5xx) beserta pesan dari backend.
class ServerException extends AppException {
  final int? statusCode;

  const ServerException(super.message, {this.statusCode});
}

/// Token tidak valid / kadaluarsa (401).
class UnauthorizedException extends AppException {
  const UnauthorizedException([
    super.message = 'Sesi Anda telah berakhir, silakan masuk kembali.',
  ]);
}

/// Error yang tidak terduga (parsing, null, dsb).
class UnknownException extends AppException {
  const UnknownException([
    super.message = 'Terjadi kesalahan yang tidak diketahui.',
  ]);
}
