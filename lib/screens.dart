import 'package:flutter/material.dart';
import 'models.dart';
import 'theme_widgets.dart';

class ExamHubTab extends StatelessWidget {
  final ProgressManager pm;
  final void Function(String title, int count, Difficulty? diff, bool isDaily) onStartExam;

  const ExamHubTab({super.key, required this.pm, required this.onStartExam});

  @override
  Widget build(BuildContext context) {
    final cards = [
      ('Kolay Deneme', '15 Soru • 12 dk', Difficulty.easy, 15, [const Color(0xFF10B981), const Color(0xFF047857)], Icons.eco_rounded),
      ('Orta Deneme', '25 Soru • 20 dk', Difficulty.medium, 25, [const Color(0xFFF59E0B), const Color(0xFFD97706)], Icons.bolt_rounded),
      ('Zor Deneme', '35 Soru • 28 dk', Difficulty.hard, 35, [const Color(0xFFF43F5E), const Color(0xFFBE123C)], Icons.local_fire_department_rounded),
      ('Hız Maratonu', '20 Soru • 10 dk', null, 20, [const Color(0xFF38BDF8), const Color(0xFF2563EB)], Icons.speed_rounded),
    ];

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 28),
      children: [
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(26),
            gradient: const LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [Color(0xFF7C3AED), Color(0xFF4F46E5), Color(0xFF1E1B4B)],
            ),
            border: Border.all(color: const Color(0xFFFDE047).withValues(alpha: 0.65), width: 1.5),
            boxShadow: [
              BoxShadow(
                color: const Color(0xFF4C1D95).withValues(alpha: 0.5),
                blurRadius: 20,
                offset: const Offset(0, 10),
              ),
            ],
          ),
          child: Row(
            children: [
              const AppGlyphBadge(
                icon: Icons.rocket_launch_rounded,
                gradient: [Color(0xFFFDE047), Color(0xFFF97316)],
                size: 56,
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Karma Genel Deneme',
                      style: TextStyle(color: Colors.white, fontSize: 19, fontWeight: FontWeight.w900),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '40 Soru • Tüm 9 Alan • Gerçek BİLSEM Simülasyonu',
                      style: TextStyle(
                        color: Colors.white.withValues(alpha: 0.85),
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 12),
                    ElevatedButton.icon(
                      onPressed: () => onStartExam('Karma Genel Deneme', 40, null, false),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFFFACC15),
                        foregroundColor: const Color(0xFF1E1B4B),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                      ),
                      icon: const Icon(Icons.play_arrow_rounded),
                      label: const Text('Denemeye Başla', style: TextStyle(fontWeight: FontWeight.w900)),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            crossAxisSpacing: 12,
            mainAxisSpacing: 12,
            childAspectRatio: 1.05,
          ),
          itemCount: cards.length,
          itemBuilder: (_, i) {
            final (title, meta, diff, count, grad, icon) = cards[i];
            return InkWell(
              borderRadius: BorderRadius.circular(22),
              onTap: () => onStartExam(title, count, diff, false),
              child: Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(22),
                  gradient: LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: grad),
                  boxShadow: [
                    BoxShadow(
                      color: grad.last.withValues(alpha: 0.35),
                      blurRadius: 12,
                      offset: const Offset(0, 6),
                    ),
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    AppGlyphBadge(
                      icon: icon,
                      gradient: [
                        Colors.white.withValues(alpha: 0.35),
                        Colors.white.withValues(alpha: 0.15),
                      ],
                      size: 44,
                    ),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          title,
                          style: const TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.w900),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          meta,
                          style: TextStyle(
                            color: Colors.white.withValues(alpha: 0.9),
                            fontSize: 11.5,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            );
          },
        ),
        const SizedBox(height: 18),
        TrophyShowcaseCard(pm: pm),
      ],
    );
  }
}

class ParentReportTab extends StatefulWidget {
  final ProgressManager pm;
  final VoidCallback onReset;

  const ParentReportTab({super.key, required this.pm, required this.onReset});

  @override
  State<ParentReportTab> createState() => _ParentReportTabState();
}

