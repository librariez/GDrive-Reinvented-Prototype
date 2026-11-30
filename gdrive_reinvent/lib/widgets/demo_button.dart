import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../flows/shared_link_flow.dart';
import '../mockfile/app_state.dart';
import '../services/feedback_sound.dart';

class DemoButton extends StatefulWidget {
  const DemoButton({super.key, this.onExpandedChanged, this.navigatorKey});

  final ValueChanged<bool>? onExpandedChanged;
  final GlobalKey<NavigatorState>? navigatorKey;

  @override
  State<DemoButton> createState() => _DemoButtonState();
}

class _DemoButtonState extends State<DemoButton> {
  bool _isMinimized = true;
  final ScrollController _controlsScrollController = ScrollController();

  @override
  void dispose() {
    _controlsScrollController.dispose();
    super.dispose();
  }

  Future<void> _openCreateFileDialog(BuildContext context) {
    final navigationContext = widget.navigatorKey?.currentContext ?? context;
    final appState = context.read<AppState>();
    return showDialog<void>(
      context: navigationContext,
      builder: (_) => _CreateMockFileDialog(
        onCreate: (name, type, isShared, sizeMb) => appState.addFile(
          name: name,
          type: type,
          isShared: isShared,
          sizeMb: sizeMb,
        ),
      ),
    );
  }

