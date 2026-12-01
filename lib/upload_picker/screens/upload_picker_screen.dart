import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../state/upload_state_extension.dart';
import '../../mockfile/app_state.dart';
import '../../mockfile/file_type_icon.dart';
import '../../services/feedback_sound.dart';
import '../utils/file_type_utils.dart';
import '../utils/filename_utils.dart';
import '../widgets/duplicate_dialog.dart';
import '../widgets/name_input_dialog.dart';
import '../../theme/app_theme.dart';

class PickerFile {
  final String id;
  final String name;
  final String type;
  final int sizeMb;
  const PickerFile(this.id, this.name, this.type, this.sizeMb);

  factory PickerFile.named(String id, String name, int sizeMb) =>
      PickerFile(id, name, typeFromName(name), sizeMb);

  PickerFile withName(String newName) => PickerFile(id, newName, type, sizeMb);
}

List<PickerFile> kSampleUploads() => [
  PickerFile.named('s0', 'Screenshot_213208.jpg', 2), // duplicate of seed
  PickerFile.named('s1', 'IMG_20261120_0845.jpg', 3),
  PickerFile.named('s2', 'GROUP 8_BSCS_Final_Report_v3.docx', 4), // duplicate
  PickerFile.named('s3', 'HCI_Wireframe_v3.pdf', 9),
  PickerFile.named('s4', 'Budget.docx', 1),
  PickerFile.named('s5', 'Presentation_Final.docx', 18),
  PickerFile.named('s6', 'Lecture_Recording.mp4', 120),
];

class UploadPickerScreen extends StatefulWidget {
  const UploadPickerScreen({super.key, this.destinationFolderId});

  final String? destinationFolderId;

  @override
  State<UploadPickerScreen> createState() => _UploadPickerScreenState();
}

void openUploadPicker(BuildContext context, {String? destinationFolderId}) {
  Navigator.of(context).push(
    MaterialPageRoute<void>(
      builder: (_) =>
          UploadPickerScreen(destinationFolderId: destinationFolderId),
    ),
  );
}

class _UploadPickerScreenState extends State<UploadPickerScreen> {
  final scheme = AppTheme.lightTheme.colorScheme;
  final Set<String> _selected = {};
  final List<PickerFile> _samples = kSampleUploads();
  int _createdCounter = 0;
  bool _busy = false;

  Future<void> _createFile() async {
    final created = await showDialog<PickerFile>(
      context: context,
      builder: (_) => _CreateFileDialog(idSeed: 'c${_createdCounter++}'),
    );
    if (created == null) return;
    setState(() {
      _samples.insert(0, created);
      _selected.add(created.id);
    });
  }

  Future<void> _confirm() async {
    final state = context.read<AppState>();
    if (state.audioCueEnabled) unawaited(FeedbackSound.prepare());
    final messenger = ScaffoldMessenger.of(context);
    final navigator = Navigator.of(context);
    setState(() => _busy = true);

    final picked = _samples.where((f) => _selected.contains(f.id)).toList();
    final toQueue = <PickerFile>[];
    final replaceIds = <String>[];
    final replacementParentFolderIds = <String, String?>{};
    final replacementNames = <String>{};
    var renamed = 0, kept = 0;

    String nameKey(String name) => name.trim().toLowerCase();
    bool sameName(String a, String b) => nameKey(a) == nameKey(b);
    bool nameTaken(String n) =>
        state.findAnyFileByName(n) != null ||
        state.findByName(n, parentFolderId: widget.destinationFolderId) !=
            null ||
        toQueue.any((q) => sameName(q.name, n));

    void keepExisting(String name) {
      toQueue.removeWhere((queued) => sameName(queued.name, name));
      final existing =
          state.findAnyFileByName(name) ??
          state.findByName(name, parentFolderId: widget.destinationFolderId);
      if (existing != null) {
        replaceIds.removeWhere((id) => id == existing.id);
      }
      replacementParentFolderIds.remove(nameKey(name));
      replacementNames.remove(nameKey(name));
      kept++;
    }

    final seen = <String>{};
    var totalDupes = 0;
    for (final p in picked) {
      final k = nameKey(p.name);
      if (state.findAnyFileByName(p.name) != null ||
          state.findByName(
                p.name,
                parentFolderId: widget.destinationFolderId,
              ) !=
              null ||
          !seen.add(k)) {
        totalDupes++;
      }
    }

    var dupIndex = 0;
    for (final p in picked) {
      if (!nameTaken(p.name)) {
        toQueue.add(p);
        continue;
      }

      dupIndex++;
      final choice = await showDuplicateDialog(
        context,
        fileName: p.name,
        position: dupIndex,
        total: totalDupes,
      );
      if (!mounted) return;

      switch (choice ?? DuplicateChoice.keep) {
        case DuplicateChoice.keep:
          keepExisting(p.name);
          break;

        case DuplicateChoice.replace:
          final existing =
              state.findAnyFileByName(p.name) ??
              state.findByName(
                p.name,
                parentFolderId: widget.destinationFolderId,
              );
          if (existing != null) {
            replaceIds.add(existing.id);
            replacementParentFolderIds[nameKey(p.name)] =
                existing.parentFolderId;
          }
          toQueue.removeWhere((q) => sameName(q.name, p.name));
          toQueue.add(p);
          replacementNames.add(nameKey(p.name));
          break;

        case DuplicateChoice.rename:
          final suggestion = generateUniqueName(p.name, [
            ...state.files.map((file) => file.name),
            ...toQueue.map((q) => q.name),
          ]);
          final newName = await showDialog<String>(
            context: context,
            barrierDismissible: false,
            builder: (_) => NameInputDialog(
              title: 'Rename file',
              label: 'File name',
              initialValue: suggestion,
              confirmText: 'Rename & upload',
              validator: (v) {
                if (v.isEmpty) return "Name can't be empty";
                if (nameTaken(v)) return 'That name is already taken';
                return null;
              },
            ),
          );
          if (!mounted) return;
          if (newName == null) {
            keepExisting(p.name);
          } else {
            toQueue.add(p.withName(newName));
            renamed++;
          }
          break;
      }
    }

    if (toQueue.isNotEmpty || replaceIds.isNotEmpty) {
      for (final id in replaceIds) {
        state.deleteFile(id);
      }
      for (final file in toQueue) {
        state.enqueueUpload(
          fileName: file.name,
          sizeMb: file.sizeMb,
          fileType: file.type,
          parentFolderId:
              replacementParentFolderIds.containsKey(nameKey(file.name))
              ? replacementParentFolderIds[nameKey(file.name)]
              : widget.destinationFolderId,
        );
      }
    }

    final parts = <String>[
      if (toQueue.isNotEmpty) '${toQueue.length} queued for upload',
      if (renamed > 0) '$renamed renamed',
      if (replacementNames.isNotEmpty) '${replacementNames.length} replaced',
      if (kept > 0) '$kept kept existing',
    ];
    messenger.showSnackBar(
      SnackBar(
        content: Text(parts.isEmpty ? 'Nothing to upload' : parts.join(' · ')),
      ),
    );
    navigator.pop();
  }

