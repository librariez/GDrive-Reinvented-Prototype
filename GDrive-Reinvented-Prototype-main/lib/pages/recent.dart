import 'package:material_ui/material_ui.dart';

import '../mockfile/app_state.dart';
import '../widgets/cleanup_item_list.dart';
import '../widgets/ellipsis_menu.dart';

class RecentPage extends StatelessWidget {
  final AppState appState;

  const RecentPage({super.key, required this.appState});

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: appState,
      builder: (context, _) {
        return CleanupItemList(
          items: appState.recentItems,
          source: MenuSource.recents,
          emptyMessage: 'No recent files',
        );
      },
    );
  }
}
