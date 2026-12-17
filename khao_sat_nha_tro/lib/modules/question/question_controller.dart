import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:khao_sat_nha_tro/api/api_repository.dart';
import 'package:khao_sat_nha_tro/models/request/sync_khao_sat_request.dart';
import 'package:khao_sat_nha_tro/models/table/khu_vuc_table.dart';
import 'package:khao_sat_nha_tro/models/table/nha_tro_table.dart';
import 'package:khao_sat_nha_tro/models/table/phieu_khao_sat_table.dart';
import 'package:khao_sat_nha_tro/models/table/phong_tro_table.dart';
import 'package:khao_sat_nha_tro/modules/base/base_controller.dart';
import 'package:khao_sat_nha_tro/modules/base/base_provider.dart';
import 'package:khao_sat_nha_tro/modules/main/main_controller.dart';
import 'package:khao_sat_nha_tro/routes/app_pages.dart';
import 'package:khao_sat_nha_tro/shared/constants/enums.dart';
import 'package:khao_sat_nha_tro/shared/utils/validator.dart';

class QuestionController extends BaseController with BaseDbProvider {
  final ApiRepository apiRepository;

  QuestionController({required this.apiRepository});

  /// 1: Thông tin & Khu vực, 2: Giá thuê & Phòng, 3: Tiện nghi & Đánh giá,
  /// 4: Kiểm tra phiếu, 5: Đã gửi phiếu, 6: Đã lưu bản nháp
  final currentStep = 1.obs;
  final savedDraftFromStep = 1.obs;
  final lastSubmitSyncedOnline = false.obs;
  final lastSubmitMessage = ''.obs;
  final stepError = ''.obs;

  late String maNhaTro;
  late DateTime _startedAt;
  int _existingThoiGianKs = 0;

  // Step 1: Thông tin nhà trọ & Khu vực (tích chọn ô tròn + tên/địa chỉ)
  final khuVucList = <KhuVucTable>[].obs;
  final selectedMaKhuVuc = 'KV01'.obs;
  final tenNhaTroCtrl = TextEditingController();
  final diaChiCtrl = TextEditingController();
  final phuongXaCtrl = TextEditingController(text: 'Gò Vấp');
  final tinhThanhCtrl = TextEditingController(text: 'TP. Hồ Chí Minh');
  final loaiHinh = LoaiHinhNhaTro.dayTro.obs;
  final tongSoPhong = 15.obs; // 8 (<10), 15 (10-20), 30 (21-40), 50 (>40)

  // Step 2: Giá thuê & Chi phí (100% tích chọn ô tròn + tùy chọn nhập tay nếu muốn)
  final giaThueThang = 2500000.obs; // 1.8M, 2.5M, 3.5M, 4.5M
  final useCustomPrice = false.obs;
  final giaThueCustomCtrl = TextEditingController();
  final dienTich = 20.0.obs; // 12, 20, 24, 30
  final soNguoiToiDa = 3.obs; // 2, 3, 4, 5
  final soPhongTrong = 2.obs; // 0, 2, 4, 6
  final giaDien = 3500.obs; // 2500, 3500, 4000, 5200
  final giaNuoc = 18000.obs; // 0, 18000, 80000, 120000
  final tienCocThang = 1.obs; // 0, 1, 2
  final phongTros = <PhongTroTable>[].obs;

  // Step 3: Tiện nghi & Đánh giá (100% tích chọn ô tròn + Skip Logic)
  final coVeSinhRieng = true.obs;
  final coBaiGiuXe = true.obs;
  final phiGuiXe = 100000.obs; // 0, 100000, 150000, 200000
  final coWifi = true.obs;
  final phiWifi = 50000.obs; // 0, 50000, 100000
  final coMayLanh = false.obs;
  final coBepRieng = false.obs;
  final coPccc = true.obs;
  final coCamera = true.obs;
  final mucDoAnNinh = 4.obs; // 5, 4, 3, 2
  final danhGiaVeSinh = 4.obs; // 5, 4, 3, 2
  final ghiChuCtrl = TextEditingController();

  void clearStepError([String? _]) {
    if (stepError.value.isNotEmpty) {
      stepError.value = '';
    }
  }

  int get effectiveGiaThue {
    if (useCustomPrice.value) {
      final parsed = AppValidator.parseMoney(giaThueCustomCtrl.text);
      if (parsed != null && parsed > 0) return parsed;
    }
    return giaThueThang.value;
  }

  String get giaDienWarning => giaDien.value > 5000
      ? 'Cảnh báo: Giá điện trên 5.000 đ/kWh cao bất thường so với mặt bằng chung.'
      : '';

