import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../mockfile/app_state.dart';
import '../mockfile/mock_file_item.dart';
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
  final scheme = AppTheme.lightTheme.colorScheme;

  return showModalBottomSheet<void>(
    context: context,
    showDragHandle: true,
    builder: (sheetContext) => SafeArea(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // File name and icon header
          ListTile(
            leading: item.type == 'docs'
                ? Image.asset('lib/assets/docs.png', width: 24, height: 24)
                : Icon(
                    item.type == 'folder'
                        ? Icons.folder
                        : item.type == 'image'
                        ? Icons.image
                        : Icons.insert_drive_file,
                    color: item.type == 'image'
                        ? const Color.fromARGB(255, 255, 75, 4)
                        : theme.colorScheme.onSurfaceVariant,
                  ),
            title: Text(
              item.name,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: theme.textTheme.bodyLarge,
            ),
            subtitle: Text(
              '${item.sizeMb} MB',
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ),
          const Divider(height: 1),

          if (isShared)
            ListTile(
              leading: const Icon(Icons.visibility_off_outlined),
              title: Text(
                'Remove from view',
                style: theme.textTheme.bodyMedium,
              ),
              onTap: () {
                Navigator.pop(sheetContext);
                state.hideFromShared(item.id);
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
                        state.restoreToShared(item.id);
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
                      Text('Size: ${item.sizeMb} MB'),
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
              subtitle: Text('Free ${item.sizeMb} MB'),
              onTap: () {
                Navigator.pop(sheetContext);
                final originalIndex = state.files.indexWhere(
                  (file) => file.id == item.id,
                );
                state.deleteFile(item.id);
                messenger.clearSnackBars();
                late final Timer dismissTimer;
                final snackBar = messenger.showSnackBar(
                  SnackBar(
                    backgroundColor: scheme.surfaceContainer,
                    duration: const Duration(milliseconds: 2500),
                    content: Text(
                      'Deleted "${item.name}" (${item.sizeMb} MB freed)',
                      style: TextStyle(color: scheme.onSurfaceVariant),
                    ),
                    action: SnackBarAction(
                      label: 'Undo',
                      textColor: scheme.onSurfaceVariant,
                      onPressed: () {
                        dismissTimer.cancel();
                        state.restoreDeletedFile(
                          item,
                          originalIndex < 0 ? 0 : originalIndex,
                        );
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
