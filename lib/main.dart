import 'dart:async';
import 'package:flutter/material.dart';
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
        builder: (_, __) => HomeShell(progress: progress),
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
      _buildModesTab(context),
      LeaderboardScreen(progress: widget.progress),
      ParentScreen(progress: widget.progress),
    ];

    return Scaffold(
      body: screens[_tab],
      bottomNavigationBar: NavigationBar(
        selectedIndex: _tab,
        onDestinationSelected: (i) => setState(() => _tab = i),
        destinations: const [
          NavigationDestination(icon: Icon(Icons.home_rounded), label: 'Ana Sayfa'),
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
        const SizedBox(height: 16),
        Row(
          children: [
            CircleAvatar(radius: 26, backgroundColor: const Color(0xFFEDE9FE), child: Text(p.avatarEmoji, style: const TextStyle(fontSize: 28))),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Merhaba, ${p.userName}!', style: const TextStyle(fontSize: 21, fontWeight: FontWeight.w900, color: Color(0xFF3B0764))),
                  Text('XP: ${p.totalXp} • Kupa: ${p.trophies}', style: const TextStyle(color: Color(0xFF6D28D9), fontWeight: FontWeight.w700)),
                ],
              ),
            ),
            IconButton(
              icon: const Icon(Icons.edit_rounded, color: Color(0xFF6D28D9)),
              onPressed: () => _openProfileDialog(context),
            ),
          ],
        ),
        const SizedBox(height: 16),
        Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            gradient: const LinearGradient(colors: [Color(0xFF5B21B6), Color(0xFF7C3AED)]),
            borderRadius: BorderRadius.circular(24),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                locked ? 'Günlük Görev Kilitlendi 🔒' : 'Günlük Hedef (${p.dailyCount}/${ProgressManager.dailyGoal})',
                style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.w900),
              ),
              const SizedBox(height: 6),
              Text(
                locked
                    ? 'Yeni görev için geri sayım: ${_fmtLock(p.timeUntilMidnight())}'
                    : 'Bugünkü genel denemeyi çözerek ekstra kupa kazan!',
                style: const TextStyle(color: Colors.white70),
              ),
              const SizedBox(height: 12),
              ElevatedButton(
                onPressed: locked || p.dailyGeneralDone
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
                child: Text(
                  p.dailyGeneralDone
                      ? 'Günlük Genel Deneme Tamamlandı ✓'
                      : (locked ? 'Kilitli (${_fmtLock(p.timeUntilMidnight())})' : 'Günlük Genel Denemeyi Başlat'),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 18),
        const Text('Konu Anlatımları & Pratik', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w900, color: Color(0xFF3B0764))),
        const SizedBox(height: 10),
        ...kBilsemTopics.map(
          (t) => Container(
            margin: const EdgeInsets.only(bottom: 10),
            decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(20)),
            child: ListTile(
              leading: CircleAvatar(backgroundColor: t.color.withValues(alpha: 0.15), child: Icon(t.icon, color: t.color)),
              title: Text(t.title, style: const TextStyle(fontWeight: FontWeight.w900)),
              subtitle: Text(t.subtitle),
              trailing: const Icon(Icons.play_circle_fill_rounded, color: Color(0xFF7C3AED), size: 30),
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => LessonAnimationScreen(topic: t, progress: p)),
              ),
            ),
          ),
        ),
      ],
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
        const SizedBox(height: 14),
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

  void _openProfileDialog(BuildContext context) {
    final ctrl = TextEditingController(text: widget.progress.userName);
    String picked = widget.progress.avatarEmoji;
    const emojis = ['🦉', '🦊', '🐼', '🚀', '🦄', '🎯'];

    showDialog(
      context: context,
      builder: (_) => StatefulBuilder(
        builder: (ctx, setLocal) => AlertDialog(
          title: const Text('Profili Düzenle'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(controller: ctrl, decoration: const InputDecoration(labelText: 'Adın')),
              const SizedBox(height: 12),
              Wrap(
                spacing: 8,
                children: emojis
                    .map((e) => ChoiceChip(
                          label: Text(e),
                          selected: picked == e,
                          onSelected: (_) => setLocal(() => picked = e),
                        ))
                    .toList(),
              ),
            ],
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('İptal')),
            ElevatedButton(
              onPressed: () {
                widget.progress.setProfile(ctrl.text, picked);
                Navigator.pop(ctx);
              },
              child: const Text('Kaydet'),
            ),
          ],
        ),
      ),
    );
  }
}
