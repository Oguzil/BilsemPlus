import 'dart:math';
import 'package:flutter/material.dart';
import 'lesson_animation.dart';
import 'models.dart';
import 'quiz_screen.dart';

class HomeTab extends StatelessWidget {
  final ProgressManager progress;
  final VoidCallback onOpenJourney;

  const HomeTab({super.key, required this.progress, required this.onOpenJourney});

  String _badgeTier(int solved) {
    if (solved >= 15) return 'Altın';
    if (solved >= 8) return 'Gümüş';
    if (solved >= 3) return 'Bronz';
    return 'Kilitli';
  }

  Color _badgeColor(int solved) {
    if (solved >= 15) return const Color(0xFFEAB308);
    if (solved >= 8) return const Color(0xFFA855F7);
    if (solved >= 3) return const Color(0xFFD97706);
    return const Color(0xFFCBD5E1);
  }

  void _showNameDialog(BuildContext context) {
    final ctrl = TextEditingController(text: progress.playerName);
    showDialog(
      context: context,
      barrierDismissible: progress.hasPlayerName,
      builder: (_) => AlertDialog(
        title: const Text('Hoş Geldin!'),
        content: TextField(
          controller: ctrl,
          autofocus: true,
          decoration: const InputDecoration(labelText: 'Kullanıcı Adı', border: OutlineInputBorder()),
        ),
        actions: [
          FilledButton(
            onPressed: () async {
              if (ctrl.text.trim().isNotEmpty) {
                await progress.setPlayerName(ctrl.text);
                if (context.mounted) Navigator.pop(context);
              }
            },
            child: const Text('Kaydet'),
          ),
        ],
      ),
    );
  }

