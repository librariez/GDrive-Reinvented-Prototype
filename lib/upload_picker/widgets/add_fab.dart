import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../state/upload_state_extension.dart';
import '../screens/upload_picker_screen.dart';
import '/theme/app_theme.dart';
import '../../mockfile/app_state.dart';
import '../utils/filename_utils.dart';
import 'name_input_dialog.dart';

class AddFab extends StatelessWidget {
  AddFab({super.key, this.destinationFolderId});

  final String? destinationFolderId;

  //upload button
  final scheme = AppTheme.lightTheme.colorScheme;
  @override
  Widget build(BuildContext context) {
    return FloatingActionButton(
      onPressed: () => _openMenu(context),
      tooltip: 'New',
      backgroundColor: scheme.secondaryContainer,
      child: Icon(Icons.add, color: scheme.tertiaryContainer),
    );
  }

  void _openMenu(BuildContext context) {
    final isInsideFolder = destinationFolderId != null;

    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      builder: (sheetCtx) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.upload_file_rounded),
              title: const Text('Upload'),
              onTap: () {
                Navigator.pop(sheetCtx);
                openUploadPicker(
                  context,
                  destinationFolderId: destinationFolderId,
                );
              },
            ),
            if (!isInsideFolder)
              ListTile(
                leading: const Icon(Icons.create_new_folder_rounded),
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
          'Untitled folder',
          state.files
              .where((file) => file.parentFolderId == null)
              .map((file) => file.name),
        ),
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