import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';
import 'models.dart';
import 'quiz_screen.dart';

class LessonAnimationScreen extends StatefulWidget {
  final BilsemTopic topic;
  final ProgressManager progress;

  const LessonAnimationScreen({
    super.key,
    required this.topic,
    required this.progress,
  });

  @override
  State<LessonAnimationScreen> createState() => _LessonAnimationScreenState();
}

class _LessonAnimationScreenState extends State<LessonAnimationScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _pulseCtrl;
  Timer? _sceneTimer;
  int _scene = 0;
  int _countdown = 5;
  bool _paused = false;

  static const _steps = [
    ('1. Kuralı İncele', 'Geri sayım biter bitmez sonraki sahneye otomatik geçer.', null),
    ('2. Hareket & Simetri', 'Eksen ve yön kuralına göre adım adım dönüşüm uygulanır.', null),
    ('3. Şık Eleme', 'Çeldiriciler elenir: kaymış, dönmemiş veya ters hizalı.', 'kaymış • dönmemiş'),
    ('4. Doğru Cevap', 'Kurala birebir uyan şık öne çıkar; şimdi teste geç!', '✓ eşleşti'),
  ];

  @override
  void initState() {
    super.initState();
    _pulseCtrl = AnimationController(vsync: this, duration: const Duration(seconds: 3))
      ..repeat();
    _startAutoFlow();
  }

  void _startAutoFlow() {
    _sceneTimer?.cancel();
    _countdown = 5;
    _sceneTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_paused || !mounted) return;
      if (_countdown > 1) {
        setState(() => _countdown--);
      } else {
        setState(() {
          _scene = (_scene + 1) % 4;
          _countdown = 5;
        });
      }
    });
  }

  @override
  void dispose() {
    _sceneTimer?.cancel();
    _pulseCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final t = widget.topic;
    final current = _steps[_scene];

    return Scaffold(
      backgroundColor: const Color(0xFFF3E8FF),
      appBar: AppBar(
        backgroundColor: const Color(0xFF6D28D9),
        foregroundColor: Colors.white,
        title: Text('${t.title} • Otomatik Anlatım', style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 16)),
        actions: [
          IconButton(
            icon: Icon(_paused ? Icons.play_arrow_rounded : Icons.pause_rounded),
            onPressed: () => setState(() => _paused = !_paused),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Row(
            children: [
              Expanded(
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(10),
                  child: LinearProgressIndicator(
                    value: (_scene + 1) / 4,
                    minHeight: 10,
                    backgroundColor: const Color(0xFFD8B4FE),
                    valueColor: const AlwaysStoppedAnimation(Color(0xFF7C3AED)),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              CircleAvatar(
                radius: 20,
                backgroundColor: const Color(0xFF4C1D95),
                child: Text('$_countdown', style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w900)),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Container(
            height: 245,
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Color(0xFF4C1D95), Color(0xFF7C3AED), Color(0xFFC084FC)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(26),
            ),
            child: AnimatedBuilder(
              animation: _pulseCtrl,
              builder: (_, __) => CustomPaint(
                painter: _TopicAnimPainter(topicId: t.id, scene: _scene, phase: _pulseCtrl.value),
              ),
            ),
          ),
          const SizedBox(height: 14),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(22),
              border: Border.all(color: const Color(0xFFD8B4FE), width: 2),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(current.$1, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w900, color: Color(0xFF4C1D95))),
                    ),
                    if (current.$3 != null)
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(
                          color: _scene == 3 ? const Color(0xFFDCFCE7) : const Color(0xFFFEE2E2),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(
                          current.$3!,
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w800,
                            color: _scene == 3 ? const Color(0xFF15803D) : const Color(0xFFB91C1C),
                          ),
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 8),
                Text(current.$2, style: const TextStyle(fontSize: 14, color: Color(0xFF334155))),
              ],
            ),
          ),
          const SizedBox(height: 18),
          SizedBox(
            height: 56,
            child: ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF7C3AED),
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
              ),
              onPressed: () => Navigator.pushReplacement(
                context,
                MaterialPageRoute(
                  builder: (_) => QuizScreen(
                    title: t.title,
                    progress: widget.progress,
                    questionCount: 10,
                    filterTopicId: t.id,
                  ),
                ),
              ),
              child: const Text('Anlatım Tamam • 10 Soru Çöz', style: TextStyle(fontWeight: FontWeight.w900, fontSize: 15)),
            ),
          ),
        ],
      ),
    );
  }
}

class _TopicAnimPainter extends CustomPainter {
  final String topicId;
  final int scene;
  final double phase;

  _TopicAnimPainter({required this.topicId, required this.scene, required this.phase});

  @override
  void paint(Canvas canvas, Size size) {
    final c = Offset(size.width / 2, size.height / 2);
    if (scene == 3) {
      final pulse = 1.0 + sin(phase * 2 * pi) * 0.08;
      final xs = [-85.0, 0.0, 85.0];
      for (int i = 0; i < 3; i++) {
        final ok = i == 1;
        canvas.save();
        canvas.translate(c.dx + xs[i], c.dy);
        canvas.scale(ok ? pulse : 0.9);
        canvas.drawRRect(
          RRect.fromRectAndRadius(const Rect.fromLTWH(-32, -32, 64, 64), const Radius.circular(16)),
          Paint()..color = ok ? const Color(0xFF22C55E) : Colors.white.withValues(alpha: 0.8),
        );
        canvas.restore();
      }
      return;
    }

    canvas.save();
    canvas.translate(c.dx, c.dy);
    if (scene == 2) {
      canvas.drawRRect(
        RRect.fromRectAndRadius(const Rect.fromLTWH(-78, -32, 62, 64), const Radius.circular(14)),
        Paint()..color = const Color(0xFFEF4444),
      );
      canvas.drawRRect(
        RRect.fromRectAndRadius(const Rect.fromLTWH(16, -32, 62, 64), const Radius.circular(14)),
        Paint()..color = const Color(0xFFEF4444),
      );
      canvas.restore();
      return;
    }

    if (topicId == 'paper_fold' || topicId == 'top_view') {
      final spread = scene == 1 ? sin(phase * pi) * 32 : 0.0;
      canvas.drawRRect(
        RRect.fromRectAndRadius(Rect.fromLTWH(-52 - spread, -40, 46, 80), const Radius.circular(10)),
        Paint()..color = Colors.white,
      );
      canvas.drawRRect(
        RRect.fromRectAndRadius(Rect.fromLTWH(6 + spread, -40, 46, 80), const Radius.circular(10)),
        Paint()..color = const Color(0xFFFDE047),
      );
    } else {
      canvas.rotate(scene == 1 ? phase * 2 * pi : 0);
      canvas.drawRRect(
        RRect.fromRectAndRadius(const Rect.fromLTWH(-44, -44, 88, 88), const Radius.circular(20)),
        Paint()..color = Colors.white,
      );
      canvas.drawCircle(const Offset(-18, -18), 10, Paint()..color = const Color(0xFFFDE047));
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _TopicAnimPainter oldDelegate) => true;
}
