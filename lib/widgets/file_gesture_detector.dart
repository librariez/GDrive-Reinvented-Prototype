import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../theme/app_theme.dart';
import '../mockfile/app_state.dart';
import '../mockfile/mock_file_item.dart';
import '../mockfile/filecard.dart';
import '../pages/folder_simulation_page.dart';

class FileGestureDetector extends StatelessWidget {
  const FileGestureDetector({
    super.key,
    required this.item,
    required this.isGridView,
    this.onMore,
  });

  final MockFileItem item;
  final bool isGridView;
  final VoidCallback? onMore;

  @override
  Widget build(BuildContext context) {
    final scheme = AppTheme.lightTheme.colorScheme;
    final highlightColor = scheme.onSurfaceVariant.withValues(alpha: 0.20);

    return Material(
      color: Colors.transparent,
      borderRadius: BorderRadius.circular(isGridView ? 12 : 0),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        highlightColor: highlightColor,
        splashColor: highlightColor,
        onTap: () {
          if (item.type == 'folder') {
            context.read<AppState>().markRecentlyOpened(item.id);
            Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (_) => FolderSimulationPage(
                  folderId: item.id,
                  folderName: item.name,
                ),
              ),
            );
            return;
          }

          final messenger = ScaffoldMessenger.of(context);
          showDialog<void>(
            context: context,
            builder: (dialogContext) => AlertDialog(
              title: Text(item.name),
              content: const Text('Preview this file in the simulation.'),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(dialogContext),
                  child: const Text('Cancel'),
                ),
                FilledButton(
                  onPressed: () {
                    context.read<AppState>().markRecentlyOpened(item.id);
                    Navigator.pop(dialogContext);
                    messenger.showSnackBar(
                      SnackBar(content: Text('Opened ${item.name}')),
                    );
                  },
                  child: const Text('Open'),
                ),
              ],
            ),
          );
        },
        onLongPress: onMore,
        child: FileCard(
          item: item,
          isGridView: isGridView,
          onMore: onMore,
        ),
      ),
    );
  }
}
