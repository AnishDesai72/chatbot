/// Result is a sealed class that represents either a Success containing a value of type T,
/// or a Failure containing an error of type E.
/// This prevents raw exceptions from leaking to the UI layer.
sealed class Result<T, E> {
  const Result();

  /// Returns true if this is a Success instance.
  bool get isSuccess => this is Success<T, E>;

  /// Returns true if this is a Failure instance.
  bool get isFailure => this is Failure<T, E>;

  /// Returns the success value, or null if it's a failure.
  T? get valueOrNull => this is Success<T, E> ? (this as Success<T, E>).value : null;

  /// Returns the failure error, or null if it's a success.
  E? get errorOrNull => this is Failure<T, E> ? (this as Failure<T, E>).error : null;
}

/// Success represents a successful operation carrying the returned result [value].
class Success<T, E> extends Result<T, E> {
  final T value;
  const Success(this.value);
}

/// Failure represents a failed operation carrying the returned [error] details.
class Failure<T, E> extends Result<T, E> {
  final E error;
  const Failure(this.error);
}
