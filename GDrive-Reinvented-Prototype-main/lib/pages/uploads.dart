import 'package:material_ui/material_ui.dart';
import '../mockfile/app_state.dart';

class UploadsPage extends StatelessWidget {
  final AppState appState;

  const UploadsPage({super.key, required this.appState});

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: appState,
      builder: (context, _) {
        final queue = appState.visibleQueueItems;

        return Column(
          children: [
            // Live Storage & Wi-Fi Status Header
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
              color: appState.isWifiConnected
                  ? Colors.grey.shade100
                  : Colors.red.shade50,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      Icon(
                        appState.isWifiConnected ? Icons.wifi : Icons.wifi_off,
                        size: 18,
                        color: appState.isWifiConnected
                            ? Colors.green.shade700
                            : Colors.red.shade700,
                      ),
                      const SizedBox(width: 6),
                      Text(
                        appState.isWifiConnected ? 'Wi-Fi Connected' : 'Offline',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: appState.isWifiConnected
                              ? Colors.green.shade800
                              : Colors.red.shade800,
                        ),
                      ),
                    ],
                  ),
                  Text(
                    'Storage: ${appState.usedStorageMb} / ${appState.maxStorageMb} MB',
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),

            // Pending & Failed Upload List
            Expanded(
              child: queue.isEmpty
                  ? const Center(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.cloud_done_outlined,
                            size: 48,
                            color: Colors.grey,
                          ),
                          SizedBox(height: 12),
                          Text(
                            'No pending or failed uploads',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w500,
                              color: Colors.black54,
                            ),
                          ),
                        ],
                      ),
                    )
                  : ListView.separated(
                      padding: const EdgeInsets.all(16),
                      itemCount: queue.length,
                      separatorBuilder: (_, _) => const SizedBox(height: 10),
                      itemBuilder: (context, index) {
                        final item = queue[index];
                        final isError = item.status == UploadStatus.failed ||
                            item.status == UploadStatus.pausedOffline;

                        return Card(
                          elevation: 1,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                            side: BorderSide(
                              color: isError
                                  ? Colors.red.shade300
                                  : Colors.grey.shade300,
                            ),
                          ),
                          child: ListTile(
                            contentPadding: const EdgeInsets.symmetric(
                              horizontal: 16,
                              vertical: 6,
                            ),
                            leading: SizedBox(
                              width: 44,
                              height: 44,
                              child: Stack(
                                alignment: Alignment.center,
                                children: [
                                  CircularProgressIndicator(
                                    value: item.progress,
                                    strokeWidth: 3.5,
                                    color: isError
                                        ? Colors.red.shade700
                                        : Colors.blue.shade700,
                                    backgroundColor: Colors.grey.shade200,
                                  ),
                                  Text(
                                    '${item.percent}%',
                                    style: const TextStyle(
                                      fontSize: 10,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            title: Text(
                              item.fileName,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            subtitle: Padding(
                              padding: const EdgeInsets.only(top: 4),
                              child: Text(
                                item.errorReason ??
                                    (item.status == UploadStatus.uploading
                                        ? 'Less than a minute remaining • ${item.sizeMb} MB'
                                        : 'Waiting in queue • ${item.sizeMb} MB'),
                                style: TextStyle(
                                  fontSize: 12,
                                  color: isError
                                      ? Colors.red.shade700
                                      : Colors.black87,
                                ),
                              ),
                            ),
                            trailing: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                if (isError)
                                  IconButton(
                                    tooltip: 'Reupload',
                                    icon: const Icon(Icons.refresh),
                                    color: Colors.red.shade700,
                                    onPressed: () =>
                                        appState.retryUpload(item.id),
                                  )
                                else if (item.status == UploadStatus.uploading)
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
        );
      },
    );
  }
}
