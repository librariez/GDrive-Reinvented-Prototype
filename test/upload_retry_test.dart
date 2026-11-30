import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:gdrive_reinvent/main.dart';
import 'package:gdrive_reinvent/mockfile/app_state.dart';
import 'package:gdrive_reinvent/pages/uploads.dart';
import 'package:gdrive_reinvent/mockfile/file_type_icon.dart';
import 'package:gdrive_reinvent/theme/app_theme.dart';
import 'package:provider/provider.dart';

Future<void> _pumpUntilUploadStops(WidgetTester tester, UploadItem item) async {
  for (
    var tick = 0;
    tick < 300 && item.status == UploadStatus.uploading;
    tick++
  ) {
    await tester.pump(const Duration(milliseconds: 500));
  }
}

void main() {
  testWidgets(
    'concurrent uploads use different speeds and finish at different times',
    (tester) async {
      final state = AppState()..setAudioCue(false);
      state.enqueueUpload(fileName: 'slow.txt', sizeMb: 20);
      state.enqueueUpload(fileName: 'fast.txt', sizeMb: 20);

      final firstStarted = state.uploadQueue.last;
      final secondStarted = state.uploadQueue.first;
      expect(
        firstStarted.speedMbPerSecond,
        greaterThan(secondStarted.speedMbPerSecond),
      );

      for (var tick = 0; tick < 4; tick++) {
        await tester.pump(const Duration(milliseconds: 500));
      }

      expect(firstStarted.status, UploadStatus.completed);
      expect(secondStarted.status, UploadStatus.uploading);
      state.dispose();
    },
  );

  testWidgets('upload history has no audio cue controls', (tester) async {
    final state = AppState()..setAudioCue(false);

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(body: UploadsPage(appState: state)),
      ),
    );

    expect(find.text('Audio cue'), findsNothing);
    expect(find.text('Test sound'), findsNothing);
    state.dispose();
  });

  testWidgets('upload history uses the matching video icon', (tester) async {
    final state = AppState()..setAudioCue(false);
    state.enqueueUpload(fileName: 'screen_recording.mp4', sizeMb: 1);
    final item = state.uploadQueue.single;

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(body: UploadsPage(appState: state)),
      ),
    );
    await _pumpUntilUploadStops(tester, item);

    final movieIcon = tester.widget<Icon>(find.byIcon(Icons.movie));
    final imageIcon = fileTypeIcon('image') as Icon;
    expect(movieIcon.color, imageIcon.color);
    state.dispose();
  });

  testWidgets('upload history filters match view toggle colors', (
    tester,
  ) async {
    final state = AppState()..setAudioCue(false);
    final scheme = AppTheme.lightTheme.colorScheme;

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.lightTheme,
        home: Scaffold(body: UploadsPage(appState: state)),
      ),
    );

    final allChip = tester.widget<ChoiceChip>(
      find.widgetWithText(ChoiceChip, 'All (0)'),
    );
    expect(allChip.selectedColor, scheme.tertiaryContainer);
    expect(allChip.backgroundColor, scheme.secondaryContainer);

    await tester.tap(find.text('Completed (0)'));
    await tester.pump();
    final completedChip = tester.widget<ChoiceChip>(
      find.widgetWithText(ChoiceChip, 'Completed (0)'),
    );
    expect(completedChip.selected, isTrue);
    expect(completedChip.selectedColor, scheme.tertiaryContainer);
    expect(completedChip.backgroundColor, scheme.secondaryContainer);
    state.dispose();
  });

  testWidgets('upload information shows full name and storage', (tester) async {
    final state = AppState()..setAudioCue(false);
    const fileName = 'A_very_long_uploaded_file_name_final_report.pdf';
    state.enqueueUpload(fileName: fileName, sizeMb: 7);

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(body: UploadsPage(appState: state)),
      ),
    );
    await tester.tap(find.byTooltip('View information'));
    await tester.pumpAndSettle();

    final dialog = find.byType(AlertDialog);
    expect(
      find.descendant(of: dialog, matching: find.text(fileName)),
      findsOneWidget,
    );
    expect(find.text('File size: 7 MB'), findsOneWidget);
    expect(
      find.descendant(
        of: dialog,
        matching: find.text(
          'Storage: ${state.usedStorageMb} / ${state.maxStorageMb} MB',
        ),
      ),
      findsOneWidget,
    );
    expect(tester.takeException(), isNull);

    await tester.tap(find.text('Close'));
    await tester.pumpAndSettle();
    state.dispose();
  });

  testWidgets('retry restarts an offline upload after Wi-Fi is restored', (
    tester,
  ) async {
    final state = AppState()..setWifiConnected(false);
    state.enqueueUpload(fileName: 'retry.txt', sizeMb: 1);
    final item = state.uploadQueue.single;
    expect(item.status, UploadStatus.pausedOffline);

    state.setWifiConnected(true);
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(body: UploadsPage(appState: state)),
      ),
    );

    await tester.tap(find.byTooltip('Retry'));
    await tester.pump();
    expect(item.status, UploadStatus.uploading);

    await _pumpUntilUploadStops(tester, item);

    expect(item.status, UploadStatus.completed);
    state.dispose();
  });

  testWidgets('retry restarts a failed upload after storage is freed', (
    tester,
  ) async {
    final state = AppState()..setStorageNearFull();
    state.enqueueUpload(fileName: 'retry.txt', sizeMb: 101);
    final item = state.uploadQueue.single;
    expect(item.status, UploadStatus.failed);

    for (final file in List.of(state.files)) {
      state.deleteFile(file.id);
    }

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(body: UploadsPage(appState: state)),
      ),
    );

    await tester.tap(find.byTooltip('Retry'));
    await tester.pump();
    expect(item.status, UploadStatus.uploading);

    await _pumpUntilUploadStops(tester, item);

    expect(item.status, UploadStatus.completed);
    state.dispose();
  });

  testWidgets('upload completion feedback has a ScaffoldMessenger', (
    tester,
  ) async {
    final state = AppState()..setAudioCue(false);
    state.enqueueUpload(fileName: 'complete.txt', sizeMb: 1);

    await tester.pumpWidget(
      ChangeNotifierProvider<AppState>.value(
        value: state,
        child: const GDrive(),
      ),
    );

    await _pumpUntilUploadStops(tester, state.uploadQueue.single);

    expect(state.uploadQueue.single.status, UploadStatus.completed);
    expect(find.byType(SnackBar), findsOneWidget);
    expect(
      tester.widget<SnackBar>(find.byType(SnackBar)).backgroundColor,
      Colors.green.shade800,
    );
    expect(tester.takeException(), isNull);
    await tester.pump(const Duration(milliseconds: 2500));
    state.dispose();
  });

  testWidgets('upload error feedback is red', (tester) async {
    final state = AppState()
      ..setAudioCue(false)
      ..setStorageNearFull();

    await tester.pumpWidget(
      ChangeNotifierProvider<AppState>.value(
        value: state,
        child: const GDrive(),
      ),
    );

    state.enqueueUpload(fileName: 'failed.txt', sizeMb: 101);
    await tester.pump();

    expect(find.byType(SnackBar), findsOneWidget);
    expect(
      tester.widget<SnackBar>(find.byType(SnackBar)).backgroundColor,
      const Color(0xFFB00020),
    );
    await tester.pump(const Duration(milliseconds: 2500));
    state.dispose();
  });

  testWidgets('completed uploads can be deleted from history', (tester) async {
    final state = AppState()..setAudioCue(false);
    state.enqueueUpload(fileName: 'history.txt', sizeMb: 1);
    final item = state.uploadQueue.single;

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(body: UploadsPage(appState: state)),
      ),
    );
    await _pumpUntilUploadStops(tester, item);

    expect(item.status, UploadStatus.completed);
    expect(find.text('history.txt'), findsOneWidget);

    await tester.tap(find.byTooltip('Delete from history'));
    await tester.pump();

    expect(state.uploadQueue, isEmpty);
    expect(find.text('history.txt'), findsNothing);
    state.dispose();
  });

  testWidgets('failed uploads can be deleted from history', (tester) async {
    final state = AppState()
      ..setAudioCue(false)
      ..setStorageNearFull();
    state.enqueueUpload(fileName: 'failed.txt', sizeMb: 101);
    final item = state.uploadQueue.single;

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(body: UploadsPage(appState: state)),
      ),
    );

    expect(item.status, UploadStatus.failed);
    await tester.tap(find.byTooltip('Delete from history'));
    await tester.pump();

    expect(state.uploadQueue, isEmpty);
    expect(find.text('failed.txt'), findsNothing);
    state.dispose();
  });

  testWidgets('all history can be deleted without removing active uploads', (
    tester,
  ) async {
    final state = AppState()..setAudioCue(false);
    state.enqueueUpload(fileName: 'completed.txt', sizeMb: 1);
    final completed = state.uploadQueue.single;
    await _pumpUntilUploadStops(tester, completed);
    expect(completed.status, UploadStatus.completed);

    state.setStorageNearFull();
    state.enqueueUpload(fileName: 'failed.txt', sizeMb: 101);
    state.enqueueUpload(fileName: 'active.txt', sizeMb: 1);
    final active = state.uploadQueue.first;
    expect(active.status, UploadStatus.uploading);

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(body: UploadsPage(appState: state)),
      ),
    );
    expect(find.text('Delete all from history'), findsOneWidget);

    await tester.tap(find.text('Delete all from history'));
    await tester.pump();

    expect(state.uploadQueue, [active]);
    expect(active.status, UploadStatus.uploading);
    expect(find.text('completed.txt'), findsNothing);
    expect(find.text('failed.txt'), findsNothing);
    expect(find.text('active.txt'), findsOneWidget);
    state.dispose();
  });
}
