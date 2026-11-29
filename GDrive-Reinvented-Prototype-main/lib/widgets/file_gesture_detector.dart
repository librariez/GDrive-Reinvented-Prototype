import 'package:flutter/cupertino.dart';
import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';
import '../mockfile/mock_file_item.dart';
import '../mockfile/filecard.dart';

class FileGestureDetector extends StatelessWidget {
  const FileGestureDetector({
    super.key,
    required this.item,
    required this.isGridView,
    this.onMore,
  });

  final MockFileItem item;
  final bool isGridView;
  final VoidCallback? onMore;

  
    @override
    Widget build(BuildContext context) {
    final scheme = AppTheme.lightTheme.colorScheme;
    final highlightColor = scheme.onSurfaceVariant.withValues(alpha: 0.20);

    

    return Material(
      color: Colors.transparent,
      borderRadius: BorderRadius.circular(isGridView ? 12 : 0),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        highlightColor: highlightColor,
        splashColor: highlightColor,
        onLongPress: () {
          showDialog<void>(
            context: context,
            builder: (dialogContext) {
              return AlertDialog(
                content: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      item.name,
                      maxLines: 100,
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 8),
                  ],
                ),
              );
            },
          );
        },
        child: FileCard(
          item: item,
          isGridView: isGridView,
          onMore: onMore,
        ),
      ),
    );
  }
}