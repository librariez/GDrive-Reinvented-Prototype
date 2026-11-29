import 'package:gdrive_reinvent/widgets/upload_queue_banner.dart';
import 'package:gdrive_reinvent/widgets/demo_button.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import 'widgets/upload_feedback_listener.dart';
import 'widgets/upload_status_banner.dart';
import 'theme/app_theme.dart';
import 'pages/files.dart';
import 'pages/home.dart';
import 'pages/shared.dart';
import 'pages/uploads.dart';
import 'mockfile/app_state.dart';
import '../upload_picker/widgets/add_fab.dart';
import '../widgets/storage_bar.dart';
import 'services/feedback_sound.dart';
import 'flows/shared_link_flow.dart';

void main() {
  FeedbackSound.initialize();
  runApp(
    ChangeNotifierProvider(create: (_) => AppState(), child: const GDrive()),
  );
}

class GDrive extends StatelessWidget {
  const GDrive({super.key});

  static final _navigatorKey = GlobalKey<NavigatorState>();

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Gdrive Reinvented',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      navigatorKey: _navigatorKey,
      onGenerateRoute: sharedLinkRoute,
      home: const Page(),
      builder: (_, child) => _DemoButtonOverlay(
        navigatorKey: _navigatorKey,
        child: child ?? const SizedBox.shrink(),
      ),
    );
  }
}

class _DemoButtonOverlay extends StatefulWidget {
  const _DemoButtonOverlay({required this.navigatorKey, required this.child});

  final Widget child;
  final GlobalKey<NavigatorState> navigatorKey;

  @override
  State<_DemoButtonOverlay> createState() => _DemoButtonOverlayState();
}

class _DemoButtonOverlayState extends State<_DemoButtonOverlay> {
  Offset _demoButtonOffset = const Offset(20, 52);
  bool _demoButtonExpanded = false;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final buttonWidth = _demoButtonExpanded
            ? (constraints.maxWidth * 0.85).clamp(0.0, 360.0).toDouble()
            : 40.0;
        final buttonHeight = _demoButtonExpanded
            ? (constraints.maxHeight * 0.75).clamp(0.0, 600.0).toDouble()
            : 40.0;
        final rightInset = MediaQuery.paddingOf(context).right;
        final maxLeft = (constraints.maxWidth - buttonWidth - rightInset)
            .clamp(0.0, constraints.maxWidth)
            .toDouble();
        final maxTop = constraints.maxHeight - buttonHeight;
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
    final scheme = AppTheme.lightTheme.colorScheme;
    final isGrid = state.isGridView;

    void openUploadsPage() {
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => Scaffold(
            appBar: AppBar(title: const Text('Uploads')),
            body: UploadsPage(appState: state),
          ),
        ),
      );
    }

    return UploadFeedbackListener(
      onViewHistory: openUploadsPage,
      child: Scaffold(
        appBar: AppBar(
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
          actions: [
            Material(
              child: Ink(
                width: 55,
                height: 40,
                decoration: ShapeDecoration(
                  color: !isGrid
                      ? scheme.tertiaryContainer
                      : scheme.secondaryContainer,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadiusGeometry.only(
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
            Padding(padding: EdgeInsetsGeometry.all(2.5)),
            Material(
              child: Ink(
                width: 55,
                height: 40,
                decoration: ShapeDecoration(
                  color: isGrid
                      ? scheme.tertiaryContainer
                      : scheme.secondaryContainer,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadiusGeometry.only(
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
          child: ListView(
            padding: EdgeInsets.zero,
            children: [
              ListTile(
                title: Row(
                  children: [
                    Text(
                      'G',
                      style: TextStyle(
                        color: Color(0xFF4285F4),
                        fontWeight: FontWeight.w200,
                      ),
                    ),
                    Text(
                      'o',
                      style: TextStyle(
                        color: Color(0xFFEA4335),
                        fontWeight: FontWeight.w200,
                      ),
                    ),
                    Text(
                      'o',
                      style: TextStyle(
                        color: Color(0xFFFBBC05),
                        fontWeight: FontWeight.w200,
                      ),
                    ),
                    Text(
                      'g',
                      style: TextStyle(
                        color: Color(0xFF4285F4),
                        fontWeight: FontWeight.w200,
                      ),
                    ),
                    Text(
                      'l',
                      style: TextStyle(
                        color: Color(0xFF34A853),
                        fontWeight: FontWeight.w200,
                      ),
                    ),
                    Text(
                      'e',
                      style: TextStyle(
                        color: Color(0xFFEA4335),
                        fontWeight: FontWeight.w200,
                      ),
                    ),
                    Text(' Drive'),
                  ],
                ),
              ),
              Divider(color: Color(0xFF18171C)),
              ListTile(
                leading: Icon(Icons.upload),
                title: const Text('Uploads'),
                onTap: () {
                  Navigator.pop(context);
                  openUploadsPage();
                },
              ),
              SwitchListTile(
                secondary: const Icon(Icons.volume_up_outlined),
                title: const Text('Audio cue'),
                value: state.audioCueEnabled,
                onChanged: state.setAudioCue,
              ),
            const StorageBar(),
            ],
          ),
          
        ),
        //upload file button
        floatingActionButton: AddFab(),
        bottomNavigationBar: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            UploadQueueBanner(appState: state, onTapViewQueue: openUploadsPage),
            UploadStatusBanner(onOpenHistory: openUploadsPage),
            NavigationBar(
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
                  label: 'File',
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
