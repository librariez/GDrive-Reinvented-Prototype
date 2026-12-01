import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import 'package:gdrive_reinvent/main.dart' as app;
import 'package:gdrive_reinvent/mockfile/app_state.dart';
import 'package:gdrive_reinvent/theme/app_theme.dart';
import 'package:gdrive_reinvent/widgets/demo_button.dart';
import 'package:gdrive_reinvent/widgets/storage_bar.dart';

void main() {
  testWidgets('sidebar uses AppTheme colors and typography', (tester) async {
    final state = AppState()..setShowDemoButton(false);
    await tester.pumpWidget(
      ChangeNotifierProvider<AppState>.value(
        value: state,
        child: const app.GDrive(),
      ),
    );

    await tester.tap(find.byIcon(Icons.menu));
    await tester.pumpAndSettle();

    final theme = AppTheme.lightTheme;
    final drawerContext = tester.element(find.byType(Drawer));
    expect(
      Theme.of(drawerContext).drawerTheme.backgroundColor,
      theme.colorScheme.surfaceContainer,
    );

    final listTileTheme = tester
        .widgetList<ListTileTheme>(find.byType(ListTileTheme))
        .firstWhere(
          (tileTheme) =>
              tileTheme.data.titleTextStyle == theme.textTheme.bodyMedium,
        );
    expect(listTileTheme.data.iconColor, theme.colorScheme.onSurface);
    expect(listTileTheme.data.textColor, theme.colorScheme.onSurface);
    expect(listTileTheme.data.titleTextStyle, theme.textTheme.bodyMedium);

    final googleLetter = tester.widget<Text>(find.text('G'));
    expect(googleLetter.style?.color, const Color(0xFF4285F4));
    expect(tester.widget<Text>(find.text(' Drive')).style, isNull);
    expect(
      tester.widget<Text>(find.textContaining('Mb left')).style,
      theme.textTheme.bodySmall,
    );

    await tester.pumpWidget(const SizedBox.shrink());
    state.dispose();
  });

  testWidgets(
    'demo control stays above the app without layout or hero errors',
    (tester) async {
      await tester.pumpWidget(
        ChangeNotifierProvider(
          create: (_) => AppState(),
          child: const app.GDrive(),
        ),
      );
      expect(
        find.descendant(of: find.byType(AppBar), matching: find.text('Home')),
        findsOneWidget,
      );
      expect(tester.takeException(), isNull);

      final demoButtonFinder = find.descendant(
        of: find.byType(DemoButton),
        matching: find.byIcon(Icons.tune),
      );
      final demoFabFinder = find.ancestor(
        of: demoButtonFinder,
        matching: find.byType(FloatingActionButton),
      );
      expect(
        tester.widget<FloatingActionButton>(demoFabFinder).backgroundColor,
        const Color(0xFFE0E0E0),
      );

      await tester.tap(find.byIcon(Icons.tune));
      await tester.pumpAndSettle();
      final demoCardFinder = find.descendant(
        of: find.byType(DemoButton),
        matching: find.byType(Card),
      );
      expect(
        tester.widget<Card>(demoCardFinder).color,
        const Color(0xFFE0E0E0),
      );
      await tester.tap(find.text('Create Mock File'));
      await tester.pumpAndSettle();
      expect(find.byType(AlertDialog), findsOneWidget);
      expect(tester.takeException(), isNull);

      await tester.tap(find.text('Cancel'));
      await tester.pumpAndSettle();
      await tester.tap(find.byTooltip('Minimize'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Shared'));
      await tester.pumpAndSettle();
      expect(
        find.descendant(of: find.byType(AppBar), matching: find.text('Shared')),
        findsOneWidget,
      );
      await tester.tap(find.text('Files'));
      await tester.pumpAndSettle();
      expect(
        find.descendant(of: find.byType(AppBar), matching: find.text('Files')),
        findsOneWidget,
      );
      expect(tester.takeException(), isNull);

      await tester.tap(find.byIcon(Icons.menu));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Uploads'));
      await tester.pumpAndSettle();

      expect(find.byType(DemoButton), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('documentation and FAQs are available above storage in menu', (
    tester,
  ) async {
    await tester.pumpWidget(
      ChangeNotifierProvider(
        create: (_) => AppState(),
        child: const app.GDrive(),
      ),
    );

    await tester.tap(find.byIcon(Icons.menu));
    await tester.pumpAndSettle();

    final uploadsY = tester.getTopLeft(find.text('Uploads')).dy;
    final documentationY = tester.getTopLeft(find.text('Documentation')).dy;
    final faqsY = tester.getTopLeft(find.text('FAQs')).dy;
    final storageY = tester.getTopLeft(find.byType(StorageBar)).dy;
    expect(uploadsY < documentationY, isTrue);
    expect(documentationY < faqsY, isTrue);
    expect(faqsY < storageY, isTrue);

    await tester.tap(find.text('Documentation'));
    await tester.pumpAndSettle();
    expect(
      find.descendant(
        of: find.byType(AppBar),
        matching: find.text('Documentation'),
      ),
      findsOneWidget,
    );
    expect(find.text('Using Drive'), findsOneWidget);

    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();
    await tester.tap(find.byIcon(Icons.menu));
    await tester.pumpAndSettle();
    await tester.tap(find.text('FAQs'));
    await tester.pumpAndSettle();
    expect(
      find.descendant(of: find.byType(AppBar), matching: find.text('FAQs')),
      findsOneWidget,
    );
    expect(find.text('Why did an upload fail?'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
