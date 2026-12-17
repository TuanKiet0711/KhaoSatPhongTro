import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:khao_sat_nha_tro/modules/base/base_view.dart';
import 'package:khao_sat_nha_tro/modules/khu_vuc/khu_vuc_controller.dart';
import 'package:khao_sat_nha_tro/shared/constants/app_colors.dart';
import 'package:khao_sat_nha_tro/shared/widgets/figma_button.dart';
import 'package:khao_sat_nha_tro/shared/widgets/figma_input.dart';

class KhuVucScreen extends GetView<KhuVucController> {
  const KhuVucScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BaseView(
      hasWrapper: true,
      appBarTitle: 'Khu vực khảo sát',
      onRefresh: controller.loadKhuVucs,
      child: Column(
        children: [
          Expanded(
            child: Obx(() {
              if (controller.summaries.isEmpty) {
                return ListView(
                  padding: const EdgeInsets.all(22),
                  children: const [
                    SizedBox(height: 40),
                    Center(
                      child: Text(
                        'Chưa có khu vực nào.\nBấm "+ Thêm khu vực" bên dưới để tạo mới.',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 16,
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ),
                  ],
                );
              }

              return ListView.separated(
                padding: const EdgeInsets.fromLTRB(22, 16, 22, 16),
                itemCount: controller.summaries.length,
                separatorBuilder: (_, _) => const SizedBox(height: 14),
                itemBuilder: (_, index) {
                  final item = controller.summaries[index];
                  final kv = item.khuVuc;
                  final ratio =
                      item.total == 0 ? 0.0 : item.completed / item.total;

                  return InkWell(
                    onTap: () => controller.openNhaTroList(kv),
                    borderRadius: BorderRadius.circular(16),
                    child: Container(
                      padding: const EdgeInsets.all(18),
                      decoration: BoxDecoration(
                        color: AppColors.surface,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: AppColors.borderCard),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 10,
                                  vertical: 4,
                                ),
                                decoration: BoxDecoration(
                                  color: AppColors.primaryLight,
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: Text(
                                  kv.maKhuVuc,
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w700,
                                    color: AppColors.primary,
                                    fontSize: 13,
                                  ),
                                ),
                              ),
                              const Spacer(),
                              Text(
                                '${item.completed}/${item.total} đã khảo sát',
                                style: const TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w600,
                                  color: AppColors.primary,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 10),
                          Text(
                            kv.tenKhuVuc,
                            style: const TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.w700,
                              color: AppColors.textPrimary,
                            ),
                          ),
                          if ((kv.quanHuyen ?? '').isNotEmpty) ...[
                            const SizedBox(height: 4),
                            Text(
                              '${kv.quanHuyen}${kv.tinhThanh != null ? ', ${kv.tinhThanh}' : ''}',
                              style: const TextStyle(
                                fontSize: 15,
                                color: AppColors.textSecondary,
                              ),
                            ),
                          ],
                          const SizedBox(height: 12),
                          ClipRRect(
                            borderRadius: BorderRadius.circular(4),
                            child: LinearProgressIndicator(
                              value: ratio,
                              minHeight: 7,
                              backgroundColor: AppColors.progressInactive,
                              valueColor:
                                  const AlwaysStoppedAnimation(AppColors.primary),
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              );
            }),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(22, 8, 22, 16),
            child: FigmaButton(
              label: '+   Thêm khu vực',
              height: 58,
              onPressed: () => _showAddKhuVucDialog(context),
            ),
          ),
        ],
      ),
    );
  }

  void _showAddKhuVucDialog(BuildContext context) {
    final tenCtrl = TextEditingController();
    final quanCtrl = TextEditingController();
    final tinhCtrl = TextEditingController(text: 'TP. Hồ Chí Minh');
    final errorText = ''.obs;

    Get.dialog(
      Dialog(
        backgroundColor: AppColors.surface,
        elevation: 0,
        insetPadding: const EdgeInsets.symmetric(horizontal: 22),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: const BorderSide(color: AppColors.borderCard),
        ),
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 22, 20, 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Thêm khu vực mới',
                style: TextStyle(
                  fontSize: 21,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textPrimary,
                ),
              ),
              const SizedBox(height: 16),
              FigmaInput(
                label: 'Tên khu vực / Phường xã',
                controller: tenCtrl,
                hintText: 'VD: Phường 15 - Tân Bình',
                onChanged: (_) => errorText.value = '',
              ),
              const SizedBox(height: 14),
              FigmaInput(
                label: 'Quận / Huyện',
                controller: quanCtrl,
                hintText: 'VD: Tân Bình',
              ),
              const SizedBox(height: 14),
              FigmaInput(
                label: 'Tỉnh / Thành phố',
                controller: tinhCtrl,
                hintText: 'VD: TP. Hồ Chí Minh',
              ),
              Obx(() {
                if (errorText.value.isEmpty) return const SizedBox(height: 18);
                return Padding(
                  padding: const EdgeInsets.only(top: 10, bottom: 14),
                  child: Text(
                    errorText.value,
                    style: const TextStyle(
                      color: AppColors.error,
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                );
              }),
              Row(
                children: [
                  Expanded(
                    child: SizedBox(
                      height: 50,
                      child: OutlinedButton(
                        onPressed: () => Get.back(),
                        style: OutlinedButton.styleFrom(
                          side: const BorderSide(
                            color: AppColors.borderInput,
                            width: 1.2,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                        ),
                        child: const Text(
                          'Hủy',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                            color: AppColors.textPrimary,
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: SizedBox(
                      height: 50,
                      child: ElevatedButton(
                        onPressed: () async {
                          if (tenCtrl.text.trim().isEmpty) {
                            errorText.value = 'Vui lòng nhập tên khu vực.';
                            return;
                          }
                          Get.back();
                          await controller.addKhuVuc(
                            tenKhuVuc: tenCtrl.text,
                            quanHuyen: quanCtrl.text,
                            tinhThanh: tinhCtrl.text,
                          );
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.primary,
                          foregroundColor: Colors.white,
                          elevation: 0,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                        ),
                        child: const Text(
                          'Lưu khu vực',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
