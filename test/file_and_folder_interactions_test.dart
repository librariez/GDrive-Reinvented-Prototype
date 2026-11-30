import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import 'package:gdrive_reinvent/mockfile/app_state.dart';
import 'package:gdrive_reinvent/pages/files.dart';
import 'package:gdrive_reinvent/pages/folder_simulation_page.dart';
import 'package:gdrive_reinvent/pages/home.dart';
import 'package:gdrive_reinvent/upload_picker/screens/upload_picker_screen.dart';
import 'package:gdrive_reinvent/upload_picker/widgets/add_fab.dart';
import 'package:gdrive_reinvent/widgets/file_gesture_detector.dart';
import 'package:gdrive_reinvent/widgets/upload_queue_banner.dart';

void main() {
  testWidgets('files open and folder upload launches the picker', (
    tester,
  ) async {
    final state = AppState()..setAudioCue(false);
    final file = state.files.firstWhere((item) => item.type != 'folder');
    final folder = state.files.firstWhere((item) => item.type == 'folder');

    await tester.pumpWidget(
      ChangeNotifierProvider<AppState>.value(
        value: state,
        child: MaterialApp(
          home: Scaffold(
            body: Builder(
              builder: (context) => Column(
                children: [
                  FileGestureDetector(
                    item: file,
                    isGridView: false,
                    onMore: null,
                  ),
                  FileGestureDetector(
                    item: folder,
                    isGridView: false,
                    onMore: null,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.text(file.name));
    await tester.pumpAndSettle();
    expect(find.text('Open'), findsOneWidget);
    await tester.tap(find.text('Open'));
    await tester.pumpAndSettle();
    expect(find.text('Opened ${file.name}'), findsOneWidget);

    await tester.tap(find.text(folder.name));
    await tester.pumpAndSettle();
    expect(find.byType(FolderSimulationPage), findsOneWidget);
    expect(find.text('Screenshot_213208.jpg'), findsOneWidget);
    expect(find.byTooltip('New'), findsOneWidget);
    await tester.tap(find.byTooltip('New'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Upload'));
    await tester.pumpAndSettle();
    expect(find.byType(UploadPickerScreen), findsOneWidget);

    await tester.tap(find.text('IMG_20261120_0845.jpg'));
    await tester.pump();
    await tester.tap(find.text('Select (1)'));
    await tester.pumpAndSettle();
    expect(state.uploadQueue.single.fileName, 'IMG_20261120_0845.jpg');
    expect(find.byType(UploadQueueBanner), findsOneWidget);
    expect(find.text('IMG_20261120_0845.jpg'), findsOneWidget);

    for (var tick = 0; tick < 10; tick++) {
      await tester.pump(const Duration(milliseconds: 500));
    }
    expect(state.uploadQueue.single.status, UploadStatus.completed);
    expect(state.recentItems.first.name, 'IMG_20261120_0845.jpg');
    final uploaded = state.files.firstWhere(
      (item) => item.name == 'IMG_20261120_0845.jpg',
    );
    expect(uploaded.parentFolderId, folder.id);
    expect(find.text('IMG_20261120_0845.jpg'), findsOneWidget);
    final uploadedItem = find.ancestor(
      of: find.text('IMG_20261120_0845.jpg'),
      matching: find.byType(FileGestureDetector),
    );
    await tester.tap(
      find.descendant(of: uploadedItem, matching: find.byIcon(Icons.more_vert)),
    );
    await tester.pumpAndSettle();
    expect(find.text('View information'), findsOneWidget);
    await tester.tap(find.text('View information'));
    await tester.pumpAndSettle();
    expect(find.text('Size: 3 MB'), findsOneWidget);
    await tester.tap(find.text('Close'));
    await tester.pumpAndSettle();

    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pumpWidget(
      ChangeNotifierProvider<AppState>.value(
        value: state,
        child: const MaterialApp(home: Scaffold(body: HomePage())),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('IMG_20261120_0845.jpg'), findsOneWidget);

    state.dispose();
  });

  testWidgets('opening a file moves it to the top of Home recents', (
    tester,
  ) async {
    final state = AppState()..setAudioCue(false);
    final file = state.files.firstWhere(
      (item) => item.name == 'Lecture_Notes.pdf',
    );
    expect(file.isRecent, isFalse);

    await tester.pumpWidget(
      ChangeNotifierProvider<AppState>.value(
        value: state,
        child: MaterialApp(
          home: Scaffold(
            body: FileGestureDetector(
              item: file,
              isGridView: false,
              onMore: null,
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.text(file.name));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Open'));
    await tester.pumpAndSettle();

    expect(state.recentItems.first, same(file));
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pumpWidget(
      ChangeNotifierProvider<AppState>.value(
        value: state,
        child: const MaterialApp(home: Scaffold(body: HomePage())),
      ),
    );
    await tester.pumpAndSettle();

    final homeItems = tester
        .widgetList<FileGestureDetector>(find.byType(FileGestureDetector))
        .map((item) => item.item.name);
    expect(homeItems.first, file.name);

    state.dispose();
  });

  testWidgets('main Upload action opens the shared picker screen', (
    tester,
  ) async {
    final state = AppState();
    await tester.pumpWidget(
      ChangeNotifierProvider<AppState>.value(
        value: state,
        child: MaterialApp(home: Scaffold(floatingActionButton: AddFab())),
      ),
    );

    await tester.tap(find.byTooltip('New'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Upload'));
    await tester.pumpAndSettle();

    expect(find.byType(UploadPickerScreen), findsOneWidget);
    state.dispose();
  });

  testWidgets('file page sorts folders first and all names alphabetically', (
    tester,
  ) async {
    final state = AppState();
    await tester.pumpWidget(
      ChangeNotifierProvider<AppState>.value(
        value: state,
        child: const MaterialApp(home: Scaffold(body: FilePage())),
      ),
    );

    final names = tester
        .widgetList<FileGestureDetector>(find.byType(FileGestureDetector))
        .map((item) => item.item.name)
        .toList();
    expect(names, [
      'Capstone_Photos',
      'Z_Photos',
      'GROUP 5_BSCS_Final_Report_v3.docx',
      'Lecture_Notes.pdf',
      'Project_Video_Final.mp4',
      'Thesis_Draft_Chapter_1.docx',
    ]);

    state.dispose();
  });
}
