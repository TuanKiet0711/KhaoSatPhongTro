import 'package:dio/dio.dart';
import 'package:khao_sat_nha_tro/api/dio_client.dart';

class ApiProvider {
  final DioClient dioClient;

  ApiProvider(this.dioClient);

  Future<Response> get(
    String path, {
    Map<String, dynamic>? queryParameters,
  }) async {
    return await dioClient.dio.get(path, queryParameters: queryParameters);
  }

  Future<Response> post(
    String path, {
    dynamic data,
    Map<String, dynamic>? queryParameters,
  }) async {
    return await dioClient.dio.post(
      path,
      data: data,
      queryParameters: queryParameters,
    );
  }
}
