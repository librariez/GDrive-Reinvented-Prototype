import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../mockfile/app_state.dart';
import '../widgets/cleanup_item_list.dart';
import '../widgets/ellipsis_menu.dart';

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final seenNames = <String>{};
    final items = state.recentItems
        .where((item) {
          final name = item.name.trim().toLowerCase();
          final key = item.type == 'folder' ? 'folder:$name' : 'file:$name';
          return seenNames.add(key);
        })
        .take(10)
        .toList();

    return CleanupItemList(
      items: items,
      source: MenuSource.home,
      emptyMessage: 'No files',
      crossAxisCount: 1,
    );
  }
}
