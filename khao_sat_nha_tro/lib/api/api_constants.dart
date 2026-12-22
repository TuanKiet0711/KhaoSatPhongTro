import 'package:flutter/foundation.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:khao_sat_nha_tro/shared/utils/storage_helper.dart';

class ApiConstants {
  ApiConstants._();

  static const String defaultProductionUrl =
      'https://khaosatphongtro.onrender.com/';

  static String get baseUrl {
    final custom = StorageHelper.customBaseUrl.trim();
    if (custom.isNotEmpty) {
      return custom.endsWith('/') ? custom : '$custom/';
    }

    var envUrl = (dotenv.isInitialized
            ? dotenv.env['API_BASE_URL']
            : null) ??
        defaultProductionUrl;
    envUrl = envUrl.trim();
    if (envUrl.isEmpty) envUrl = defaultProductionUrl;

    // Tự động map sang localhost khi chạy Web PWA / Windows / iOS Simulator ở môi trường dev
    if ((kIsWeb || defaultTargetPlatform != TargetPlatform.android) &&
        envUrl.contains('10.0.2.2')) {
      envUrl = envUrl.replaceAll('10.0.2.2', 'localhost');
    }
    return envUrl.endsWith('/') ? envUrl : '$envUrl/';
  }

  static const String login = 'api/auth/login';
  static const String khuVuc = 'api/khuvuc';
  static const String nhaTro = 'api/nhatro';
  static const String syncKhaoSat = 'api/khaosat/sync';
  static const String getKhaoSat = 'api/khaosat';
}
