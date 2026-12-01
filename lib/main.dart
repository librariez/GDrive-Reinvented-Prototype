import 'dart:async';

import 'package:app_links/app_links.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import 'flows/shared_link_flow.dart';
import 'mockfile/app_state.dart';
import 'pages/documentation.dart';
import 'pages/files.dart';
import 'pages/home.dart';
import 'pages/link_preview_page.dart';
import 'pages/shared.dart';
import 'pages/uploads.dart';
import 'services/feedback_sound.dart';
import 'theme/app_theme.dart';
import 'upload_picker/widgets/add_fab.dart';
import 'widgets/demo_button.dart';
import 'widgets/storage_bar.dart';
import 'widgets/upload_feedback_listener.dart';
import 'widgets/upload_queue_banner.dart';
import 'widgets/upload_status_banner.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  FeedbackSound.initialize();
  final appLinks = AppLinks();
  final initialLink = await appLinks.getInitialLink();
  runApp(
    ChangeNotifierProvider(
      create: (_) => AppState(),
      child: GDrive(appLinks: appLinks, initialLink: initialLink),
    ),
  );
}

class GDrive extends StatefulWidget {
  const GDrive({super.key, this.appLinks, this.initialLink});

  final AppLinks? appLinks;
  final Uri? initialLink;
  static final _navigatorKey = GlobalKey<NavigatorState>();

  @override
  State<GDrive> createState() => _GDriveState();
}

class _GDriveState extends State<GDrive> {
  late final GoRouter _router;
  StreamSubscription<Uri>? _linkSubscription;

  @override
  void initState() {
    super.initState();
    final initialItemId = sharedLinkItemIdFromRoute(
      widget.initialLink?.toString(),
    );
    _router = GoRouter(
      navigatorKey: GDrive._navigatorKey,
      initialLocation: initialItemId == null
          ? '/'
          : sharedLinkRouteFor(initialItemId),
      routes: [
        GoRoute(path: '/', builder: (_, _) => const Page()),
        GoRoute(
          path: '/share/:itemId',
          builder: (_, state) =>
              LinkPreviewPage(itemId: state.pathParameters['itemId']!),
        ),
      ],
    );

    final appLinks = widget.appLinks;
    if (appLinks != null) {
      _linkSubscription = appLinks.uriLinkStream.listen(
        _handleIncomingLink,
        onError: _reportLinkError,
      );
    }
  }

  void _handleIncomingLink(Uri uri) {
    final itemId = sharedLinkItemIdFromRoute(uri.toString());
    if (itemId != null) {
      _router.go(sharedLinkRouteFor(itemId));
    }
  }

  void _reportLinkError(Object error, StackTrace stackTrace) {
    FlutterError.reportError(
      FlutterErrorDetails(
        exception: error,
        stack: stackTrace,
        library: 'app_links',
        context: ErrorDescription('while processing an incoming deep link'),
      ),
    );
  }

  @override
  void dispose() {
    _linkSubscription?.cancel();
    _router.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final showDemoButton = context.watch<AppState>().showDemoButton;

    return MaterialApp.router(
      title: 'Gdrive Reinvented',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      routerConfig: _router,
      builder: (_, child) => _DemoButtonOverlay(
        navigatorKey: GDrive._navigatorKey,
        enabled: showDemoButton,
        child: child ?? const SizedBox.shrink(),
      ),
    );
  }
}

class _DemoButtonOverlay extends StatefulWidget {
  const _DemoButtonOverlay({
    required this.navigatorKey,
    required this.enabled,
    required this.child,
  });

  final Widget child;
  final GlobalKey<NavigatorState> navigatorKey;
  final bool enabled;

  @override
  State<_DemoButtonOverlay> createState() => _DemoButtonOverlayState();
}

class _DemoButtonOverlayState extends State<_DemoButtonOverlay> {
  Offset _demoButtonOffset = const Offset(20, 52);
  bool _demoButtonExpanded = false;

