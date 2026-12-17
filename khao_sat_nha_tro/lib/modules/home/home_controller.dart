import 'package:get/get.dart';
import 'package:khao_sat_nha_tro/api/api_repository.dart';
import 'package:khao_sat_nha_tro/models/table/nha_tro_table.dart';
import 'package:khao_sat_nha_tro/modules/base/base_controller.dart';
import 'package:khao_sat_nha_tro/modules/base/base_provider.dart';
import 'package:khao_sat_nha_tro/modules/drafts/drafts_controller.dart';
import 'package:khao_sat_nha_tro/modules/main/main_controller.dart';
import 'package:khao_sat_nha_tro/modules/sent/sent_controller.dart';
import 'package:khao_sat_nha_tro/routes/app_pages.dart';
import 'package:khao_sat_nha_tro/shared/utils/storage_helper.dart';

class HomeController extends BaseController with BaseDbProvider {
  final ApiRepository apiRepository;

  HomeController({required this.apiRepository});

  static const int maxHomeDrafts = 2;
  static const int maxHomeRecentSent = 3;

  final drafts = <NhaTroTable>[].obs;
  final recentSent = <NhaTroTable>[].obs;
  final allNhaTros = <NhaTroTable>[].obs;
  final areaNameMap = <String, String>{}.obs;
  final pendingSyncCount = 0.obs;
  final khuVucCount = 0.obs;
  final showProgressChart = false.obs;
  final isDownloading = false.obs;

  int get totalCount => allNhaTros.length;
  int get completedCount => allNhaTros.where((e) => e.isCompleted == 1).length;
  int get inProgressCount =>
      allNhaTros.where((e) => e.trangThaiKs == 1 && e.isCompleted == 0).length;
  int get pendingCount =>
      allNhaTros.where((e) => e.trangThaiKs == 0 && e.isCompleted == 0).length;

  List<NhaTroTable> get previewDrafts => drafts.take(maxHomeDrafts).toList();
  List<NhaTroTable> get previewRecentSent =>
      recentSent.take(maxHomeRecentSent).toList();

  String areaLabel(String maKhuVuc) => areaNameMap[maKhuVuc] ?? maKhuVuc;

  @override
  void onInit() {
    super.onInit();
    _initAndLoad();
  }

  Future<void> _initAndLoad() async {
    await loadLocalData();
    await syncFromServer();
  }

  Future<void> loadLocalData() async {
    try {
      final all = await nhaTroProvider.getAll();
      final draftList = await nhaTroProvider.getDrafts();
      final completedList = await nhaTroProvider.getCompleted();
      final pendingSync = await nhaTroProvider.getPendingSync();
      final areas = await khuVucProvider.getAll();

      areaNameMap.value = {
        for (final kv in areas) kv.maKhuVuc: kv.tenKhuVuc,
      };
      allNhaTros.value = all;
      drafts.value = draftList;
      recentSent.value = completedList;
      pendingSyncCount.value = pendingSync.length;
      khuVucCount.value = areas.length;

      if (Get.isRegistered<DraftsController>()) {
        Get.find<DraftsController>().loadDrafts();
      }
      if (Get.isRegistered<SentController>()) {
        Get.find<SentController>().loadLocalSent();
      }
    } catch (e) {
      showError('Lỗi đọc dữ liệu cục bộ', e.toString());
    }
  }

  Future<void> syncFromServer() async {
    if (isDownloading.value) return;
    isDownloading.value = true;
    try {
      final kvRes = await apiRepository.fetchKhuVucs();
      if (!kvRes.isSuccess) return;

      final ntRes = await apiRepository.fetchNhaTros();
      if (!ntRes.isSuccess) return;

      final pksRes = await apiRepository.fetchPhieuKhaoSats();

      if (kvRes.data != null) {
        await khuVucProvider.insertBatch(kvRes.data!);
      }
      if (ntRes.data != null) {
        final localPending = await nhaTroProvider.getPendingSync();
        final localDrafts = await nhaTroProvider.getDrafts();
        final protectedCodes = {
          ...localPending.map((e) => e.maNhaTro),
          ...localDrafts.map((e) => e.maNhaTro),
        };
        final toSave = ntRes.data!
            .where((item) => !protectedCodes.contains(item.maNhaTro))
            .toList();
        await nhaTroProvider.insertBatch(toSave);
      }
      if (pksRes.isSuccess && pksRes.data != null) {
        for (final p in pksRes.data!) {
          await phieuKsProvider.upsert(p);
        }
      }

      await StorageHelper.setDbInitialized(true);
      await loadLocalData();
    } catch (e) {
      showError('Lỗi cập nhật', e.toString());
    } finally {
      isDownloading.value = false;
    }
  }

  Future<void> refreshHome() async {
    await syncFromServer();
    await loadLocalData();
  }

  void goToTab(int tabIndex) {
    if (Get.isRegistered<MainController>()) {
      Get.find<MainController>().changeTab(tabIndex);
    }
  }

  Future<void> createNewSurvey() async {
    await Get.toNamed(Routes.QUESTION, arguments: {'mode': 'new'});
    await loadLocalData();
  }

  Future<void> resumeDraft(NhaTroTable nhaTro) async {
    await Get.toNamed(
      Routes.QUESTION,
      arguments: {
        'mode': 'edit',
        'maNhaTro': nhaTro.maNhaTro,
        'initialStep': nhaTro.buocHienTai.clamp(1, 4),
      },
    );
    await loadLocalData();
  }

  Future<void> openReviewSurvey(NhaTroTable nhaTro) async {
    await Get.toNamed(
      Routes.QUESTION,
      arguments: {
        'mode': 'edit',
        'maNhaTro': nhaTro.maNhaTro,
        'initialStep': 4,
      },
    );
    await loadLocalData();
  }

  Future<void> openKhuVuc() async {
    await Get.toNamed(Routes.KHU_VUC);
    await loadLocalData();
  }

  Future<void> openSendData() async {
    await Get.toNamed(Routes.SEND_DATA);
    await loadLocalData();
  }

  Future<void> openSettings() async {
    await Get.toNamed(Routes.SETTING);
    await loadLocalData();
  }
}
