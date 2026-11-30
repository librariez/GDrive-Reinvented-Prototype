import 'package:material_ui/material_ui.dart';

import '../mockfile/app_state.dart';

class UploadQueueBanner extends StatelessWidget {
  final AppState appState;
  final VoidCallback onTapViewQueue;

  const UploadQueueBanner({
    super.key,
    required this.appState,
    required this.onTapViewQueue,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return ListenableBuilder(
      listenable: appState,
      builder: (context, _) {
        final items = appState.visibleQueueItems;
        if (items.isEmpty) return const SizedBox.shrink();

        final current = items.first;
        final isError =
            current.status == UploadStatus.failed ||
            current.status == UploadStatus.pausedOffline;

        final subtitle = isError
            ? (current.errorReason ?? 'Upload interrupted')
            : current.status == UploadStatus.paused
            ? 'Paused at ${current.percent}%'
            : '${current.speedMbPerSecond.toStringAsFixed(1)} MB/s · ${current.remainingTimeLabel}';
        final accent = isError ? scheme.error : scheme.primary;

        return Material(
          elevation: 4,
          color: isError ? scheme.errorContainer : scheme.secondaryContainer,
          child: InkWell(
            onTap: onTapViewQueue,
            child: Container(
              decoration: BoxDecoration(
                border: Border(
                  top: BorderSide(color: accent.withValues(alpha: 0.35)),
                ),
              ),
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
              child: Row(
                children: [
                  SizedBox(
                    width: 36,
                    height: 36,
                    child: Stack(
                      alignment: Alignment.center,
                      children: [
                        CircularProgressIndicator(
                          value: current.progress,
                          strokeWidth: 3,
                          color: accent,
                          backgroundColor: scheme.onSurface.withValues(
                            alpha: 0.12,
                          ),
                        ),
                        Text(
                          '${current.percent}%',
                          style: theme.textTheme.labelSmall?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          items.length > 1
                              ? '${current.fileName} (+${items.length - 1} more)'
                              : current.fileName,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: theme.textTheme.bodyMedium?.copyWith(
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          subtitle,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: isError ? scheme.error : scheme.onSurface,
                          ),
                        ),
                      ],
                    ),
                  ),
                  if (isError)
                    IconButton(
                      tooltip: 'Retry upload',
                      icon: const Icon(Icons.refresh),
                      color: scheme.error,
                      onPressed: () => appState.retryUpload(current.id),
                    )
                  else if (current.status == UploadStatus.uploading)
                    IconButton(
                      tooltip: 'Pause upload',
                      icon: const Icon(Icons.pause),
                      onPressed: () => appState.pauseUpload(current.id),
                    )
                  else if (current.status == UploadStatus.paused)
                    IconButton(
                      tooltip: 'Resume upload',
                      icon: const Icon(Icons.play_arrow),
                      onPressed: () => appState.resumeUpload(current.id),
                    ),
                  IconButton(
                    tooltip: 'Cancel upload',
                    icon: const Icon(Icons.close),
                    onPressed: () => appState.cancelUpload(current.id),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
