/// Base type for all expected errors in the app (domain layer).
sealed class Failure {
  const Failure(this.message);

  final String message;
}

final class NetworkFailure extends Failure {
  const NetworkFailure([super.message = 'Network error']);
}

final class ServerFailure extends Failure {
  const ServerFailure([super.message = 'Server error']);
}

final class CacheFailure extends Failure {
  const CacheFailure([super.message = 'Local storage error']);
}

final class AuthFailure extends Failure {
  const AuthFailure([super.message = 'Authentication error']);
}

final class ValidationFailure extends Failure {
  const ValidationFailure([super.message = 'Invalid data']);
}

final class UnknownFailure extends Failure {
  const UnknownFailure([super.message = 'Something went wrong']);
}
