import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:gdrive_reinvent/main.dart';
import 'package:gdrive_reinvent/mockfile/app_state.dart';
import 'package:gdrive_reinvent/pages/uploads.dart';
import 'package:provider/provider.dart';

void main() {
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

    for (var tick = 0; tick < 9; tick++) {
      await tester.pump(const Duration(milliseconds: 500));
    }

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

    for (var tick = 0; tick < 9; tick++) {
      await tester.pump(const Duration(milliseconds: 500));
    }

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

    for (var tick = 0; tick < 9; tick++) {
      await tester.pump(const Duration(milliseconds: 500));
    }

    expect(state.uploadQueue.single.status, UploadStatus.completed);
    expect(find.byType(SnackBar), findsOneWidget);
    expect(tester.takeException(), isNull);
    state.dispose();
  });
}
