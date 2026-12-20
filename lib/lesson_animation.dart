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
  late final AnimationController _ctrl;
  int _scene = 0;

  static const _scenes = [
    ('1. Sahne: Kuralı Tanı', 'Şeklin yönünü, simetrisini veya sayısını sakinçe incele.'),
    ('2. Sahne: Hareketi Takip Et', 'İşaretli nokta ve eksenler kurala göre adım adım ilerler.'),
    ('3. Sahne: İpucunu Yakala', 'Çeldirici şıkları eleyip kurala birebir uyanı seç.'),
    ('4. Sahne: Sınav Simülasyonu', 'Doğru cevap vurgulanır; şimdi kendi sıranı testte dene!'),
  ];

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(vsync: this, duration: const Duration(seconds: 4))
      ..repeat();
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final t = widget.topic;
    return Scaffold(
      backgroundColor: const Color(0xFFF3E8FF),
      appBar: AppBar(
        backgroundColor: const Color(0xFF6D28D9),
        foregroundColor: Colors.white,
        title: Text('${t.title} • Anlatım', style: const TextStyle(fontWeight: FontWeight.w900)),
        actions: [
          IconButton(
            icon: Icon(_ctrl.isAnimating ? Icons.pause_rounded : Icons.play_arrow_rounded),
            onPressed: () => setState(() => _ctrl.isAnimating ? _ctrl.stop() : _ctrl.repeat()),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(18),
        children: [
          Container(
            height: 255,
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [Color(0xFF4C1D95), Color(0xFF7C3AED), Color(0xFFC084FC)],
              ),
              borderRadius: BorderRadius.circular(28),
              boxShadow: const [BoxShadow(color: Color(0x444C1D95), blurRadius: 18, offset: Offset(0, 10))],
            ),
            child: AnimatedBuilder(
              animation: _ctrl,
              builder: (_, __) => CustomPaint(
                painter: _LessonScenePainter(topicId: t.id, scene: _scene, progress: _ctrl.value),
              ),
            ),
          ),
          const SizedBox(height: 14),
          GridView.count(
            crossAxisCount: 2,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            mainAxisSpacing: 8,
            crossAxisSpacing: 8,
            childAspectRatio: 3.1,
            children: List.generate(4, (i) {
              final active = _scene == i;
              return _ThreeDButton(
                label: 'Sahne ${i + 1}',
                color: active ? const Color(0xFF7C3AED) : Colors.white,
                textColor: active ? Colors.white : const Color(0xFF4C1D95),
                shadowColor: active ? const Color(0xFF4C1D95) : const Color(0xFFD8B4FE),
                height: 44,
                onTap: () => setState(() => _scene = i),
              );
            }),
          ),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(24),
              border: Border.all(color: const Color(0xFFD8B4FE), width: 2),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(_scenes[_scene].$1, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w900, color: Color(0xFF4C1D95))),
                const SizedBox(height: 8),
                Text(_scenes[_scene].$2, style: const TextStyle(fontSize: 15, color: Color(0xFF334155), height: 1.4)),
                const SizedBox(height: 10),
                Text('Konu Özeti: ${t.subtitle}', style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: Color(0xFF7C3AED))),
              ],
            ),
          ),
          const SizedBox(height: 18),
          _ThreeDButton(
            label: 'Anlatım Bitti • 10 Soru Çöz',
            color: const Color(0xFF9333EA),
            textColor: Colors.white,
            shadowColor: const Color(0xFF581C87),
            height: 60,
            onTap: () => Navigator.pushReplacement(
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
          ),
        ],
      ),
    );
  }
}

class _LessonScenePainter extends CustomPainter {
  final String topicId;
  final int scene;
  final double progress;

