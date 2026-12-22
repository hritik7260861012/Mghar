import '../errors/app_exception.dart';

/// Small, explicit async state container used by feature controllers.
sealed class AsyncState<T> {
  const AsyncState();

  bool get isLoading => this is AsyncLoading<T>;
  T? get valueOrNull =>
      this is AsyncData<T> ? (this as AsyncData<T>).value : null;
  AppException? get errorOrNull =>
      this is AsyncError<T> ? (this as AsyncError<T>).error : null;
}

class AsyncIdle<T> extends AsyncState<T> {
  const AsyncIdle();
}

class AsyncLoading<T> extends AsyncState<T> {
  const AsyncLoading();
}

class AsyncData<T> extends AsyncState<T> {
  const AsyncData(this.value);

  final T value;
}

class AsyncError<T> extends AsyncState<T> {
  const AsyncError(this.error);

  final AppException error;
}
