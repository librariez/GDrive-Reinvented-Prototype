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
    return ListenableBuilder(
      listenable: appState,
      builder: (context, _) {
        final items = appState.visibleQueueItems;
        if (items.isEmpty) return const SizedBox.shrink();

        final current = items.first;
        final isError = current.status == UploadStatus.failed ||
            current.status == UploadStatus.pausedOffline;

        final subtitle = isError
            ? (current.errorReason ?? 'Upload interrupted')
            : current.status == UploadStatus.paused
                ? 'Paused at ${current.percent}%'
                : 'Less than a minute remaining';

        return Material(
          elevation: 4,
          color: isError ? Colors.red.shade50 : Colors.blue.shade50,
          child: InkWell(
            onTap: onTapViewQueue,
            child: Container(
              decoration: BoxDecoration(
                border: Border(
                  top: BorderSide(
                    color: isError ? Colors.red.shade200 : Colors.blue.shade200,
                  ),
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
                          color: isError
                              ? Colors.red.shade700
                              : Colors.blue.shade700,
                          backgroundColor: Colors.black12,
                        ),
                        Text(
                          '${current.percent}%',
                          style: const TextStyle(
                            fontSize: 9,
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
                          style: const TextStyle(fontWeight: FontWeight.w600),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          subtitle,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 12,
                            color: isError
                                ? Colors.red.shade800
                                : Colors.black87,
                          ),
                        ),
                      ],
                    ),
                  ),
                  if (isError)
                    IconButton(
                      tooltip: 'Retry upload',
                      icon: const Icon(Icons.refresh),
                      color: Colors.red.shade800,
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