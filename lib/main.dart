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
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF7C3AED)),
        scaffoldBackgroundColor: const Color(0xFFF5F3FF),
        appBarTheme: const AppBarTheme(
          centerTitle: true,
          elevation: 0,
          backgroundColor: Color(0xFFF5F3FF),
          foregroundColor: Color(0xFF3B0764),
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
  final TextEditingController _nameCtrl = TextEditingController();
  bool _loaded = false;
  int _tab = 0;

  @override
  void initState() {
    super.initState();
    _init();
  }

  Future<void> _init() async {
    await _progress.load();
    if (mounted) setState(() => _loaded = true);
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (!_loaded) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    if (!_progress.hasPlayerName) {
      return Scaffold(
        body: Container(
          padding: const EdgeInsets.all(24),
          decoration: const BoxDecoration(
            gradient: LinearGradient(colors: [Color(0xFF4C1D95), Color(0xFF9333EA)]),
          ),
          child: Center(
            child: Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(28)),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text('BilsemGo', style: TextStyle(fontSize: 30, fontWeight: FontWeight.w900, color: Color(0xFF4C1D95))),
                  const SizedBox(height: 8),
                  const Text('Maceraya başlamak için adını yaz', style: TextStyle(color: Color(0xFF64748B))),
                  const SizedBox(height: 18),
                  TextField(
                    controller: _nameCtrl,
                    decoration: const InputDecoration(labelText: 'Kullanıcı Adı', border: OutlineInputBorder()),
                  ),
                  const SizedBox(height: 18),
                  SizedBox(
                    width: double.infinity,
                    height: 54,
                    child: FilledButton(
                      style: FilledButton.styleFrom(backgroundColor: const Color(0xFF7C3AED)),
                      onPressed: () async {
                        if (_nameCtrl.text.trim().isNotEmpty) {
                          await _progress.setPlayerName(_nameCtrl.text);
                        }
                      },
                      child: const Text('Başla', style: TextStyle(fontSize: 17, fontWeight: FontWeight.w900)),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      );
    }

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
            indicatorColor: const Color(0xFFEDE9FE),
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
