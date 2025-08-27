import 'package:equatable/equatable.dart';

abstract class AppException extends Equatable implements Exception {
  const AppException({required this.message, this.properties = const <dynamic>[]});

  final String message;
  final List<dynamic> properties;

  @override
  List<Object> get props => [message, ...properties];

  @override
  String toString() => message;
}

class ServerException extends AppException {
  const ServerException({required super.message, super.properties});
}

class CacheException extends AppException {
  const CacheException({required super.message, super.properties});
}

class NetworkException extends AppException {
  const NetworkException({required super.message, super.properties});
}

class ValidationException extends AppException {
  const ValidationException({required super.message, super.properties});
}

class UnauthorizedException extends AppException {
  const UnauthorizedException({required super.message, super.properties});
}

class NotFoundException extends AppException {
  const NotFoundException({required super.message, super.properties});
}

class ConflictException extends AppException {
  const ConflictException({required super.message, super.properties});
}

class UnknownException extends AppException {
  const UnknownException({required super.message, super.properties});
}
