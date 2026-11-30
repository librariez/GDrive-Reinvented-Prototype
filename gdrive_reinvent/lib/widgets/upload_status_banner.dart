import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../mockfile/app_state.dart';
import '../services/upload_item_extensions.dart';

/// Bottom banner: "3 uploads complete · 1 upload unsuccessful" with an
/// expandable (^) quick summary.
class UploadStatusBanner extends StatefulWidget {
  final VoidCallback? onOpenHistory;
  const UploadStatusBanner({super.key, this.onOpenHistory});

  @override
  State<UploadStatusBanner> createState() => _UploadStatusBannerState();
}

class _UploadStatusBannerState extends State<UploadStatusBanner> {
  bool isBannerExpanded = false;
  int _dismissedSignature = -1;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final queue = context.watch<AppState>().uploadQueue;
    final done = queue.where((f) => f.isDone).toList();
    final failed = queue.where((f) => f.isUnsuccessful).toList();
    final signature = done.length * 1000 + failed.length;

    if ((done.isEmpty && failed.isEmpty) || signature == _dismissedSignature) {
      return const SizedBox.shrink();
    }

    final hasFail = failed.isNotEmpty;
    final accent = hasFail ? scheme.error : scheme.primary;
    final recent = [...failed, ...done].take(5).toList();

    return Material(
      color: scheme.surfaceContainer,
      elevation: 6,
      child: Container(
        decoration: BoxDecoration(
          border: Border(top: BorderSide(color: accent, width: 2)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              dense: true,
              leading: Icon(
                hasFail ? Icons.error_outline : Icons.check_circle_outline,
                color: accent,
              ),
              title: Text(
                [
                  if (done.isNotEmpty)
                    '${done.length} upload${done.length == 1 ? '' : 's'} complete',
                  if (failed.isNotEmpty)
                    '${failed.length} upload${failed.length == 1 ? '' : 's'} unsuccessful',
                ].join(' · '),
                style: theme.textTheme.bodyMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                  color: scheme.onSurface,
                ),
              ),
              trailing: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  IconButton(
                    tooltip: isBannerExpanded ? 'Collapse' : 'Expand',
                    icon: AnimatedRotation(
                      turns: isBannerExpanded ? 0.5 : 0,
                      duration: const Duration(milliseconds: 200),
                      child: const Icon(Icons.keyboard_arrow_up),
                    ),
                    onPressed: () =>
                        setState(() => isBannerExpanded = !isBannerExpanded),
                  ),
                  IconButton(
                    tooltip: 'Dismiss',
                    icon: const Icon(Icons.close),
                    onPressed: () => setState(() {
                      _dismissedSignature = signature;
                      isBannerExpanded = false;
                    }),
                  ),
                ],
              ),
            ),
            AnimatedCrossFade(
              duration: const Duration(milliseconds: 220),
              crossFadeState: isBannerExpanded
                  ? CrossFadeState.showSecond
                  : CrossFadeState.showFirst,
              firstChild: const SizedBox(width: double.infinity),
              secondChild: Column(
                children: [
                  for (final f in recent)
                    ListTile(
                      dense: true,
                      leading: Icon(
                        f.isUnsuccessful ? Icons.close : Icons.check,
                        color: f.isUnsuccessful ? scheme.error : scheme.primary,
                        size: 18,
                      ),
                      title: Text(
                        f.fileName,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      subtitle: f.isUnsuccessful
                          ? Text(f.errorReason ?? 'Upload unsuccessful')
                          : null,
                    ),
                  if (widget.onOpenHistory != null)
                    Align(
                      alignment: Alignment.centerRight,
                      child: TextButton(
                        onPressed: widget.onOpenHistory,
                        child: const Text('Open History'),
                      ),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
