import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:khao_sat_nha_tro/modules/drafts/drafts_screen.dart';
import 'package:khao_sat_nha_tro/modules/home/home_controller.dart';
import 'package:khao_sat_nha_tro/modules/home/home_screen.dart';
import 'package:khao_sat_nha_tro/modules/main/main_controller.dart';
import 'package:khao_sat_nha_tro/modules/sent/sent_screen.dart';
import 'package:khao_sat_nha_tro/shared/constants/app_colors.dart';
import 'package:khao_sat_nha_tro/shared/widgets/figma_bottom_nav.dart';

class MainScreen extends GetView<MainController> {
  const MainScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final homeController = Get.find<HomeController>();

    return Obx(
      () => Scaffold(
        backgroundColor: AppColors.background,
        body: IndexedStack(
          index: controller.currentIndex.value,
          children: const [
            HomeScreen(),
            DraftsScreen(),
            SentScreen(),
          ],
        ),
        bottomNavigationBar: FigmaBottomNav(
          currentIndex: controller.currentIndex.value,
          onTap: controller.changeTab,
          draftBadgeCount: homeController.drafts.length,
          pendingSyncCount: homeController.pendingSyncCount.value,
        ),
      ),
    );
  }
}
