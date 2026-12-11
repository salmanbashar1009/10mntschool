import 'package:freezed_annotation/freezed_annotation.dart';

part 'failure.freezed.dart';

/// Typed domain failure hierarchy. Raw exceptions must never reach the UI.
@freezed
sealed class Failure with _$Failure {
  const factory Failure.network() = NetworkFailure;
  const factory Failure.server() = ServerFailure;
  const factory Failure.cache() = CacheFailure;
}