  String get selectedKhuVucLabel {
    final kv = khuVucList.firstWhereOrNull(
      (e) => e.maKhuVuc == selectedMaKhuVuc.value,
    );
    return kv?.tenKhuVuc ?? phuongXaCtrl.text;
  }

  @override
  void onInit() {
    super.onInit();
    _startedAt = DateTime.now();
    _initSurvey();
  }

  Future<void> _initSurvey() async {
    khuVucList.value = await khuVucProvider.getAll();
    if (khuVucList.isNotEmpty) {
      selectKhuVuc(khuVucList.first.maKhuVuc);
    }

    final args = Get.arguments as Map<String, dynamic>? ?? {};
    final mode = args['mode']?.toString() ?? 'new';
    final argMaNhaTro = args['maNhaTro']?.toString();
    final argMaKhuVuc = args['maKhuVuc']?.toString();
    final initialStep = args['initialStep'] as int? ?? 1;

    if (argMaKhuVuc != null && argMaKhuVuc.isNotEmpty) {
      selectKhuVuc(argMaKhuVuc);
    }

    if (mode == 'edit' && argMaNhaTro != null && argMaNhaTro.isNotEmpty) {
      maNhaTro = argMaNhaTro;
      await _loadExistingSurvey(maNhaTro);
      currentStep.value = initialStep.clamp(1, 4);
    } else {
      maNhaTro = 'NT${DateTime.now().millisecondsSinceEpoch % 1000000}';
      currentStep.value = 1;
    }
  }

  void selectKhuVuc(String maKv) {
    selectedMaKhuVuc.value = maKv;
    final kv = khuVucList.firstWhereOrNull((e) => e.maKhuVuc == maKv);
    if (kv != null) {
      phuongXaCtrl.text = kv.quanHuyen ?? kv.tenKhuVuc;
      tinhThanhCtrl.text = kv.tinhThanh ?? 'TP. Hồ Chí Minh';
    }
  }

  Future<void> _loadExistingSurvey(String code) async {
    final nhaTro = await nhaTroProvider.getByCode(code);
    final phieu = await phieuKsProvider.getByNhaTro(code);
    final rooms = await phongTroProvider.getByNhaTro(code);

    if (nhaTro != null) {
      selectedMaKhuVuc.value = nhaTro.maKhuVuc;
      tenNhaTroCtrl.text = nhaTro.tenNhaTro;
      diaChiCtrl.text = nhaTro.diaChi ?? '';
      phuongXaCtrl.text = nhaTro.phuongXa ?? '';
      tinhThanhCtrl.text = nhaTro.tinhThanh ?? 'TP. Hồ Chí Minh';
      ghiChuCtrl.text = nhaTro.ghiChu ?? '';
      _existingThoiGianKs = nhaTro.thoiGianKs;
    }

    if (phieu != null) {
      loaiHinh.value = phieu.loaiHinh ?? LoaiHinhNhaTro.dayTro;
      tongSoPhong.value = _snapTongSoPhong(phieu.tongSoPhong ?? 15);

      if (phieu.giaThueThang != null && phieu.giaThueThang! > 0) {
        final snappedPrice = _snapGiaThue(phieu.giaThueThang!);
        giaThueThang.value = snappedPrice;
        if (!const [1800000, 2500000, 3500000, 4500000]
            .contains(phieu.giaThueThang)) {
          useCustomPrice.value = true;
          giaThueCustomCtrl.text =
              AppValidator.formatCurrency(phieu.giaThueThang);
        }
      }

      dienTich.value = _snapDienTich(phieu.dienTichTrungBinh ?? 20);
      soNguoiToiDa.value = _snapSoNguoi(phieu.soNguoiToiDa ?? 3);
      soPhongTrong.value = _snapPhongTrong(phieu.soPhongTrong ?? 2);
      giaDien.value = _snapGiaDien(phieu.giaDien ?? 3500);
      giaNuoc.value = _snapGiaNuoc(phieu.giaNuoc ?? 18000);
      tienCocThang.value = (phieu.tienCocThang ?? 1).clamp(0, 2);

      coVeSinhRieng.value = phieu.coVeSinhRieng == 1;
      coBaiGiuXe.value = phieu.coBaiGiuXe == 1;
      phiGuiXe.value = _snapPhiGuiXe(phieu.phiGuiXe ?? 100000);
      coWifi.value = phieu.coWifi == 1;
      phiWifi.value = _snapPhiWifi(phieu.phiWifi ?? 50000);
      coMayLanh.value = phieu.coMayLanh == 1;
      coBepRieng.value = phieu.coBepRieng == 1;
      coPccc.value = phieu.coPccc == 1;
      coCamera.value = phieu.coCamera == 1;
      mucDoAnNinh.value = (phieu.mucDoAnNinh ?? 4).clamp(2, 5);
      danhGiaVeSinh.value = (phieu.danhGiaVeSinh ?? 4).clamp(2, 5);
    }

    phongTros.value = rooms;
  }

