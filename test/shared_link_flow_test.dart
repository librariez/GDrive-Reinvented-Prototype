import 'package:flutter_test/flutter_test.dart';
import 'package:gdrive_reinvent/flows/shared_link_flow.dart';
import 'package:gdrive_reinvent/main.dart' as app;
import 'package:gdrive_reinvent/mockfile/app_state.dart';
import 'package:gdrive_reinvent/pages/link_preview_page.dart';
import 'package:gdrive_reinvent/widgets/demo_button.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

void main() {
  test('shared link uses HTTPS and encodes item IDs', () {
    final link = sharedLinkUriFor('folder with spaces');

    expect(
      link.toString(),
      'https://librariez.github.io/share/folder%20with%20spaces',
    );
    expect(sharedLinkItemIdFromRoute(link.toString()), 'folder with spaces');
    expect(
      sharedLinkItemIdFromRoute('/share/folder%20with%20spaces'),
      'folder with spaces',
    );
    expect(
      sharedLinkItemIdFromRoute('gdrive-reinvent://share/folder-1'),
      'folder-1',
    );
    expect(
      sharedLinkItemIdFromRoute('https://librariez.github.io/share/folder-1'),
      'folder-1',
    );
    expect(
      sharedLinkItemIdFromRoute(
        'https://librariez.github.io/test.github.io/share/folder-1',
      ),
      'folder-1',
    );
  });

  test(
    'shared link routes accept internal paths and reject malformed links',
    () {
      expect(sharedLinkItemIdFromRoute('/share/folder-1'), 'folder-1');
      expect(
        sharedLinkItemIdFromRoute('gdrive-reinvent://other/folder-1'),
        isNull,
      );
      expect(sharedLinkItemIdFromRoute('gdrive-reinvent://share'), isNull);
    },
  );

  testWidgets('initial HTTPS link opens the GoRouter share route', (
    tester,
  ) async {
    final state = AppState()..setShowDemoButton(false);
    await tester.pumpWidget(
      ChangeNotifierProvider<AppState>.value(
        value: state,
        child: app.GDrive(
          initialLink: Uri.parse(
            'https://librariez.github.io/share/link-folder-1',
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byType(LinkPreviewPage), findsOneWidget);
    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();

    expect(find.byType(LinkPreviewPage), findsNothing);
    expect(
      find.descendant(of: find.byType(AppBar), matching: find.text('Shared')),
      findsOneWidget,
    );

    await tester.pumpWidget(const SizedBox.shrink());
    state.dispose();
  });

  testWidgets('demo controls omit share, sound, and upload shortcuts', (
    tester,
  ) async {
    final state = AppState()..setShowDemoButton(true);
    await tester.pumpWidget(
      ChangeNotifierProvider<AppState>.value(
        value: state,
        child: const app.GDrive(),
      ),
    );

    await tester.tap(
      find.descendant(
        of: find.byType(DemoButton),
        matching: find.byIcon(Icons.tune),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Generate shared link'), findsNothing);
    expect(find.text('Test Sound (Chime)'), findsNothing);
    expect(find.text('Test Sound (Error)'), findsNothing);
    expect(find.text('Upload Normal File (15 MB)'), findsNothing);
    expect(find.text('Upload Large File (150 MB)'), findsNothing);

    await tester.pumpWidget(const SizedBox.shrink());
    state.dispose();
  });
}
