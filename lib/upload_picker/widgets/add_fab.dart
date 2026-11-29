import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../state/upload_state_extension.dart';
import '../screens/upload_picker_screen.dart';
import '../../mockfile/app_state.dart';
import '../utils/filename_utils.dart';
import 'name_input_dialog.dart';

/// Floating "+" button. Use: Scaffold(floatingActionButton: const AddFab())
class AddFab extends StatelessWidget {
  const AddFab({super.key});

  @override
  Widget build(BuildContext context) {
    return FloatingActionButton(
      onPressed: () => _openMenu(context),
      tooltip: 'New',
      child: const Icon(Icons.add),
    );
  }

  void _openMenu(BuildContext context) {
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      builder: (sheetCtx) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.upload_file),
              title: const Text('Upload'),
              onTap: () {
                Navigator.pop(sheetCtx);
                Navigator.of(context).push(MaterialPageRoute<void>(
                  builder: (_) => const UploadPickerScreen(),
                ));
              },
            ),
            ListTile(
              leading: const Icon(Icons.create_new_folder_outlined),
              title: const Text('New folder'),
              onTap: () {
                Navigator.pop(sheetCtx);
                _createFolder(context);
              },
            ),
            const SizedBox(height: 8),
          ],
        ),
      ),
    );
  }

  Future<void> _createFolder(BuildContext context) async {
    final state = context.read<AppState>();
    final name = await showDialog<String>(
      context: context,
      builder: (_) => NameInputDialog(
        title: 'New folder',
        label: 'Folder name',
        initialValue: generateUniqueName(
            'Untitled folder', state.files.map((f) => f.name)),
        confirmText: 'Create',
        validator: (v) {
          if (v.isEmpty) return 'Enter a name';
          if (state.findByName(v) != null) {
            return 'A file or folder with this name already exists';
          }
          return null;
        },
      ),
    );
    if (name != null) state.addFolder(name);
  }
}
