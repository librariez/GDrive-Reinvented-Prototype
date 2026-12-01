import 'dart:async';

import 'package:flutter/foundation.dart';

import 'mock_file_item.dart';
import '../services/feedback_sound.dart';

enum UploadStatus {
  queued,
  uploading,
  paused, // Manual pause (optional task)
  pausedOffline, // Wi-Fi dropped mid-upload
  failed, // Storage full error
  completed,
}

class UploadItem {
  final String id;
  final String fileName;
  final int sizeMb;
  final String? fileType;
  final String? parentFolderId;
  final double speedMbPerSecond;
  double progress; // 0.0 to 1.0
  UploadStatus status;
  String? errorReason;

  UploadItem({
    required this.id,
    required this.fileName,
    required this.sizeMb,
    this.fileType,
    this.parentFolderId,
    required this.speedMbPerSecond,
    this.progress = 0.0,
    this.status = UploadStatus.queued,
    this.errorReason,
  });

  /// Converts 0.0–1.0 progress into 0–100 for circular rings and error messages
  int get percent => (progress * 100).round();

  String get remainingTimeLabel {
    final seconds = sizeMb <= 0
        ? 0
        : ((1 - progress).clamp(0.0, 1.0) * sizeMb / speedMbPerSecond).ceil();
    if (seconds >= 60) {
      return '${seconds ~/ 60} min ${seconds % 60} sec remaining';
    }
    return '$seconds sec remaining';
  }

  /// Determines whether the item should stay visible in the queue banner & list
  bool get isActiveInQueue =>
      status == UploadStatus.queued ||
      status == UploadStatus.uploading ||
      status == UploadStatus.paused ||
      status == UploadStatus.pausedOffline ||
      status == UploadStatus.failed;
}

class DeletedFileSnapshot {
  const DeletedFileSnapshot({required this.item, required this.index});

  final MockFileItem item;
  final int index;
}

class AppState extends ChangeNotifier {
  static const maxUploadHistoryItems = 20;

  bool audioCueEnabled = true;
  bool showDemoButton = true;

  void setAudioCue(bool value) {
    audioCueEnabled = value;
    if (value) unawaited(FeedbackSound.prepare());
    notifyListeners();
  }

  void setShowDemoButton(bool value) {
    showDemoButton = value;
    notifyListeners();
  }

  late List<MockFileItem> files;
  bool isGridView = false;
  int maxStorageMb = 15000;
  int usedStorageMb = 0;
  bool isWifiConnected = true;
  Timer? _activeTimer;
  int currentTabIndex = 0;
  bool showHiddenShared = false;
  final List<UploadItem> uploadQueue = [];
  final Set<String> _dismissedUploadIds = {};
  int _uploadIdSequence = 0;
  int _uploadSpeedSequence = 0;

  AppState() {
    files = _seed();
    usedStorageMb = files.fold<int>(0, (sum, item) => sum + item.sizeMb);
  }

  void addFile({
    required String name,
    required String type,
    required int sizeMb,
    required bool isShared,
    String? parentFolderId,
  }) {
    final newItem = MockFileItem(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      name: name,
      type: type,
      sizeMb: sizeMb,
      isShared: isShared,
      showInFiles: !isShared,
      isRecent: true,
      parentFolderId: parentFolderId,
    );

    files.insert(0, newItem);
    usedStorageMb = (usedStorageMb + sizeMb).clamp(0, maxStorageMb);
    notifyListeners();
  }

  void setGridView(bool value) {
    isGridView = value;
    notifyListeners();
  }

  static List<MockFileItem> _seed() => [
    MockFileItem(
      id: '1',
      name: 'GROUP 8_BSCS_Final_Report_v3.docx',
      type: 'docs',
      sizeMb: 4,
      isShared: true,
      isRecent: true,
    ),
    MockFileItem(
      id: '2',
      name: 'Screenshot_213208.jpg',
      type: 'image',
      sizeMb: 2,
      isShared: true,
      isRecent: true,
      parentFolderId: 'link-folder-1',
    ),
    MockFileItem(
      id: '3',
      name: 'Project_Video_Final.mp4',
      type: 'video',
      sizeMb: 80,
      isRecent: true,
    ),
    MockFileItem(
      id: '4',
      name: 'Lecture_Notes.pdf',
      type: 'file',
      sizeMb: 6,
      isShared: true,
    ),
    MockFileItem(
      id: '5',
      name: 'Thesis_Draft_Chapter_1.docx',
      type: 'docs',
      sizeMb: 3,
      isShared: true,
      isRecent: true,
    ),
    MockFileItem(
      id: 'link-folder-1',
      name: 'Capstone_Photos',
      type: 'folder',
      sizeMb: 0,
      isShared: true,
    ),
    MockFileItem(
      id: 'link-folder-2',
      name: 'Z_Photos',
      type: 'folder',
      sizeMb: 0,
      isShared: true,
    ),
  ];

