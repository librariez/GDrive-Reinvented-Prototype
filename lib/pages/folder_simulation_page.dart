import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../mockfile/app_state.dart';
import '../flows/shared_link_flow.dart';
import '../pages/uploads.dart';
import '../upload_picker/widgets/add_fab.dart';
import '../widgets/cleanup_item_list.dart';
import '../widgets/ellipsis_menu.dart';
import '../widgets/upload_queue_banner.dart';

class FolderSimulationPage extends StatelessWidget {
  const FolderSimulationPage({
    super.key,
    required this.folderId,
    required this.folderName,
  });

  final String folderId;
  final String folderName;

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final children = state.files
        .where((file) => file.parentFolderId == folderId)
        .toList();

    void openUploadsPage() {
      Navigator.of(context).push(
        MaterialPageRoute<void>(
          builder: (_) => Scaffold(
            appBar: AppBar(title: const Text('Uploads')),
            body: UploadsPage(appState: state),
          ),
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(
        leading: BackButton(onPressed: () => returnToShared(context)),
        title: Text(folderName, overflow: TextOverflow.ellipsis),
      ),
      body: Column(
        children: [
          Expanded(
            child: CleanupItemList(
              items: children,
              source: MenuSource.files,
              emptyMessage: 'This folder is empty',
              crossAxisCount: 2,
            ),
          ),
        ],
      ),
      floatingActionButton: AddFab(destinationFolderId: folderId),
      bottomNavigationBar: UploadQueueBanner(
        appState: state,
        onTapViewQueue: openUploadsPage,
      ),
    );
  }
}
