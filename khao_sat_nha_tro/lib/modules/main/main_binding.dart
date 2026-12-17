import 'package:get/get.dart';
import 'package:khao_sat_nha_tro/api/api_repository.dart';
import 'package:khao_sat_nha_tro/modules/drafts/drafts_controller.dart';
import 'package:khao_sat_nha_tro/modules/home/home_controller.dart';
import 'package:khao_sat_nha_tro/modules/main/main_controller.dart';
import 'package:khao_sat_nha_tro/modules/sent/sent_controller.dart';

class MainBinding implements Bindings {
  @override
  void dependencies() {
    Get.lazyPut<MainController>(() => MainController());
    Get.lazyPut<HomeController>(
      () => HomeController(apiRepository: Get.find<ApiRepository>()),
    );
    Get.lazyPut<DraftsController>(() => DraftsController());
    Get.lazyPut<SentController>(
      () => SentController(apiRepository: Get.find<ApiRepository>()),
    );
  }
}