  void setTab(int index) {
    currentTabIndex = index;
    notifyListeners();
  }

  void resetDemo() {
    _activeTimer?.cancel();
    _activeTimer = null;

    files = _seed();
    usedStorageMb = files.fold<int>(0, (sum, item) => sum + item.sizeMb);
    isWifiConnected = true;
    showHiddenShared = false;
    currentTabIndex = 0;
    uploadQueue.clear();
    _dismissedUploadIds.clear();
    _uploadIdSequence = 0;
    _uploadSpeedSequence = 0;
    isGridView = false;
    notifyListeners();
  }

  List<MockFileItem> get sharedItems => files
      .where((item) => item.isShared && (showHiddenShared || !item.isHidden))
      .toList();

  List<MockFileItem> get recentItems =>
      files.where((item) => item.isRecent).toList();

  MockFileItem? _find(String id) {
    final index = files.indexWhere((item) => item.id == id);
    return index == -1 ? null : files[index];
  }

  int folderSizeMb(String folderId) {
    final contents = _folderContents(folderId);
    return files
        .where(
          (item) => contents.contains(item.id) && item.type != 'folder',
        )
        .fold<int>(0, (sum, item) => sum + item.sizeMb);
  }

  Set<String> _folderContents(String folderId) {
    final contents = <String>{};
    final folderIds = <String>{folderId};
    var foundNestedFolder = true;

    while (foundNestedFolder) {
      foundNestedFolder = false;
      for (final item in files) {
        if (item.parentFolderId != null &&
            folderIds.contains(item.parentFolderId)) {
          contents.add(item.id);
          if (item.type == 'folder' && folderIds.add(item.id)) {
            foundNestedFolder = true;
          }
        }
      }
    }

    return contents;
  }

  void addSharedFile({
    required String name,
    required String type,
    required int sizeMb,
  }) {
    files.add(
      MockFileItem(
        id: 'shared-${DateTime.now().microsecondsSinceEpoch}',
        name: name,
        type: type,
        sizeMb: sizeMb,
        isShared: true,
        isRecent: true,
      ),
    );
    usedStorageMb = (usedStorageMb + sizeMb).clamp(0, maxStorageMb);
    notifyListeners();
  }

  void hideFromShared(String id) {
    final item = _find(id);
    if (item == null) return;
    item.isHidden = true;
    notifyListeners();
  }

  void restoreToShared(String id) {
    final item = _find(id);
    if (item == null) return;
    item.isHidden = false;
    notifyListeners();
  }

  void removeFromRecents(String id) {
    final item = _find(id);
    if (item == null) return;
    item.isRecent = false;
    notifyListeners();
  }

  void restoreToRecents(String id) {
    final item = _find(id);
    if (item == null) return;
    item.isRecent = true;
    notifyListeners();
  }

  void markRecentlyOpened(String id) {
    final item = _find(id);
    if (item == null) return;
    _markRecentForOpenedItem(item);
    notifyListeners();
  }

  void _markRecentForOpenedItem(MockFileItem item) {
    final recentItem = item.type == 'folder' || item.parentFolderId == null
        ? item
        : _find(item.parentFolderId!) ?? item;
    if (!identical(recentItem, item)) item.isRecent = false;
    recentItem.isRecent = true;
    files
      ..remove(recentItem)
      ..insert(0, recentItem);
  }

  void setShowHiddenShared(bool value) {
    showHiddenShared = value;
    notifyListeners();
  }

  void simulateOpenSharedLink(String id) {
    final item = _find(id);
    if (item == null) return;
    item.isShared = true;
    item.isHidden = false;
    item.openedViaLink = true;
    _markRecentForOpenedItem(item);
    notifyListeners();
  }

  List<DeletedFileSnapshot> deleteFile(String id) {
    final index = files.indexWhere((item) => item.id == id);
    if (index == -1) return [];

    final item = files[index];
    final idsToDelete = <String>{id};
    if (item.type == 'folder') {
      idsToDelete.addAll(_folderContents(id));
    }

    final deleted = <DeletedFileSnapshot>[
      for (var itemIndex = 0; itemIndex < files.length; itemIndex++)
        if (idsToDelete.contains(files[itemIndex].id))
          DeletedFileSnapshot(item: files[itemIndex], index: itemIndex),
    ];
    final deletedSizeMb = deleted.fold<int>(
      0,
      (sum, snapshot) => sum + snapshot.item.sizeMb,
    );
    files.removeWhere((file) => idsToDelete.contains(file.id));
    usedStorageMb = (usedStorageMb - deletedSizeMb).clamp(0, maxStorageMb);
    notifyListeners();
    return deleted;
  }

