import 'dart:math';
import 'package:flutter/material.dart';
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
    if (solved >= 8) return const Color(0xFF94A3B8);
    if (solved >= 3) return const Color(0xFFD97706);
    return const Color(0xFFCBD5E1);
  }

  void _showBadgesSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      showDragHandle: true,
      builder: (_) => ListView(
        padding: const EdgeInsets.all(18),
        children: [
          const Text('Alan Rozetleri', style: TextStyle(fontSize: 20, fontWeight: FontWeight.w900)),
          const SizedBox(height: 4),
          const Text('3 soru: Bronz • 8 soru: Gümüş • 15 soru: Altın', style: TextStyle(color: Color(0xFF64748B))),
          const SizedBox(height: 14),
          ...kAllTopics.map((t) {
            final solved = progress.topicSolved[t.id] ?? 0;
            final tier = _badgeTier(solved);
            final bColor = _badgeColor(solved);
            return ListTile(
              leading: CircleAvatar(
                backgroundColor: bColor.withOpacity(0.18),
                child: Icon(Icons.military_tech_rounded, color: bColor),
              ),
              title: Text(t.title, style: const TextStyle(fontWeight: FontWeight.w800)),
              subtitle: Text('$solved soru çözüldü'),
              trailing: Chip(
                label: Text(tier, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 12)),
                backgroundColor: bColor.withOpacity(0.15),
                side: BorderSide.none,
              ),
            );
          }),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final missionDone = progress.dailyMissionSolved >= 20;
    final weak = progress.weakestGroup;
    final earnedBadges = kAllTopics.where((t) => (progress.topicSolved[t.id] ?? 0) >= 3).length;
    final weeklyRatio = (progress.dailyMissionSolved / 20).clamp(0.0, 1.0);
    const days = ['Pzt', 'Sal', 'Çar', 'Per', 'Cum', 'Cmt', 'Paz'];

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        AnimatedContainer(
          duration: const Duration(milliseconds: 350),
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            gradient: const LinearGradient(colors: [Color(0xFF2563EB), Color(0xFF38BDF8)]),
            borderRadius: BorderRadius.circular(24),
            boxShadow: const [BoxShadow(color: Color(0x332563EB), blurRadius: 16, offset: Offset(0, 8))],
          ),
          child: Column(
            children: [
              Row(
                children: [
                  const CircleAvatar(
                    radius: 26,
                    backgroundColor: Colors.white,
                    child: Icon(Icons.auto_awesome_rounded, color: Color(0xFF2563EB), size: 28),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('BilsemGo', style: TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.w900)),
                        Text('Seviye ${progress.level} • ${progress.xpInCurrentLevel}/100 XP', style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w600)),
                      ],
                    ),
                  ),
                  DropdownButton<int>(
                    value: progress.grade,
                    dropdownColor: const Color(0xFF1D4ED8),
                    style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w800),
                    underline: const SizedBox(),
                    items: [1, 2, 3, 4].map((g) => DropdownMenuItem(value: g, child: Text('$g. Sınıf'))).toList(),
                    onChanged: (v) {
                      if (v != null) progress.setGrade(v);
                    },
                  ),
                ],
              ),
              const SizedBox(height: 12),
              TweenAnimationBuilder<double>(
                tween: Tween(begin: 0, end: progress.xpInCurrentLevel / 100),
                duration: const Duration(milliseconds: 500),
                builder: (_, val, __) => ClipRRect(
                  borderRadius: BorderRadius.circular(99),
                  child: LinearProgressIndicator(
                    value: val,
                    minHeight: 8,
                    backgroundColor: Colors.white24,
                    color: const Color(0xFFFDE047),
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(child: _MiniMetric(icon: Icons.local_fire_department_rounded, color: const Color(0xFFEA580C), label: 'Günlük Seri', value: '${progress.streak} Gün')),
            const SizedBox(width: 10),
            Expanded(
              child: InkWell(
                borderRadius: BorderRadius.circular(18),
                onTap: () => _showBadgesSheet(context),
                child: _MiniMetric(icon: Icons.military_tech_rounded, color: const Color(0xFFEAB308), label: 'Rozetler', value: '$earnedBadges/${kAllTopics.length}'),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        // Haftalik Ilerleme Karti
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: const Color(0xFFE2E8F0)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text('Haftalık İlerleme', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 15)),
                  Text('%${(weeklyRatio * 100).round()}', style: const TextStyle(fontWeight: FontWeight.w900, color: Color(0xFF2563EB))),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                crossAxisAlignment: CrossAxisAlignment.end,
                children: List.generate(7, (i) {
                  final active = i <= (DateTime.now().weekday - 1);
                  final h = active ? (18.0 + ((progress.totalSolved + i * 7) % 34)) : 12.0;
                  return Column(
                    children: [
                      AnimatedContainer(
                        duration: const Duration(milliseconds: 400),
                        width: 20,
                        height: h,
                        decoration: BoxDecoration(
                          color: active ? const Color(0xFF2563EB) : const Color(0xFFE2E8F0),
                          borderRadius: BorderRadius.circular(7),
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(days[i], style: const TextStyle(fontSize: 11, color: Color(0xFF64748B))),
                    ],
                  );
                }),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        _BannerCard(
          title: 'Günlük Görev (20 Soru)',
          subtitle: missionDone ? 'Bugünkü görev tamamlandı!' : 'İlerleme: ${progress.dailyMissionSolved}/20',
          color: const Color(0xFF16A34A),
          icon: Icons.play_arrow_rounded,
          onTap: () => Navigator.push(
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
        GridView.count(
          crossAxisCount: 3,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          mainAxisSpacing: 10,
          crossAxisSpacing: 10,
          childAspectRatio: 1.02,
          children: [
            ...MainGroup.values.map((g) {
              final groupBadges = kAllTopics.where((t) => t.group == g && (progress.topicSolved[t.id] ?? 0) >= 3).length;
              return InkWell(
                borderRadius: BorderRadius.circular(18),
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => QuizScreen(title: groupTitle(g), progress: progress, questionCount: 10, filterGroup: g),
                  ),
                ),
                child: Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(color: const Color(0xFFE2E8F0)),
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(groupIcon(g), color: groupColor(g), size: 26),
                      const SizedBox(height: 5),
                      Text(groupTitle(g).split(' ').first, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 12)),
                      Text('$groupBadges rozet', style: const TextStyle(fontSize: 10.5, color: Color(0xFF64748B))),
                    ],
                  ),
                ),
              );
            }),
            InkWell(
              borderRadius: BorderRadius.circular(18),
              onTap: onOpenJourney,
              child: Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: const Color(0xFFEFF6FF),
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(color: const Color(0xFFBFDBFE)),
                ),
                child: const Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.map_rounded, color: Color(0xFF2563EB), size: 26),
                    SizedBox(height: 5),
                    Text('Yolculuk', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 12, color: Color(0xFF1D4ED8))),
                  ],
                ),
              ),
            ),
            InkWell(
              borderRadius: BorderRadius.circular(18),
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
              child: Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: const Color(0xFFFEF2F2),
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(color: const Color(0xFFFECACA)),
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(Icons.replay_rounded, color: Color(0xFFDC2626), size: 26),
                    const SizedBox(height: 5),
                    Text(
                      progress.mistakeTopicIds.isNotEmpty ? 'Yanlışlar' : 'Odak',
                      style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 12, color: Color(0xFFB91C1C)),
                    ),
                  ],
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
        gradient: LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [Color(0xFFBAE6FD), Color(0xFFDCFCE7)]),
      ),
      child: ListView.builder(
        padding: const EdgeInsets.all(18),
        itemCount: kAllTopics.length,
        itemBuilder: (context, i) {
          final t = kAllTopics[i];
          final solved = progress.topicSolved[t.id] ?? 0;
          final unlocked = i <= (progress.level * 2) + 2;
          final align = i.isEven ? Alignment.centerLeft : Alignment.centerRight;

          return Align(
            alignment: align,
            child: Container(
              margin: const EdgeInsets.only(bottom: 14),
              width: 255,
              child: InkWell(
                borderRadius: BorderRadius.circular(22),
                onTap: unlocked
                    ? () => Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => QuizScreen(title: t.title, progress: progress, questionCount: 10, filterTopicId: t.id),
                          ),
                        )
                    : null,
                child: Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: unlocked ? Colors.white : Colors.white.withOpacity(0.75),
                    borderRadius: BorderRadius.circular(22),
                    border: Border.all(color: unlocked ? t.color : const Color(0xFFCBD5E1), width: 2),
                  ),
                  child: Row(
                    children: [
                      CircleAvatar(
                        backgroundColor: unlocked ? t.color.withOpacity(0.14) : const Color(0xFFE2E8F0),
                        child: Icon(unlocked ? t.icon : Icons.lock_rounded, color: unlocked ? t.color : const Color(0xFF64748B)),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('${i + 1}. ${t.title}', style: const TextStyle(fontWeight: FontWeight.w800)),
                            Text(unlocked ? '$solved soru • ${t.subtitle}' : 'Seviye atlayınca açılır', style: const TextStyle(fontSize: 11.5, color: Color(0xFF64748B))),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

class _MiniMetric extends StatelessWidget {
  final IconData icon;
  final Color color;
  final String label;
  final String value;

  const _MiniMetric({required this.icon, required this.color, required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(18), border: Border.all(color: const Color(0xFFE2E8F0))),
      child: Row(
        children: [
          Icon(icon, color: color, size: 26),
          const SizedBox(width: 8),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(value, style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 16)),
              Text(label, style: const TextStyle(fontSize: 11.5, color: Color(0xFF64748B))),
            ],
          ),
        ],
      ),
    );
  }
}

class _BannerCard extends StatelessWidget {
  final String title;
  final String subtitle;
  final Color color;
  final IconData icon;
  final VoidCallback onTap;

  const _BannerCard({required this.title, required this.subtitle, required this.color, required this.icon, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(20),
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(20), border: Border.all(color: const Color(0xFFE2E8F0))),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 16)),
                  Text(subtitle, style: const TextStyle(color: Color(0xFF64748B), fontSize: 13)),
                ],
              ),
            ),
            CircleAvatar(backgroundColor: color, child: Icon(icon, color: Colors.white)),
          ],
        ),
      ),
    );
  }
}
