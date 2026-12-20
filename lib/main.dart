import 'package:flutter/material.dart';
import 'home_journey_tabs.dart';
import 'models.dart';
import 'quiz_parent_tabs.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const BilsemGoApp());
}

class BilsemGoApp extends StatelessWidget {
  const BilsemGoApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'BilsemGo',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF2563EB)),
        scaffoldBackgroundColor: const Color(0xFFF2F6FC),
        appBarTheme: const AppBarTheme(
          centerTitle: true,
          elevation: 0,
          backgroundColor: Color(0xFFF2F6FC),
          foregroundColor: Color(0xFF0F172A),
        ),
      ),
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
  final ProgressManager _progress = ProgressManager();
  int _tab = 0;

  @override
  void initState() {
    super.initState();
    _progress.load();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _progress,
      builder: (context, _) {
        final pages = [
          HomeTab(progress: _progress, onOpenJourney: () => setState(() => _tab = 1)),
          JourneyTab(progress: _progress),
          ExamHubTab(progress: _progress),
          ParentTab(progress: _progress),
        ];

        return Scaffold(
          body: SafeArea(child: pages[_tab]),
          bottomNavigationBar: NavigationBar(
            selectedIndex: _tab,
            backgroundColor: Colors.white,
            indicatorColor: const Color(0xFFDBEAFE),
            onDestinationSelected: (i) => setState(() => _tab = i),
            destinations: const [
              NavigationDestination(icon: Icon(Icons.home_rounded), label: 'Ana Sayfa'),
              NavigationDestination(icon: Icon(Icons.route_rounded), label: 'Yolculuk'),
              NavigationDestination(icon: Icon(Icons.assignment_rounded), label: 'Deneme'),
              NavigationDestination(icon: Icon(Icons.admin_panel_settings_rounded), label: 'Veli'),
            ],
          ),
        );
      },
    );
  }
}
