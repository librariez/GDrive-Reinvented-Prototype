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
  pathSegments: ['test.github.io', 'share', itemId],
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
  if (uri.scheme == 'https' &&
      uri.host == kSharedLinkHost &&
      segments.length == 3 &&
      segments[0] == 'test.github.io' &&
      segments[1] == 'share') {
    return segments[2].isEmpty ? null : segments[2];
  }

  if (segments.length != 2 || segments.first != 'share') return null;
  return segments.last.isEmpty ? null : segments.last;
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
