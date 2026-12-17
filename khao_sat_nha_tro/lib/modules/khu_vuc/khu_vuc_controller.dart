import 'package:get/get.dart';
import 'package:khao_sat_nha_tro/api/api_repository.dart';
import 'package:khao_sat_nha_tro/models/table/khu_vuc_table.dart';
import 'package:khao_sat_nha_tro/modules/base/base_controller.dart';
import 'package:khao_sat_nha_tro/modules/base/base_provider.dart';
import 'package:khao_sat_nha_tro/routes/app_pages.dart';

class KhuVucBinding implements Bindings {
  @override
  void dependencies() {
    Get.lazyPut<KhuVucController>(
      () => KhuVucController(apiRepository: Get.find<ApiRepository>()),
    );
  }
}

class KhuVucSummary {
  final KhuVucTable khuVuc;
  final int total;
  final int completed;

  KhuVucSummary({
    required this.khuVuc,
    required this.total,
    required this.completed,
  });
}

class KhuVucController extends BaseController with BaseDbProvider {
  final ApiRepository apiRepository;

  KhuVucController({required this.apiRepository});

  final summaries = <KhuVucSummary>[].obs;

  @override
  void onInit() {
    super.onInit();
    loadKhuVucs();
  }

  Future<void> loadKhuVucs() async {
    final areas = await khuVucProvider.getAll();
    final houses = await nhaTroProvider.getAll();

    summaries.value = areas.map((kv) {
      final list = houses.where((h) => h.maKhuVuc == kv.maKhuVuc).toList();
      final done = list.where((h) => h.isCompleted == 1).length;
      return KhuVucSummary(khuVuc: kv, total: list.length, completed: done);
    }).toList();
  }

  Future<bool> addKhuVuc({
    required String tenKhuVuc,
    String? quanHuyen,
    String? tinhThanh,
  }) async {
    final cleanName = tenKhuVuc.trim();
    if (cleanName.isEmpty) return false;

    final nextNum = summaries.length + 1;
    final maKhuVuc =
        'KV${nextNum.toString().padLeft(2, '0')}_${DateTime.now().millisecondsSinceEpoch % 1000}';

    final newArea = KhuVucTable(
      maKhuVuc: maKhuVuc,
      tenKhuVuc: cleanName,
      quanHuyen: quanHuyen?.trim().isEmpty == true ? null : quanHuyen?.trim(),
      tinhThanh: tinhThanh?.trim().isEmpty == true
          ? 'TP. Hồ Chí Minh'
          : tinhThanh?.trim(),
      maCtvPhuTrach: currentMaCtv.isEmpty ? 'CTV01' : currentMaCtv,
    );

    setLoading(true, status: 'Đang lưu khu vực...');
    // Lưu cục bộ SQLite trước (Offline-First)
    await khuVucProvider.insert(newArea);

    // Đồng bộ lên máy chủ nếu có mạng
    final res = await apiRepository.createKhuVuc(newArea);
    if (res.isSuccess && res.data != null) {
      await khuVucProvider.insert(res.data!);
    }

    await loadKhuVucs();
    setLoading(false);
    return true;
  }

  Future<void> openNhaTroList(KhuVucTable kv) async {
    await Get.toNamed(
      Routes.NHA_TRO,
      arguments: {'maKhuVuc': kv.maKhuVuc, 'tenKhuVuc': kv.tenKhuVuc},
    );
    await loadKhuVucs();
  }
}