  @override
  Widget build(BuildContext context) {
    final n = _selected.length;

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.close),
          tooltip: 'Cancel',
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: Text(n == 0 ? 'Select files' : '$n selected'),
        actions: [
          TextButton.icon(
            onPressed: _createFile,
            icon: Icon(Icons.add, color: scheme.secondary),
            label: Text(
              'Create file',
              style: TextStyle(color: scheme.secondary),
            ),
          ),
        ],
      ),
      body: ListView.builder(
        itemCount: _samples.length,
        itemBuilder: (context, i) {
          final f = _samples[i];
          return CheckboxListTile(
            value: _selected.contains(f.id),
            onChanged: (v) => setState(() {
              v == true ? _selected.add(f.id) : _selected.remove(f.id);
            }),
            controlAffinity: ListTileControlAffinity.trailing,
            secondary: fileTypeIcon(f.type),
            title: Text(f.name, maxLines: 1, overflow: TextOverflow.ellipsis),
            subtitle: Row(
              children: [
                Text(f.type == 'folder' ? 'Folder' : '${f.sizeMb} MB'),
              ],
            ),
          );
        },
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
          child: FilledButton(
            onPressed: (n == 0 || _busy) ? null : _confirm,
            child: Text('Select ($n)'),
          ),
        ),
      ),
    );
  }
}

class _CreateFileDialog extends StatefulWidget {
  final String idSeed;
  const _CreateFileDialog({required this.idSeed});

  @override
  State<_CreateFileDialog> createState() => _CreateFileDialogState();
}

class _CreateFileDialogState extends State<_CreateFileDialog> {
  final _name = TextEditingController();
  final _size = TextEditingController(text: '10');
  String _type = 'docs';
  String? _nameErr, _sizeErr;

  @override
  void dispose() {
    _name.dispose();
    _size.dispose();
    super.dispose();
  }

  void _submit() {
    var name = _name.text.trim();
    final size = _type == 'folder' ? 0 : int.tryParse(_size.text.trim());
    setState(() {
      _nameErr = name.isEmpty ? 'Enter a file name' : null;
      _sizeErr = _type == 'folder'
          ? null
          : (size == null || size < 1 || size > 15000)
          ? 'Enter a whole number from 1 to 15000'
          : null;
    });
    if (_nameErr != null || _sizeErr != null) return;
    if (_type != 'folder' && !name.contains('.')) {
      name = '$name.${extensionForType(_type)}';
    }
    Navigator.of(context).pop(PickerFile(widget.idSeed, name, _type, size!));
  }

  @override
  Widget build(BuildContext context) {
    final scheme = AppTheme.lightTheme.colorScheme;
    return AlertDialog(
      title: const Text('Create mock file'),
      content: SizedBox(
        width: 320,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: _name,
              autofocus: true,
              decoration: InputDecoration(
                labelText: 'File name (e.g. Notes.pdf)',
                errorText: _nameErr,
                errorMaxLines: 1,
                helperText: ' ',
                border: const OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 12),
            DropdownButtonFormField<String>(
              initialValue: _type,
              decoration: const InputDecoration(
                labelText: 'File type',
                border: OutlineInputBorder(),
              ),
              items: const [
                DropdownMenuItem(value: 'docs', child: Text('Docs')),
                DropdownMenuItem(value: 'image', child: Text('Image')),
                DropdownMenuItem(value: 'video', child: Text('Video')),
                DropdownMenuItem(value: 'file', child: Text('File')),
              ],
              onChanged: (value) {
                if (value != null) setState(() => _type = value);
              },
            ),
            if (_type != 'folder') ...[
              const SizedBox(height: 12),
              TextField(
                controller: _size,
                keyboardType: TextInputType.number,
                decoration: InputDecoration(
                  labelText: 'Size in MB (150+ tests Storage full)',
                  errorText: _sizeErr,
                  errorMaxLines: 1,
                  helperText: ' ',
                  border: const OutlineInputBorder(),
                ),
              ),
            ],
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text('Cancel', style: TextStyle(color: scheme.secondary)),
        ),
        FilledButton(onPressed: _submit, child: const Text('Create')),
      ],
    );
  }
}
