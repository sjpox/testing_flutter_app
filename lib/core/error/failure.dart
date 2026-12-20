/// Expected, recoverable errors that cross layer boundaries.
///
/// Repositories and use cases return these inside a `Result` instead of
/// throwing, so the UI is forced to handle every failure explicitly.
sealed class Failure {
  const Failure(this.message);

  /// A user-facing description of what went wrong.
  final String message;

  @override
  String toString() => message;
}

/// Input did not satisfy a business rule (empty name, negative threshold…).
final class ValidationFailure extends Failure {
  const ValidationFailure(super.message);
}

/// The requested record does not exist (anymore).
final class NotFoundFailure extends Failure {
  const NotFoundFailure([super.message = 'The record could not be found.']);
}

/// A unique value (SKU, category name) is already taken.
final class DuplicateFailure extends Failure {
  const DuplicateFailure(super.message);
}

/// A stock change would make the quantity negative.
final class InsufficientStockFailure extends Failure {
  const InsufficientStockFailure([
    super.message = 'There is not enough stock for this change.',
  ]);
}

/// Unexpected storage error. [cause] keeps the original error for logging.
final class StorageFailure extends Failure {
  const StorageFailure({
    this.cause,
    this.stackTrace,
    String message = 'Something went wrong while saving. Please try again.',
  }) : super(message);

  final Object? cause;
  final StackTrace? stackTrace;
}
