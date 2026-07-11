/// State generik untuk merepresentasikan hasil sebuah request/aksi:
/// Initial -> Loading -> Success(data) atau Failure(message).
///
/// Reusable di seluruh fitur (auth, dashboard, dll) supaya setiap
/// notifier tidak perlu bikin sealed class state dari nol tiap kali.
/// Ini juga yang memastikan setiap error di aplikasi punya
/// Loading / Empty / Error / Success state sesuai aturan CLAUDE.md.
sealed class RequestState<T> {
  const RequestState();
}

class RequestInitial<T> extends RequestState<T> {
  const RequestInitial();
}

class RequestLoading<T> extends RequestState<T> {
  const RequestLoading();
}

class RequestSuccess<T> extends RequestState<T> {
  final T data;
  const RequestSuccess(this.data);
}

class RequestFailure<T> extends RequestState<T> {
  final String message;
  const RequestFailure(this.message);
}
