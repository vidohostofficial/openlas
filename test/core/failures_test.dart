import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:openlas/core/errors/app_result.dart';
import 'package:openlas/core/errors/failures.dart';

void main() {
  test('failures keep their message', () {
    expect(const ServerFailure('boom').message, 'boom');
    expect(const NetworkFailure().message, 'Network error');
  });

  test('AppResult holds data on the right and failure on the left', () {
    const AppResult<int> ok = Right(5);
    const AppResult<int> bad = Left(CacheFailure());

    expect(ok, isA<Right<Failure, int>>());
    expect(bad, isA<Left<Failure, int>>());
  });
}
