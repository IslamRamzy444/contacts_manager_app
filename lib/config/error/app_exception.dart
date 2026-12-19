import 'dart:io';

import 'package:dio/dio.dart';

abstract class AppException implements Exception {
  final String message;

  const AppException({required this.message});
}

class RemoteException extends AppException {
  /// true when the failure is caused by connectivity (no internet, DNS,
  /// timeouts) rather than by the server answering with an error.
  final bool isNetworkError;

  const RemoteException({required super.message, this.isNetworkError = false});
  factory RemoteException.fromDioError(Object e) {
    if (e is DioException) {
      switch (e.type) {
        case DioExceptionType.connectionTimeout:
          return const RemoteException(
            message: 'Connection timeout',
            isNetworkError: true,
          );
        case DioExceptionType.receiveTimeout:
          return const RemoteException(
            message: 'Receive timeout',
            isNetworkError: true,
          );
        case DioExceptionType.sendTimeout:
          return const RemoteException(
            message: 'Send timeout',
            isNetworkError: true,
          );
        case DioExceptionType.transformTimeout:
          return const RemoteException(message: 'Transform timeout');
        case DioExceptionType.badCertificate:
          return const RemoteException(message: 'Bad certificate');
        case DioExceptionType.cancel:
          return const RemoteException(message: 'Request was canceled');
        case DioExceptionType.connectionError:
          return RemoteException(
            message: 'Connection error: ${e.message}',
            isNetworkError: true,
          );
        case DioExceptionType.unknown:
          return RemoteException(
            message: 'Unexpected error: ${e.message}',
            isNetworkError: e.error is SocketException,
          );
        case DioExceptionType.badResponse:
          final data = e.response?.data;

          String serverMessage = '';
          if (data is Map) {
            serverMessage = (data['message'] ?? data['error'] ?? '').toString();
          } else if (data is String) {
            serverMessage = data.length > 200
                ? '${data.substring(0, 200)}...'
                : data;
          }

          final status = e.response?.statusCode;
          final msg = serverMessage.isNotEmpty
              ? 'Bad response ($status): $serverMessage'
              : 'Bad response ($status)';

          return RemoteException(message: msg);
      }
    }
    if (e is TypeError) {
      // غالبًا الرد جه ناقص (data = null).
      return const RemoteException(message: 'Unexpected response from server');
    }
    return RemoteException(message: 'Unexpected error: ${e.toString()}');
  }
}

class LocalException extends AppException {
  const LocalException({required super.message});
}