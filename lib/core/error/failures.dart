import 'package:equatable/equatable.dart';

abstract class Failure extends Equatable {
  const Failure({required this.message, this.properties = const <dynamic>[]});

  final String message;
  final List<dynamic> properties;

  @override
  List<Object> get props => [message, ...properties];
}

// General failures
class ServerFailure extends Failure {
  const ServerFailure({required super.message, super.properties});
}

class CacheFailure extends Failure {
  const CacheFailure({required super.message, super.properties});
}

class NetworkFailure extends Failure {
  const NetworkFailure({required super.message, super.properties});
}

class ValidationFailure extends Failure {
  const ValidationFailure({required super.message, super.properties});
}

class UnauthorizedFailure extends Failure {
  const UnauthorizedFailure({required super.message, super.properties});
}

class NotFoundFailure extends Failure {
  const NotFoundFailure({required super.message, super.properties});
}

class ConflictFailure extends Failure {
  const ConflictFailure({required super.message, super.properties});
}

class UnknownFailure extends Failure {
  const UnknownFailure({required super.message, super.properties});
}
