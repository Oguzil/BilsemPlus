import 'package:flutter/material.dart';
import 'models.dart';
import 'quiz_screen.dart';

class ActionCard extends StatelessWidget {
  final String title;
  final String subtitle;
  final IconData icon;
  final Color color;
  final String badge;
  final VoidCallback onTap;

  const ActionCard({
    super.key,
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.color,
    required this.badge,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(18),
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: const Color(0xFFE2E8F0)),
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(color: color.withOpacity(0.12), borderRadius: BorderRadius.circular(14)),
              child: Icon(icon, color: color, size: 26),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 15)),
                  const SizedBox(height: 2),
                  Text(subtitle, style: const TextStyle(color: Color(0xFF64748B), fontSize: 12)),
                ],
              ),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              decoration: BoxDecoration(color: color.withOpacity(0.12), borderRadius: BorderRadius.circular(10)),
              child: Text(badge, style: TextStyle(color: color, fontWeight: FontWeight.w800, fontSize: 12)),
            ),
          ],
        ),
      ),
    );
  }
}

class TopicsTab extends StatelessWidget {
  final ProgressManager progress;
  const TopicsTab({super.key, required this.progress});

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(18),
      children: [
        const Text('15 BİLSEM Alanı', style: TextStyle(fontSize: 24, fontWeight: FontWeight.w900)),
        const SizedBox(height: 14),
        ...MainGroup.values.map((g) {
          final topics = kAllTopics.where((t) => t.group == g).toList();
          return Container(
            margin: const EdgeInsets.only(bottom: 12),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: const Color(0xFFE2E8F0)),
            ),
            child: ExpansionTile(
              initiallyExpanded: g == MainGroup.visual,
              leading: Icon(groupIcon(g), color: groupColor(g)),
              title: Text(groupTitle(g), style: const TextStyle(fontWeight: FontWeight.w800)),
              children: topics.map((t) => ListTile(
                leading: CircleAvatar(backgroundColor: t.color.withOpacity(0.12), child: Icon(t.icon, color: t.color, size: 20)),
                title: Text(t.title, style: const TextStyle(fontWeight: FontWeight.w700)),
                subtitle: Text(t.subtitle, style: const TextStyle(fontSize: 12)),
                trailing: const Icon(Icons.play_arrow_rounded),
                onTap: () => Navigator.push(context, MaterialPageRoute(
                  builder: (_) => QuizScreen(title: t.title, progress: progress, questionCount: 10, filterTopicId: t.id),
                )),
              )).toList(),
            ),
          );
        }),
      ],
    );
  }
}

class ParentTab extends StatelessWidget {
  final ProgressManager progress;
  const ParentTab({super.key, required this.progress});

  @override
  Widget build(BuildContext context) {
    final acc = progress.totalSolved == 0 ? 0 : ((progress.totalCorrect / progress.totalSolved) * 100).round();
    return ListView(
      padding: const EdgeInsets.all(18),
      children: [
        const Text('Veli Takip Paneli', style: TextStyle(fontSize: 24, fontWeight: FontWeight.w900)),
        const SizedBox(height: 14),
        Row(
          children: [
            Expanded(child: _StatBox(label: 'Seviye', value: 'Lv.${progress.level}', color: const Color(0xFF4F46E5))),
            const SizedBox(width: 8),
            Expanded(child: _StatBox(label: 'Çözülen', value: '${progress.totalSolved}', color: const Color(0xFF0284C7))),
            const SizedBox(width: 8),
            Expanded(child: _StatBox(label: 'Başarı', value: '%$acc', color: const Color(0xFF16A34A))),
          ],
        ),
        const SizedBox(height: 20),
        ...MainGroup.values.map((g) {
          final s = progress.groupSolved[g.name] ?? 0;
          final c = progress.groupCorrect[g.name] ?? 0;
          final ratio = s == 0 ? 0.0 : c / s;
          return Container(
            margin: const EdgeInsets.only(bottom: 10),
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16), border: Border.all(color: const Color(0xFFE2E8F0))),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(groupTitle(g), style: const TextStyle(fontWeight: FontWeight.w700)),
                    Text('$c / $s (%${(ratio * 100).round()})', style: const TextStyle(color: Color(0xFF64748B), fontSize: 13)),
                  ],
                ),
                const SizedBox(height: 8),
                ClipRRect(
                  borderRadius: BorderRadius.circular(6),
                  child: LinearProgressIndicator(value: ratio, minHeight: 8, color: groupColor(g), backgroundColor: const Color(0xFFE2E8F0)),
                ),
              ],
            ),
          );
        }),
        const SizedBox(height: 14),
        OutlinedButton.icon(
          onPressed: () async {
            await progress.resetAll();
            if (context.mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('İstatistikler sıfırlandı.')));
          },
          icon: const Icon(Icons.refresh_rounded, color: Colors.red),
          label: const Text('İstatistikleri Sıfırla', style: TextStyle(color: Colors.red)),
        ),
      ],
    );
  }
}

class _StatBox extends StatelessWidget {
  final String label;
  final String value;
  final Color color;
  const _StatBox({required this.label, required this.value, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 14),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16), border: Border.all(color: const Color(0xFFE2E8F0))),
      child: Column(
        children: [
          Text(value, style: TextStyle(fontSize: 20, fontWeight: FontWeight.w900, color: color)),
          Text(label, style: const TextStyle(color: Color(0xFF64748B), fontSize: 12)),
        ],
      ),
    );
  }
}
