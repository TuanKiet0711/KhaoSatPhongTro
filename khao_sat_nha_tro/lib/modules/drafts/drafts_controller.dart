import 'package:get/get.dart';
import 'package:khao_sat_nha_tro/models/table/nha_tro_table.dart';
import 'package:khao_sat_nha_tro/modules/base/base_controller.dart';
import 'package:khao_sat_nha_tro/modules/base/base_provider.dart';
import 'package:khao_sat_nha_tro/modules/home/home_controller.dart';
import 'package:khao_sat_nha_tro/routes/app_pages.dart';
import 'package:khao_sat_nha_tro/shared/widgets/figma_date_filter_bar.dart';
import 'package:khao_sat_nha_tro/shared/widgets/survey_group_helper.dart';

class DraftsController extends BaseController with BaseDbProvider {
  static const int pageSize = 5;

  final drafts = <NhaTroTable>[].obs;
  final areaNameMap = <String, String>{}.obs;
  final selectedDate = Rxn<DateTime>();
  final currentPage = 1.obs;

  List<NhaTroTable> get filteredDrafts => drafts
      .where(
        (e) => FigmaDateFilterBar.matchesDate(
          isoDate: e.ngayCapNhat,
          selectedDate: selectedDate.value,
        ),
      )
      .toList();

  int get totalPages {
    final len = filteredDrafts.length;
    if (len == 0) return 1;
    return (len / pageSize).ceil();
  }

  List<NhaTroTable> get pagedDrafts {
    final list = filteredDrafts;
    final page = currentPage.value.clamp(1, totalPages);
    final start = (page - 1) * pageSize;
    if (start >= list.length) return [];
    final end = (start + pageSize).clamp(0, list.length);
    return list.sublist(start, end);
  }

  List<AreaSurveyGroup> get areaGroups =>
      SurveyGrouping.groupByAreaThenDate(pagedDrafts, areaNameMap);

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
    loadDrafts();
  }

  Future<void> loadDrafts() async {
    final areas = await khuVucProvider.getAll();
    areaNameMap.value = {for (final kv in areas) kv.maKhuVuc: kv.tenKhuVuc};
    drafts.value = await nhaTroProvider.getDrafts();
    if (currentPage.value > totalPages) {
      currentPage.value = totalPages;
    }
  }

  Future<void> createNewSurvey() async {
    await Get.toNamed(Routes.QUESTION, arguments: {'mode': 'new'});
    await _refreshAll();
  }

  Future<void> resumeDraft(NhaTroTable item) async {
    await Get.toNamed(
      Routes.QUESTION,
      arguments: {
        'mode': 'edit',
        'maNhaTro': item.maNhaTro,
        'initialStep': item.buocHienTai.clamp(1, 4),
      },
    );
    await _refreshAll();
  }

  Future<void> deleteDraft(NhaTroTable item) async {
    await phieuKsProvider.delete(item.maNhaTro);
    await nhaTroProvider.delete(item.maNhaTro);
    await _refreshAll();
  }

  Future<void> _refreshAll() async {
    await loadDrafts();
    if (Get.isRegistered<HomeController>()) {
      await Get.find<HomeController>().loadLocalData();
    }
  }
}
