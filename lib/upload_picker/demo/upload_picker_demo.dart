import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../mockfile/app_state.dart';
import '../../mockfile/file_type_icon.dart';
import '../../theme/app_theme.dart';
import '../widgets/add_fab.dart';

void main() {
  runApp(
    ChangeNotifierProvider(
      create: (_) => AppState(),
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        theme: AppTheme.lightTheme,
        home: const _UploadPickerDemoHome(),
      ),
    ),
  );
}

class _UploadPickerDemoHome extends StatelessWidget {
  const _UploadPickerDemoHome();

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    return Scaffold(
      appBar: AppBar(title: const Text('My Drive (Upload picker test)')),
      floatingActionButton: AddFab(),
      body: ListView(
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: Text(
              'Storage: ${state.usedStorageMb} / ${state.maxStorageMb} MB',
            ),
          ),
          for (final f in state.files)
            ListTile(
              leading: fileTypeIcon(f.type),
              title: Text(f.name, maxLines: 1, overflow: TextOverflow.ellipsis),
              subtitle: Text('${f.sizeMb} MB'),
            ),
        ],
      ),
    );
  }
}
