import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:khao_sat_nha_tro/export.dart';

void main() {
  test('AppValidator parses currency and formats VND correctly', () {
    expect(AppValidator.parseMoney('2.500.000'), 2500000);
    expect(AppValidator.formatCurrency(2500000), '2.500.000');
  });

  test('ThousandsSeparatorInputFormatter inserts dots for thousands and millions', () {
    final formatter = ThousandsSeparatorInputFormatter();
    String format(String input) => formatter
        .formatEditUpdate(
          const TextEditingValue(text: ''),
          TextEditingValue(
            text: input,
            selection: TextSelection.collapsed(offset: input.length),
          ),
        )
        .text;

    expect(format('3500'), '3.500');
    expect(format('2500000'), '2.500.000');
    expect(format('12500000'), '12.500.000');
    expect(format('0'), '0');
  });

  test('PhieuKhaoSatTable enforces skip logic when coBaiGiuXe is 0', () {
    final phieu = PhieuKhaoSatTable(
      maNhaTro: 'NT001',
      maCtv: 'CTV01',
      coBaiGiuXe: 0,
      phiGuiXe: 100000,
      coWifi: 0,
      phiWifi: 50000,
    );
    final json = phieu.toApiJson();
    expect(json['coBaiGiuXe'], isFalse);
    expect(json['phiGuiXe'], isNull);
    expect(json['coWifi'], isFalse);
    expect(json['phiWifi'], isNull);
  });

  testWidgets('FigmaCheckboxTile toggles visual selection state', (tester) async {
    bool checked = false;
    await tester.pumpWidget(
      MaterialApp(
        theme: AppThemeData.lightTheme,
        home: Scaffold(
          body: StatefulBuilder(
            builder: (context, setState) => FigmaCheckboxTile(
              label: 'Nhà vệ sinh riêng',
              value: checked,
              onChanged: (v) => setState(() => checked = v),
            ),
          ),
        ),
      ),
    );

    expect(find.text('Nhà vệ sinh riêng'), findsOneWidget);
    expect(find.text('✓'), findsNothing);

    await tester.tap(find.text('Nhà vệ sinh riêng'));
    await tester.pumpAndSettle();

    expect(find.text('✓'), findsOneWidget);
  });
}
