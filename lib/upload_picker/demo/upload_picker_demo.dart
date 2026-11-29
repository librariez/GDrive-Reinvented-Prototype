// OPTIONAL: test only your part in VS Code with
//   flutter run -t lib/upload_picker/demo/upload_picker_demo.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../state/upload_state_extension.dart';
import '../../mockfile/app_state.dart';
import '../utils/file_type_utils.dart';
import '../widgets/add_fab.dart';

void main() {
  runApp(ChangeNotifierProvider(
    create: (_) => AppState(),
    child: MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorSchemeSeed: const Color(0xFF0B57D0),
        scaffoldBackgroundColor: const Color(0xFFF8FAFD),
      ),
      home: const _UploadPickerDemoHome(),
    ),
  ));
}

class _UploadPickerDemoHome extends StatelessWidget {
  const _UploadPickerDemoHome();

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    return Scaffold(
      appBar: AppBar(
        title: const Text('My Drive (Upload picker test)'),
        actions: [
          IconButton(
            tooltip: 'Reset demo',
            icon: const Icon(Icons.restart_alt),
            onPressed: state.resetDemo,
          ),
        ],
      ),
      floatingActionButton: const AddFab(),
      body: ListView(
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: Text('Storage: ${state.usedStorageMb} / ${state.maxStorageMb} MB'),
          ),
          for (final f in state.files)
            ListTile(
              leading: Icon(iconForType(f.type)),
              title: Text(f.name, maxLines: 1, overflow: TextOverflow.ellipsis),
              subtitle: Text('${f.sizeMb} MB'),
            ),
        ],
      ),
    );
  }
}
