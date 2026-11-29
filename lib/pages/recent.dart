import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../mockfile/app_state.dart';
import '../widgets/cleanup_item_list.dart';
import '../widgets/ellipsis_menu.dart';

class RecentPage extends StatelessWidget {
  final AppState appState;
  const RecentPage({super.key, required this.appState});

  @override
  Widget build(BuildContext context) {
    final items = context.watch<AppState>().recentItems;

    return CleanupItemList(
      items: items,
      source: MenuSource.recents,
      emptyMessage: 'No recent files',
    );
  }
}
