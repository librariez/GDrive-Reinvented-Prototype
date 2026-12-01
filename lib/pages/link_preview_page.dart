import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../flows/shared_link_flow.dart';
import '../mockfile/app_state.dart';
import 'folder_simulation_page.dart';

class LinkPreviewPage extends StatefulWidget {
  const LinkPreviewPage({super.key, required this.itemId});

  final String itemId;

  @override
  State<LinkPreviewPage> createState() => _LinkPreviewPageState();
}

class _LinkPreviewPageState extends State<LinkPreviewPage> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        context.read<AppState>().simulateOpenSharedLink(widget.itemId);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final files = context.watch<AppState>().files;
    final itemIndex = files.indexWhere((file) => file.id == widget.itemId);
    if (itemIndex == -1) {
      return Scaffold(
        appBar: AppBar(
          leading: BackButton(onPressed: () => returnToShared(context)),
          title: const Text('Shared link'),
        ),
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.link_off, size: 72),
                const SizedBox(height: 16),
                const Text('This link is invalid or the file is unavailable.'),
                const SizedBox(height: 24),
                FilledButton(
                  onPressed: () => returnToShared(context),
                  child: const Text('Back to Shared'),
                ),
              ],
            ),
          ),
        ),
      );
    }

    final item = files[itemIndex];
    final isFolder = item.type == 'folder';
    if (isFolder) {
      return FolderSimulationPage(folderId: item.id, folderName: item.name);
    }

    return Scaffold(
      appBar: AppBar(
        leading: BackButton(onPressed: () => returnToShared(context)),
        title: Text(item.name, overflow: TextOverflow.ellipsis),
      ),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 480),
            child: TextFormField(
              initialValue: isFolder
                  ? 'Demo folder has been opened.'
                  : 'Demo file has been opened.',
              readOnly: true,
              showCursor: false,
              decoration: InputDecoration(
                border: const OutlineInputBorder(),
                filled: true,
                fillColor: Theme.of(context)
                    .colorScheme
                    .surfaceContainerHighest,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