  int _snapTongSoPhong(int v) {
    if (v < 10) return 8;
    if (v <= 20) return 15;
    if (v <= 40) return 30;
    return 50;
  }

  int _snapGiaThue(int v) {
    if (v < 2000000) return 1800000;
    if (v <= 3000000) return 2500000;
    if (v <= 4000000) return 3500000;
    return 4500000;
  }

  double _snapDienTich(double v) {
    if (v < 15) return 12;
    if (v <= 20) return 20;
    if (v <= 25) return 24;
    return 30;
  }

  int _snapSoNguoi(int v) {
    if (v <= 2) return 2;
    if (v == 3) return 3;
    if (v == 4) return 4;
    return 5;
  }

  int _snapPhongTrong(int v) {
    if (v <= 0) return 0;
    if (v <= 2) return 2;
    if (v <= 5) return 4;
    return 6;
  }

  int _snapGiaDien(int v) {
    if (v <= 2800) return 2500;
    if (v <= 3700) return 3500;
    if (v <= 4500) return 4000;
    return 5200;
  }

  int _snapGiaNuoc(int v) {
    if (v <= 0) return 0;
    if (v <= 30000) return 18000;
    if (v <= 100000) return 80000;
    return 120000;
  }

  int _snapPhiGuiXe(int v) {
    if (v <= 0) return 0;
    if (v <= 100000) return 100000;
    if (v <= 150000) return 150000;
    return 200000;
  }

  int _snapPhiWifi(int v) {
    if (v <= 0) return 0;
    if (v <= 80000) return 50000;
    return 100000;
  }

  // Skip Logic: Tắt Chỗ để xe -> phiGuiXe = 0 (gửi null lên server)
  void toggleBaiGiuXe(bool value) {
    coBaiGiuXe.value = value;
  }

  void toggleWifi(bool value) {
    coWifi.value = value;
  }

  bool _validateStep1() {
    clearStepError();
    if (tenNhaTroCtrl.text.trim().isEmpty) {
      stepError.value = 'Vui lòng nhập tên nhà trọ.';
      return false;
    }
    if (diaChiCtrl.text.trim().isEmpty) {
      stepError.value = 'Vui lòng nhập số nhà và tên đường.';
      return false;
    }
    return true;
  }

  bool _validateStep2() {
    clearStepError();
    if (useCustomPrice.value) {
      final parsed = AppValidator.parseMoney(giaThueCustomCtrl.text);
      if (parsed == null || parsed <= 0) {
        stepError.value = 'Vui lòng nhập giá thuê hợp lệ hoặc chọn mức giá có sẵn.';
        return false;
      }
    }
    return true;
  }

  Future<void> nextStep() async {
    if (currentStep.value == 1) {
      if (!_validateStep1()) return;
      currentStep.value = 2;
      await _persistToSqlite(isCompleted: false, isSync: false, step: 2);
    } else if (currentStep.value == 2) {
      if (!_validateStep2()) return;
      currentStep.value = 3;
      await _persistToSqlite(isCompleted: false, isSync: false, step: 3);
    } else if (currentStep.value == 3) {
      currentStep.value = 4;
      await _persistToSqlite(isCompleted: false, isSync: false, step: 4);
    }
  }

  void prevStep() {
    clearStepError();
    if (currentStep.value > 1 && currentStep.value <= 4) {
      currentStep.value = currentStep.value - 1;
    } else {
      Get.back();
    }
  }

  void jumpToStep(int step) {
    clearStepError();
    currentStep.value = step.clamp(1, 4);
  }

  Future<void> saveDraftAndShowScreen() async {
    if (tenNhaTroCtrl.text.trim().isEmpty) {
      tenNhaTroCtrl.text = 'Nhà trọ chưa đặt tên';
    }
    final stepBeforeSave = currentStep.value.clamp(1, 4);
    savedDraftFromStep.value = stepBeforeSave;
    await _persistToSqlite(
      isCompleted: false,
      isSync: false,
      step: stepBeforeSave,
    );
    currentStep.value = 6;
  }

  void continueEditingDraft() {
    currentStep.value = savedDraftFromStep.value.clamp(1, 4);
  }

