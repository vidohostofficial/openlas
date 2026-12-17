import 'package:fpdart/fpdart.dart';
import 'package:openlas/core/errors/failures.dart';

/// Result type used by repositories and use cases: Left = failure, Right = data.
typedef AppResult<T> = Either<Failure, T>;
