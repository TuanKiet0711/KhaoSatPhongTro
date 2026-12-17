import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:khao_sat_nha_tro/lang/en_us.dart';
import 'package:khao_sat_nha_tro/lang/vi_vn.dart';

class TranslationService extends Translations {
  static const locale = Locale('vi', 'VN');
  static const fallbackLocale = Locale('vi', 'VN');

  @override
  Map<String, Map<String, String>> get keys => {
        'vi_VN': viVN,
        'en_US': enUS,
      };
}