  Future<void> submitSurvey() async {
    if (!_validateStep1() || !_validateStep2()) return;

    try {
      setLoading(true, status: 'Đang lưu & gửi phiếu khảo sát...');
      final pair = await _persistToSqlite(
        isCompleted: true,
        isSync: false,
        step: 4,
      );

      final syncRes = await apiRepository.syncKhaoSat(
        SyncKhaoSatRequest(
          nhaTro: pair.$1,
          phieuKhaoSat: pair.$2,
          phongTros: phongTros.toList(),
        ),
      );

      if (syncRes.isSuccess) {
        await nhaTroProvider.markSynced(maNhaTro);
        lastSubmitSyncedOnline.value = true;
        lastSubmitMessage.value =
            'Phiếu khảo sát đã được ghi nhận và đồng bộ lên máy chủ.';
      } else {
        lastSubmitSyncedOnline.value = false;
        lastSubmitMessage.value =
            'Phiếu đã lưu an toàn trên máy. Bạn có thể đồng bộ khi có mạng.';
      }

      setLoading(false);
      currentStep.value = 5;
    } catch (e) {
      setLoading(false);
      showError('Lỗi gửi phiếu', e.toString());
    }
  }

  void startNewSurveyFromResult() {
    maNhaTro = 'NT${DateTime.now().millisecondsSinceEpoch % 1000000}';
    _startedAt = DateTime.now();
    _existingThoiGianKs = 0;

    tenNhaTroCtrl.clear();
    diaChiCtrl.clear();
    giaThueCustomCtrl.clear();
    ghiChuCtrl.clear();
    phongTros.clear();

    loaiHinh.value = LoaiHinhNhaTro.dayTro;
    tongSoPhong.value = 15;
    giaThueThang.value = 2500000;
    useCustomPrice.value = false;
    dienTich.value = 20;
    soNguoiToiDa.value = 3;
    soPhongTrong.value = 2;
    giaDien.value = 3500;
    giaNuoc.value = 18000;
    tienCocThang.value = 1;
    coVeSinhRieng.value = true;
    coBaiGiuXe.value = true;
    phiGuiXe.value = 100000;
    coWifi.value = true;
    phiWifi.value = 50000;
    coMayLanh.value = false;
    coBepRieng.value = false;
    coPccc.value = true;
    coCamera.value = true;
    mucDoAnNinh.value = 4;
    danhGiaVeSinh.value = 4;
    currentStep.value = 1;
  }

  void navigateMainTab(int tabIndex) {
    if (Get.isRegistered<MainController>()) {
      Get.find<MainController>().changeTab(tabIndex);
      Get.until((route) => route.settings.name == Routes.MAIN || route.isFirst);
    } else {
      Get.offAllNamed(Routes.MAIN, arguments: {'tab': tabIndex});
    }
  }

  Future<(NhaTroTable, PhieuKhaoSatTable)> _persistToSqlite({
    required bool isCompleted,
    required bool isSync,
    required int step,
  }) async {
    final elapsedSeconds =
        _existingThoiGianKs + DateTime.now().difference(_startedAt).inSeconds;
    final price = effectiveGiaThue;

    final nhaTro = NhaTroTable(
      maNhaTro: maNhaTro,
      maKhuVuc: selectedMaKhuVuc.value,
      tenNhaTro: tenNhaTroCtrl.text.trim(),
      diaChi: diaChiCtrl.text.trim(),
      phuongXa: phuongXaCtrl.text.trim(),
      tinhThanh: tinhThanhCtrl.text.trim(),
      trangThaiKs: isCompleted
          ? TrangThaiKhaoSat.hoanThanh
          : TrangThaiKhaoSat.dangKhaoSat,
      buocHienTai: step,
      thoiGianKs: elapsedSeconds,
      ghiChu: ghiChuCtrl.text.trim().isEmpty ? null : ghiChuCtrl.text.trim(),
      ngayCapNhat: DateTime.now().toIso8601String(),
      isCompleted: isCompleted ? 1 : 0,
      isSync: isSync ? 1 : 0,
    );

    final phieu = PhieuKhaoSatTable(
      maNhaTro: maNhaTro,
      maCtv: currentMaCtv.isEmpty ? 'CTV01' : currentMaCtv,
      loaiHinh: loaiHinh.value,
      tongSoPhong: tongSoPhong.value,
      soPhongTrong: soPhongTrong.value,
      dienTichTrungBinh: dienTich.value,
      soNguoiToiDa: soNguoiToiDa.value,
      giaThueThang: price,
      giaPhongThapNhat: price,
      giaPhongCaoNhat: price,
      giaDien: giaDien.value,
      giaNuoc: giaNuoc.value,
      phiWifi: coWifi.value ? phiWifi.value : null,
      tienCocThang: tienCocThang.value,
      coVeSinhRieng: coVeSinhRieng.value ? 1 : 0,
      coBaiGiuXe: coBaiGiuXe.value ? 1 : 0,
      phiGuiXe: coBaiGiuXe.value ? phiGuiXe.value : null,
      coWifi: coWifi.value ? 1 : 0,
      coMayLanh: coMayLanh.value ? 1 : 0,
      coBepRieng: coBepRieng.value ? 1 : 0,
      coPccc: coPccc.value ? 1 : 0,
      coCamera: coCamera.value ? 1 : 0,
      mucDoAnNinh: mucDoAnNinh.value,
      danhGiaVeSinh: danhGiaVeSinh.value,
      ngayDongBo: DateTime.now().toIso8601String(),
    );

    await nhaTroProvider.upsert(nhaTro);
    await phieuKsProvider.upsert(phieu);
    await phongTroProvider.replaceByNhaTro(maNhaTro, phongTros.toList());

    return (nhaTro, phieu);
  }

