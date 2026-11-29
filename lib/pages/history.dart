import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../mockfile/app_state.dart';
import '../services/feedback_sound.dart';
import '../services/upload_item_extensions.dart';

enum HistoryFilter { all, completed, failed }

class HistoryScreen extends StatefulWidget {
  const HistoryScreen({super.key});
  @override
  State<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends State<HistoryScreen> {
  HistoryFilter filter = HistoryFilter.all;

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final all = state.uploadQueue
        .where((f) => f.isDone || f.isUnsuccessful)
        .toList();
    final nDone = all.where((i) => i.isDone).length;
    final nFail = all.length - nDone;
    final shown = all.where((f) {
      switch (filter) {
        case HistoryFilter.completed:
          return f.isDone;
        case HistoryFilter.failed:
          return f.isUnsuccessful;
        case HistoryFilter.all:
          return true;
      }
    }).toList();

    final labels = {
      HistoryFilter.all: 'All (${all.length})',
      HistoryFilter.completed: 'Completed ($nDone)',
      HistoryFilter.failed: 'Failed ($nFail)',
    };

    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFD),
      appBar: AppBar(
        title: const Text('Upload history'),
        backgroundColor: Colors.white,
      ),
      body: Column(
        children: [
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
                  value: state.audioCueEnabled,
                  onChanged: state.setAudioCue,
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
                for (final f in HistoryFilter.values)
                  Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: ChoiceChip(
                      label: Text(labels[f]!),
                      selected: filter == f,
                      selectedColor: const Color(0xFFD3E3FD),
                      onSelected: (_) => setState(() => filter = f),
                    ),
                  ),
              ],
            ),
          ),
          Expanded(
            child: shown.isEmpty
                ? const Center(child: Text('No uploads here yet'))
                : ListView.separated(
                    itemCount: shown.length,
                    separatorBuilder: (_, _) =>
                        const Divider(height: 1, color: Color(0xFFE0E2E7)),
                    itemBuilder: (_, i) => _HistoryTile(item: shown[i]),
                  ),
          ),
        ],
      ),
    );
  }
}

class _HistoryTile extends StatelessWidget {
  final UploadItem item;
  const _HistoryTile({required this.item});

  @override
  Widget build(BuildContext context) {
    late final Color color;
    late final String label;
    late final IconData icon;
    if (item.isDone) {
      color = const Color(0xFF1E6B3A);
      label = 'Completed';
      icon = Icons.check;
    } else if (item.status == UploadStatus.pausedOffline) {
      color = const Color(0xFFB26A00);
      label = 'No Wi-Fi';
      icon = Icons.wifi_off;
    } else {
      color = const Color(0xFFB3261E);
      label = 'Failed';
      icon = Icons.close;
    }

    return ListTile(
      tileColor: Colors.white,
      leading: Icon(Icons.insert_drive_file_outlined, color: color),
      title: Text(item.fileName, maxLines: 1, overflow: TextOverflow.ellipsis),
      subtitle: Text(
        item.isDone
            ? '${item.sizeMb} MB uploaded'
            : (item.errorReason ?? 'Upload unsuccessful'),
      ),
      trailing: Chip(
        label: Text(
          label,
          style: TextStyle(color: color, fontWeight: FontWeight.w600),
        ),
        backgroundColor: color.withValues(alpha: 0.1),
        side: BorderSide(color: color.withValues(alpha: 0.4)),
        avatar: Icon(icon, size: 16, color: color),
      ),
    );
  }
}
