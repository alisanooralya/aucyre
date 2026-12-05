import 'package:liquid_glass_widgets/liquid_glass_widgets.dart';
import 'package:material_ui/material_ui.dart';

import 'pages/channel_page.dart';
import 'pages/home_page.dart';
import 'pages/playlist_page.dart';
import 'pages/search_page.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await LiquidGlassWidgets.initialize();

  runApp(
    LiquidGlassWidgets.wrap(
      child: const MainApp(),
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
    'Search',
    'Playlist',
    'Channel',
  ];

  static const List<Widget> _pages = [
    _Page(const HomePage()),
    _Page(const SearchPage()),
    _Page(const PlaylistPage()),
    _Page(const ChannelPage()),
  ];

  static const List<GlassTab> _tabs = [
    GlassTab(icon: Icon(Icons.home), label: 'Home'),
    GlassTab(icon: Icon(Icons.search), label: 'Search'),
    GlassTab(icon: Icon(Icons.list), label: 'Playlist'),
    GlassTab(icon: Icon(Icons.live_tv), label: 'Channel'),
  ];

  @override
  Widget build(BuildContext context) {
    return GlassScaffold(
      background: const _AppBackground(),
      appBar: GlassAppBar(title: Text(_titles[_selectedIndex])),
      bottomBar: GlassTabBar.bottom(
        tabs: _tabs,
        selectedIndex: _selectedIndex,
        onTabSelected: (index) => setState(() => _selectedIndex = index),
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