  void _showLessonsSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      showDragHandle: true,
      backgroundColor: const Color(0xFFFAF5FF),
      builder: (_) => ListView(
        padding: const EdgeInsets.all(18),
        children: [
          const Text('Animasyonlu Konu Anlatımı', style: TextStyle(fontSize: 20, fontWeight: FontWeight.w900, color: Color(0xFF4C1D95))),
          const SizedBox(height: 10),
          ...kAllTopics.map((t) => Card(
                color: Colors.white,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
                child: ListTile(
                  leading: CircleAvatar(backgroundColor: t.color.withOpacity(0.16), child: Icon(Icons.play_circle_fill_rounded, color: t.color)),
                  title: Text(t.title, style: const TextStyle(fontWeight: FontWeight.w800)),
                  subtitle: Text(t.subtitle),
                  onTap: () {
                    Navigator.pop(context);
                    Navigator.push(context, MaterialPageRoute(builder: (_) => LessonAnimationScreen(topic: t, progress: progress)));
                  },
                ),
              )),
        ],
      ),
    );
  }

  void _showBadgesSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      showDragHandle: true,
      builder: (_) => ListView(
        padding: const EdgeInsets.all(18),
        children: [
          const Text('Alan Rozetleri', style: TextStyle(fontSize: 20, fontWeight: FontWeight.w900)),
          const SizedBox(height: 10),
          ...kAllTopics.map((t) {
            final solved = progress.topicSolved[t.id] ?? 0;
            final bColor = _badgeColor(solved);
            return ListTile(
              leading: CircleAvatar(backgroundColor: bColor.withOpacity(0.18), child: Icon(Icons.military_tech_rounded, color: bColor)),
              title: Text(t.title, style: const TextStyle(fontWeight: FontWeight.w800)),
              subtitle: Text('$solved soru çözüldü'),
              trailing: Chip(label: Text(_badgeTier(solved)), backgroundColor: bColor.withOpacity(0.15), side: BorderSide.none),
            );
          }),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final locked = progress.isDailyMissionLocked;
    final weak = progress.weakestGroup;
    final earnedBadges = kAllTopics.where((t) => (progress.topicSolved[t.id] ?? 0) >= 3).length;
    final weeklyRatio = (progress.dailyMissionSolved / 20).clamp(0.0, 1.0);
    const days = ['Pzt', 'Sal', 'Çar', 'Per', 'Cum', 'Cmt', 'Paz'];
    final displayName = progress.hasPlayerName ? progress.playerName : 'Kaşif';

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        // Buyutulmus Mor BilsemGo Ust Banner
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            gradient: const LinearGradient(colors: [Color(0xFF4C1D95), Color(0xFF7C3AED), Color(0xFFC084FC)]),
            borderRadius: BorderRadius.circular(28),
            boxShadow: const [BoxShadow(color: Color(0xFF5B21B6), offset: Offset(0, 6), blurRadius: 0)],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('BilsemGo', style: TextStyle(color: Colors.white, fontSize: 32, fontWeight: FontWeight.w900, letterSpacing: -0.5)),
                        Text('Hoş geldin, $displayName!', style: const TextStyle(color: Color(0xFFF3E8FF), fontSize: 16, fontWeight: FontWeight.w700)),
                      ],
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.edit_rounded, color: Colors.white),
                    onPressed: () => _showNameDialog(context),
                  ),
                  DropdownButton<int>(
                    value: progress.grade,
                    dropdownColor: const Color(0xFF5B21B6),
                    style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w800),
                    underline: const SizedBox(),
                    items: [1, 2, 3, 4].map((g) => DropdownMenuItem(value: g, child: Text('$g. Sınıf'))).toList(),
                    onChanged: (v) {
                      if (v != null) progress.setGrade(v);
                    },
                  ),
                ],
              ),
              const SizedBox(height: 14),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('Seviye ${progress.level}', style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w800)),
                  Text('${progress.xpInCurrentLevel}/100 XP', style: const TextStyle(color: Color(0xFFFDE047), fontWeight: FontWeight.w800)),
                ],
              ),
              const SizedBox(height: 6),
              ClipRRect(
                borderRadius: BorderRadius.circular(99),
                child: LinearProgressIndicator(
                  value: progress.xpInCurrentLevel / 100,
                  minHeight: 10,
                  backgroundColor: Colors.white24,
                  color: const Color(0xFFFDE047),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),

        Row(
          children: [
            Expanded(child: _StatPill(icon: Icons.local_fire_department_rounded, color: const Color(0xFFEA580C), title: '${progress.streak} Gün', sub: 'Seri')),
            const SizedBox(width: 10),
            Expanded(
              child: InkWell(
                borderRadius: BorderRadius.circular(20),
                onTap: () => _showBadgesSheet(context),
                child: _StatPill(icon: Icons.military_tech_rounded, color: const Color(0xFF9333EA), title: '$earnedBadges/${kAllTopics.length}', sub: 'Rozet'),
              ),
            ),
          ],
        ),
        const SizedBox(height: 14),

        // Haftalik Ilerleme
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(22),
            border: Border.all(color: const Color(0xFFE9D5FF), width: 2),
          ),
          child: Column(
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text('Haftalık İlerleme', style: TextStyle(fontWeight: FontWeight.w900, color: Color(0xFF4C1D95))),
                  Text('%${(weeklyRatio * 100).round()}', style: const TextStyle(fontWeight: FontWeight.w900, color: Color(0xFF7C3AED))),
                ],
              ),
              const SizedBox(height: 10),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                crossAxisAlignment: CrossAxisAlignment.end,
                children: List.generate(7, (i) {
                  final active = i <= (DateTime.now().weekday - 1);
                  final h = active ? (18.0 + ((progress.totalSolved + i * 7) % 34)) : 12.0;
                  return Column(
                    children: [
                      Container(
                        width: 20,
                        height: h,
                        decoration: BoxDecoration(
                          color: active ? const Color(0xFF7C3AED) : const Color(0xFFF3E8FF),
                          borderRadius: BorderRadius.circular(7),
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(days[i], style: const TextStyle(fontSize: 11, color: Color(0xFF6B21A8))),
                    ],
                  );
                }),
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),

        // Gunluk Gorev (20/20 olunca kilitlenir)
        _Big3DCard(
          title: locked ? 'Günlük Görev Kilitlendi 🔒' : 'Günlük Görev (20 Soru)',
          subtitle: locked ? 'Bugünkü görev bitti, yarın yeni görev açılır!' : 'İlerleme: ${progress.dailyMissionSolved}/20',
          color: locked ? const Color(0xFF94A3B8) : const Color(0xFF7C3AED),
          shadowColor: locked ? const Color(0xFF64748B) : const Color(0xFF4C1D95),
          icon: locked ? Icons.lock_rounded : Icons.play_arrow_rounded,
          onTap: locked
              ? () => ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Günlük görev tamamlandı ve kilitlendi.')))
              : () => Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => QuizScreen(
                        title: 'Günlük Görev',
                        progress: progress,
                        questionCount: max(5, 20 - progress.dailyMissionSolved),
                        isDailyMission: true,
                      ),
                    ),
                  ),
        ),
        const SizedBox(height: 12),

        // Animasyonlu Konu Anlatimi Butonu
        _Big3DCard(
          title: 'Animasyonlu Konu Anlatımı',
          subtitle: 'Konular ve ekle • 3 sahneli görsel dersler',
          color: const Color(0xFFC026D3),
          shadowColor: const Color(0xFF701A75),
          icon: Icons.ondemand_video_rounded,
          onTap: () => _showLessonsSheet(context),
        ),
        const SizedBox(height: 14),

        // Buyuk 3D Alan Butonlari
        GridView.count(
          crossAxisCount: 2,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          mainAxisSpacing: 12,
          crossAxisSpacing: 12,
          childAspectRatio: 1.35,
          children: [
            ...MainGroup.values.map((g) {
              final badges = kAllTopics.where((t) => t.group == g && (progress.topicSolved[t.id] ?? 0) >= 3).length;
              return _Grid3DButton(
                title: groupTitle(g).split(' ').first,
                sub: '$badges rozet',
                icon: groupIcon(g),
                color: groupColor(g),
                onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => QuizScreen(title: groupTitle(g), progress: progress, questionCount: 10, filterGroup: g))),
              );
            }),
            _Grid3DButton(title: 'Yolculuk', sub: 'Harita', icon: Icons.map_rounded, color: const Color(0xFF6D28D9), onTap: onOpenJourney),
            _Grid3DButton(
              title: progress.mistakeTopicIds.isNotEmpty ? 'Yanlışlar' : 'Odak',
              sub: 'Tekrar',
              icon: Icons.replay_rounded,
              color: const Color(0xFFDB2777),
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => QuizScreen(
                    title: progress.mistakeTopicIds.isNotEmpty ? 'Yanlışlar Testi' : 'Güçlendirme',
                    progress: progress,
                    questionCount: 10,
                    filterGroup: progress.mistakeTopicIds.isEmpty ? weak : null,
                    isMistakeReview: progress.mistakeTopicIds.isNotEmpty,
                  ),
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class JourneyTab extends StatelessWidget {
  final ProgressManager progress;
  const JourneyTab({super.key, required this.progress});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [Color(0xFFEDE9FE), Color(0xFFFAE8FF)]),
      ),
      child: ListView.builder(
        padding: const EdgeInsets.all(18),
        itemCount: kAllTopics.length,
        itemBuilder: (context, i) {
          final t = kAllTopics[i];
          final unlocked = i <= (progress.level * 2) + 2;
          return Card(
            margin: const EdgeInsets.only(bottom: 12),
            color: unlocked ? Colors.white : Colors.white70,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
            child: ListTile(
              leading: CircleAvatar(backgroundColor: t.color.withOpacity(0.16), child: Icon(unlocked ? t.icon : Icons.lock_rounded, color: t.color)),
              title: Text('${i + 1}. ${t.title}', style: const TextStyle(fontWeight: FontWeight.w800)),
              subtitle: Text(t.subtitle),
              trailing: unlocked ? const Icon(Icons.play_circle_fill_rounded, color: Color(0xFF7C3AED)) : null,
              onTap: unlocked
                  ? () => Navigator.push(context, MaterialPageRoute(builder: (_) => LessonAnimationScreen(topic: t, progress: progress)))
                  : null,
            ),
          );
        },
      ),
    );
  }
}

