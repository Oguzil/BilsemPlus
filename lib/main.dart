import 'dart:async';
import 'package:flutter/material.dart';
import 'avatars.dart';
import 'games_screen.dart';
import 'leaderboard_screen.dart';
import 'lesson_animation.dart';
import 'models.dart';
import 'parent_screen.dart';
import 'quiz_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final progress = ProgressManager();
  await progress.load();
  runApp(BilsemGoApp(progress: progress));
}

class BilsemGoApp extends StatelessWidget {
  final ProgressManager progress;
  const BilsemGoApp({super.key, required this.progress});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'BilsemGo',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF7C3AED)),
        useMaterial3: true,
      ),
      home: AnimatedBuilder(
        animation: progress,
        builder: (_, __) => progress.isOnboarded
            ? HomeShell(progress: progress)
            : OnboardingScreen(progress: progress),
      ),
    );
  }
}

class HomeShell extends StatefulWidget {
  final ProgressManager progress;
  const HomeShell({super.key, required this.progress});

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  int _tab = 0;
  Timer? _clock;

  @override
  void initState() {
    super.initState();
    _clock = Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted && widget.progress.isDailyLocked) setState(() {});
    });
  }

  @override
  void dispose() {
    _clock?.cancel();
    super.dispose();
  }

  String _fmtLock(Duration d) {
    final h = d.inHours.toString().padLeft(2, '0');
    final m = (d.inMinutes % 60).toString().padLeft(2, '0');
    final s = (d.inSeconds % 60).toString().padLeft(2, '0');
    return '$h:$m:$s';
  }

  @override
  Widget build(BuildContext context) {
    final screens = [
      _buildHomeTab(context),
      BilsemGamesScreen(progress: widget.progress),
      _buildModesTab(context),
      LeaderboardScreen(progress: widget.progress),
      ParentScreen(progress: widget.progress),
    ];

    return Scaffold(
      backgroundColor: const Color(0xFFFFFBF0),
      body: SafeArea(child: screens[_tab]),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _tab,
        onDestinationSelected: (i) => setState(() => _tab = i),
        destinations: const [
          NavigationDestination(icon: Icon(Icons.home_rounded), label: 'Ana Sayfa'),
          NavigationDestination(icon: Icon(Icons.sports_esports_rounded), label: 'Oyunlar'),
          NavigationDestination(icon: Icon(Icons.assignment_rounded), label: 'Deneme'),
          NavigationDestination(icon: Icon(Icons.leaderboard_rounded), label: 'Sıralama'),
          NavigationDestination(icon: Icon(Icons.family_restroom_rounded), label: 'Veli'),
        ],
      ),
    );
  }

  Widget _buildHomeTab(BuildContext context) {
    final p = widget.progress;
    final locked = p.isDailyLocked;

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Row(
          children: [
            GestureDetector(
              onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => OnboardingScreen(progress: p))),
              child: StyledAvatar(index: p.avatarIndex, size: 54),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Merhaba ${p.userName}! 👋', style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w900, color: Color(0xFF1E1B4B))),
                  Text('⭐ ${p.totalXp} XP • 🏆 ${p.trophies} Kupa', style: const TextStyle(fontWeight: FontWeight.w700, color: Color(0xFF6D28D9))),
                ],
              ),
            ),
            IconButton(
              icon: const Icon(Icons.settings_rounded, color: Color(0xFF64748B)),
              onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => OnboardingScreen(progress: p))),
            ),
          ],
        ),
        const SizedBox(height: 18),
        const Text('⚡ Hemen Başla', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w900, color: Color(0xFF1E1B4B))),
        const SizedBox(height: 12),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            _QuickCircle(
              label: locked ? _fmtLock(p.timeUntilMidnight()) : 'Günün Testi',
              icon: locked ? Icons.lock_clock_rounded : Icons.calendar_today_rounded,
              color: const Color(0xFF0EA5E9),
              onTap: locked
                  ? null
                  : () => Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => QuizScreen(
                            title: 'Günün Testi',
                            progress: p,
                            questionCount: 10,
                            isExam: false,
                          ),
                        ),
                      ),
            ),
            _QuickCircle(
              label: 'Genel\nDeneme',
              icon: Icons.rocket_launch_rounded,
              color: const Color(0xFF8B5CF6),
              onTap: p.dailyGeneralDone
                  ? null
                  : () => Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => QuizScreen(
                            title: 'Günlük Genel Deneme',
                            progress: p,
                            questionCount: 20,
                            isExam: true,
                            examDurationSeconds: 15 * 60,
                            isDailyGeneral: true,
                          ),
                        ),
                      ),
            ),
            _QuickCircle(
              label: 'Oyun\nDünyaları',
              icon: Icons.sports_esports_rounded,
              color: const Color(0xFFF43F5E),
              onTap: () => setState(() => _tab = 1),
            ),
            _QuickCircle(
              label: 'Sıralama',
              icon: Icons.emoji_events_rounded,
              color: const Color(0xFFF59E0B),
              onTap: () => setState(() => _tab = 3),
            ),
          ],
        ),
        const SizedBox(height: 22),
        _SectionHeader(number: '1', title: 'Öğren', subtitle: 'Konu anlatımlarını izle'),
        const SizedBox(height: 10),
        Row(
          children: [
            Expanded(
              child: _BigRoadCard(
                title: 'Video Dersler',
                subtitle: '${kBilsemTopics.length} beceri • animasyonlu',
                icon: Icons.movie_filter_rounded,
                bg: const Color(0xFFF3E8FF),
                accent: const Color(0xFF9333EA),
                onTap: () => _openTopicPicker(context),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _BigRoadCard(
                title: 'Sınıf Sıralaması',
                subtitle: '34+ çocukla günlük yarış',
                icon: Icons.leaderboard_rounded,
                bg: const Color(0xFFFEF3C7),
                accent: const Color(0xFFD97706),
                onTap: () => setState(() => _tab = 3),
              ),
            ),
          ],
        ),
        const SizedBox(height: 18),
        _SectionHeader(number: '2', title: 'Oyna & Pekiştir', subtitle: 'Becerileri oyunla güçlendir'),
        const SizedBox(height: 10),
        Row(
          children: [
            Expanded(
              child: _BigRoadCard(
                title: 'BİLSEM Oyunları',
                subtitle: '9 dünya • 10 seviye',
                icon: Icons.psychology_rounded,
                bg: const Color(0xFFDCFCE7),
                accent: const Color(0xFF16A34A),
                onTap: () => setState(() => _tab = 1),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _BigRoadCard(
                title: 'Konu Testleri',
                subtitle: 'Kolaydan zora pratik',
                icon: Icons.track_changes_rounded,
                bg: const Color(0xFFE0F2FE),
                accent: const Color(0xFF0284C7),
                onTap: () => _openTopicPicker(context, openQuiz: true),
              ),
            ),
          ],
        ),
        const SizedBox(height: 18),
        _SectionHeader(number: '3', title: 'Kendini Dene', subtitle: 'Gerçek sınav gibi'),
        const SizedBox(height: 10),
        _BigRoadCard(
          title: 'Deneme Sınavları & Analiz',
          subtitle: 'Süreli denemeler, soru soru çözüm ve rapor',
          icon: Icons.assignment_turned_in_rounded,
          bg: const Color(0xFFFCE7F3),
          accent: const Color(0xFFDB2777),
          onTap: () => setState(() => _tab = 2),
        ),
      ],
    );
  }

  void _openTopicPicker(BuildContext context, {bool openQuiz = false}) {
    showModalBottomSheet(
      context: context,
      showDragHandle: true,
      builder: (_) => ListView(
        padding: const EdgeInsets.all(16),
        children: kBilsemTopics
            .map(
              (t) => ListTile(
                leading: CircleAvatar(backgroundColor: t.color.withValues(alpha: 0.15), child: Icon(t.icon, color: t.color)),
                title: Text(t.title, style: const TextStyle(fontWeight: FontWeight.w800)),
                subtitle: Text(t.subtitle),
                onTap: () {
                  Navigator.pop(context);
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => openQuiz
                          ? QuizScreen(title: t.title, progress: widget.progress, questionCount: 10, filterTopicId: t.id)
                          : LessonAnimationScreen(topic: t, progress: widget.progress),
                    ),
                  );
                },
              ),
            )
            .toList(),
      ),
    );
  }

  Widget _buildModesTab(BuildContext context) {
    final p = widget.progress;
    final modes = [
      ('1. Genel Deneme (20 Soru)', 20, 15 * 60, null),
      ('Hız Maratonu (12 Soru)', 12, 6 * 60, null),
      ('Üstten Görünüm & Küp Seti', 10, 7 * 60, 'top_view'),
      ('Kağıt Katlama Denemesi', 10, 7 * 60, 'paper_fold'),
      ('Görsel Hafıza Seti', 10, 5 * 60, 'memory_grid'),
      ('Matris & Şifre Denemesi', 12, 9 * 60, 'matrix_3x3'),
    ];

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        const SizedBox(height: 8),
        const Text('Deneme & Alternatif Modlar', style: TextStyle(fontSize: 22, fontWeight: FontWeight.w900, color: Color(0xFF3B0764))),
        const SizedBox(height: 12),
        ...modes.map(
          (m) => Container(
            margin: const EdgeInsets.only(bottom: 10),
            child: ListTile(
              tileColor: Colors.white,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
              title: Text(m.$1, style: const TextStyle(fontWeight: FontWeight.w900)),
              subtitle: Text('Süre: ${m.$3 ~/ 60} dakika • Otomatik geçiş aktif'),
              trailing: const Icon(Icons.arrow_forward_ios_rounded, size: 16),
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => QuizScreen(
                    title: m.$1,
                    progress: p,
                    questionCount: m.$2,
                    filterTopicId: m.$4,
                    isExam: true,
                    examDurationSeconds: m.$3,
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _QuickCircle extends StatelessWidget {
  final String label;
  final IconData icon;
  final Color color;
  final VoidCallback? onTap;
  const _QuickCircle({required this.label, required this.icon, required this.color, this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: SizedBox(
        width: 76,
        child: Column(
          children: [
            Container(
              width: 60,
              height: 60,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: onTap == null ? Colors.grey.shade400 : color,
                boxShadow: [BoxShadow(color: color.withValues(alpha: 0.35), blurRadius: 8, offset: const Offset(0, 4))],
              ),
              child: Icon(icon, color: Colors.white, size: 28),
            ),
            const SizedBox(height: 6),
            Text(label, textAlign: TextAlign.center, style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w800, color: Color(0xFF1E1B4B))),
          ],
        ),
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  final String number;
  final String title;
  final String subtitle;
  const _SectionHeader({required this.number, required this.title, required this.subtitle});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        CircleAvatar(
          radius: 14,
          backgroundColor: const Color(0xFF6D28D9),
          child: Text(number, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w900, fontSize: 13)),
        ),
        const SizedBox(width: 8),
        Text(title, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w900, color: Color(0xFF1E1B4B))),
        const SizedBox(width: 8),
        Expanded(child: Text('• $subtitle', style: const TextStyle(fontSize: 12, color: Color(0xFF64748B), fontWeight: FontWeight.w600))),
      ],
    );
  }
}

class _BigRoadCard extends StatelessWidget {
  final String title;
  final String subtitle;
  final IconData icon;
  final Color bg;
  final Color accent;
  final VoidCallback onTap;

  const _BigRoadCard({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.bg,
    required this.accent,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(22),
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: bg,
          borderRadius: BorderRadius.circular(22),
          boxShadow: [BoxShadow(color: accent.withValues(alpha: 0.16), blurRadius: 8, offset: const Offset(0, 4))],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(color: accent, borderRadius: BorderRadius.circular(14)),
              child: Icon(icon, color: Colors.white, size: 24),
            ),
            const SizedBox(height: 10),
            Text(title, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w900, color: Color(0xFF1E1B4B))),
            const SizedBox(height: 2),
            Text(subtitle, style: const TextStyle(fontSize: 11, color: Color(0xFF475569), fontWeight: FontWeight.w600)),
          ],
        ),
      ),
    );
  }
}
