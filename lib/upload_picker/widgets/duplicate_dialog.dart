import 'package:flutter/material.dart';

enum DuplicateChoice { rename, replace, keep }

/// Error-prevention modal. User MUST choose (barrier not dismissible).
/// Returns null only if something closes it unexpectedly -> treat as keep.
Future<DuplicateChoice?> showDuplicateDialog(
  BuildContext context, {
  required String fileName,
  int? position,
  int? total,
}) {
  return showDialog<DuplicateChoice>(
    context: context,
    barrierDismissible: false,
    builder: (ctx) {
      final cs = Theme.of(ctx).colorScheme;
      return AlertDialog(
        icon: Icon(Icons.content_copy_rounded, color: cs.primary),
        title: const Text('Duplicate file'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (position != null && total != null && total > 1)
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Text('$position of $total duplicates',
                    style: Theme.of(ctx).textTheme.labelMedium),
              ),
            Text.rich(TextSpan(children: [
              TextSpan(
                  text: fileName,
                  style: const TextStyle(fontWeight: FontWeight.w600)),
              const TextSpan(text: ' seems to be a duplicate file.'),
            ])),
            const SizedBox(height: 12),
            const Text(
              'Rename: upload as a new copy\n'
              'Replace: overwrite the existing file\n'
              'Keep existing: skip this file',
              style: TextStyle(fontSize: 13, height: 1.5),
            ),
          ],
        ),
        actionsOverflowDirection: VerticalDirection.down,
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, DuplicateChoice.keep),
            child: const Text('Keep existing'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, DuplicateChoice.replace),
            child: const Text('Replace'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, DuplicateChoice.rename),
            child: const Text('Rename'),
          ),
        ],
      );
    },
  );
}
