import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:provider/provider.dart';

import 'package:frontend/providers/theme_provider.dart';
import 'package:frontend/screens/lock_screen.dart';
import 'package:frontend/screens/more_screen.dart';
import 'package:frontend/screens/splash_screen.dart';
import 'package:frontend/theme/app_theme.dart';
import 'package:frontend/widgets/error_state.dart';
import 'package:frontend/widgets/salingka_loading.dart';
import 'package:frontend/widgets/status_chip.dart';

void main() {
  setUpAll(() async {
    await initializeDateFormatting('id_ID');
  });

  testWidgets('MoreScreen renders menu items, security, and switches dark mode', (
    WidgetTester tester,
  ) async {
    final themeProvider = ThemeProvider();

    await tester.pumpWidget(
      ChangeNotifierProvider.value(
        value: themeProvider,
        child: Consumer<ThemeProvider>(
          builder: (_, tp, _) => MaterialApp(
            theme: AppTheme.light,
            darkTheme: AppTheme.dark,
            themeMode: tp.mode,
            home: const MoreScreen(),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Menu & Pengaturan'), findsOneWidget);
    expect(find.text('Tema Tampilan'), findsOneWidget);
    expect(find.text('Repertoar Tari'), findsOneWidget);
    expect(find.text('Peran'), findsOneWidget);
    expect(find.text('Daftar Klien'), findsOneWidget);

    expect(themeProvider.isDark, isFalse);
    await tester.tap(find.text('Gelap'));
    await tester.pumpAndSettle();
    expect(themeProvider.isDark, isTrue);
    expect(themeProvider.mode, ThemeMode.dark);

    await tester.scrollUntilVisible(
      find.text('Ubah Password Aplikasi'),
      200,
      scrollable: find.byType(Scrollable),
    );
    await tester.pumpAndSettle();
    expect(find.text('Pembukuan & Kas Sanggar'), findsOneWidget);
    expect(find.text('Absensi Latihan'), findsOneWidget);
    expect(find.text('Ubah Password Aplikasi'), findsOneWidget);
    expect(find.text('Kunci Aplikasi Sekarang'), findsOneWidget);
  });

  testWidgets('StatusChip without menunggu and ErrorState render properly', (
    WidgetTester tester,
  ) async {
    var retried = false;

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        home: Scaffold(
          body: Column(
            children: [
              const StatusChip('lunas'),
              const StatusChip('dp'),
              ErrorState(
                pesan: 'Server offline',
                onRetry: () => retried = true,
              ),
            ],
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('LUNAS'), findsOneWidget);
    expect(find.text('DP'), findsOneWidget);
    expect(find.text('MENUNGGU'), findsNothing);
    expect(find.text('Koneksi Terkendala'), findsOneWidget);

    await tester.tap(find.text('Coba Lagi'));
    expect(retried, isTrue);
  });

  testWidgets('SplashScreen renders IMAMI Surabaya branding', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        home: const SplashScreen(duration: Duration(seconds: 10)),
      ),
    );
    await tester.pump(const Duration(milliseconds: 1200));

    expect(find.text('Salingka Art & Culture'), findsOneWidget);
    expect(
      find.text('Sanggar Seni & Budaya Minang • IMAMI Surabaya'),
      findsOneWidget,
    );
  });

  testWidgets('LockScreen renders password field and unlock button', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        home: const LockScreen(),
      ),
    );
    await tester.pump(const Duration(milliseconds: 400));

    expect(find.text('Akses Manager Sanggar'), findsOneWidget);
    expect(find.text('Masuk ke Aplikasi'), findsOneWidget);
  });

  testWidgets('SalingkaLoading renders logo animation and message', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        home: const Scaffold(
          body: SalingkaLoading(pesan: 'Memuat data sanggar...'),
        ),
      ),
    );
    await tester.pump(const Duration(milliseconds: 300));

    expect(find.text('Memuat data sanggar...'), findsOneWidget);
  });
}