  // Labels dùng cho màn hình Kiểm tra phiếu (Bước 4)
  String get quyMoLabel {
    switch (tongSoPhong.value) {
      case 8:
        return 'Dưới 10 phòng';
      case 15:
        return '10 – 20 phòng';
      case 30:
        return '21 – 40 phòng';
      default:
        return 'Trên 40 phòng';
    }
  }

  String get dienTichLabel {
    if (dienTich.value < 15) return 'Dưới 15 m²';
    if (dienTich.value <= 20) return '15 – 20 m²';
    if (dienTich.value <= 25) return '20 – 25 m²';
    return 'Trên 25 m²';
  }

  String get phongTrongLabel {
    switch (soPhongTrong.value) {
      case 0:
        return 'Hết phòng';
      case 2:
        return 'Còn 1 – 2 phòng trống';
      case 4:
        return 'Còn 3 – 5 phòng trống';
      default:
        return 'Còn trên 5 phòng trống';
    }
  }

  String get giaDienLabel {
    switch (giaDien.value) {
      case 2500:
        return 'Điện: Giá nhà nước (~2.500 đ/kWh)';
      case 3500:
        return 'Điện: 3.000 – 3.500 đ/kWh';
      case 4000:
        return 'Điện: 3.800 – 4.000 đ/kWh';
      default:
        return 'Điện: Trên 4.500 đ/kWh';
    }
  }

  String get giaNuocLabel {
    switch (giaNuoc.value) {
      case 0:
        return 'Nước: Miễn phí';
      case 18000:
        return 'Nước: 15.000 – 20.000 đ/m³';
      case 80000:
        return 'Nước: 50.000 – 100.000 đ/người';
      default:
        return 'Nước: Trên 100.000 đ/tháng';
    }
  }

  String get cocLabel =>
      tienCocThang.value == 0 ? 'Không cần cọc' : 'Đặt cọc ${tienCocThang.value} tháng';

  String ratingLabel(int v) {
    switch (v) {
      case 5:
        return 'Rất tốt (5/5)';
      case 4:
        return 'Tốt (4/5)';
      case 3:
        return 'Bình thường (3/5)';
      default:
        return 'Cần cải thiện (2/5)';
    }
  }

  List<String> get selectedAmenitiesPreview {
    final items = <String>[];
    if (coVeSinhRieng.value) items.add('Nhà vệ sinh riêng');
    if (coBaiGiuXe.value) {
      items.add(
        phiGuiXe.value == 0
            ? 'Chỗ để xe (Miễn phí)'
            : 'Chỗ để xe (~${AppValidator.formatCurrency(phiGuiXe.value)} đ/tháng)',
      );
    }
    if (coWifi.value) {
      items.add(
        phiWifi.value == 0
            ? 'Wi-Fi (Miễn phí)'
            : 'Wi-Fi (~${AppValidator.formatCurrency(phiWifi.value)} đ/tháng)',
      );
    }
    if (coMayLanh.value) items.add('Máy lạnh');
    if (coBepRieng.value) items.add('Bếp riêng');
    if (coPccc.value) items.add('Bình chữa cháy PCCC');
    if (coCamera.value) items.add('Camera an ninh');
    return items;
  }

  @override
  void onClose() {
    tenNhaTroCtrl.dispose();
    diaChiCtrl.dispose();
    phuongXaCtrl.dispose();
    tinhThanhCtrl.dispose();
    giaThueCustomCtrl.dispose();
    ghiChuCtrl.dispose();
    super.onClose();
  }
}
