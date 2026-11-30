import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../pages/link_preview_page.dart';
import '../mockfile/app_state.dart';

const kSampleLinkItemId = 'link-folder-1';
const kSharedTabIndex = 1;

String sharedLinkRouteFor(String itemId) =>
    '/share/${Uri.encodeComponent(itemId)}';

Uri sharedLinkUriFor(String itemId, {Uri? baseUri}) =>
    (baseUri ?? Uri.base).replace(fragment: sharedLinkRouteFor(itemId));

String? sharedLinkItemIdFromRoute(String? routeName) {
  if (routeName == null) return null;
  final uri = Uri.tryParse(routeName);
  if (uri == null) return null;

  final segments = uri.pathSegments;
  if (segments.length != 2 || segments.first != 'share') return null;
  return segments.last.isEmpty ? null : segments.last;
}

Route<dynamic>? sharedLinkRoute(RouteSettings settings) {
  final itemId = sharedLinkItemIdFromRoute(settings.name);
  if (itemId == null) return null;

  return MaterialPageRoute<void>(
    settings: settings,
    builder: (_) => LinkPreviewPage(itemId: itemId),
  );
}

Future<void> openSharedLink(
  BuildContext context, {
  String itemId = kSampleLinkItemId,
}) async {
  final state = context.read<AppState>();
  final navigator = Navigator.of(context);
  final messenger = ScaffoldMessenger.of(context);

  await navigator.pushNamed(sharedLinkRouteFor(itemId));

  state.setTab(kSharedTabIndex);
  messenger
    ..clearSnackBars()
    ..showSnackBar(const SnackBar(content: Text('Added to Shared')));
}
