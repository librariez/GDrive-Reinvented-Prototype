import 'package:material_ui/material_ui.dart';

import '../mockfile/app_state.dart';
import '../services/feedback_sound.dart';
import '../services/upload_item_extensions.dart';

enum UploadFilter { all, active, completed, failed }

class UploadsPage extends StatefulWidget {
  final AppState appState;

  const UploadsPage({super.key, required this.appState});

  @override
  State<UploadsPage> createState() => _UploadsPageState();
}

class _UploadsPageState extends State<UploadsPage> {
  UploadFilter _filter = UploadFilter.all;

  @override
  Widget build(BuildContext context) {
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
          color: const Color(0xFFF8FAFD),
          child: Column(
            children: [
              Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 10,
                ),
                color: appState.isWifiConnected
                    ? Colors.grey.shade100
                    : Colors.red.shade50,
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
                              ? Colors.green.shade700
                              : Colors.red.shade700,
                        ),
                        const SizedBox(width: 6),
                        Text(
                          appState.isWifiConnected
                              ? 'Wi-Fi Connected'
                              : 'Offline',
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
              Container(
                color: Colors.white,
                child: Row(
                  children: [
                    const SizedBox(width: 16),
                    const Icon(Icons.volume_up_outlined),
                    const SizedBox(width: 8),
                    const Expanded(child: Text('Audio cue')),
                    TextButton(
                      onPressed: () => FeedbackSound.play(success: true),
                      child: const Text('Test sound'),
                    ),
                    Switch(
                      value: appState.audioCueEnabled,
                      onChanged: appState.setAudioCue,
                    ),
                    const SizedBox(width: 8),
                  ],
                ),
              ),
              const Divider(height: 1),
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
                          selectedColor: const Color(0xFFD3E3FD),
                          onSelected: (_) => setState(() => _filter = filter),
                        ),
                      ),
                  ],
                ),
              ),
              Expanded(
                child: shown.isEmpty
                    ? const Center(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              Icons.cloud_upload_outlined,
                              size: 48,
                              color: Colors.grey,
                            ),
                            SizedBox(height: 12),
                            Text(
                              'No uploads here yet',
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
                        padding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
                        itemCount: shown.length,
                        separatorBuilder: (_, _) =>
                            const Divider(height: 1, color: Color(0xFFE0E2E7)),
                        itemBuilder: (context, index) {
                          final item = shown[index];
                          final isError = item.isUnsuccessful;
                          final isDone = item.isDone;
                          final color = isDone
                              ? const Color(0xFF1E6B3A)
                              : isError
                              ? const Color(0xFFB3261E)
                              : const Color(0xFF1967D2);
                          final statusLabel = switch (item.status) {
                            UploadStatus.queued => 'Waiting in queue',
                            UploadStatus.uploading => 'Uploading',
                            UploadStatus.paused => 'Paused',
                            UploadStatus.pausedOffline => 'No Wi-Fi',
                            UploadStatus.failed => 'Failed',
                            UploadStatus.completed => 'Completed',
                          };

                          return Material(
                            color: Colors.white,
                            child: ListTile(
                              contentPadding: const EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 4,
                              ),
                              leading: isDone
                                  ? Icon(
                                      Icons.insert_drive_file_outlined,
                                      color: color,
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
                                            backgroundColor:
                                                Colors.grey.shade200,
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
                              subtitle: Text(
                                isDone
                                    ? '${item.sizeMb} MB uploaded'
                                    : item.errorReason ??
                                          (item.status == UploadStatus.uploading
                                              ? 'Less than a minute remaining • ${item.sizeMb} MB'
                                              : '$statusLabel • ${item.sizeMb} MB'),
                                style: TextStyle(
                                  fontSize: 12,
                                  color: isError ? color : Colors.black87,
                                ),
                              ),
                              trailing: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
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
                                  if (!isDone)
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
