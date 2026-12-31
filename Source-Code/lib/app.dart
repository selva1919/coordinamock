import 'package:material_ui/material_ui.dart';

import 'providers/festival_controller.dart';
import 'screens/screens.dart';
import 'services/festival_storage_service.dart';
import 'theme/app_theme.dart';

class CoordinaApp extends StatefulWidget {
  const CoordinaApp({
    super.key,
    this.storage,
    this.showSplash = false,
    this.requireLogin = false,
  });

  final FestivalStorageService? storage;
  final bool showSplash;
  final bool requireLogin;

  @override
  State<CoordinaApp> createState() => _CoordinaAppState();
}

class _CoordinaAppState extends State<CoordinaApp> {
  late final FestivalController _controller;
  late bool _showingSplash;
  int _selectedIndex = 0;

  @override
  void initState() {
    super.initState();
    _showingSplash = widget.showSplash;
    _controller = FestivalController(
      widget.storage ?? FestivalStorageService(null),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: _controller,
      builder: (context, _) {
        final pages = <Widget>[
          HomeOverviewScreen(
            controller: _controller,
            onNavigateTab: (index) => setState(() => _selectedIndex = index),
          ),
          ScheduleScreen(controller: _controller),
          TasksScreen(controller: _controller),
          VolunteersScreen(controller: _controller),
          AnnouncementsScreen(controller: _controller),
        ];

        final shell = Scaffold(
          body: IndexedStack(index: _selectedIndex, children: pages),
          bottomNavigationBar: NavigationBar(
            selectedIndex: _selectedIndex,
            onDestinationSelected: (index) =>
                setState(() => _selectedIndex = index),
            destinations: const [
              NavigationDestination(
                icon: Icon(Icons.home_outlined),
                selectedIcon: Icon(Icons.home),
                label: 'Home',
              ),
              NavigationDestination(
                icon: Icon(Icons.event_outlined),
                selectedIcon: Icon(Icons.event),
                label: 'Schedule',
              ),
              NavigationDestination(
                icon: Icon(Icons.checklist_outlined),
                selectedIcon: Icon(Icons.checklist),
                label: 'Tasks',
              ),
              NavigationDestination(
                icon: Icon(Icons.groups_outlined),
                selectedIcon: Icon(Icons.groups),
                label: 'Team',
              ),
              NavigationDestination(
                icon: Icon(Icons.campaign_outlined),
                selectedIcon: Icon(Icons.campaign),
                label: 'Updates',
              ),
            ],
          ),
        );

        Widget activeHome;
        if (_showingSplash) {
          activeHome = SplashScreen(
            key: const ValueKey('splash'),
            onFinished: () => setState(() => _showingSplash = false),
          );
        } else if (widget.requireLogin && !_controller.isSignedIn) {
          activeHome = LoginScreen(
            key: const ValueKey('login'),
            onAuthenticated: _controller.signIn,
          );
        } else {
          activeHome = KeyedSubtree(
            key: const ValueKey('shell'),
            child: shell,
          );
        }

        return MaterialApp(
          title: 'Coordina',
          debugShowCheckedModeBanner: false,
          theme: AppTheme.light,
          darkTheme: AppTheme.dark,
          themeMode: _controller.themeMode,
          home: AnimatedSwitcher(
            duration: const Duration(milliseconds: 450),
            child: activeHome,
          ),
        );
      },
    );
  }
}

/// Preserved wrapper for backward compatibility with the initial template.
class RainWaterApp extends CoordinaApp {
  const RainWaterApp({super.key});
}