  @override
  void didUpdateWidget(covariant _DemoButtonOverlay oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!widget.enabled && _demoButtonExpanded) {
      _demoButtonExpanded = false;
    }
  }

  @override
  Widget build(BuildContext context) {
    if (!widget.enabled) {
      return widget.child;
    }

    return LayoutBuilder(
      builder: (context, constraints) {
        final buttonWidth = _demoButtonExpanded
            ? (constraints.maxWidth * 0.85).clamp(0.0, 360.0).toDouble()
            : 40.0;
        final buttonHeight = _demoButtonExpanded
            ? (constraints.maxHeight * 0.6).clamp(0.0, 480.0).toDouble()
            : 40.0;
        final rightInset = MediaQuery.paddingOf(context).right;
        final maxLeft = (constraints.maxWidth - buttonWidth - rightInset)
            .clamp(0.0, constraints.maxWidth)
            .toDouble();
        final maxTop = (constraints.maxHeight - buttonHeight)
            .clamp(0.0, constraints.maxHeight)
            .toDouble();
        final left = _demoButtonOffset.dx.clamp(0.0, maxLeft).toDouble();
        final top = _demoButtonOffset.dy.clamp(0.0, maxTop).toDouble();

        return Stack(
          fit: StackFit.expand,
          children: [
            widget.child,
            Positioned(
              left: left,
              top: top,
              child: SizedBox(
                width: buttonWidth,
                height: buttonHeight,
                child: Overlay.wrap(
                  clipBehavior: Clip.none,
                  child: GestureDetector(
                    onPanUpdate: (details) {
                      setState(() {
                        _demoButtonOffset = Offset(
                          (left + details.delta.dx)
                              .clamp(0.0, maxLeft)
                              .toDouble(),
                          (top + details.delta.dy)
                              .clamp(0.0, maxTop)
                              .toDouble(),
                        );
                      });
                    },
                    child: DemoButton(
                      navigatorKey: widget.navigatorKey,
                      onExpandedChanged: (expanded) {
                        setState(() {
                          _demoButtonExpanded = expanded;
                        });
                      },
                    ),
                  ),
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}

class Page extends StatelessWidget {
  const Page({super.key});

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final appTheme = AppTheme.lightTheme;
    final scheme = appTheme.colorScheme;
    final textTheme = appTheme.textTheme;
    final isGrid = state.isGridView;
    final showHorizontalBar =
        state.visibleQueueItems.isNotEmpty ||
        state.uploadQueue.any((item) => item.status == UploadStatus.completed);

    void openUploadsPage() {
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => Scaffold(
            backgroundColor: scheme.surface,
            appBar: AppBar(
              backgroundColor: scheme.surfaceContainer,
              title: Text(
                'Uploads',
                style: textTheme.bodyLarge?.copyWith(
                  fontWeight: FontWeight.normal,
                ),
              ),
            ),
            body: DefaultTextStyle.merge(
              style: const TextStyle(
                fontWeight: FontWeight.normal,
              ),
              child: UploadsPage(appState: state),
            ),
          ),
        ),
      );
    }

    return UploadFeedbackListener(
      onViewHistory: openUploadsPage,
      child: Scaffold(
        appBar: AppBar(
          backgroundColor: scheme.surfaceContainer,
          leading: Builder(
            builder: (context) {
              return IconButton(
                icon: const Icon(Icons.menu),
                onPressed: () {
                  Scaffold.of(context).openDrawer();
                },
              );
            },
          ),
          title: Text(
            switch (state.currentTabIndex) {
              0 => 'Home',
              1 => 'Shared',
              2 => 'Files',
              _ => 'Home',
            },
            style: textTheme.bodyLarge?.copyWith(
              fontWeight: FontWeight.normal,
            ),
          ),
          actions: [
            Material(
              color: Colors.transparent,
              child: Ink(
                width: 55,
                height: 40,
                decoration: ShapeDecoration(
                  color: !isGrid
                      ? scheme.tertiaryContainer
                      : scheme.secondaryContainer,
                  shape: const RoundedRectangleBorder(
                    borderRadius: BorderRadius.only(
                      topLeft: Radius.circular(100),
                      topRight: Radius.circular(20),
                      bottomLeft: Radius.circular(100),
                      bottomRight: Radius.circular(20),
                    ),
                  ),
                ),
                child: IconButton(
                  tooltip: 'List',
                  icon: Icon(
                    color: !isGrid ? scheme.surface : scheme.onSurface,
                    Icons.list,
                    size: 25,
                  ),
                  onPressed: () {
                    state.setGridView(false);
                  },
                ),
              ),
            ),
            const SizedBox(width: 5),
            Material(
              color: Colors.transparent,
              child: Ink(
                width: 55,
                height: 40,
                decoration: ShapeDecoration(
                  color: isGrid
                      ? scheme.tertiaryContainer
                      : scheme.secondaryContainer,
                  shape: const RoundedRectangleBorder(
                    borderRadius: BorderRadius.only(
                      topLeft: Radius.circular(20),
                      topRight: Radius.circular(100),
                      bottomLeft: Radius.circular(20),
                      bottomRight: Radius.circular(100),
                    ),
                  ),
                ),
                child: IconButton(
                  tooltip: 'Grid',
                  icon: Icon(
                    color: isGrid ? scheme.surface : scheme.onSurface,
                    Icons.grid_view,
                    size: 25,
                  ),
                  onPressed: () {
                    state.setGridView(true);
                  },
                ),
              ),
            ),
          ],
        ),
        drawer: Drawer(
          child: ListTileTheme(
            data: ListTileThemeData(
              iconColor: scheme.onSurface,
              textColor: scheme.onSurface,
              titleTextStyle: textTheme.bodyMedium,
            ),
            child: SwitchTheme(
              data: SwitchThemeData(
                thumbColor: WidgetStateProperty.resolveWith((states) {
                  return states.contains(WidgetState.selected)
                      ? scheme.onPrimary
                      : scheme.onSurfaceVariant;
                }),
                trackColor: WidgetStateProperty.resolveWith((states) {
                  return states.contains(WidgetState.selected)
                      ? scheme.primary
                      : scheme.secondaryContainer;
                }),
              ),
              child: ListView(
                padding: EdgeInsets.fromLTRB(0, 15, 0, 0),
                children: [
                  const ListTile(
                    title: Row(
                      children: [
                        Text(
                          'G',
                          style: TextStyle(
                            color: Color(0xFF4285F4),
                            fontWeight: FontWeight.w600,
                            fontSize: 20,
                          ),
                        ),
                        Text(
                          'o',
                          style: TextStyle(
                            color: Color(0xFFEA4335),
                            fontWeight: FontWeight.w600,
                            fontSize: 20,
                          ),
                        ),
                        Text(
                          'o',
                          style: TextStyle(
                            color: Color(0xFFFBBC05),
                            fontWeight: FontWeight.w600,
                            fontSize: 20,
                          ),
                        ),
                        Text(
                          'g',
                          style: TextStyle(
                            color: Color(0xFF4285F4),
                            fontWeight: FontWeight.w600,
                            fontSize: 20,
                          ),
                        ),
                        Text(
                          'l',
                          style: TextStyle(
                            color: Color(0xFF34A853),
                            fontWeight: FontWeight.w600,
                            fontSize: 20,
                          ),
                        ),
                        Text(
                          'e',
                          style: TextStyle(
                            color: Color(0xFFEA4335),
                            fontWeight: FontWeight.w600,
                            fontSize: 20,
                          ),
                        ),
                        Text(' Drive',
                          style: TextStyle(
                          fontSize: 20,
                        ),),
                      ],
                    ),
                  ),
                  Divider(
                    height: 16,
                    thickness: .5,
                    color: scheme.outline,
                  ),
                  ListTile(
                    leading: const Icon(Icons.upload),
                    title: const Text('Uploads'),
                    onTap: () {
                      Navigator.pop(context);
                      openUploadsPage();
                    },
                  ),
                  ListTile(
                    leading: const Icon(Icons.menu_book_outlined),
                    title: const Text('Documentation and FAQs'),
                    onTap: () {
                      Navigator.pop(context);
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const DocumentationPage(),
                        ),
                      );
                    },
                  ),
                  SwitchListTile(
                    secondary: const Icon(Icons.volume_up_outlined),
                    title: const Text('Audio cue'),
                    value: state.audioCueEnabled,
                    onChanged: state.setAudioCue,
                  ),
                  SwitchListTile(
                    secondary: const Icon(Icons.tune),
                    title: const Text('Demo button'),
                    value: state.showDemoButton,
                    onChanged: state.setShowDemoButton,
                  ),
                  const StorageBar(),
                ],
              ),
            ),
          ),
        ),
        floatingActionButton: AddFab(),
        bottomNavigationBar: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            UploadQueueBanner(appState: state, onTapViewQueue: openUploadsPage),
            UploadStatusBanner(onOpenHistory: openUploadsPage),
            if (showHorizontalBar)
              Divider(
                height: 1,
                thickness: 1,
                color: scheme.primary,
              ),
            NavigationBar(
              backgroundColor: scheme.surfaceContainer,
              selectedIndex: state.currentTabIndex < 3
                  ? state.currentTabIndex
                  : 0,
              onDestinationSelected: state.setTab,
              destinations: const [
                NavigationDestination(
                  icon: Icon(Icons.home_outlined),
                  selectedIcon: Icon(Icons.home),
                  label: 'Home',
                ),
                NavigationDestination(
                  icon: Icon(Icons.people_outline_rounded),
                  selectedIcon: Icon(Icons.people_rounded),
                  label: 'Shared',
                ),
                NavigationDestination(
                  icon: Icon(Icons.folder_outlined),
                  selectedIcon: Icon(Icons.folder),
                  label: 'Files',
                ),
              ],
            ),
          ],
        ),
        body: IndexedStack(
          index: state.currentTabIndex,
          children: const [HomePage(), SharedPage(), FilePage()],
        ),
      ),
    );
  }
}
