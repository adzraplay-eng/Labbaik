import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:labbaik/app.dart';
import 'package:labbaik/core/constants/app_strings.dart';
import 'package:labbaik/core/theme/app_colors.dart';
import 'package:labbaik/core/theme/app_theme.dart';
import 'package:labbaik/core/theme/theme_providers.dart';
import 'package:labbaik/core/utils/date_format.dart';
import 'package:labbaik/shared/widgets/arabic_text.dart';
import 'package:labbaik/shared/widgets/illustrations.dart';
import 'package:labbaik/shared/widgets/pattern_banner.dart';
import 'package:labbaik/shared/widgets/labbaik_button.dart';
import 'package:labbaik/shared/widgets/state_views.dart';
import 'package:material_ui/material_ui.dart';

/// Starts the full app. Google Fonts is switched off because tests have no
/// internet connection.
Future<void> pumpApp(WidgetTester tester) async {
  await tester.pumpWidget(
    ProviderScope(
      overrides: [useGoogleFontsProvider.overrideWithValue(false)],
      child: const LabbaikApp(),
    ),
  );
  await tester.pumpAndSettle();
}

/// Wraps a single widget in the Labbaik theme for widget tests.
Widget themed(Widget child) => ProviderScope(
  overrides: [useGoogleFontsProvider.overrideWithValue(false)],
  child: MaterialApp(
    theme: AppTheme.light(useGoogleFonts: false),
    home: Scaffold(body: child),
  ),
);

void main() {
  group('App start and routing', () {
    testWidgets('opens on the home page with the app name', (tester) async {
      await pumpApp(tester);
      expect(find.text(AppStrings.appName), findsOneWidget);
      expect(find.text(AppStrings.appNameArabic), findsOneWidget);
    });

    testWidgets('each main section opens and can go back', (tester) async {
      await pumpApp(tester);
      for (final title in [
        AppStrings.ibadah,
        AppStrings.sedekah,
        AppStrings.knowledge,
      ]) {
        await tester.ensureVisible(find.text(title));
        await tester.pumpAndSettle();
        await tester.tap(find.text(title));
        await tester.pumpAndSettle();
        expect(
          find.text(AppStrings.comingSoon),
          findsOneWidget,
          reason: '$title page should open',
        );

        await tester.tap(find.byType(BackButton));
        await tester.pumpAndSettle();
        expect(find.text(AppStrings.appName), findsOneWidget);
      }
    });
  });

  group('Design system', () {
    test('light theme uses the Labbaik palette', () {
      final theme = AppTheme.light(useGoogleFonts: false);
      expect(theme.colorScheme.primary, AppColors.emerald);
      expect(theme.colorScheme.secondary, AppColors.darkGreen);
      expect(theme.scaffoldBackgroundColor, AppColors.cream);
      expect(theme.useMaterial3, isTrue);
    });

    testWidgets('ArabicText renders right-to-left', (tester) async {
      await tester.pumpWidget(
        themed(const ArabicText(AppStrings.appNameArabic)),
      );
      final text = tester.widget<Text>(find.text(AppStrings.appNameArabic));
      expect(text.textDirection, TextDirection.rtl);
      expect(text.textAlign, TextAlign.right);
    });

    testWidgets('LabbaikButton blocks taps while loading', (tester) async {
      var taps = 0;
      await tester.pumpWidget(
        themed(
          LabbaikButton(
            label: 'Kirim',
            isLoading: true,
            onPressed: () => taps++,
          ),
        ),
      );
      expect(find.byType(CircularProgressIndicator), findsOneWidget);
      await tester.tap(find.byType(FilledButton));
      expect(taps, 0);
    });

    test('dates are written in Indonesian', () {
      expect(
        AppDateFormat.fullDate(DateTime(2026, 12, 14)),
        'Senin, 14 Desember 2026',
      );
      expect(
        AppDateFormat.fullDate(DateTime(2027, 1, 3)),
        'Minggu, 3 Januari 2027',
      );
    });

    test('every colour tone is readable (contrast at least 4.5:1)', () {
      double luminance(Color c) => c.computeLuminance();
      for (final tone in AppTone.values) {
        final light = luminance(tone.background);
        final dark = luminance(tone.foreground);
        final ratio = (light + 0.05) / (dark + 0.05);
        expect(ratio, greaterThanOrEqualTo(4.5), reason: tone.name);
      }
    });

    testWidgets('pattern banner and illustrations draw without errors', (
      tester,
    ) async {
      await tester.pumpWidget(
        themed(
          const PatternBanner(
            trailing: KaabaIllustration(),
            child: Column(children: [LanternIllustration(), Text('Banner')]),
          ),
        ),
      );
      expect(find.text('Banner'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('ErrorView shows a retry button that works', (tester) async {
      var retried = false;
      await tester.pumpWidget(
        themed(
          ErrorView(
            message: 'Tidak ada koneksi',
            onRetry: () => retried = true,
          ),
        ),
      );
      await tester.tap(find.text(AppStrings.retry));
      expect(retried, isTrue);
    });
  });
}