  void restoreDeletedFile(MockFileItem item, int index) {
    restoreDeletedFiles([DeletedFileSnapshot(item: item, index: index)]);
  }

  void restoreDeletedFiles(List<DeletedFileSnapshot> deletedFiles) {
    final existingIds = files.map((file) => file.id).toSet();
    final itemsToRestore =
        deletedFiles
            .where((snapshot) => existingIds.add(snapshot.item.id))
            .toList()
          ..sort((a, b) => a.index.compareTo(b.index));
    if (itemsToRestore.isEmpty) return;

    for (final snapshot in itemsToRestore) {
      final safeIndex = snapshot.index.clamp(0, files.length).toInt();
      files.insert(safeIndex, snapshot.item);
      usedStorageMb = (usedStorageMb + snapshot.item.sizeMb).clamp(
        0,
        maxStorageMb,
      );
    }
    notifyListeners();
  }

  void setStorageNearFull() {
    usedStorageMb = 14900;
    notifyListeners();
  }

  @override
  void dispose() {
    _activeTimer?.cancel();
    super.dispose();
  }

  List<UploadItem> get visibleQueueItems => uploadQueue
      .where(
        (item) =>
            item.isActiveInQueue && !_dismissedUploadIds.contains(item.id),
      )
      .toList();

  int get activeUploadingCount =>
      uploadQueue.where((item) => item.status == UploadStatus.uploading).length;

  /// Adds a new file to the queue and starts uploading immediately
  void enqueueUpload({
    required String fileName,
    required int sizeMb,
    String? fileType,
    String? parentFolderId,
  }) {
    if (audioCueEnabled) unawaited(FeedbackSound.prepare());

    final hasUnfinishedUploads = uploadQueue.any(
      (queued) =>
          queued.status != UploadStatus.completed &&
          queued.status != UploadStatus.failed,
    );
    if (!hasUnfinishedUploads) _uploadSpeedSequence = 0;
    final targetDurationSeconds = 2.0 + (_uploadSpeedSequence++ * 1.5);
    final effectiveSizeMb = sizeMb > 0 ? sizeMb : 1;
    final speedMbPerSecond = effectiveSizeMb / targetDurationSeconds;
    final item = UploadItem(
      id: '${DateTime.now().microsecondsSinceEpoch}-${_uploadIdSequence++}',
      fileName: fileName,
      sizeMb: sizeMb,
      fileType: fileType,
      parentFolderId: parentFolderId,
      speedMbPerSecond: speedMbPerSecond,
    );
    uploadQueue.insert(0, item);
    startOrTickUpload(item);
    notifyListeners();
  }

  /// Task 2, 3 & 4: Validates Wi-Fi & storage capacity, then starts _activeTimer
  void startOrTickUpload(UploadItem item) {
    // Wi-Fi check
    if (!isWifiConnected) {
      item.status = UploadStatus.pausedOffline;
      item.errorReason = 'No Wi-Fi — progress saved at ${item.percent}%';
      _pruneUploadHistory();
      notifyListeners();
      return;
    }

    // Full Memory check (preserves item.progress)
    if (usedStorageMb + item.sizeMb > maxStorageMb) {
      item.status = UploadStatus.failed;
      item.errorReason =
          'Upload failed — Storage full ($usedStorageMb/$maxStorageMb MB)';
      _pruneUploadHistory();
      notifyListeners();
      return;
    }

    item.status = UploadStatus.uploading;
    item.errorReason = null;
    _ensureTimerRunning();
  }

  void _ensureTimerRunning() {
    if (_activeTimer != null && _activeTimer!.isActive) return;

    _activeTimer = Timer.periodic(const Duration(milliseconds: 500), (timer) {
      final uploadingItems = uploadQueue
          .where((item) => item.status == UploadStatus.uploading)
          .toList();

      if (uploadingItems.isEmpty) {
        timer.cancel();
        return;
      }

      // Check Wi-Fi on every tick
      if (!isWifiConnected) {
        for (final item in uploadingItems) {
          item.status = UploadStatus.pausedOffline;
          item.errorReason = 'No Wi-Fi — progress saved at ${item.percent}%';
        }
        timer.cancel();
        _pruneUploadHistory();
        notifyListeners();
        return;
      }

      for (final item in uploadingItems) {
        // Re-check storage capacity during upload
        if (usedStorageMb + item.sizeMb > maxStorageMb) {
          item.status = UploadStatus.failed;
          item.errorReason =
              'Upload failed — Storage full ($usedStorageMb/$maxStorageMb MB)';
          continue;
        }

        final sizeMb = item.sizeMb > 0 ? item.sizeMb : 1;
        final progressStep = item.speedMbPerSecond * 0.5 / sizeMb;
        item.progress = (item.progress + progressStep).clamp(0.0, 1.0);

        if (item.progress >= 1.0) {
          item.status = UploadStatus.completed;
          item.errorReason = null;
          final lower = item.fileName.toLowerCase();
          final fileType =
              item.fileType ??
              (lower.endsWith('.doc') || lower.endsWith('.docx')
                  ? 'docs'
                  : (lower.endsWith('.jpg') || lower.endsWith('.png'))
                  ? 'image'
                  : lower.endsWith('.mp4')
                  ? 'video'
                  : 'file');
          addFile(
            name: item.fileName,
            type: fileType,
            sizeMb: item.sizeMb,
            isShared: false,
            parentFolderId: item.parentFolderId,
          );
        }
      }

      _pruneUploadHistory();
      notifyListeners();
    });
  }

