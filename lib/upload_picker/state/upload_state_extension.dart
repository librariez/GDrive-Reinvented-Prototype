import '../../mockfile/app_state.dart';
import '../../mockfile/mock_file_item.dart';

/// Upload picker additions to AppState WITHOUT editing app_state.dart.
/// Only uses members the team's AppState already exposes:
/// files, usedStorageMb, maxStorageMb, deleteFile().
extension UploadPickerAppState on AppState {
  /// Case-insensitive duplicate lookup.
  MockFileItem? findByName(String name) {
    final key = name.trim().toLowerCase();
    for (final f in files) {
      if (f.name.trim().toLowerCase() == key) return f;
    }
    return null;
  }

  void addFolder(String name) {
    files.insert(
      0,
      MockFileItem(
        id: 'folder-${DateTime.now().microsecondsSinceEpoch}',
        name: name,
        type: 'folder',
        sizeMb: 0,
        isRecent: true,
      ),
    );
    // ignore: invalid_use_of_protected_member
    notifyListeners();
  }

  /// TRISTAN: build the real upload queue on top of this method later.
  void enqueueUploads(List<MockFileItem> items) {
    var n = 0;
    for (final item in items.reversed) {
      files.insert(
        0,
        MockFileItem(
          id: 'up-${DateTime.now().microsecondsSinceEpoch}-${n++}',
          name: item.name,
          type: item.type,
          sizeMb: item.sizeMb,
          isRecent: true,
        ),
      );
      usedStorageMb = (usedStorageMb + item.sizeMb).clamp(0, maxStorageMb);
    }
    // ignore: invalid_use_of_protected_member
    notifyListeners();
  }

  /// "Replace": deletes the old entries, then queues the new ones.
  void replaceAndEnqueue({
    required List<String> replaceIds,
    required List<MockFileItem> incoming,
  }) {
    for (final id in replaceIds) {
      deleteFile(id);
    }
    enqueueUploads(incoming);
  }
}
