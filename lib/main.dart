import 'package:audio_service/audio_service.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:liquid_glass_widgets/liquid_glass_widgets.dart';
import 'package:media_kit/media_kit.dart';
import 'package:material_ui/material_ui.dart';

import 'data/database.dart';
import 'features/player/audio_handler.dart';
import 'features/player/playback_service.dart';
import 'pages/home_page.dart';
import 'pages/library_page.dart';
import 'pages/search_page.dart';
import 'pages/subscriptions_page.dart';
import 'pages/you_page.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  MediaKit.ensureInitialized();
  await LiquidGlassWidgets.initialize();
  await AudioService.init(
    builder: () {
      final handler = AucyreAudioHandler(PlaybackService.instance);
      PlaybackService.instance.attachHandler(handler);
      return handler;
    },
    config: const AudioServiceConfig(
      androidNotificationChannelId: 'com.alisanooralya.aucyre.audio',
      androidNotificationChannelName: 'Aucyre playback',
      androidNotificationIcon: 'drawable/ic_stat_play',
      androidNotificationOngoing: true,
      // Android 12+ tidak boleh restart foreground service dari background.
      androidStopForegroundOnPause: false,
      notificationColor: Color(0xFF123B5A),
    ),
  );

  runApp(
    LiquidGlassWidgets.wrap(
      child: RepositoryProvider<AppDatabase>(
        create: (_) => AppDatabase(),
        child: const MainApp(),
      ),
      brightnessResolver: Theme.maybeBrightnessOf,
      adaptiveQuality: true,
    ),
  );
}

class MainApp extends StatelessWidget {
  const MainApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: ThemeData.dark(useMaterial3: true),
      home: const MainShell(),
    );
  }
}

class MainShell extends StatefulWidget {
  const MainShell({super.key});

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  int _selectedIndex = 0;

  static const List<String> _titles = [
    'Home',
    'Subscriptions',
    'Search',
    'Library',
    'You',
  ];

  static const List<Widget> _pages = [
    _Page(HomePage()),
    _Page(SubscriptionsPage()),
    _Page(SearchPage()),
    _Page(LibraryPage()),
    _Page(YouPage()),
  ];

  static const List<GlassTab> _tabs = [
    GlassTab(icon: Icon(Icons.home), label: 'Home'),
    GlassTab(icon: Icon(Icons.subscriptions), label: 'Subscriptions'),
    GlassTab(icon: Icon(Icons.search), label: 'Search'),
    GlassTab(icon: Icon(Icons.video_library), label: 'Library'),
    GlassTab(icon: Icon(Icons.person), label: 'You'),
  ];

  @override
  Widget build(BuildContext context) {
    return GlassScaffold(
      background: const _AppBackground(),
      appBar: GlassAppBar(
        title: Text(_titles[_selectedIndex]),
        // Keep the bar transparent (iOS 26 style): no scroll-under backdrop
        // blur or hairline border; glass stays only on the bar's buttons.
        surfaceStyle: GlassAppBarSurfaceStyle.transparent,
      ),
      bottomBar: GlassTabBar.bottom(
        tabs: _tabs,
        selectedIndex: _selectedIndex,
        onTabSelected: (index) => setState(() => _selectedIndex = index),
        // GlassTabBar sits outside any Material ancestor, so MaterialApp's
        // fallback _errorTextStyle (yellow double underline) merges into the
        // label Text. Disable the decoration explicitly.
        selectedLabelStyle: const TextStyle(decoration: TextDecoration.none),
        unselectedLabelStyle: const TextStyle(decoration: TextDecoration.none),
        verticalPadding: 12,
      ),
      body: IndexedStack(index: _selectedIndex, children: _pages),
    );
  }
}

// GlassScaffold paints its body with Positioned.fill and draws the app bar
// above it, so every page needs a Material ancestor plus a top spacer.
class _Page extends StatelessWidget {
  const _Page(this.child);

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Material(
      type: MaterialType.transparency,
      child: SafeArea(
        bottom: false,
        child: Padding(
          padding: const EdgeInsets.only(top: 44),
          child: child,
        ),
      ),
    );
  }
}

class _AppBackground extends StatelessWidget {
  const _AppBackground();

  @override
  Widget build(BuildContext context) {
    return const DecoratedBox(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF0B1F33), Color(0xFF123B5A)],
        ),
      ),
    );
  }
}
