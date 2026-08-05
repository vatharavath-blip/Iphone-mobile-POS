import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:phteah_ko_chum_mobile_pos/main.dart';
import 'package:phteah_ko_chum_mobile_pos/features/menu/menu_provider.dart';
import 'package:phteah_ko_chum_mobile_pos/features/tables/table_provider.dart';
import 'package:phteah_ko_chum_mobile_pos/features/order/order_provider.dart';
import 'package:phteah_ko_chum_mobile_pos/features/reports/report_provider.dart';
import 'package:phteah_ko_chum_mobile_pos/providers/settings_provider.dart';

void main() {
  testWidgets('Welcome Splash Screen & Mobile POS Smoke Test', (WidgetTester tester) async {
    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider(create: (_) => MenuProvider()),
          ChangeNotifierProvider(create: (_) => TableProvider()),
          ChangeNotifierProvider(create: (_) => OrderProvider()),
          ChangeNotifierProvider(create: (_) => ReportProvider()),
          ChangeNotifierProvider(create: (_) => SettingsProvider()),
        ],
        child: const PhteahKoChumMobilePosApp(),
      ),
    );

    // Verify Welcome Splash Screen renders
    expect(find.text('ផ្ទះគោជុំ'), findsOneWidget);
    expect(find.text('ចាប់ផ្តើម'), findsOneWidget);
  });
}
