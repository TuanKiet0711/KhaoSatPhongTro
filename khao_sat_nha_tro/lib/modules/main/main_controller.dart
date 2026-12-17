import 'package:get/get.dart';
import 'package:khao_sat_nha_tro/modules/base/base_controller.dart';
import 'package:khao_sat_nha_tro/modules/drafts/drafts_controller.dart';
import 'package:khao_sat_nha_tro/modules/home/home_controller.dart';
import 'package:khao_sat_nha_tro/modules/sent/sent_controller.dart';

class MainController extends BaseController {
  final currentIndex = 0.obs;

  @override
  void onInit() {
    super.onInit();
    final args = Get.arguments;
    if (args is Map && args['tab'] is int) {
      currentIndex.value = (args['tab'] as int).clamp(0, 2);
    }
  }

  void changeTab(int index) {
    currentIndex.value = index;
    if (index == 0 && Get.isRegistered<HomeController>()) {
      Get.find<HomeController>().loadLocalData();
    } else if (index == 1 && Get.isRegistered<DraftsController>()) {
      Get.find<DraftsController>().loadDrafts();
    } else if (index == 2 && Get.isRegistered<SentController>()) {
      Get.find<SentController>().loadLocalSent();
    }
  }
}
