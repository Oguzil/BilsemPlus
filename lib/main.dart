import 'dart:math';
import 'package:flutter/material.dart';
import 'models.dart';
import 'quiz_screen.dart';
import 'tabs.dart';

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
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF4F46E5)),
        scaffoldBackgroundColor: const Color(0xFFF6F8FC),
        appBarTheme: const AppBarTheme(
          centerTitle: true,
          elevation: 0,
          backgroundColor: Color(0xFFF6F8FC),
          foregroundColor: Color(0xFF1E293B),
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
          HomeTab(progress: _progress),
          TopicsTab(progress: _progress),
          ParentTab(progress: _progress),
        ];

        return Scaffold(
          body: SafeArea(child: pages[_tab]),
          bottomNavigationBar: NavigationBar(
            selectedIndex: _tab,
            onDestinationSelected: (i) => setState(() => _tab = i),
            destinations: const [
              NavigationDestination(icon: Icon(Icons.home_rounded), label: 'Ana Sayfa'),
              NavigationDestination(icon: Icon(Icons.category_rounded), label: 'Alanlar'),
              NavigationDestination(icon: Icon(Icons.insights_rounded), label: 'Veli'),
            ],
          ),
        );
      },
    );
  }
}

class HomeTab extends StatelessWidget {
  final ProgressManager progress;
  const HomeTab({super.key, required this.progress});

  @override
  Widget build(BuildContext context) {
    final missionDone = progress.dailyMissionSolved >= 20;
    final weak = progress.weakestGroup;

    return ListView(
      padding: const EdgeInsets.all(18),
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('BilsemGo', style: TextStyle(fontSize: 26, fontWeight: FontWeight.w900, color: Color(0xFF0F172A))),
                Text('Akıllı BİLSEM antrenmanı', style: TextStyle(color: Color(0xFF64748B), fontSize: 13)),
              ],
            ),
            Row(
              children: [
                DropdownButton<int>(
                  value: progress.grade,
                  underline: const SizedBox(),
                  items: [1, 2, 3, 4].map((g) => DropdownMenuItem(value: g, child: Text('$g. Sınıf', style: const TextStyle(fontWeight: FontWeight.w800)))).toList(),
                  onChanged: (v) { if (v != null) progress.setGrade(v); },
                ),
                const SizedBox(width: 6),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                  decoration: BoxDecoration(
                    color: const Color(0xFFFFF7ED),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: const Color(0xFFFED7AA)),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.local_fire_department_rounded, color: Color(0xFFEA580C), size: 18),
                      const SizedBox(width: 3),
                      Text('${progress.streak}', style: const TextStyle(fontWeight: FontWeight.w900, color: Color(0xFFEA580C))),
                    ],
                  ),
                ),
              ],
            ),
          ],
        ),
        const SizedBox(height: 16),

        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            gradient: const LinearGradient(colors: [Color(0xFF4F46E5), Color(0xFF6366F1)]),
            borderRadius: BorderRadius.circular(20),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('Seviye ${progress.level}', style: const TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.w900)),
                  Text('${progress.xpInCurrentLevel} / 100 XP', style: const TextStyle(color: Colors.white70, fontWeight: FontWeight.w700)),
                ],
              ),
              const SizedBox(height: 8),
              ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: LinearProgressIndicator(
                  value: progress.xpInCurrentLevel / 100,
                  minHeight: 9,
                  backgroundColor: Colors.white24,
                  color: const Color(0xFFFDE047),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),

        ActionCard(
          title: 'Günlük 20 Soruluk Görev',
          subtitle: missionDone ? 'Bugünkü görev tamamlandı!' : 'İlerleme: ${progress.dailyMissionSolved}/20 (Karışık zorluk)',
          icon: Icons.flag_rounded,
          color: const Color(0xFF16A34A),
          badge: '${progress.dailyMissionSolved}/20',
          onTap: () => Navigator.push(context, MaterialPageRoute(
            builder: (_) => QuizScreen(title: 'Günlük Görev', progress: progress, questionCount: max(5, 20 - progress.dailyMissionSolved), isDailyMission: true),
          )),
        ),
        const SizedBox(height: 10),

        if (progress.mistakeTopicIds.isNotEmpty) ...[
          ActionCard(
            title: 'Yanlışlarımı Tekrar Çöz',
            subtitle: 'Hata yaptığın konulardan özel tekrar testi',
            icon: Icons.replay_circle_filled_rounded,
            color: const Color(0xFFDC2626),
            badge: '${progress.mistakeTopicIds.length} Soru',
            onTap: () => Navigator.push(context, MaterialPageRoute(
              builder: (_) => QuizScreen(title: 'Yanlışlar Testi', progress: progress, questionCount: min(10, progress.mistakeTopicIds.length), isMistakeReview: true),
            )),
          ),
          const SizedBox(height: 10),
        ],

        ActionCard(
          title: 'Sana Özel Güçlendirme',
          subtitle: 'Zayıf alanın: ${groupTitle(weak)} (10 soru)',
          icon: Icons.auto_awesome_rounded,
          color: const Color(0xFF7C3AED),
          badge: 'Özel',
          onTap: () => Navigator.push(context, MaterialPageRoute(
            builder: (_) => QuizScreen(title: 'Özel: ${groupTitle(weak)}', progress: progress, questionCount: 10, filterGroup: weak),
          )),
        ),
        const SizedBox(height: 10),

        ActionCard(
          title: '60 Saniye Hız Kapışması',
          subtitle: 'Zamana karşı yarış! Rekorun: ${progress.bestSpeedScore} doğru',
          icon: Icons.bolt_rounded,
          color: const Color(0xFFEA580C),
          badge: '60 sn',
          onTap: () => Navigator.push(context, MaterialPageRoute(
            builder: (_) => QuizScreen(title: 'Hız Kapışması', progress: progress, questionCount: 30, isSpeedMode: true),
          )),
        ),
        const SizedBox(height: 10),

        ActionCard(
          title: 'Büyük Genel Deneme (40 Soru)',
          subtitle: 'Tüm 15 alandan gerçek BİLSEM provası',
          icon: Icons.emoji_events_rounded,
          color: const Color(0xFF0284C7),
          badge: '40 Soru',
          onTap: () => Navigator.push(context, MaterialPageRoute(
            builder: (_) => QuizScreen(title: 'Genel Deneme', progress: progress, questionCount: 40, isDailyExam: true),
          )),
        ),
      ],
    );
  }
}
