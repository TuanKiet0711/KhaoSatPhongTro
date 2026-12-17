import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:khao_sat_nha_tro/modules/base/base_view.dart';
import 'package:khao_sat_nha_tro/modules/question/question_controller.dart';
import 'package:khao_sat_nha_tro/modules/question/sections/result_screen.dart';
import 'package:khao_sat_nha_tro/modules/question/sections/step_1_address.dart';
import 'package:khao_sat_nha_tro/modules/question/sections/step_2_room_info.dart';
import 'package:khao_sat_nha_tro/modules/question/sections/step_3_amenities.dart';
import 'package:khao_sat_nha_tro/modules/question/sections/step_4_review.dart';
import 'package:khao_sat_nha_tro/shared/widgets/figma_bottom_nav.dart';

class QuestionScreen extends GetView<QuestionController> {
  const QuestionScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final step = controller.currentStep.value;

      // Active tab indicator matching Figma Screens 6 (Đã gửi) and 7 (Bản nháp)
      int activeNavIndex = -1;
      if (step == 5) activeNavIndex = 2;
      if (step == 6) activeNavIndex = 1;

      Widget body;
      switch (step) {
        case 1:
          body = const Step1AddressSection();
          break;
        case 2:
          body = const Step2RoomInfoSection();
          break;
        case 3:
          body = const Step3AmenitiesSection();
          break;
        case 4:
          body = const Step4ReviewSection();
          break;
        case 5:
          body = const SurveyResultSection(isDraftSaved: false);
          break;
        case 6:
          body = const SurveyResultSection(isDraftSaved: true);
          break;
        default:
          body = const Step1AddressSection();
      }

      return BaseView(
        hasWrapper: true,
        bottomNavigationBar: FigmaBottomNav(
          currentIndex: activeNavIndex,
          onTap: controller.navigateMainTab,
        ),
        child: body,
      );
    });
  }
}