  Future<void> _showSharedLinkDialog(BuildContext context) async {
    final itemId = kSampleLinkItemId;
    final link = sharedLinkUriFor(itemId);
    final navigationContext = widget.navigatorKey?.currentContext ?? context;
    final navigator = Navigator.of(navigationContext);
    final messenger = ScaffoldMessenger.of(navigationContext);

    await showDialog<void>(
      context: navigationContext,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Share link'),
        content: SelectableText(link.toString()),
        actions: [
          TextButton(
            onPressed: () async {
              try {
                await Clipboard.setData(ClipboardData(text: link.toString()));
              } catch (error) {
                messenger.showSnackBar(
                  SnackBar(content: Text('Could not copy link: $error')),
                );
                return;
              }

              if (!dialogContext.mounted) return;
              navigator.pop();
              messenger.showSnackBar(
                const SnackBar(content: Text('Link copied')),
              );
            },
            child: const Text('Copy link'),
          ),
          FilledButton(
            onPressed: () {
              navigator.pop();
              openSharedLink(navigationContext, itemId: itemId);
            },
            child: const Text('Open in app'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_isMinimized) {
      return FloatingActionButton.small(
        heroTag: null,
        backgroundColor: const Color(0xFFE0E0E0),
        foregroundColor: Colors.black87,
        onPressed: () {
          setState(() {
            _isMinimized = false;
          });
          widget.onExpandedChanged?.call(true);
        },
        child: const Icon(Icons.tune),
      );
    }

    final appState = context.watch<AppState>();

    return Card(
      color: const Color(0xFFE0E0E0),
      child: Padding(
        padding: const EdgeInsets.all(8),
        child: Column(
          children: [
            Row(
              children: [
                const Expanded(
                  child: Text('Demo Controls', style: TextStyle(fontSize: 18)),
                ),
                IconButton(
                  tooltip: 'Minimize',
                  icon: const Icon(Icons.expand_circle_down),
                  onPressed: () {
                    setState(() {
                      _isMinimized = true;
                    });
                    widget.onExpandedChanged?.call(false);
                  },
                ),
              ],
            ),
            Expanded(
              child: Scrollbar(
                controller: _controlsScrollController,
                thumbVisibility: true,
                child: SingleChildScrollView(
                  controller: _controlsScrollController,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      TextButton.icon(
                        onPressed: () => _openCreateFileDialog(context),
                        icon: const Icon(Icons.add),
                        label: const Text('Create Mock File'),
                      ),
                      TextButton.icon(
                        onPressed: () =>
                            context.read<AppState>().setStorageNearFull(),
                        icon: const Icon(Icons.storage),
                        label: const Text('Set storage to almost full'),
                      ),
                      TextButton.icon(
                        onPressed: () => context
                            .read<AppState>()
                            .setWifiConnected(!appState.isWifiConnected),
                        icon: Icon(
                          appState.isWifiConnected
                              ? Icons.wifi
                              : Icons.wifi_off,
                        ),
                        label: Text(
                          appState.isWifiConnected ? 'Wi-Fi: On' : 'Wi-Fi: Off',
                        ),
                      ),
                      TextButton.icon(
                        onPressed: () {
                          context.read<AppState>().resetDemo();
                          setState(() {
                            _isMinimized = true;
                          });
                          widget.onExpandedChanged?.call(false);
                        },
                        icon: const Icon(Icons.restart_alt),
                        label: const Text('Reset Data'),
                      ),
                      TextButton.icon(
                        onPressed: () => _showSharedLinkDialog(context),
                        icon: const Icon(Icons.link),
                        label: const Text('Generate shared link'),
                      ),
                      const Divider(),
                      TextButton.icon(
                        onPressed: () => FeedbackSound.play(success: true),
                        icon: const Icon(Icons.volume_up),
                        label: const Text('Test Sound (Chime)'),
                      ),
                      TextButton.icon(
                        onPressed: () => FeedbackSound.play(success: false),
                        icon: const Icon(Icons.error_outline),
                        label: const Text('Test Sound (Error)'),
                      ),
                      const Divider(),
                      Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 4,
                        ),
                        child: Text(
                          'Storage: ${appState.usedStorageMb} / ${appState.maxStorageMb} MB',
                          style: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                      TextButton.icon(
                        onPressed: () {
                          context.read<AppState>().enqueueUpload(
                            fileName: 'HCI_Prototype_Report.pdf',
                            sizeMb: 15,
                          );
                        },
                        icon: const Icon(Icons.upload_file),
                        label: const Text('Upload Normal File (15 MB)'),
                      ),
                      TextButton.icon(
                        onPressed: () {
                          context.read<AppState>().enqueueUpload(
                            fileName: 'Demo_Video_4K.mp4',
                            sizeMb: 150,
                          );
                        },
                        icon: const Icon(Icons.video_file_outlined),
                        label: const Text('Upload Large File (150 MB)'),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _CreateMockFileDialog extends StatefulWidget {
  const _CreateMockFileDialog({required this.onCreate});

  final void Function(String name, String type, bool isShared, int sizeMb)
  onCreate;

  @override
  State<_CreateMockFileDialog> createState() => _CreateMockFileDialogState();
}

class _CreateMockFileDialogState extends State<_CreateMockFileDialog> {
  final _nameController = TextEditingController();
  final _mbController = TextEditingController();
  final _scrollController = ScrollController();
  String _selectedType = 'docs';
  bool _isShared = false;

  @override
  void dispose() {
    _nameController.dispose();
    _mbController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Create Mock File'),
      content: Scrollbar(
        controller: _scrollController,
        thumbVisibility: true,
        child: SingleChildScrollView(
          controller: _scrollController,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: _nameController,
                autofocus: true,
                decoration: const InputDecoration(labelText: 'File Name'),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: _mbController,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                inputFormatters: [
                  FilteringTextInputFormatter.allow(RegExp(r'^\d*\.?\d*')),
                ],
                decoration: const InputDecoration(
                  labelText: 'MB file',
                  suffixText: 'MB',
                ),
              ),
              const SizedBox(height: 12),
              DropdownButtonFormField<String>(
                initialValue: _selectedType,
                isExpanded: true,
                decoration: const InputDecoration(labelText: 'File Type'),
                items: const [
                  DropdownMenuItem(value: 'docs', child: Text('Docs (docs)')),
                  DropdownMenuItem(
                    value: 'folder',
                    child: Text('Folder (folder)'),
                  ),
                  DropdownMenuItem(
                    value: 'image',
                    child: Text('Image (image)'),
                  ),
                  DropdownMenuItem(
                    value: 'video',
                    child: Text('Video (video)'),
                  ),
                  DropdownMenuItem(value: 'file', child: Text('File (file)')),
                ],
                onChanged: (value) {
                  if (value != null) setState(() => _selectedType = value);
                },
              ),
              const SizedBox(height: 8),
              CheckboxListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text('Shared'),
                value: _isShared,
                onChanged: (value) =>
                    setState(() => _isShared = value ?? false),
              ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
        FilledButton(
          onPressed: () {
            final name = _nameController.text.trim();
            final mbText = _mbController.text.trim();
            if (name.isEmpty || mbText.isEmpty) return;

            final parsedMb = double.tryParse(mbText);
            if (parsedMb == null || parsedMb < 0) return;

            widget.onCreate(name, _selectedType, _isShared, parsedMb.round());
            Navigator.pop(context);
          },
          child: const Text('Add'),
        ),
      ],
    );
  }
}
