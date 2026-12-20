import 'dart:math';
import 'package:flutter/material.dart';
import 'models.dart';
import 'quiz_parent_tabs.dart';

class HomeTab extends StatelessWidget {
  final ProgressManager progress;
  final VoidCallback onOpenJourney;

  const HomeTab({super.key, required this.progress, required this.onOpenJourney});

  @override
  Widget build(BuildContext context) {
    final missionDone = progress.dailyMissionSolved >= 20;
    final weak = progress.weakestGroup;

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            gradient: const LinearGradient(colors: [Color(0xFF2563EB), Color(0xFF38BDF8)]),
            borderRadius: BorderRadius.circular(24),
          ),
          child: Row(
            children: [
              const CircleAvatar(
                radius: 28,
                backgroundColor: Colors.white,
                child: Icon(Icons.auto_awesome_rounded, color: Color(0xFF2563EB), size: 30),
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
        ),
        const SizedBox(height: 14),
        Row(
          children: [
            Expanded(child: _MiniMetric(icon: Icons.local_fire_department_rounded, color: const Color(0xFFEA580C), label: 'Günlük Seri', value: '${progress.streak} Gün')),
            const SizedBox(width: 10),
            Expanded(child: _MiniMetric(icon: Icons.bolt_rounded, color: const Color(0xFF2563EB), label: 'Hız Rekoru', value: '${progress.bestSpeedScore}')),
          ],
        ),
        const SizedBox(height: 14),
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
          childAspectRatio: 1.05,
          children: [
            ...MainGroup.values.map((g) {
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
                      Icon(groupIcon(g), color: groupColor(g), size: 28),
                      const SizedBox(height: 6),
                      Text(groupTitle(g).split(' ').first, textAlign: TextAlign.center, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 12)),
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
                    Icon(Icons.map_rounded, color: Color(0xFF2563EB), size: 28),
                    SizedBox(height: 6),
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
                    const Icon(Icons.replay_rounded, color: Color(0xFFDC2626), size: 28),
                    const SizedBox(height: 6),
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
          final unlocked = i <= (progress.level * 2) + 2;
          final align = i.isEven ? Alignment.centerLeft : Alignment.centerRight;

          return Align(
            alignment: align,
            child: Container(
              margin: const EdgeInsets.only(bottom: 14),
              width: 245,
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
                            Text(unlocked ? t.subtitle : 'Seviye atlayınca açılır', style: const TextStyle(fontSize: 11.5, color: Color(0xFF64748B))),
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
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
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
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: const Color(0xFFE2E8F0)),
        ),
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