  _LessonScenePainter({required this.topicId, required this.scene, required this.progress});

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);

    // Arka plan yildiz/halka animasyonu
    for (int i = 0; i < 6; i++) {
      final angle = i * pi / 3 + progress * 2 * pi;
      final p = center + Offset(cos(angle) * 95, sin(angle) * 78);
      canvas.drawCircle(p, 5 + (i % 2) * 3, Paint()..color = Colors.white.withOpacity(0.22));
    }

    canvas.save();
    canvas.translate(center.dx, center.dy);

    if (scene == 3) {
      // 4. Sahne: Sinav simulasyonu (3 secenek, dogru olan nabizla parlar)
      final pulse = 1.0 + sin(progress * 2 * pi) * 0.08;
      final positions = [const Offset(-86, 0), const Offset(0, 0), const Offset(86, 0)];
      for (int i = 0; i < 3; i++) {
        final isCorrect = i == 1;
        canvas.save();
        canvas.translate(positions[i].dx, positions[i].dy);
        canvas.scale(isCorrect ? pulse : 0.94);
        final card = RRect.fromRectAndRadius(const Rect.fromLTWH(-34, -34, 68, 68), const Radius.circular(16));
        canvas.drawRRect(card, Paint()..color = isCorrect ? const Color(0xFF22C55E) : Colors.white.withOpacity(0.85));
        canvas.drawCircle(
          const Offset(-12, -12),
          8,
          Paint()..color = isCorrect ? const Color(0xFFFEF08A) : const Color(0xFF7C3AED),
        );
        canvas.restore();
      }
      canvas.restore();
      return;
    }

    if (topicId == 'reflection' || topicId == 'paper_fold') {
      final flip = scene == 1 ? sin(progress * pi) : 0.0;
      canvas.drawLine(const Offset(0, -85), const Offset(0, 85), Paint()..color = const Color(0xFFFDE047)..strokeWidth = 3);
      final rect = RRect.fromRectAndRadius(const Rect.fromLTWH(-78, -42, 62, 84), const Radius.circular(14));
      canvas.drawRRect(rect, Paint()..color = Colors.white);
      canvas.save();
      canvas.scale(1 - flip * 0.4, 1);
      final rRect = RRect.fromRectAndRadius(const Rect.fromLTWH(16, -42, 62, 84), const Radius.circular(14));
      canvas.drawRRect(rRect, Paint()..color = const Color(0xFFFDE047));
      canvas.restore();
    } else if (topicId == 'cubes' || topicId == 'top_view') {
      final lift = sin(progress * 2 * pi) * 14;
      for (int i = 0; i < 3; i++) {
        final y = 26.0 - i * 24 - (scene == 1 ? lift * 0.4 : 0);
        final box = RRect.fromRectAndRadius(Rect.fromLTWH(-36, y, 72, 22), const Radius.circular(6));
        canvas.drawRRect(box, Paint()..color = i == 2 ? const Color(0xFFFDE047) : Colors.white.withOpacity(0.9));
      }
    } else {
      final rot = scene == 0 ? 0.0 : (progress * 2 * pi);
      canvas.rotate(rot);
      final shape = RRect.fromRectAndRadius(const Rect.fromLTWH(-46, -46, 92, 92), const Radius.circular(22));
      canvas.drawRRect(shape, Paint()..color = Colors.white);
      canvas.drawCircle(const Offset(-22, -22), 13, Paint()..color = const Color(0xFFFDE047));
    }

    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _LessonScenePainter oldDelegate) => true;
}

class _ThreeDButton extends StatefulWidget {
  final String label;
  final Color color;
  final Color textColor;
  final Color shadowColor;
  final double height;
  final VoidCallback onTap;

  const _ThreeDButton({
    required this.label,
    required this.color,
    required this.textColor,
    required this.shadowColor,
    required this.height,
    required this.onTap,
  });

  @override
  State<_ThreeDButton> createState() => _ThreeDButtonState();
}

class _ThreeDButtonState extends State<_ThreeDButton> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTapDown: (_) => setState(() => _pressed = true),
      onTapUp: (_) {
        setState(() => _pressed = false);
        widget.onTap();
      },
      onTapCancel: () => setState(() => _pressed = false),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 90),
        height: widget.height,
        transform: Matrix4.translationValues(0, _pressed ? 4 : 0, 0),
        decoration: BoxDecoration(
          color: widget.color,
          borderRadius: BorderRadius.circular(20),
          boxShadow: _pressed
              ? []
              : [BoxShadow(color: widget.shadowColor, offset: const Offset(0, 5), blurRadius: 0)],
        ),
        alignment: Alignment.center,
        child: Text(
          widget.label,
          style: TextStyle(color: widget.textColor, fontWeight: FontWeight.w900, fontSize: 14),
        ),
      ),
    );
  }
}
