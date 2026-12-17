import 'package:get/get.dart';
import 'package:khao_sat_nha_tro/modules/auth/login_binding.dart';
import 'package:khao_sat_nha_tro/modules/auth/login_screen.dart';
import 'package:khao_sat_nha_tro/modules/khu_vuc/khu_vuc_controller.dart';
import 'package:khao_sat_nha_tro/modules/khu_vuc/khu_vuc_screen.dart';
import 'package:khao_sat_nha_tro/modules/main/main_binding.dart';
import 'package:khao_sat_nha_tro/modules/main/main_screen.dart';
import 'package:khao_sat_nha_tro/modules/nha_tro/nha_tro_controller.dart';
import 'package:khao_sat_nha_tro/modules/nha_tro/nha_tro_screen.dart';
import 'package:khao_sat_nha_tro/modules/nha_tro_status/nha_tro_status_controller.dart';
import 'package:khao_sat_nha_tro/modules/nha_tro_status/nha_tro_status_screen.dart';
import 'package:khao_sat_nha_tro/modules/question/question_binding.dart';
import 'package:khao_sat_nha_tro/modules/question/question_screen.dart';
import 'package:khao_sat_nha_tro/modules/send_data/send_data_controller.dart';
import 'package:khao_sat_nha_tro/modules/send_data/send_data_screen.dart';
import 'package:khao_sat_nha_tro/modules/setting/setting_controller.dart';
import 'package:khao_sat_nha_tro/modules/setting/setting_screen.dart';

part 'app_routes.dart';

class AppPages {
  AppPages._();

  static final routes = <GetPage>[
    GetPage(
      name: Routes.LOGIN,
      page: () => const LoginScreen(),
      binding: LoginBinding(),
    ),
    GetPage(
      name: Routes.MAIN,
      page: () => const MainScreen(),
      binding: MainBinding(),
    ),
    GetPage(
      name: Routes.KHU_VUC,
      page: () => const KhuVucScreen(),
      binding: KhuVucBinding(),
    ),
    GetPage(
      name: Routes.NHA_TRO,
      page: () => const NhaTroScreen(),
      binding: NhaTroBinding(),
    ),
    GetPage(
      name: Routes.NHA_TRO_STATUS,
      page: () => const NhaTroStatusScreen(),
      binding: NhaTroStatusBinding(),
    ),
    GetPage(
      name: Routes.QUESTION,
      page: () => const QuestionScreen(),
      binding: QuestionBinding(),
    ),
    GetPage(
      name: Routes.SEND_DATA,
      page: () => const SendDataScreen(),
      binding: SendDataBinding(),
    ),
    GetPage(
      name: Routes.SETTING,
      page: () => const SettingScreen(),
      binding: SettingBinding(),
    ),
  ];
}
