import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../mockfile/app_state.dart';
import '../services/feedback_sound.dart';
import '../services/upload_item_extensions.dart';

/// Wrap a screen's Scaffold with this. It watches upload status changes and
/// shows a snackbar + optional sound so changes are never silent.
class UploadFeedbackListener extends StatefulWidget {
  final Widget child;
  final VoidCallback? onViewHistory;
  const UploadFeedbackListener({
    super.key,
    required this.child,
    this.onViewHistory,
  });

  @override
  State<UploadFeedbackListener> createState() => _UploadFeedbackListenerState();
}

class _UploadFeedbackListenerState extends State<UploadFeedbackListener> {
  late final AppState _state;
  final Map<String, UploadStatus> _prev = {};
  int _batchCompleted = 0;
  int _batchFailed = 0;

  @override
  void initState() {
    super.initState();
    _state = context.read<AppState>();
    for (final f in _state.uploadQueue) {
      _prev[f.id] = f.status;
    }
    _state.addListener(_onChange);
  }

  @override
  void dispose() {
    _state.removeListener(_onChange);
    super.dispose();
  }

  void _onChange() {
    int newlyDone = 0;
    final List<UploadItem> newlyFailed = [];

    for (final f in _state.uploadQueue) {
      final before = _prev[f.id];
      // before == null means the item was just added to the queue.
      final wasActive =
          before == null ||
          before == UploadStatus.queued ||
          before == UploadStatus.uploading;
      if (wasActive && f.isDone) newlyDone++;
      if (wasActive && f.isUnsuccessful) newlyFailed.add(f);
      _prev[f.id] = f.status;
    }
    _prev.removeWhere((id, _) => !_state.uploadQueue.any((f) => f.id == id));

    _batchCompleted += newlyDone;
    _batchFailed += newlyFailed.length;

    // Failures / Wi-Fi drops are announced immediately.
    if (newlyFailed.isNotEmpty) {
      final more = newlyFailed.length > 1
          ? ' (+${newlyFailed.length - 1} more)'
          : '';
      _snack(
        '${newlyFailed.first.errorReason ?? 'Upload unsuccessful'}$more',
        isError: true,
      );
      if (_state.audioCueEnabled) FeedbackSound.play(success: false);
    }

    final stillActive = _state.uploadQueue.any(
      (f) =>
          f.status == UploadStatus.uploading || f.status == UploadStatus.queued,
    );

    // Completion is announced once the whole batch has finished.
    if (!stillActive && newlyDone > 0) {
      final msg = _batchFailed == 0
          ? '$_batchCompleted upload${_batchCompleted == 1 ? '' : 's'} complete'
          : '$_batchCompleted complete, $_batchFailed unsuccessful';
      _snack(msg, isError: _batchFailed > 0);
      if (_state.audioCueEnabled && _batchFailed == 0) {
        FeedbackSound.play(success: true);
      }
    }
    if (!stillActive) {
      _batchCompleted = 0;
      _batchFailed = 0;
    }
  }

  void _snack(String text, {required bool isError}) {
    if (!mounted) return;
    final m = ScaffoldMessenger.of(context);
    final scheme = Theme.of(context).colorScheme;
    final backgroundColor = isError ? scheme.error : Colors.green.shade800;
    final foregroundColor = isError ? scheme.onError : Colors.white;
    m.hideCurrentSnackBar();

    late final Timer dismissTimer;
    final snackBar = m.showSnackBar(
      SnackBar(
        behavior: SnackBarBehavior.floating,
        backgroundColor: backgroundColor,
        content: Row(
          children: [
            Icon(
              isError ? Icons.error_outline : Icons.check_circle_outline,
              color: foregroundColor,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(text, style: TextStyle(color: foregroundColor)),
            ),
          ],
        ),
        action: widget.onViewHistory == null
            ? null
            : SnackBarAction(
                label: 'VIEW',
                textColor: foregroundColor,
                onPressed: widget.onViewHistory!,
              ),
      ),
    );

    dismissTimer = Timer(const Duration(milliseconds: 2500), () {
      if (!mounted) return;
      m.hideCurrentSnackBar();
    });

    snackBar.closed.then((_) {
      dismissTimer.cancel();
    });
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