  /// Task 4: Immediately pauses active uploads when Wi-Fi is toggled off
  void setWifiConnected(bool connected) {
    isWifiConnected = connected;

    if (!connected) {
      for (final item in uploadQueue) {
        if (item.status == UploadStatus.uploading ||
            item.status == UploadStatus.queued) {
          item.status = UploadStatus.pausedOffline;
          item.errorReason = 'No Wi-Fi — progress saved at ${item.percent}%';
        }
      }
      _activeTimer?.cancel();
    }
    _pruneUploadHistory();
    notifyListeners();
  }

  /// Task 5: Re-verifies Wi-Fi & storage, then resumes from saved progress
  void retryUpload(String id) {
    final index = uploadQueue.indexWhere((item) => item.id == id);
    if (index == -1) return;

    _dismissedUploadIds.remove(id);
    startOrTickUpload(uploadQueue[index]);
    notifyListeners();
  }

  void dismissUploadFromQueue(String id) {
    final index = uploadQueue.indexWhere((item) => item.id == id);
    if (index == -1) return;

    final status = uploadQueue[index].status;
    if (status != UploadStatus.failed && status != UploadStatus.pausedOffline) {
      return;
    }

    if (_dismissedUploadIds.add(id)) notifyListeners();
  }

  /// Task 1: Cancels and removes an item from the upload queue
  void cancelUpload(String id) {
    uploadQueue.removeWhere((item) => item.id == id);
    _dismissedUploadIds.remove(id);
    if (activeUploadingCount == 0) {
      _activeTimer?.cancel();
    }
    notifyListeners();
  }

  void deleteUploadHistoryItem(String id) {
    final index = uploadQueue.indexWhere((item) => item.id == id);
    if (index == -1) return;

    final item = uploadQueue[index];
    if (!_isUploadHistoryItem(item)) return;

    uploadQueue.removeAt(index);
    _dismissedUploadIds.remove(id);
    notifyListeners();
  }

  void deleteAllUploadHistory() {
    final removedIds = uploadQueue
        .where(_isUploadHistoryItem)
        .map((item) => item.id)
        .toSet();
    if (removedIds.isEmpty) return;

    uploadQueue.removeWhere(_isUploadHistoryItem);
    _dismissedUploadIds.removeAll(removedIds);
    notifyListeners();
  }

  bool _isUploadHistoryItem(UploadItem item) =>
      item.status == UploadStatus.completed ||
      item.status == UploadStatus.failed ||
      item.status == UploadStatus.pausedOffline;

  void _pruneUploadHistory() {
    final excessIds = uploadQueue
        .where(_isUploadHistoryItem)
        .skip(maxUploadHistoryItems)
        .map((item) => item.id)
        .toSet();
    if (excessIds.isEmpty) return;

    uploadQueue.removeWhere((item) => excessIds.contains(item.id));
    _dismissedUploadIds.removeAll(excessIds);
  }

  /// Task 6 (Optional): Manual per-item Pause & Resume
  void pauseUpload(String id) {
    final index = uploadQueue.indexWhere((item) => item.id == id);
    if (index == -1) return;

    final item = uploadQueue[index];
    if (item.status == UploadStatus.uploading) {
      item.status = UploadStatus.paused;
      item.errorReason = 'Paused at ${item.percent}%';
      if (activeUploadingCount == 0) _activeTimer?.cancel();
      notifyListeners();
    }
  }

  void resumeUpload(String id) {
    final index = uploadQueue.indexWhere((item) => item.id == id);
    if (index == -1) return;

    final item = uploadQueue[index];
    if (item.status == UploadStatus.paused) {
      startOrTickUpload(item);
      notifyListeners();
    }
  }

  void notifyStateChanged() => notifyListeners();
}
