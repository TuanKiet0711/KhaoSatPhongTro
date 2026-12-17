import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:khao_sat_nha_tro/models/table/nha_tro_table.dart';
import 'package:khao_sat_nha_tro/modules/base/base_controller.dart';
import 'package:khao_sat_nha_tro/modules/base/base_provider.dart';
import 'package:khao_sat_nha_tro/routes/app_pages.dart';
import 'package:khao_sat_nha_tro/shared/widgets/figma_date_filter_bar.dart';
import 'package:khao_sat_nha_tro/shared/widgets/survey_group_helper.dart';

class NhaTroBinding implements Bindings {
  @override
  void dependencies() {
    Get.lazyPut<NhaTroController>(() => NhaTroController());
  }
}

class NhaTroController extends BaseController with BaseDbProvider {
  static const int pageSize = 6;

  late final String maKhuVuc;
  late final String tenKhuVuc;

  final searchCtrl = TextEditingController();
  final searchKeyword = ''.obs;
  final selectedStatus = (-1).obs; // -1: Tất cả, 0, 1, 2, 3
  final selectedDate = Rxn<DateTime>();
  final currentPage = 1.obs;
  final allItems = <NhaTroTable>[].obs;

  List<NhaTroTable> get filteredItems {
    return allItems.where((item) {
      if (selectedStatus.value != -1 &&
          item.trangThaiKs != selectedStatus.value) {
        return false;
      }
      if (!FigmaDateFilterBar.matchesDate(
        isoDate: item.ngayCapNhat,
        selectedDate: selectedDate.value,
      )) {
        return false;
      }
      final kw = searchKeyword.value.trim().toLowerCase();
      if (kw.isNotEmpty) {
        final matchName = item.tenNhaTro.toLowerCase().contains(kw);
        final matchAddr = (item.diaChi ?? '').toLowerCase().contains(kw);
        final matchCode = item.maNhaTro.toLowerCase().contains(kw);
        return matchName || matchAddr || matchCode;
      }
      return true;
    }).toList();
  }

  int get totalPages {
    final len = filteredItems.length;
    if (len == 0) return 1;
    return (len / pageSize).ceil();
  }

  List<NhaTroTable> get pagedItems {
    final list = filteredItems;
    final page = currentPage.value.clamp(1, totalPages);
    final start = (page - 1) * pageSize;
    if (start >= list.length) return [];
    final end = (start + pageSize).clamp(0, list.length);
    return list.sublist(start, end);
  }

  List<DateSurveyGroup> get dateGroups =>
      SurveyGrouping.groupByDate(pagedItems);

  void setSearch(String v) {
    searchKeyword.value = v;
    currentPage.value = 1;
  }

  void setStatus(int st) {
    selectedStatus.value = st;
    currentPage.value = 1;
  }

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
    final args = Get.arguments as Map<String, dynamic>? ?? {};
    maKhuVuc = args['maKhuVuc']?.toString() ?? '';
    tenKhuVuc = args['tenKhuVuc']?.toString() ?? 'Danh sách nhà trọ';
    loadNhaTros();
  }

  Future<void> loadNhaTros() async {
    if (maKhuVuc.isNotEmpty) {
      allItems.value = await nhaTroProvider.getByKhuVuc(maKhuVuc);
    } else {
      allItems.value = await nhaTroProvider.getAll();
    }
    if (currentPage.value > totalPages) {
      currentPage.value = totalPages;
    }
  }

  Future<void> openStatusAndGps(NhaTroTable item) async {
    await Get.toNamed(
      Routes.NHA_TRO_STATUS,
      arguments: {'maNhaTro': item.maNhaTro},
    );
    await loadNhaTros();
  }

  Future<void> createInThisArea() async {
    await Get.toNamed(
      Routes.QUESTION,
      arguments: {'mode': 'new', 'maKhuVuc': maKhuVuc},
    );
    await loadNhaTros();
  }

  @override
  void onClose() {
    searchCtrl.dispose();
    super.onClose();
  }
}
