import 'package:flutter/services.dart';
import 'package:intl/intl.dart';

/// Tự động chèn dấu chấm (.) ngăn cách hàng nghìn, triệu, chục triệu... khi nhập tiền VNĐ
class ThousandsSeparatorInputFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    final raw = newValue.text;
    if (raw.isEmpty) {
      return const TextEditingValue(text: '');
    }

    // Đếm số chữ số nằm trước vị trí con trỏ để giữ con trỏ chính xác khi sửa giữa chuỗi
    final selectionIndex = newValue.selection.end.clamp(0, raw.length);
    final digitsBeforeCursor = raw
        .substring(0, selectionIndex)
        .replaceAll(RegExp(r'[^0-9]'), '')
        .length;

    var digits = raw.replaceAll(RegExp(r'[^0-9]'), '');
    if (digits.isEmpty) {
      return const TextEditingValue(text: '');
    }

    // Bỏ số 0 dư ở đầu (giữ lại đúng 1 số 0 nếu người dùng nhập "0")
    if (digits.length > 1) {
      digits = digits.replaceFirst(RegExp(r'^0+'), '');
      if (digits.isEmpty) digits = '0';
    }

    final formatted = _formatDigits(digits);

    // Tìm lại vị trí con trỏ tương ứng với số chữ số trước con trỏ
    int newCursor = formatted.length;
    if (digitsBeforeCursor == 0) {
      newCursor = 0;
    } else {
      int seenDigits = 0;
      for (int i = 0; i < formatted.length; i++) {
        if (formatted[i] != '.') {
          seenDigits++;
          if (seenDigits == digitsBeforeCursor) {
            newCursor = i + 1;
            break;
          }
        }
      }
    }

    return TextEditingValue(
      text: formatted,
      selection: TextSelection.collapsed(offset: newCursor),
    );
  }

  static String _formatDigits(String digits) {
    final buffer = StringBuffer();
    final len = digits.length;
    for (int i = 0; i < len; i++) {
      buffer.write(digits[i]);
      final remaining = len - i - 1;
      if (remaining > 0 && remaining % 3 == 0) {
        buffer.write('.');
      }
    }
    return buffer.toString();
  }
}

class AppValidator {
  AppValidator._();

  static String? requiredText(String? value, String fieldName) {
    if (value == null || value.trim().isEmpty) {
      return 'Vui lòng nhập $fieldName';
    }
    return null;
  }

  static int? parseMoney(String? raw) {
    if (raw == null || raw.trim().isEmpty) return null;
    final cleaned = raw.replaceAll(RegExp(r'[^0-9]'), '');
    if (cleaned.isEmpty) return null;
    return int.tryParse(cleaned);
  }

  static double? parseDouble(String? raw) {
    if (raw == null || raw.trim().isEmpty) return null;
    final cleaned = raw.trim().replaceAll(',', '.');
    return double.tryParse(cleaned);
  }

  static String formatCurrency(num? amount) {
    if (amount == null) return '0';
    final formatter = NumberFormat('#,###', 'vi_VN');
    return formatter.format(amount).replaceAll(',', '.');
  }

  static String formatDateTimeShort(String? iso) {
    if (iso == null || iso.isEmpty) return '';
    final dt = DateTime.tryParse(iso);
    if (dt == null) return iso;
    final now = DateTime.now();
    final timeStr = DateFormat('HH:mm').format(dt);
    final dateStr = DateFormat('dd/MM/yyyy').format(dt);
    if (dt.year == now.year && dt.month == now.month && dt.day == now.day) {
      return 'Hôm nay, $dateStr • $timeStr';
    }
    final yesterday = now.subtract(const Duration(days: 1));
    if (dt.year == yesterday.year &&
        dt.month == yesterday.month &&
        dt.day == yesterday.day) {
      return 'Hôm qua, $dateStr • $timeStr';
    }
    return '$dateStr • $timeStr';
  }

  static String formatDateOnly(DateTime dt) {
    return DateFormat('dd/MM/yyyy').format(dt);
  }

  static String dateKey(String? iso) {
    final dt = iso != null ? DateTime.tryParse(iso) : null;
    if (dt == null) return '0000-00-00';
    return DateFormat('yyyy-MM-dd').format(dt);
  }

  static String formatDateGroupLabel(String? iso) {
    final dt = iso != null ? DateTime.tryParse(iso) : null;
    if (dt == null) return 'Chưa rõ ngày';
    final now = DateTime.now();
    final yesterday = now.subtract(const Duration(days: 1));
    final dateStr = DateFormat('dd/MM/yyyy').format(dt);
    if (dt.year == now.year && dt.month == now.month && dt.day == now.day) {
      return 'Hôm nay • $dateStr';
    }
    if (dt.year == yesterday.year &&
        dt.month == yesterday.month &&
        dt.day == yesterday.day) {
      return 'Hôm qua • $dateStr';
    }
    return 'Ngày $dateStr';
  }

  static bool isSameDay(String? iso, DateTime target) {
    final dt = iso != null ? DateTime.tryParse(iso) : null;
    if (dt == null) return false;
    return dt.year == target.year &&
        dt.month == target.month &&
        dt.day == target.day;
  }

  static String formatTimeOnly(String? iso) {
    if (iso == null || iso.isEmpty) return '';
    final dt = DateTime.tryParse(iso);
    if (dt == null) return iso;
    return DateFormat('HH:mm').format(dt);
  }
}
