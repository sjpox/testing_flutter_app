import 'package:inventory_app/core/error/failure.dart';

/// The outcome of an operation that can fail in an expected way.
///
/// Use pattern matching to handle both cases:
/// ```dart
/// switch (result) {
///   case Ok(:final value): ...
///   case Err(:final failure): ...
/// }
/// ```
sealed class Result<T> {
  const Result();

  bool get isOk => this is Ok<T>;

  /// Transforms the success value, passing failures through untouched.
  Result<R> map<R>(R Function(T value) transform) => switch (this) {
    Ok<T>(:final value) => Ok(transform(value)),
    Err<T>(:final failure) => Err(failure),
  };
}

final class Ok<T> extends Result<T> {
  const Ok(this.value);
  final T value;
}

final class Err<T> extends Result<T> {
  const Err(this.failure);
  final Failure failure;
}

/// Runs [body] and converts any unexpected exception into a [StorageFailure].
///
/// Used at the data-layer boundary so infrastructure exceptions never leak
/// into the domain or presentation layers.
Future<Result<T>> guard<T>(Future<Result<T>> Function() body) async {
  try {
    return await body();
  } on Exception catch (error, stackTrace) {
    return Err(StorageFailure(cause: error, stackTrace: stackTrace));
  }
}
