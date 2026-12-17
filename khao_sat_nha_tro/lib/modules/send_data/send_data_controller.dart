import 'package:get/get.dart';
import 'package:khao_sat_nha_tro/api/api_repository.dart';
import 'package:khao_sat_nha_tro/models/request/sync_khao_sat_request.dart';
import 'package:khao_sat_nha_tro/models/table/nha_tro_table.dart';
import 'package:khao_sat_nha_tro/models/table/phieu_khao_sat_table.dart';
import 'package:khao_sat_nha_tro/modules/base/base_controller.dart';
import 'package:khao_sat_nha_tro/modules/base/base_provider.dart';

class SendDataBinding implements Bindings {
  @override
  void dependencies() {
    Get.lazyPut<SendDataController>(
      () => SendDataController(apiRepository: Get.find<ApiRepository>()),
    );
  }
}

class SendDataController extends BaseController with BaseDbProvider {
  final ApiRepository apiRepository;

  SendDataController({required this.apiRepository});

  final pendingList = <NhaTroTable>[].obs;

  @override
  void onInit() {
    super.onInit();
    loadPending();
  }

  Future<void> loadPending() async {
    pendingList.value = await nhaTroProvider.getPendingSync();
  }

  Future<void> syncSingle(NhaTroTable nhaTro) async {
    setLoading(true, status: 'Đang đồng bộ ${nhaTro.tenNhaTro}...');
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
    setLoading(false);

    if (res.isSuccess) {
      await nhaTroProvider.markSynced(nhaTro.maNhaTro);
      await loadPending();
      showSuccess('Đồng bộ thành công', '${nhaTro.tenNhaTro} đã được lưu trên SQL Server.');
    } else {
      showError('Đồng bộ thất bại', res.message);
    }
  }

  Future<void> syncAll() async {
    if (pendingList.isEmpty) {
      showSuccess('Hoàn tất', 'Không còn phiếu nào cần đồng bộ.');
      return;
    }

    setLoading(true, status: 'Đang đồng bộ ${pendingList.length} phiếu...');
    int okCount = 0;
    String lastErr = '';

    for (final item in List<NhaTroTable>.from(pendingList)) {
      final phieu = await phieuKsProvider.getByNhaTro(item.maNhaTro) ??
          PhieuKhaoSatTable(maNhaTro: item.maNhaTro, maCtv: currentMaCtv);
      final rooms = await phongTroProvider.getByNhaTro(item.maNhaTro);

      final res = await apiRepository.syncKhaoSat(
        SyncKhaoSatRequest(
          nhaTro: item,
          phieuKhaoSat: phieu,
          phongTros: rooms,
        ),
      );
      if (res.isSuccess) {
        await nhaTroProvider.markSynced(item.maNhaTro);
        okCount++;
      } else {
        lastErr = res.message;
      }
    }

    setLoading(false);
    await loadPending();

    if (okCount > 0 && lastErr.isEmpty) {
      showSuccess('Đồng bộ hoàn tất', 'Đã gửi thành công $okCount phiếu lên máy chủ.');
    } else if (okCount > 0) {
      showWarning('Đồng bộ một phần', 'Thành công $okCount phiếu. Lỗi: $lastErr');
    } else {
      showError('Đồng bộ thất bại', lastErr);
    }
  }
}