class _StatPill extends StatelessWidget {
  final IconData icon;
  final Color color;
  final String title;
  final String sub;

  const _StatPill({required this.icon, required this.color, required this.title, required this.sub});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: const [BoxShadow(color: Color(0xFFE9D5FF), offset: Offset(0, 4), blurRadius: 0)],
      ),
      child: Row(
        children: [
          Icon(icon, color: color, size: 28),
          const SizedBox(width: 10),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 16)),
              Text(sub, style: const TextStyle(fontSize: 12, color: Color(0xFF6B21A8))),
            ],
          ),
        ],
      ),
    );
  }
}

class _Big3DCard extends StatelessWidget {
  final String title;
  final String subtitle;
  final Color color;
  final Color shadowColor;
  final IconData icon;
  final VoidCallback onTap;

  const _Big3DCard({required this.title, required this.subtitle, required this.color, required this.shadowColor, required this.icon, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(24),
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          color: color,
          borderRadius: BorderRadius.circular(24),
          boxShadow: [BoxShadow(color: shadowColor, offset: const Offset(0, 6), blurRadius: 0)],
        ),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w900, fontSize: 18)),
                  const SizedBox(height: 3),
                  Text(subtitle, style: const TextStyle(color: Colors.white70, fontWeight: FontWeight.w600)),
                ],
              ),
            ),
            CircleAvatar(radius: 24, backgroundColor: Colors.white, child: Icon(icon, color: color, size: 28)),
          ],
        ),
      ),
    );
  }
}

class _Grid3DButton extends StatelessWidget {
  final String title;
  final String sub;
  final IconData icon;
  final Color color;
  final VoidCallback onTap;

  const _Grid3DButton({required this.title, required this.sub, required this.icon, required this.color, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(22),
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(22),
          border: Border.all(color: color.withOpacity(0.35), width: 2),
          boxShadow: [BoxShadow(color: color.withOpacity(0.28), offset: const Offset(0, 5), blurRadius: 0)],
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: color, size: 32),
            const SizedBox(height: 6),
            Text(title, style: TextStyle(fontWeight: FontWeight.w900, fontSize: 15, color: color)),
            Text(sub, style: const TextStyle(fontSize: 11.5, color: Color(0xFF64748B))),
          ],
        ),
      ),
    );
  }
}
