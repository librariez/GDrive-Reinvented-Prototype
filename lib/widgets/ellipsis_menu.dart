import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../flows/shared_link_flow.dart';
import '../mockfile/app_state.dart';
import '../mockfile/mock_file_item.dart';
import '../mockfile/file_type_icon.dart';
import '/theme/app_theme.dart';

enum MenuSource { files, home, shared }

String _formatDateTime(DateTime dt) {
  const months = [
    'Jan',
    'Feb',
    'Mar',
    'Apr',
    'May',
    'Jun',
    'Jul',
    'Aug',
    'Sep',
    'Oct',
    'Nov',
    'Dec',
  ];
  final month = months[dt.month - 1];
  final day = dt.day.toString().padLeft(2, '0');
  final year = dt.year;
  return '$month $day, $year';
}

Future<void> showItemActionsSheet(
  BuildContext context,
  MockFileItem item,
  MenuSource source,
) {
  final messenger = ScaffoldMessenger.of(context);
  final state = context.read<AppState>();
  final theme = Theme.of(context);
  final isShared = source == MenuSource.shared;
  final isHome = source == MenuSource.home;
  final scheme = AppTheme.lightTheme.colorScheme;
  final sizeMb = item.type == 'folder'
      ? state.folderSizeMb(item.id)
      : item.sizeMb;

  return showModalBottomSheet<void>(
    context: context,
    showDragHandle: true,
    builder: (sheetContext) => SafeArea(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // File name and icon header
          ListTile(
            leading: fileTypeIcon(item.type),
            title: Text(
              item.name,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: theme.textTheme.bodyLarge,
            ),
            subtitle: item.type == 'folder'
                ? null
                : Text(
                    '$sizeMb MB',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
          ),
          const Divider(height: 1),

          if (item.type == 'folder')
            ListTile(
              leading: const Icon(Icons.link),
              title: Text('Generate link', style: theme.textTheme.bodyMedium),
              onTap: () async {
                Navigator.pop(sheetContext);
                await showSharedLinkDialog(context, itemId: item.id);
              },
            ),
          if (isShared || isHome)
            ListTile(
              leading: const Icon(Icons.visibility_off_outlined),
              title: Text(
                'Remove from view',
                style: theme.textTheme.bodyMedium,
              ),
              onTap: () {
                Navigator.pop(sheetContext);
                if (isShared) {
                  state.hideFromShared(item.id);
                } else {
                  state.removeFromRecents(item.id);
                }
                messenger.clearSnackBars();
                late final Timer dismissTimer;
                final snackBar = messenger.showSnackBar(
                  SnackBar(
                    backgroundColor: scheme.surfaceContainer,
                    duration: const Duration(milliseconds: 2500),
                    content: Text(
                      'Removed from view',
                      style: TextStyle(color: scheme.onSurfaceVariant),
                    ),
                    action: SnackBarAction(
                      label: 'Undo',
                      textColor: scheme.onSurfaceVariant,
                      onPressed: () {
                        dismissTimer.cancel();
                        if (isShared) {
                          state.restoreToShared(item.id);
                        } else {
                          state.restoreToRecents(item.id);
                        }
                      },
                    ),
                  ),
                );
                dismissTimer = Timer(
                  const Duration(milliseconds: 2500),
                  () => messenger.hideCurrentSnackBar(),
                );
                snackBar.closed.then((_) {
                  dismissTimer.cancel();
                });
              },
            ),
          ListTile(
            leading: const Icon(Icons.info_outline),
            title: Text('View information', style: theme.textTheme.bodyMedium),
            onTap: () {
              Navigator.pop(sheetContext);
              showDialog<void>(
                context: context,
                builder: (dialogContext) => AlertDialog(
                  title: Text(item.name),
                  content: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const SizedBox(height: 8),
                      Text('Size: $sizeMb MB'),
                      const SizedBox(height: 8),
                      Text('Created: ${_formatDateTime(DateTime.now())}'),
                    ],
                  ),
                  actions: [
                    TextButton(
                      onPressed: () => Navigator.pop(dialogContext),
                      child: const Text('Close'),
                    ),
                  ],
                ),
              );
            },
          ),
          if (!isShared)
            ListTile(
              leading: Icon(
                Icons.delete_outline,
                color: theme.colorScheme.error,
              ),
              title: Text(
                'Delete',
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: theme.colorScheme.error,
                ),
              ),
              subtitle: item.type == 'folder' ? null : Text('Free $sizeMb MB'),
              onTap: () {
                Navigator.pop(sheetContext);
                final deletedFiles = state.deleteFile(item.id);
                final freedStorageMb = deletedFiles.fold<int>(
                  0,
                  (sum, snapshot) => sum + snapshot.item.sizeMb,
                );
                messenger.clearSnackBars();
                late final Timer dismissTimer;
                final snackBar = messenger.showSnackBar(
                  SnackBar(
                    backgroundColor: scheme.surfaceContainer,
                    duration: const Duration(milliseconds: 2500),
                    content: Text(
                      item.type == 'folder'
                          ? 'Deleted "${item.name}"'
                          : 'Deleted "${item.name}" ($freedStorageMb MB freed)',
                      style: TextStyle(color: scheme.onSurfaceVariant),
                    ),
                    action: SnackBarAction(
                      label: 'Undo',
                      textColor: scheme.onSurfaceVariant,
                      onPressed: () {
                        dismissTimer.cancel();
                        state.restoreDeletedFiles(deletedFiles);
                      },
                    ),
                  ),
                );
                dismissTimer = Timer(
                  const Duration(milliseconds: 2500),
                  () => messenger.hideCurrentSnackBar(),
                );
                snackBar.closed.then((_) {
                  dismissTimer.cancel();
                });
              },
            ),
        ],
      ),
    ),
  );
}
