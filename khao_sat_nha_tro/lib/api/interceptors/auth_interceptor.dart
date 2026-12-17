import 'package:dio/dio.dart';
import 'package:khao_sat_nha_tro/api/api_constants.dart';
import 'package:khao_sat_nha_tro/shared/utils/storage_helper.dart';

class AuthInterceptor extends Interceptor {
  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    // Allow dynamic server URL switching from Setting screen
    options.baseUrl = ApiConstants.baseUrl;

    final token = StorageHelper.token;
    if (token.isNotEmpty) {
      options.headers['Authorization'] = 'Bearer $token';
    }
    options.headers['Accept'] = 'application/json';
    super.onRequest(options, handler);
  }
}
