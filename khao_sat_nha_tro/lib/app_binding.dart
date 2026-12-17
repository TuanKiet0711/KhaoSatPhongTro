import 'package:get/get.dart';
import 'package:khao_sat_nha_tro/api/api_constants.dart';
import 'package:khao_sat_nha_tro/api/api_provider.dart';
import 'package:khao_sat_nha_tro/api/api_repository.dart';
import 'package:khao_sat_nha_tro/api/dio_client.dart';

/// Global permanent DI theo chuẩn flutter-getx-offline-architecture
class AppBinding implements Bindings {
  @override
  void dependencies() {
    Get.put<ApiProvider>(
      ApiProvider(DioClient(ApiConstants.baseUrl)),
      permanent: true,
    );
    Get.put<ApiRepository>(
      ApiRepository(apiProvider: Get.find<ApiProvider>()),
      permanent: true,
    );
  }
}
