import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../state/upload_state_extension.dart';
import '../../mockfile/app_state.dart';
import '../../mockfile/mock_file_item.dart';
import '../utils/file_type_utils.dart';
import '../utils/filename_utils.dart';
import '../widgets/duplicate_dialog.dart';
import '../widgets/name_input_dialog.dart';

/// Lightweight item shown in the picker (immutable, so rename = new object).
class PickerFile {
  final String id;
  final String name;
  final String type;
  final int sizeMb;
  const PickerFile(this.id, this.name, this.type, this.sizeMb);

  factory PickerFile.named(String id, String name, int sizeMb) =>
      PickerFile(id, name, typeFromName(name), sizeMb);

  PickerFile withName(String newName) =>
      PickerFile(id, newName, typeFromName(newName), sizeMb);
}

/// Curated "phone gallery". Storage near full = 14900/15000 MB, so any file
/// bigger than 100 MB triggers Tristan's "Storage full" error.
List<PickerFile> kSampleUploads() => [
      PickerFile.named('s0', 'Screenshot_213208.jpg', 2), // duplicate of seed
      PickerFile.named('s1', 'IMG_20261120_0845.jpg', 3),
      PickerFile.named('s2', 'GROUP 5_BSCS_Final_Report_v3.docx', 4), // duplicate
      PickerFile.named('s3', 'HCI_Wireframe_v3.pdf', 9),
      PickerFile.named('s4', 'Budget.xlsx', 1),
      PickerFile.named('s5', 'Presentation_Final.pptx', 18),
      PickerFile.named('s6', 'Lecture_Recording.mp4', 120),
    ];

class UploadPickerScreen extends StatefulWidget {
  const UploadPickerScreen({super.key});

  @override
  State<UploadPickerScreen> createState() => _UploadPickerScreenState();
}

class _UploadPickerScreenState extends State<UploadPickerScreen> {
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
    final messenger = ScaffoldMessenger.of(context);
    final navigator = Navigator.of(context);
    setState(() => _busy = true);

    final picked = _samples.where((f) => _selected.contains(f.id)).toList();
    final toQueue = <PickerFile>[];
    final replaceIds = <String>[];
    var renamed = 0, replaced = 0, kept = 0;

    bool sameName(String a, String b) =>
        a.trim().toLowerCase() == b.trim().toLowerCase();
    bool nameTaken(String n) =>
        state.findByName(n) != null || toQueue.any((q) => sameName(q.name, n));

    final seen = <String>{};
    var totalDupes = 0;
    for (final p in picked) {
      final k = p.name.trim().toLowerCase();
      if (state.findByName(p.name) != null || !seen.add(k)) totalDupes++;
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
          kept++;
          break;

        case DuplicateChoice.replace:
          final existing = state.findByName(p.name);
          if (existing != null) replaceIds.add(existing.id);
          toQueue.removeWhere((q) => sameName(q.name, p.name));
          toQueue.add(p);
          replaced++;
          break;

        case DuplicateChoice.rename:
          final suggestion = generateUniqueName(p.name, [
            ...state.files.map((f) => f.name),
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
            kept++;
          } else {
            toQueue.add(p.withName(newName));
            renamed++;
          }
          break;
      }
    }

    if (toQueue.isNotEmpty || replaceIds.isNotEmpty) {
      state.replaceAndEnqueue(
        replaceIds: replaceIds,
        incoming: toQueue
            .map((p) => MockFileItem(
                id: p.id, name: p.name, type: p.type, sizeMb: p.sizeMb))
            .toList(),
      );
    }

    final parts = <String>[
      if (toQueue.isNotEmpty) '${toQueue.length} queued for upload',
      if (renamed > 0) '$renamed renamed',
      if (replaced > 0) '$replaced replaced',
      if (kept > 0) '$kept kept existing',
    ];
    messenger.showSnackBar(
      SnackBar(
          content: Text(parts.isEmpty ? 'Nothing to upload' : parts.join(' · '))),
    );
    navigator.pop();
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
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
            icon: const Icon(Icons.add),
            label: const Text('Create file'),
          ),
        ],
      ),
      body: ListView.builder(
        itemCount: _samples.length,
        itemBuilder: (context, i) {
          final f = _samples[i];
          final isDup = state.findByName(f.name) != null;
          return CheckboxListTile(
            value: _selected.contains(f.id),
            onChanged: (v) => setState(() {
              v == true ? _selected.add(f.id) : _selected.remove(f.id);
            }),
            controlAffinity: ListTileControlAffinity.trailing,
            secondary: Icon(iconForType(f.type)),
            title: Text(f.name, maxLines: 1, overflow: TextOverflow.ellipsis),
            subtitle: Row(
              children: [
                Text('${f.sizeMb} MB'),
                if (isDup) ...[
                  const SizedBox(width: 8),
                  Chip(
                    label: const Text('Duplicate'),
                    visualDensity: VisualDensity.compact,
                    padding: EdgeInsets.zero,
                    labelStyle: const TextStyle(fontSize: 11),
                    avatar: const Icon(Icons.content_copy, size: 14),
                  ),
                ],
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
  String? _nameErr, _sizeErr;

  @override
  void dispose() {
    _name.dispose();
    _size.dispose();
    super.dispose();
  }

  void _submit() {
    var name = _name.text.trim();
    final size = int.tryParse(_size.text.trim());
    setState(() {
      _nameErr = name.isEmpty ? 'Enter a file name' : null;
      _sizeErr = (size == null || size < 1 || size > 15000)
          ? 'Enter a whole number from 1 to 15000'
          : null;
    });
    if (_nameErr != null || _sizeErr != null) return;
    if (!name.contains('.')) name = '$name.txt';
    Navigator.of(context).pop(PickerFile.named(widget.idSeed, name, size!));
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Create mock file'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          TextField(
            controller: _name,
            autofocus: true,
            decoration: InputDecoration(
              labelText: 'File name (e.g. Notes.pdf)',
              errorText: _nameErr,
              border: const OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _size,
            keyboardType: TextInputType.number,
            decoration: InputDecoration(
              labelText: 'Size in MB (150+ tests Storage full)',
              errorText: _sizeErr,
              border: const OutlineInputBorder(),
            ),
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancel'),
        ),
        FilledButton(onPressed: _submit, child: const Text('Create')),
      ],
    );
  }
}
