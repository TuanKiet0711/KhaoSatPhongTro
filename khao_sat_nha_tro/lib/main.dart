import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_easyloading/flutter_easyloading.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:get/get.dart';
import 'package:sqflite/sqflite.dart';
import 'package:sqflite_common_ffi_web/sqflite_ffi_web.dart';
import 'package:khao_sat_nha_tro/app_binding.dart';
import 'package:khao_sat_nha_tro/lang/translation_service.dart';
import 'package:khao_sat_nha_tro/routes/app_pages.dart';
import 'package:khao_sat_nha_tro/shared/constants/app_colors.dart';
import 'package:khao_sat_nha_tro/shared/utils/storage_helper.dart';
import 'package:khao_sat_nha_tro/theme/theme_data.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  if (kIsWeb) {
    databaseFactory = databaseFactoryFfiWeb;
  }
  try {
    await dotenv.load(fileName: '.env');
  } catch (_) {
    // Một số static host (như Netlify) chặn file bắt đầu bằng dấu chấm (.env),
    // khi đó ApiConstants sẽ dùng URL production mặc định.
  }
  await StorageHelper.init();
  _configureEasyLoading();
  runApp(const KhaoSatNhaTroApp());
}

void _configureEasyLoading() {
  EasyLoading.instance
    ..indicatorType = EasyLoadingIndicatorType.fadingCircle
    ..loadingStyle = EasyLoadingStyle.custom
    ..backgroundColor = AppColors.textPrimary
    ..indicatorColor = AppColors.primaryLight
    ..textColor = Colors.white
    ..maskColor = Colors.black.withValues(alpha: 0.35)
    ..dismissOnTap = false;
}

class KhaoSatNhaTroApp extends StatelessWidget {
  const KhaoSatNhaTroApp({super.key});

  @override
  Widget build(BuildContext context) {
    return GetMaterialApp(
      title: 'Khảo sát nhà trọ sinh viên',
      debugShowCheckedModeBanner: false,
      theme: AppThemeData.lightTheme,
      translations: TranslationService(),
      locale: TranslationService.locale,
      fallbackLocale: TranslationService.fallbackLocale,
      supportedLocales: const [
        Locale('vi', 'VN'),
        Locale('en', 'US'),
      ],
      localizationsDelegates: const [
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      initialBinding: AppBinding(),
      initialRoute: StorageHelper.isLoggedIn ? Routes.MAIN : Routes.LOGIN,
      getPages: AppPages.routes,
      builder: EasyLoading.init(),
    );
  }
}
