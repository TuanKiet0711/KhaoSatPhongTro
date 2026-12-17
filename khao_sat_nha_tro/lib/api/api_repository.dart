import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:dio/dio.dart';
import 'package:khao_sat_nha_tro/api/api_constants.dart';
import 'package:khao_sat_nha_tro/api/api_provider.dart';
import 'package:khao_sat_nha_tro/models/request/login_request.dart';
import 'package:khao_sat_nha_tro/models/request/sync_khao_sat_request.dart';
import 'package:khao_sat_nha_tro/models/response/api_response.dart';
import 'package:khao_sat_nha_tro/models/response/login_response.dart';
import 'package:khao_sat_nha_tro/models/table/khu_vuc_table.dart';
import 'package:khao_sat_nha_tro/models/table/nha_tro_table.dart';
import 'package:khao_sat_nha_tro/models/table/phieu_khao_sat_table.dart';
import 'package:khao_sat_nha_tro/modules/base/base_result_response.dart';

class ApiRepository {
  final ApiProvider apiProvider;

  ApiRepository({required this.apiProvider});

  Future<bool> hasNetworkConnection() async {
    final results = await Connectivity().checkConnectivity();
    return results.any((r) => r != ConnectivityResult.none);
  }

  String _extractDioError(DioException e) {
    final data = e.response?.data;
    if (data is Map<String, dynamic> && data['message'] != null) {
      return data['message'].toString();
    }
    switch (e.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.receiveTimeout:
      case DioExceptionType.sendTimeout:
        return 'Hết thời gian kết nối máy chủ. Vui lòng thử lại.';
      case DioExceptionType.connectionError:
        return 'Không thể kết nối tới máy chủ. Vui lòng kiểm tra kết nối mạng và thử lại.';
      default:
        return e.message ?? 'Đã xảy ra lỗi kết nối mạng.';
    }
  }

  Future<ApiResponse<LoginResponse>> login(LoginRequest request) async {
    if (!await hasNetworkConnection()) {
      return ApiResponse.error('Không có kết nối mạng. Vui lòng kiểm tra Wi-Fi hoặc 4G.');
    }
    try {
      final res = await apiProvider.post(ApiConstants.login, data: request.toJson());
      return ApiResponse<LoginResponse>.fromJson(
        res.data as Map<String, dynamic>,
        (json) => LoginResponse.fromJson(json as Map<String, dynamic>),
      );
    } on DioException catch (e) {
      return ApiResponse.error(_extractDioError(e), status: e.response?.statusCode);
    } catch (e) {
      return ApiResponse.error('Lỗi đăng nhập: $e');
    }
  }

  Future<ApiResponse<List<KhuVucTable>>> fetchKhuVucs() async {
    if (!await hasNetworkConnection()) {
      return ApiResponse.error('Thiết bị đang ngoại tuyến (Offline).');
    }
    try {
      final res = await apiProvider.get(ApiConstants.khuVuc);
      return ApiResponse<List<KhuVucTable>>.fromJson(
        res.data as Map<String, dynamic>,
        (json) => (json as List)
            .map((e) => KhuVucTable.fromJson(e as Map<String, dynamic>))
            .toList(),
      );
    } on DioException catch (e) {
      return ApiResponse.error(_extractDioError(e), status: e.response?.statusCode);
    } catch (e) {
      return ApiResponse.error('Lỗi tải danh sách khu vực: $e');
    }
  }

  Future<ApiResponse<KhuVucTable>> createKhuVuc(KhuVucTable khuVuc) async {
    if (!await hasNetworkConnection()) {
      return ApiResponse.error('Thiết bị đang ngoại tuyến.');
    }
    try {
      final res = await apiProvider.post(
        ApiConstants.khuVuc,
        data: khuVuc.toJson()..remove('id'),
      );
      return ApiResponse<KhuVucTable>.fromJson(
        res.data as Map<String, dynamic>,
        (json) => KhuVucTable.fromJson(json as Map<String, dynamic>),
      );
    } on DioException catch (e) {
      return ApiResponse.error(_extractDioError(e), status: e.response?.statusCode);
    } catch (e) {
      return ApiResponse.error('Lỗi thêm khu vực: $e');
    }
  }

  Future<ApiResponse<List<NhaTroTable>>> fetchNhaTros({String? maKhuVuc}) async {
    if (!await hasNetworkConnection()) {
      return ApiResponse.error('Thiết bị đang ngoại tuyến (Offline).');
    }
    try {
      final res = await apiProvider.get(
        ApiConstants.nhaTro,
        queryParameters: maKhuVuc != null ? {'maKhuVuc': maKhuVuc} : null,
      );
      return ApiResponse<List<NhaTroTable>>.fromJson(
        res.data as Map<String, dynamic>,
        (json) => (json as List)
            .map((e) => NhaTroTable.fromJson(e as Map<String, dynamic>))
            .toList(),
      );
    } on DioException catch (e) {
      return ApiResponse.error(_extractDioError(e), status: e.response?.statusCode);
    } catch (e) {
      return ApiResponse.error('Lỗi tải danh sách nhà trọ: $e');
    }
  }

  Future<ApiResponse<List<PhieuKhaoSatTable>>> fetchPhieuKhaoSats() async {
    if (!await hasNetworkConnection()) {
      return ApiResponse.error('Thiết bị đang ngoại tuyến (Offline).');
    }
    try {
      final res = await apiProvider.get(ApiConstants.getKhaoSat);
      return ApiResponse<List<PhieuKhaoSatTable>>.fromJson(
        res.data as Map<String, dynamic>,
        (json) => (json as List)
            .map((e) => PhieuKhaoSatTable.fromJson(e as Map<String, dynamic>))
            .toList(),
      );
    } on DioException catch (e) {
      return ApiResponse.error(_extractDioError(e), status: e.response?.statusCode);
    } catch (e) {
      return ApiResponse.error('Lỗi tải phiếu khảo sát: $e');
    }
  }

  Future<BaseResult<dynamic>> syncKhaoSat(SyncKhaoSatRequest request) async {
    if (!await hasNetworkConnection()) {
      return BaseResult.fail('Đang ngoại tuyến — phiếu đã được lưu cục bộ và sẽ đồng bộ khi có mạng.');
    }
    try {
      final res = await apiProvider.post(
        ApiConstants.syncKhaoSat,
        data: request.toJson(),
      );
      final map = res.data as Map<String, dynamic>;
      final isOk = map['isSuccess'] as bool? ?? false;
      return BaseResult(
        isSuccess: isOk,
        data: map['data'],
        message: (map['message'] ?? '').toString(),
        statusCode: res.statusCode,
      );
    } on DioException catch (e) {
      return BaseResult.fail(_extractDioError(e), statusCode: e.response?.statusCode);
    } catch (e) {
      return BaseResult.fail('Lỗi đồng bộ phiếu khảo sát: $e');
    }
  }
}
