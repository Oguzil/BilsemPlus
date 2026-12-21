import 'package:flutter/material.dart';
import 'models.dart';
import 'quiz_screen.dart';

class ParentScreen extends StatelessWidget {
  final ProgressManager progress;
  const ParentScreen({super.key, required this.progress});

  @override
  Widget build(BuildContext context) {
    final accPct = (progress.overallAccuracy * 100).round();
    final avgSec = progress.avgSecondsPerQuestion.toStringAsFixed(1);

    final sortedTopics = List<BilsemTopic>.from(kBilsemTopics)
      ..sort((a, b) => progress.topicAccuracy(a.id).compareTo(progress.topicAccuracy(b.id)));
    final weakest = sortedTopics.first;

    return Scaffold(
      backgroundColor: const Color(0xFFF5F3FF),
      appBar: AppBar(
        backgroundColor: const Color(0xFF4C1D95),
        foregroundColor: Colors.white,
        title: const Text('Veli Analiz Paneli', style: TextStyle(fontWeight: FontWeight.w900)),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Row(
            children: [
              Expanded(child: _MetricCard(label: 'Genel Başarı', value: '%$accPct')),
              const SizedBox(width: 10),
              Expanded(child: _MetricCard(label: 'Ort. Süre', value: '${avgSec}s')),
              const SizedBox(width: 10),
              Expanded(child: _MetricCard(label: 'Çözülen', value: '${progress.totalAnswered}')),
            ],
          ),
          const SizedBox(height: 14),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(20)),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Öncelikli Tekrar Alanı', style: TextStyle(fontWeight: FontWeight.w900, color: Color(0xFF4C1D95))),
                const SizedBox(height: 6),
                Text('${weakest.title} — ${weakest.subtitle}'),
                const SizedBox(height: 10),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF7C3AED), foregroundColor: Colors.white),
                  onPressed: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => QuizScreen(
                        title: '${weakest.title} Tekrarı',
                        progress: progress,
                        questionCount: 10,
                        filterTopicId: weakest.id,
                      ),
                    ),
                  ),
                  child: const Text('Zayıf Alanı Çalıştır'),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          const Text('Konu Bazlı Performans', style: TextStyle(fontWeight: FontWeight.w900, fontSize: 16, color: Color(0xFF3B0764))),
          const SizedBox(height: 8),
          ...kBilsemTopics.map((t) {
            final ratio = progress.topicAccuracy(t.id);
            return Container(
              margin: const EdgeInsets.only(bottom: 8),
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16)),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(t.title, style: const TextStyle(fontWeight: FontWeight.w800)),
                      Text('%${(ratio * 100).round()}', style: const TextStyle(fontWeight: FontWeight.w900, color: Color(0xFF6D28D9))),
                    ],
                  ),
                  const SizedBox(height: 6),
                  LinearProgressIndicator(
                    value: ratio,
                    backgroundColor: const Color(0xFFEDE9FE),
                    valueColor: const AlwaysStoppedAnimation(Color(0xFF7C3AED)),
                  ),
                ],
              ),
            );
          }),
          const SizedBox(height: 14),
          const Text('Son Deneme Geçmişi', style: TextStyle(fontWeight: FontWeight.w900, fontSize: 16, color: Color(0xFF3B0764))),
          const SizedBox(height: 8),
          if (progress.history.isEmpty)
            const Text('Henüz kayıtlı deneme yok.', style: TextStyle(color: Color(0xFF64748B)))
          else
            ...progress.history.take(5).map(
                  (h) => ListTile(
                    tileColor: Colors.white,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                    title: Text(h.title, style: const TextStyle(fontWeight: FontWeight.w800)),
                    trailing: Text('${h.correct}/${h.total}', style: const TextStyle(fontWeight: FontWeight.w900, color: Color(0xFF6D28D9))),
                  ),
                ),
          const SizedBox(height: 18),
          OutlinedButton(
            onPressed: () => progress.resetProgress(),
            child: const Text('İlerlemeyi Sıfırla', style: TextStyle(color: Color(0xFFDC2626), fontWeight: FontWeight.w800)),
          ),
        ],
      ),
    );
  }
}

class _MetricCard extends StatelessWidget {
  final String label;
  final String value;
  const _MetricCard({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(18)),
      child: Column(
        children: [
          Text(value, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w900, color: Color(0xFF4C1D95))),
          Text(label, style: const TextStyle(fontSize: 12, color: Color(0xFF64748B))),
        ],
      ),
    );
  }
}
