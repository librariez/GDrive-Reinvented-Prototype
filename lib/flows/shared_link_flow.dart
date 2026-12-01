import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../mockfile/app_state.dart';

const kSampleLinkItemId = 'link-folder-1';
const kSharedTabIndex = 1;
const kSharedLinkScheme = 'gdrive-reinvent';
const kSharedLinkHost = 'librariez.github.io';

String sharedLinkRouteFor(String itemId) =>
    '/share/${Uri.encodeComponent(itemId)}';

Uri sharedLinkUriFor(String itemId) => Uri(
  scheme: 'https',
  host: kSharedLinkHost,
  pathSegments: ['share', itemId],
);

String? sharedLinkItemIdFromRoute(String? routeName) {
  if (routeName == null) return null;
  final uri = Uri.tryParse(routeName);
  if (uri == null) return null;

  if (uri.scheme == kSharedLinkScheme) {
    final segments = uri.host == 'share'
        ? ['share', ...uri.pathSegments]
        : uri.host.isEmpty
        ? uri.pathSegments
        : const <String>[];
    if (segments.length != 2 || segments.first != 'share') return null;
    final itemId = segments.last;
    return itemId.isEmpty ? null : itemId;
  }

  final segments = uri.pathSegments;
  if (uri.scheme == 'https' && uri.host == kSharedLinkHost) {
    if (segments.length == 2 && segments[0] == 'share') {
      return segments[1].isEmpty ? null : segments[1];
    }
    if (segments.length == 3 &&
        segments[0] == 'test.github.io' &&
        segments[1] == 'share') {
      return segments[2].isEmpty ? null : segments[2];
    }
  }

  if (segments.length != 2 || segments.first != 'share') return null;
  return segments.last.isEmpty ? null : segments.last;
}

void returnToShared(BuildContext context) {
  context.read<AppState>().setTab(kSharedTabIndex);
  final router = GoRouter.of(context);
  if (router.canPop()) {
    router.pop();
  } else {
    router.go('/');
  }
}

Future<void> showSharedLinkDialog(
  BuildContext context, {
  required String itemId,
}) async {
  final link = sharedLinkUriFor(itemId);
  final navigator = Navigator.of(context);
  final messenger = ScaffoldMessenger.of(context);

  await showDialog<void>(
    context: context,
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
            openSharedLink(context, itemId: itemId);
          },
          child: const Text('Open in app'),
        ),
      ],
    ),
  );
}

Future<void> openSharedLink(
  BuildContext context, {
  String itemId = kSampleLinkItemId,
}) async {
  final state = context.read<AppState>();
  final messenger = ScaffoldMessenger.of(context);

  await GoRouter.of(context).push<void>(sharedLinkRouteFor(itemId));

  state.setTab(kSharedTabIndex);
  messenger
    ..clearSnackBars()
    ..showSnackBar(const SnackBar(content: Text('Added to Shared')));
}
