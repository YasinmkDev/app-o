import 'package:dio/dio.dart';
import 'package:equatable/equatable.dart';
import '../../constants.dart';

enum ServerExceptionType {
  requestCancelled,
  badCertificate,
  unauthorisedRequest,
  connectionError,
  badRequest,
  notFound,
  requestTimeout,
  sendTimeout,
  recieveTimeout,
  conflict,
  internalServerError,
  notImplemented,
  serviceUnavailable,
  SocketException,
  formatException,
  unableToProcess,
  defaultError,
  unexpectedError,
}

class ServerException extends Equatable implements Exception {
  final String name, message;
  final int? statusCode;
  final ServerExceptionType exceptionType;

  ServerException._({
    required this.message,
    this.exceptionType = ServerExceptionType.unexpectedError,
    int? statusCode,
  })  : statusCode = statusCode ?? 500,
        name = exceptionType.name;

  factory ServerException(dynamic error) {
    if (error is DioException) {
      final res = error.response;
      final code = res?.statusCode;
      switch (error.type) {
        case DioExceptionType.cancel:
          return ServerException._(
            exceptionType: ServerExceptionType.requestCancelled,
            statusCode: code,
            message: 'Request cancelled $baseUrl $res',
          );
        case DioExceptionType.connectionTimeout:
          return ServerException._(
            exceptionType: ServerExceptionType.requestTimeout,
            statusCode: code,
            message: 'Connection timeout $baseUrl $res',
          );
        case DioExceptionType.receiveTimeout:
          return ServerException._(
            exceptionType: ServerExceptionType.recieveTimeout,
            statusCode: code,
            message: 'Receive timeout $baseUrl $res',
          );
        case DioExceptionType.sendTimeout:
          return ServerException._(
            exceptionType: ServerExceptionType.sendTimeout,
            statusCode: code,
            message: 'Send timeout $baseUrl $res',
          );
        case DioExceptionType.connectionError:
          return ServerException._(
            exceptionType: ServerExceptionType.connectionError,
            statusCode: code,
            message: 'Connection error $baseUrl $res',
          );
        case DioExceptionType.badCertificate:
          return ServerException._(
            exceptionType: ServerExceptionType.badCertificate,
            statusCode: code,
            message: 'Bad certificate $res',
          );
        case DioExceptionType.unknown:
          final msg = error.error?.toString() ?? 'Unknown';
          if (msg.contains(ServerExceptionType.SocketException.name)) {
            return ServerException._(
              exceptionType: ServerExceptionType.connectionError,
              statusCode: code,
              message: 'Verify your internet connection $baseUrl $res',
            );
          }
          return ServerException._(
            exceptionType: ServerExceptionType.unexpectedError,
            statusCode: code,
            message: 'Unexpected error $baseUrl $res',
          );
        case DioExceptionType.badResponse:
          switch (code) {
            case 400:
              return ServerException._(
                exceptionType: ServerExceptionType.badRequest,
                statusCode: code,
                message: 'Bad request. $res',
              );
            case 401:
              return ServerException._(
                exceptionType: ServerExceptionType.unauthorisedRequest,
                statusCode: code,
                message: 'Authentication failure $baseUrl $res',
              );
            case 403:
              return ServerException._(
                exceptionType: ServerExceptionType.unauthorisedRequest,
                statusCode: code,
                message: 'User not authorized $res',
              );
            case 404:
              return ServerException._(
                exceptionType: ServerExceptionType.notFound,
                statusCode: code,
                message: 'Resource does not exist $res',
              );
            case 405:
              return ServerException._(
                exceptionType: ServerExceptionType.unauthorisedRequest,
                statusCode: code,
                message: 'Operation not allowed $res',
              );
            case 415:
              return ServerException._(
                exceptionType: ServerExceptionType.notImplemented,
                statusCode: code,
                message: 'Unsupported media type $res',
              );
            case 422:
              return ServerException._(
                exceptionType: ServerExceptionType.unableToProcess,
                statusCode: code,
                message: 'Validation failure $res',
              );
            case 409:
              final body409 = res?.data;
              String conflictMsg = 'Conflict';
              if (body409 is Map) {
                conflictMsg = (body409['message'] ??
                        body409['title'] ??
                        body409['detail'] ??
                        'Conflict')
                    .toString();
              } else if (body409 is String && body409.isNotEmpty) {
                conflictMsg = body409;
              }
              return ServerException._(
                exceptionType: ServerExceptionType.conflict,
                statusCode: code,
                message: conflictMsg,
              );
            case 429:
              return ServerException._(
                exceptionType: ServerExceptionType.conflict,
                statusCode: code,
                message: 'Too many requests $baseUrl $res',
              );
            case 500:
              return ServerException._(
                exceptionType: ServerExceptionType.internalServerError,
                statusCode: code,
                message: 'Internal server error $baseUrl $res',
              );
            case 503:
              return ServerException._(
                exceptionType: ServerExceptionType.serviceUnavailable,
                statusCode: code,
                message: 'Service unavailable $baseUrl $res',
              );
            default:
              return ServerException._(
                exceptionType: ServerExceptionType.unexpectedError,
                statusCode: code,
                message: 'Unexpected error $baseUrl $res',
              );
          }
      }
    }

    // Non-Dio exceptions
    return ServerException._(
      exceptionType: ServerExceptionType.unexpectedError,
      message: 'Unexpected error $baseUrl',
    );
  }

  @override
  List<Object?> get props => [name, statusCode, exceptionType, message];
}