class _ParentReportTabState extends State<ParentReportTab> {
  bool weekly = false;

  @override
  Widget build(BuildContext context) {
    final pm = widget.pm;
    final accPct = (pm.overallAccuracy * 100).round();
    final avgSec = pm.avgSecondsPerQuestion.toStringAsFixed(1);

    final sortedTopics = List<BilsemTopic>.from(kBilsemTopics)
      ..sort((a, b) => pm.topicAccuracy(a.id).compareTo(pm.topicAccuracy(b.id)));
    final weakest = sortedTopics.first;

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 28),
      children: [
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.95),
            borderRadius: BorderRadius.circular(24),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const AppGlyphBadge(
                    icon: Icons.analytics_rounded,
                    gradient: [Color(0xFF7C3AED), Color(0xFF4F46E5)],
                    size: 42,
                  ),
                  const SizedBox(width: 10),
                  const Expanded(
                    child: Text(
                      'Veli Gelişim Raporu',
                      style: TextStyle(fontSize: 18, fontWeight: FontWeight.w900, color: Color(0xFF2E1065)),
                    ),
                  ),
                  SegmentedButton<bool>(
                    segments: const [
                      ButtonSegment(value: false, label: Text('Günlük')),
                      ButtonSegment(value: true, label: Text('Haftalık')),
                    ],
                    selected: {weekly},
                    onSelectionChanged: (s) => setState(() => weekly = s.first),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              Row(
                children: [
                  _MetricBox(label: weekly ? 'Haftalık XP' : 'Bugün XP', value: '${weekly ? pm.weeklyXp : pm.dailyXp}'),
                  const SizedBox(width: 8),
                  _MetricBox(label: 'Başarı', value: '%$accPct'),
                  const SizedBox(width: 8),
                  _MetricBox(label: 'Ort. Hız', value: '${avgSec}s'),
                ],
              ),
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: const Color(0xFFF5F3FF),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.lightbulb_rounded, color: Color(0xFF7C3AED)),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'Öneri: Bu hafta en çok "${weakest.title}" alanında pratik yapılması gelişimi hızlandırır.',
                        style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w700, color: Color(0xFF3B0764)),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.95),
            borderRadius: BorderRadius.circular(24),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Alan Bazlı Gelişim Barları (9 Alan)',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.w900, color: Color(0xFF2E1065)),
              ),
              const SizedBox(height: 12),
              ...kBilsemTopics.map((t) {
                final total = pm.topicTotal[t.id] ?? 0;
                final ratio = total == 0 ? 0.0 : pm.topicAccuracy(t.id);
                return Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            t.title,
                            style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w800, color: Color(0xFF1E1B4B)),
                          ),
                          Text(
                            total == 0 ? 'Henüz yok' : '%${(ratio * 100).round()} ($total soru)',
                            style: TextStyle(fontSize: 12, fontWeight: FontWeight.w800, color: t.color),
                          ),
                        ],
                      ),
                      const SizedBox(height: 5),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(8),
                        child: LinearProgressIndicator(
                          value: ratio.clamp(0.0, 1.0),
                          minHeight: 9,
                          backgroundColor: const Color(0xFFEDE9FE),
                          valueColor: AlwaysStoppedAnimation<Color>(t.color),
                        ),
                      ),
                    ],
                  ),
                );
              }),
              const SizedBox(height: 6),
              OutlinedButton.icon(
                onPressed: widget.onReset,
                icon: const Icon(Icons.restart_alt_rounded),
                label: const Text('İlerlemeyi Sıfırla'),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _MetricBox extends StatelessWidget {
  final String label;
  final String value;
  const _MetricBox({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 8),
        decoration: BoxDecoration(
          color: const Color(0xFFEDE9FE),
          borderRadius: BorderRadius.circular(14),
        ),
        child: Column(
          children: [
            Text(
              value,
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w900, color: Color(0xFF4C1D95)),
            ),
            Text(
              label,
              style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: Color(0xFF6D28D9)),
            ),
          ],
        ),
      ),
    );
  }
}
