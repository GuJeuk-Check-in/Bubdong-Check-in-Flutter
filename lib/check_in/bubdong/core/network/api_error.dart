import 'package:dio/dio.dart';

//에러문구
String? serverErrorMessage(Object error) {
  if (error is! DioException) return null;
  final response = error.response;
  final status = response?.statusCode;
  if (status == null || status < 400 || status >= 500) return null;
  final data = response!.data;
  if (data is Map && data['message'] is String) return data['message'] as String;
  return null;
}

String errorMessage(Object error) {
  if (error is! DioException) return '알 수 없는 문제가 생겼어요';
  final serverMessage = serverErrorMessage(error);
  if(serverMessage != null) return serverMessage;
  switch (error.type) {
    case DioExceptionType.connectionTimeout:
    case DioExceptionType.sendTimeout:
    case DioExceptionType.receiveTimeout:
      return '연결이 느려 다시 시도해주세요';
    case DioExceptionType.connectionError:
      return '인터넷이 끊겼어요';
    default:
    break;
  }

  final status = error.response?.statusCode;
  if (status != null && status >= 500) return '서버에 문제가 생겼습니다 다시 시도해주세요';
  return '잠시후 다시 시도해주세요';
}