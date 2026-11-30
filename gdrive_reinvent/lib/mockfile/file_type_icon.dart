import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';

const _mediaIconColor = Color.fromARGB(255, 255, 75, 4);

Widget fileTypeIcon(String type) {
  switch (type) {
    case 'docs':
      return Image.asset('lib/assets/docs.png', width: 24, height: 24);
    case 'image':
      return const Icon(Icons.image, color: _mediaIconColor);
    case 'video':
      return const Icon(Icons.movie, color: _mediaIconColor);
    case 'folder':
      return Icon(
        Icons.folder,
        color: AppTheme.lightTheme.colorScheme.onSurfaceVariant,
      );
    default:
      return Icon(
        Icons.insert_drive_file,
        color: AppTheme.lightTheme.colorScheme.onSurfaceVariant,
      );
  }
}
