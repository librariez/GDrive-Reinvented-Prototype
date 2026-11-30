import 'package:material_ui/material_ui.dart';

import '../mockfile/app_state.dart';
import '../mockfile/file_type_icon.dart';
import '../services/upload_item_extensions.dart';
import '../upload_picker/utils/file_type_utils.dart';

enum UploadFilter { all, active, completed, failed }

class UploadsPage extends StatefulWidget {
  final AppState appState;

  const UploadsPage({super.key, required this.appState});

  @override
  State<UploadsPage> createState() => _UploadsPageState();
}

class _UploadsPageState extends State<UploadsPage> {
  UploadFilter _filter = UploadFilter.all;

  void _showUploadInformation(UploadItem item) {
    final appState = widget.appState;
    showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(item.fileName),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('File size: ${item.sizeMb} MB'),
            const SizedBox(height: 8),
            Text(
              'Storage: ${appState.usedStorageMb} / ${appState.maxStorageMb} MB',
            ),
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
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return ListenableBuilder(
      listenable: widget.appState,
      builder: (context, _) {
        final appState = widget.appState;
        final all = appState.uploadQueue;
        final active = all
            .where((item) => !item.isDone && !item.isUnsuccessful)
            .toList();
        final completed = all.where((item) => item.isDone).toList();
        final failed = all.where((item) => item.isUnsuccessful).toList();
        final shown = switch (_filter) {
          UploadFilter.all => all,
          UploadFilter.active => active,
          UploadFilter.completed => completed,
          UploadFilter.failed => failed,
        };
        final labels = {
          UploadFilter.all: 'All (${all.length})',
          UploadFilter.active: 'Active (${active.length})',
          UploadFilter.completed: 'Completed (${completed.length})',
          UploadFilter.failed: 'Failed (${failed.length})',
        };

        return ColoredBox(
          color: scheme.surfaceContainer,
          child: Column(
            children: [
              Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 10,
                ),
                color: appState.isWifiConnected
                    ? scheme.surface
                    : scheme.errorContainer,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      children: [
                        Icon(
                          appState.isWifiConnected
                              ? Icons.wifi
                              : Icons.wifi_off,
                          size: 18,
                          color: appState.isWifiConnected
                              ? scheme.primary
                              : scheme.error,
                        ),
                        const SizedBox(width: 6),
                        Text(
                          appState.isWifiConnected
                              ? 'Wi-Fi Connected'
                              : 'Offline',
                          style: theme.textTheme.bodySmall?.copyWith(
                            fontSize: 12,
                            color: appState.isWifiConnected
                                ? scheme.primary
                                : scheme.error,
                          ),
                        ),
                      ],
                    ),
                    Text(
                      'Storage: ${appState.usedStorageMb} / ${appState.maxStorageMb} MB',
                      style: theme.textTheme.bodySmall?.copyWith(
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.all(12),
                child: Row(
                  children: [
                    for (final filter in UploadFilter.values)
                      Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: ChoiceChip(
                          label: Text(labels[filter]!),
                          selected: _filter == filter,
                          selectedColor: scheme.tertiaryContainer,
                          backgroundColor: scheme.secondaryContainer,
                          labelStyle: TextStyle(
                            color: _filter == filter
                                ? scheme.surface
                                : scheme.onSurface,
                          ),
                          checkmarkColor: scheme.surface,
                          onSelected: (_) => setState(() => _filter = filter),
                        ),
                      ),
                  ],
                ),
              ),
              if (completed.isNotEmpty || failed.isNotEmpty)
                Padding(
                  padding: const EdgeInsets.fromLTRB(12, 0, 16, 6),
                  child: Align(
                    alignment: Alignment.centerRight,
                    child: TextButton.icon(
                      onPressed: appState.deleteAllUploadHistory,
                      icon: const Icon(Icons.delete_sweep_outlined),
                      label: const Text('Delete all from history'),
                      style: TextButton.styleFrom(
                        foregroundColor: scheme.error,
                      ),
                    ),
                  ),
                ),
              Expanded(
                child: shown.isEmpty
                    ? Center(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              Icons.cloud_upload_outlined,
                              size: 48,
                              color: scheme.onSurfaceVariant,
                            ),
                            SizedBox(height: 12),
                            Text(
                              'No uploads here yet',
                              style: TextStyle(
                                fontSize: 16,
                                color: scheme.onSurfaceVariant,
                              ),
                            ),
                          ],
                        ),
                      )
                    : ListView.separated(
                        padding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
                        itemCount: shown.length,
                        separatorBuilder: (_, _) =>
                            Divider(height: 1, color: scheme.outlineVariant),
                        itemBuilder: (context, index) {
                          final item = shown[index];
                          final isError = item.isUnsuccessful;
                          final isDone = item.isDone;
                          final color = isError
                              ? scheme.error
                              : isDone
                              ? scheme.primary
                              : scheme.secondary;
                          final statusLabel = switch (item.status) {
                            UploadStatus.queued => 'Waiting in queue',
                            UploadStatus.uploading => 'Uploading',
                            UploadStatus.paused => 'Paused',
                            UploadStatus.pausedOffline => 'No Wi-Fi',
                            UploadStatus.failed => 'Failed',
                            UploadStatus.completed => 'Completed',
                          };

                          return Material(
                            color: scheme.surface,
                            child: ListTile(
                              contentPadding: const EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 4,
                              ),
                              leading: isDone || isError
                                  ? fileTypeIcon(
                                      item.fileType ??
                                          typeFromName(item.fileName),
                                    )
                                  : SizedBox(
                                      width: 44,
                                      height: 44,
                                      child: Stack(
                                        alignment: Alignment.center,
                                        children: [
                                          CircularProgressIndicator(
                                            value: item.progress,
                                            strokeWidth: 3.5,
                                            color: color,
                                            backgroundColor: scheme.onSurface
                                                .withValues(alpha: 0.12),
                                          ),
                                          Text(
                                            '${item.percent}%',
                                            style: const TextStyle(
                                              fontSize: 10,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                              title: Text(
                                item.fileName,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: theme.textTheme.bodyMedium?.copyWith(
                                  color: scheme.onSurface,
                                ),
                              ),
                              subtitle: Text(
                                isDone
                                    ? '${item.sizeMb} MB uploaded · ${item.speedMbPerSecond.toStringAsFixed(1)} MB/s'
                                    : item.errorReason ??
                                          (item.status == UploadStatus.uploading
                                              ? '${item.speedMbPerSecond.toStringAsFixed(1)} MB/s · ${item.remainingTimeLabel} • ${item.sizeMb} MB'
                                              : '$statusLabel • ${item.sizeMb} MB · ${item.speedMbPerSecond.toStringAsFixed(1)} MB/s'),
                                style: theme.textTheme.bodySmall?.copyWith(
                                  color: isError
                                      ? color
                                      : scheme.onSurfaceVariant,
                                ),
                              ),
                              trailing: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  IconButton(
                                    tooltip: 'View information',
                                    icon: const Icon(Icons.info_outline),
                                    onPressed: () =>
                                        _showUploadInformation(item),
                                  ),
                                  if (isError)
                                    IconButton(
                                      tooltip: 'Retry',
                                      icon: const Icon(Icons.refresh),
                                      color: color,
                                      onPressed: () =>
                                          appState.retryUpload(item.id),
                                    )
                                  else if (item.status ==
                                      UploadStatus.uploading)
                                    IconButton(
                                      tooltip: 'Pause',
                                      icon: const Icon(Icons.pause),
                                      onPressed: () =>
                                          appState.pauseUpload(item.id),
                                    )
                                  else if (item.status == UploadStatus.paused)
                                    IconButton(
                                      tooltip: 'Resume',
                                      icon: const Icon(Icons.play_arrow),
                                      onPressed: () =>
                                          appState.resumeUpload(item.id),
                                    ),
                                  if (isDone || isError)
                                    IconButton(
                                      tooltip: 'Delete from history',
                                      icon: const Icon(Icons.delete_outline),
                                      onPressed: () => appState
                                          .deleteUploadHistoryItem(item.id),
                                    )
                                  else
                                    IconButton(
                                      tooltip: 'Cancel',
                                      icon: const Icon(Icons.close),
                                      onPressed: () =>
                                          appState.cancelUpload(item.id),
                                    ),
                                ],
                              ),
                            ),
                          );
                        },
                      ),
              ),
            ],
          ),
        );
      },
    );
  }
}
