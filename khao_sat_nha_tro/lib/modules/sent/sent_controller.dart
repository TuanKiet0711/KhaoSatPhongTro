import 'package:get/get.dart';
import 'package:khao_sat_nha_tro/api/api_repository.dart';
import 'package:khao_sat_nha_tro/models/request/sync_khao_sat_request.dart';
import 'package:khao_sat_nha_tro/models/table/nha_tro_table.dart';
import 'package:khao_sat_nha_tro/models/table/phieu_khao_sat_table.dart';
import 'package:khao_sat_nha_tro/modules/base/base_controller.dart';
import 'package:khao_sat_nha_tro/modules/base/base_provider.dart';
import 'package:khao_sat_nha_tro/modules/home/home_controller.dart';
import 'package:khao_sat_nha_tro/routes/app_pages.dart';
import 'package:khao_sat_nha_tro/shared/widgets/figma_date_filter_bar.dart';
import 'package:khao_sat_nha_tro/shared/widgets/survey_group_helper.dart';

class SentController extends BaseController with BaseDbProvider {
  final ApiRepository apiRepository;

  SentController({required this.apiRepository});

  static const int pageSize = 5;

  final sentList = <NhaTroTable>[].obs;
  final areaNameMap = <String, String>{}.obs;
  final selectedDate = Rxn<DateTime>();
  final currentPage = 1.obs;

  int get pendingSyncCount => sentList.where((e) => e.isSync == 0).length;

  List<NhaTroTable> get filteredSent => sentList
      .where(
        (e) => FigmaDateFilterBar.matchesDate(
          isoDate: e.ngayCapNhat,
          selectedDate: selectedDate.value,
        ),
      )
      .toList();

  int get totalPages {
    final len = filteredSent.length;
    if (len == 0) return 1;
    return (len / pageSize).ceil();
  }

  List<NhaTroTable> get pagedSent {
    final list = filteredSent;
    final page = currentPage.value.clamp(1, totalPages);
    final start = (page - 1) * pageSize;
    if (start >= list.length) return [];
    final end = (start + pageSize).clamp(0, list.length);
    return list.sublist(start, end);
  }

  List<AreaSurveyGroup> get areaGroups =>
      SurveyGrouping.groupByAreaThenDate(pagedSent, areaNameMap);

  void setDateFilter(DateTime? date) {
    selectedDate.value = date;
    currentPage.value = 1;
  }

  void prevPage() {
    if (currentPage.value > 1) currentPage.value--;
  }

  void nextPage() {
    if (currentPage.value < totalPages) currentPage.value++;
  }

  @override
  void onInit() {
    super.onInit();
    loadLocalSent();
  }

  Future<void> loadLocalSent() async {
    final areas = await khuVucProvider.getAll();
    areaNameMap.value = {for (final kv in areas) kv.maKhuVuc: kv.tenKhuVuc};
    sentList.value = await nhaTroProvider.getCompleted();
    if (currentPage.value > totalPages) {
      currentPage.value = totalPages;
    }
  }

  Future<void> createNewSurvey() async {
    await Get.toNamed(Routes.QUESTION, arguments: {'mode': 'new'});
    await _refreshAll();
  }

  Future<void> viewSurvey(NhaTroTable item) async {
    await Get.toNamed(
      Routes.QUESTION,
      arguments: {
        'mode': 'edit',
        'maNhaTro': item.maNhaTro,
        'initialStep': 4,
      },
    );
    await _refreshAll();
  }

  Future<void> syncPendingSurveys() async {
    final pending = await nhaTroProvider.getPendingSync();
    if (pending.isEmpty) return;

    setLoading(true, status: 'Đang đồng bộ ${pending.length} phiếu...');
    for (final nhaTro in pending) {
      final phieu = await phieuKsProvider.getByNhaTro(nhaTro.maNhaTro) ??
          PhieuKhaoSatTable(maNhaTro: nhaTro.maNhaTro, maCtv: currentMaCtv);
      final rooms = await phongTroProvider.getByNhaTro(nhaTro.maNhaTro);

      final res = await apiRepository.syncKhaoSat(
        SyncKhaoSatRequest(
          nhaTro: nhaTro,
          phieuKhaoSat: phieu,
          phongTros: rooms,
        ),
      );
      if (res.isSuccess) {
        await nhaTroProvider.markSynced(nhaTro.maNhaTro);
      }
    }

    setLoading(false);
    await _refreshAll();
  }

  Future<void> _refreshAll() async {
    await loadLocalSent();
    if (Get.isRegistered<HomeController>()) {
      await Get.find<HomeController>().loadLocalData();
    }
  }
}
