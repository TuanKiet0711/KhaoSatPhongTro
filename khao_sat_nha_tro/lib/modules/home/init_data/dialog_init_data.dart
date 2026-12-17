import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:khao_sat_nha_tro/api/api_repository.dart';
import 'package:khao_sat_nha_tro/modules/base/base_controller.dart';
import 'package:khao_sat_nha_tro/modules/base/base_provider.dart';
import 'package:khao_sat_nha_tro/shared/constants/app_colors.dart';
import 'package:khao_sat_nha_tro/shared/utils/storage_helper.dart';
import 'package:khao_sat_nha_tro/shared/widgets/figma_button.dart';

class InitDataController extends BaseController with BaseDbProvider {
  final ApiRepository apiRepository;
  final VoidCallback onCompleted;

  InitDataController({
    required this.apiRepository,
    required this.onCompleted,
  });

  final statusText = 'Đang tải dữ liệu phân công...'.obs;
  final progress = 0.1.obs;
  final isDone = false.obs;
  final isDownloading = true.obs;
  final errorText = ''.obs;

  @override
  void onInit() {
    super.onInit();
    startDownload();
  }

  Future<void> startDownload() async {
    try {
      isDownloading.value = true;
      isDone.value = false;
      errorText.value = '';
      progress.value = 0.2;
      statusText.value = 'Đang tải danh sách khu vực...';

      final kvRes = await apiRepository.fetchKhuVucs();
      if (!kvRes.isSuccess) {
        errorText.value = kvRes.message;
        isDownloading.value = false;
        return;
      }

      progress.value = 0.5;
      statusText.value = 'Đang tải danh sách nhà trọ...';
      final ntRes = await apiRepository.fetchNhaTros();
      if (!ntRes.isSuccess) {
        errorText.value = ntRes.message;
        isDownloading.value = false;
        return;
      }

      progress.value = 0.75;
      statusText.value = 'Đang tải phiếu khảo sát hiện có...';
      final pksRes = await apiRepository.fetchPhieuKhaoSats();

      progress.value = 0.9;
      statusText.value = 'Đang lưu dữ liệu ngoại tuyến...';

      if (kvRes.data != null) {
        await khuVucProvider.insertBatch(kvRes.data!);
      }
      if (ntRes.data != null) {
        // Không ghi đè các phiếu offline chưa đồng bộ cục bộ
        final pendingLocal = await nhaTroProvider.getPendingSync();
        final pendingCodes = pendingLocal.map((e) => e.maNhaTro).toSet();
        final toSave = ntRes.data!
            .where((item) => !pendingCodes.contains(item.maNhaTro))
            .toList();
        await nhaTroProvider.insertBatch(toSave);
      }
      if (pksRes.isSuccess && pksRes.data != null) {
        for (final p in pksRes.data!) {
          await phieuKsProvider.upsert(p);
        }
      }

      await StorageHelper.setDbInitialized(true);
      progress.value = 1.0;
      statusText.value =
          'Đã cập nhật ${kvRes.data?.length ?? 0} khu vực và ${ntRes.data?.length ?? 0} nhà trọ.';
      isDone.value = true;
      isDownloading.value = false;

      onCompleted();
      await Future.delayed(const Duration(milliseconds: 550));
      if (Get.isDialogOpen ?? false) {
        Get.back();
      }
    } catch (e) {
      errorText.value = 'Không thể tải dữ liệu: $e';
      isDownloading.value = false;
    }
  }
}

class DialogInitData extends StatelessWidget {
  const DialogInitData({super.key});

  static Future<void> show({required VoidCallback onCompleted}) async {
    if (Get.isRegistered<InitDataController>()) {
      Get.delete<InitDataController>();
    }
    Get.put(
      InitDataController(
        apiRepository: Get.find<ApiRepository>(),
        onCompleted: onCompleted,
      ),
    );
    await Get.dialog(
      const DialogInitData(),
      barrierDismissible: false,
    );
    if (Get.isRegistered<InitDataController>()) {
      Get.delete<InitDataController>();
    }
  }

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<InitDataController>();

    return Dialog(
      backgroundColor: AppColors.surface,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
      child: Padding(
        padding: const EdgeInsets.all(22),
        child: Obx(
          () => Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      color: AppColors.primaryLight,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Icon(
                      controller.isDone.value
                          ? Icons.check_circle_outline_rounded
                          : Icons.cloud_download_outlined,
                      color: AppColors.primary,
                    ),
                  ),
                  const SizedBox(width: 12),
                  const Expanded(
                    child: Text(
                      'Cập nhật dữ liệu',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.w700,
                        color: AppColors.textPrimary,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Text(
                controller.statusText.value,
                style: const TextStyle(
                  fontSize: 15,
                  color: AppColors.textSecondary,
                ),
              ),
              const SizedBox(height: 14),
              ClipRRect(
                borderRadius: BorderRadius.circular(6),
                child: LinearProgressIndicator(
                  value: controller.progress.value,
                  minHeight: 8,
                  backgroundColor: AppColors.progressInactive,
                  valueColor: const AlwaysStoppedAnimation(AppColors.primary),
                ),
              ),
              if (controller.errorText.value.isNotEmpty) ...[
                const SizedBox(height: 14),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: AppColors.errorSoft,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Text(
                    controller.errorText.value,
                    style: const TextStyle(color: AppColors.error, fontSize: 13),
                  ),
                ),
                const SizedBox(height: 16),
                FigmaButton(
                  label: 'Thử lại',
                  height: 48,
                  onPressed: controller.startDownload,
                ),
                const SizedBox(height: 6),
                Center(
                  child: TextButton(
                    onPressed: () => Get.back(),
                    child: const Text(
                      'Đóng',
                      style: TextStyle(color: AppColors.textSecondary),
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
