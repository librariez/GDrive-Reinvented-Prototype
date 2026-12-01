import '../../mockfile/app_state.dart';
import '../../mockfile/mock_file_item.dart';

extension UploadPickerAppState on AppState {
  MockFileItem? findAnyFileByName(String name) {
    final key = name.trim().toLowerCase();
    for (final file in files) {
      if (file.type != 'folder' && file.name.trim().toLowerCase() == key) {
        return file;
      }
    }
    return null;
  }

  MockFileItem? findByName(String name, {String? parentFolderId}) {
    final key = name.trim().toLowerCase();
    for (final f in files) {
      if (f.parentFolderId == parentFolderId &&
          f.name.trim().toLowerCase() == key) {
        return f;
      }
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
    notifyStateChanged();
  }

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
    notifyStateChanged();
  }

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
