import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import 'package:gdrive_reinvent/mockfile/app_state.dart';
import 'package:gdrive_reinvent/mockfile/mock_file_item.dart';
import 'package:gdrive_reinvent/pages/files.dart';
import 'package:gdrive_reinvent/pages/folder_simulation_page.dart';
import 'package:gdrive_reinvent/pages/home.dart';
import 'package:gdrive_reinvent/upload_picker/screens/upload_picker_screen.dart';
import 'package:gdrive_reinvent/upload_picker/state/upload_state_extension.dart';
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

  test('file name lookup is scoped to the parent folder', () {
    final state = AppState();

    expect(
      state.findByName(
        'Screenshot_213208.jpg',
        parentFolderId: 'link-folder-1',
      ),
      isNotNull,
    );
    expect(state.findByName('Screenshot_213208.jpg'), isNull);
    expect(
      state.findByName(
        'Screenshot_213208.jpg',
        parentFolderId: 'link-folder-2',
      ),
      isNull,
    );

    state.dispose();
  });

  testWidgets('picker allows a name that exists only in another folder', (
    tester,
  ) async {
    final state = AppState()..setAudioCue(false);
    await tester.pumpWidget(
      ChangeNotifierProvider<AppState>.value(
        value: state,
        child: const MaterialApp(
          home: UploadPickerScreen(destinationFolderId: 'link-folder-2'),
        ),
      ),
    );

    await tester.tap(find.text('Screenshot_213208.jpg'));
    await tester.pump();
    await tester.tap(find.text('Select (1)'));
    await tester.pumpAndSettle();

    expect(find.byType(AlertDialog), findsNothing);
    expect(state.uploadQueue.single.fileName, 'Screenshot_213208.jpg');
    expect(state.uploadQueue.single.parentFolderId, 'link-folder-2');

    await tester.pumpWidget(const SizedBox.shrink());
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
      'GROUP 8_BSCS_Final_Report_v3.docx',
      'Lecture_Notes.pdf',
      'Project_Video_Final.mp4',
      'Thesis_Draft_Chapter_1.docx',
    ]);

    state.dispose();
  });

  testWidgets('folders show total size and deletion removes their contents', (
    tester,
  ) async {
    final state = AppState()..setAudioCue(false);
    final folder = state.files.firstWhere(
      (item) => item.name == 'Capstone_Photos',
    );
    final nestedFolder = MockFileItem(
      id: 'nested-folder',
      name: 'Nested',
      type: 'folder',
      sizeMb: 0,
      parentFolderId: folder.id,
    );
    state.files.add(nestedFolder);
    state.addFile(
      name: 'Nested file.pdf',
      type: 'file',
      sizeMb: 5,
      isShared: false,
      parentFolderId: nestedFolder.id,
    );
    final originalStorageMb = state.usedStorageMb;

    await tester.pumpWidget(
      ChangeNotifierProvider<AppState>.value(
        value: state,
        child: const MaterialApp(home: Scaffold(body: FilePage())),
      ),
    );

    expect(find.text('7 MB'), findsNothing);
    state.setGridView(true);
    await tester.pumpAndSettle();
    expect(find.text('7 MB'), findsNothing);
    state.setGridView(false);
    await tester.pumpAndSettle();

    final folderCard = find.ancestor(
      of: find.text(folder.name),
      matching: find.byType(FileGestureDetector),
    );
    await tester.tap(
      find.descendant(of: folderCard, matching: find.byIcon(Icons.more_vert)),
    );
    await tester.pumpAndSettle();
    expect(find.text('7 MB'), findsNothing);
    await tester.tap(find.text('View information'));
    await tester.pumpAndSettle();
    expect(find.text('Size: 7 MB'), findsOneWidget);
    await tester.tap(find.text('Close'));
    await tester.pumpAndSettle();
    expect(find.text('7 MB'), findsNothing);

    await tester.tap(
      find.descendant(of: folderCard, matching: find.byIcon(Icons.more_vert)),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Delete'));
    await tester.pumpAndSettle();
    expect(find.text('Deleted "Capstone_Photos"'), findsOneWidget);

    expect(state.files.any((item) => item.id == folder.id), isFalse);
    expect(state.files.any((item) => item.id == nestedFolder.id), isFalse);
    expect(
      state.files.any((item) => item.name == 'Screenshot_213208.jpg'),
      isFalse,
    );
    expect(state.files.any((item) => item.name == 'Nested file.pdf'), isFalse);
    expect(state.usedStorageMb, originalStorageMb - 7);

    await tester.tap(find.text('Undo'));
    await tester.pumpAndSettle();
    expect(state.files.any((item) => item.id == folder.id), isTrue);
    expect(state.files.any((item) => item.id == nestedFolder.id), isTrue);
    expect(
      state.files.any((item) => item.name == 'Screenshot_213208.jpg'),
      isTrue,
    );
    expect(state.files.any((item) => item.name == 'Nested file.pdf'), isTrue);
    expect(state.usedStorageMb, originalStorageMb);

    await tester.pumpWidget(const SizedBox.shrink());
    state.dispose();
  });

  testWidgets('shared mock files appear in Shared but not Files', (
    tester,
  ) async {
    final state = AppState()..setAudioCue(false);
    state.addFile(
      name: 'Shared mock.pdf',
      type: 'file',
      sizeMb: 3,
      isShared: true,
    );

    await tester.pumpWidget(
      ChangeNotifierProvider<AppState>.value(
        value: state,
        child: const MaterialApp(home: Scaffold(body: FilePage())),
      ),
    );

    expect(find.text('Shared mock.pdf'), findsNothing);
    expect(
      state.sharedItems.any((item) => item.name == 'Shared mock.pdf'),
      isTrue,
    );

    await tester.pumpWidget(const SizedBox.shrink());
    state.dispose();
  });

  testWidgets('folder dots menu generates a link for that folder', (
    tester,
  ) async {
    final state = AppState()..setAudioCue(false);
    final folder = state.files.firstWhere((item) => item.id == 'link-folder-2');

    await tester.pumpWidget(
      ChangeNotifierProvider<AppState>.value(
        value: state,
        child: const MaterialApp(home: Scaffold(body: FilePage())),
      ),
    );

    final folderCard = find.ancestor(
      of: find.text(folder.name),
      matching: find.byType(FileGestureDetector),
    );
    await tester.tap(
      find.descendant(of: folderCard, matching: find.byIcon(Icons.more_vert)),
    );
    await tester.pumpAndSettle();
    expect(find.text('Generate link'), findsOneWidget);

    await tester.tap(find.text('Generate link'));
    await tester.pumpAndSettle();
    expect(
      find.text(
        'https://librariez.github.io/test.github.io/share/link-folder-2',
      ),
      findsOneWidget,
    );

    await tester.pumpWidget(const SizedBox.shrink());
    state.dispose();
  });
}
