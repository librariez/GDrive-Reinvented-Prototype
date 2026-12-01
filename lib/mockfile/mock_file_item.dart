class MockFileItem {
  MockFileItem({
    required this.id,
    required this.name,
    this.type = 'file',
    this.sizeMb = 1,
    this.isShared = false,
    this.showInFiles = true,
    this.isRecent = false,
    this.isHidden = false,
    this.openedViaLink = false,
    this.parentFolderId,
  });

  final String id;
  final String name;
  final String type;
  final int sizeMb;
  final String? parentFolderId;

  bool isShared;
  bool showInFiles;
  bool isRecent;
  bool isHidden;
  bool openedViaLink;
}
