import 'dart:math';
import 'package:flutter/material.dart';
import 'models.dart';

class BilsemSpaceBackdrop extends StatelessWidget {
  final Widget child;
  const BilsemSpaceBackdrop({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Color(0xFF140736),
            Color(0xFF280D60),
            Color(0xFF3E1682),
            Color(0xFF1E0B4A),
          ],
          stops: [0.0, 0.38, 0.72, 1.0],
        ),
      ),
      child: Stack(
        children: [
          Positioned.fill(
            child: IgnorePointer(
              child: CustomPaint(painter: _SpaceGlowPainter()),
            ),
          ),
          child,
        ],
      ),
    );
  }
}

class _SpaceGlowPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final g1 = RadialGradient(
      colors: [const Color(0xFFA855F7).withValues(alpha: 0.28), Colors.transparent],
    );
    canvas.drawCircle(
      Offset(size.width * 0.85, size.height * 0.12),
      size.width * 0.55,
      Paint()
        ..shader = g1.createShader(
          Rect.fromCircle(
            center: Offset(size.width * 0.85, size.height * 0.12),
            radius: size.width * 0.55,
          ),
        ),
    );

    final g2 = RadialGradient(
      colors: [const Color(0xFFFACC15).withValues(alpha: 0.11), Colors.transparent],
    );
    canvas.drawCircle(
      Offset(size.width * 0.12, size.height * 0.36),
      size.width * 0.42,
      Paint()
        ..shader = g2.createShader(
          Rect.fromCircle(
            center: Offset(size.width * 0.12, size.height * 0.36),
            radius: size.width * 0.42,
          ),
        ),
    );

    final starPaint = Paint()..color = Colors.white.withValues(alpha: 0.45);
    final rng = Random(2026);
    for (int i = 0; i < 26; i++) {
      final x = rng.nextDouble() * size.width;
      final y = rng.nextDouble() * size.height;
      final r = 0.8 + rng.nextDouble() * 1.6;
      canvas.drawCircle(Offset(x, y), r, starPaint);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class AppGlyphBadge extends StatelessWidget {
  final IconData icon;
  final List<Color> gradient;
  final double size;

  const AppGlyphBadge({
    super.key,
    required this.icon,
    required this.gradient,
    this.size = 42,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(size * 0.32),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: gradient,
        ),
        boxShadow: [
          BoxShadow(
            color: gradient.last.withValues(alpha: 0.45),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
        border: Border.all(color: Colors.white.withValues(alpha: 0.35), width: 1.2),
      ),
      child: Icon(icon, color: Colors.white, size: size * 0.54),
    );
  }
}

class TrophyBadgeItem {
  final String id;
  final String title;
  final String subtitle;
  final Color primary;
  final Color secondary;
  final int shape;
  final bool unlocked;

  const TrophyBadgeItem({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.primary,
    required this.secondary,
    required this.shape,
    required this.unlocked,
  });
}

List<TrophyBadgeItem> buildTrophyCollection(ProgressManager pm) {
  final maxScore = pm.history.isEmpty
      ? 0.0
      : pm.history
          .map((e) => e.total == 0 ? 0.0 : e.correct / e.total)
          .reduce(max);
  final shadowAcc = pm.topicAccuracy('shadow');
  final memoryAcc = pm.topicAccuracy('memory_grid');

  return [
    TrophyBadgeItem(
      id: 'first_step',
      title: 'İlk Kıvılcım',
      subtitle: '10+ soru çöz',
      primary: const Color(0xFF38BDF8),
      secondary: const Color(0xFF2563EB),
      shape: 2,
      unlocked: pm.totalAnswered >= 10,
    ),
    TrophyBadgeItem(
      id: 'xp_hunter',
      title: 'Yıldız Avcısı',
      subtitle: '250 XP topla',
      primary: const Color(0xFFFACC15),
      secondary: const Color(0xFFEA580C),
      shape: 1,
      unlocked: pm.totalXp >= 250,
    ),
    TrophyBadgeItem(
      id: 'shadow_master',
      title: 'Gölge Ustası',
      subtitle: 'Gölgede %75+',
      primary: const Color(0xFFC084FC),
      secondary: const Color(0xFF6D28D9),
      shape: 0,
      unlocked: (pm.topicTotal['shadow'] ?? 0) >= 3 && shadowAcc >= 0.75,
    ),
    TrophyBadgeItem(
      id: 'memory_pro',
      title: 'Hafıza Küpü',
      subtitle: 'Hafızada %75+',
      primary: const Color(0xFF22D3EE),
      secondary: const Color(0xFF0F766E),
      shape: 1,
      unlocked: (pm.topicTotal['memory_grid'] ?? 0) >= 3 && memoryAcc >= 0.75,
    ),
    TrophyBadgeItem(
      id: 'exam_hero',
      title: 'Deneme Kaşifi',
      subtitle: '1 deneme bitir',
      primary: const Color(0xFFF472B6),
      secondary: const Color(0xFFBE185D),
      shape: 0,
      unlocked: pm.history.isNotEmpty,
    ),
    TrophyBadgeItem(
      id: 'crown_master',
      title: 'Altın Taç',
      subtitle: 'Denemede %85+',
      primary: const Color(0xFFFDE047),
      secondary: const Color(0xFFB45309),
      shape: 3,
      unlocked: maxScore >= 0.85,
    ),
  ];
}

class TrophyShowcaseCard extends StatelessWidget {
  final ProgressManager pm;
  const TrophyShowcaseCard({super.key, required this.pm});

  @override
  Widget build(BuildContext context) {
    final badges = buildTrophyCollection(pm);
    final unlockedCount = badges.where((b) => b.unlocked).length;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.94),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: const Color(0xFFD8B4FE), width: 1.5),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF140736).withValues(alpha: 0.35),
            blurRadius: 18,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const AppGlyphBadge(
                icon: Icons.emoji_events_rounded,
                gradient: [Color(0xFFFDE047), Color(0xFFEA580C)],
                size: 40,
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      '3D Kupa & Rozet Koleksiyonu',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w900,
                        color: Color(0xFF2E1065),
                      ),
                    ),
                    Text(
                      '$unlockedCount / ${badges.length} rozet açıldı • ${pm.trophies} kupa puanı',
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: Color(0xFF6D28D9),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 3,
              crossAxisSpacing: 10,
              mainAxisSpacing: 10,
              childAspectRatio: 0.86,
            ),
            itemCount: badges.length,
            itemBuilder: (_, i) {
              final b = badges[i];
              return Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: b.unlocked ? const Color(0xFFF5F3FF) : const Color(0xFFF1F5F9),
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(
                    color: b.unlocked ? b.primary : const Color(0xFFCBD5E1),
                    width: b.unlocked ? 2 : 1.2,
                  ),
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    SizedBox(
                      width: 54,
                      height: 54,
                      child: CustomPaint(
                        painter: _TrophyMedalPainter(
                          primary: b.unlocked ? b.primary : const Color(0xFF94A3B8),
                          secondary: b.unlocked ? b.secondary : const Color(0xFF64748B),
                          shape: b.shape,
                          locked: !b.unlocked,
                        ),
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      b.title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w900,
                        color: b.unlocked ? const Color(0xFF2E1065) : const Color(0xFF64748B),
                      ),
                    ),
                    Text(
                      b.subtitle,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 9.5,
                        fontWeight: FontWeight.w700,
                        color: Color(0xFF64748B),
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}

class _TrophyMedalPainter extends CustomPainter {
  final Color primary;
  final Color secondary;
  final int shape;
  final bool locked;

  _TrophyMedalPainter({
    required this.primary,
    required this.secondary,
    required this.shape,
    required this.locked,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final c = Offset(size.width / 2, size.height / 2 + 2);
    final grad = LinearGradient(
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
      colors: [primary, secondary],
    );
    final paint = Paint()
      ..shader = grad.createShader(Rect.fromCircle(center: c, radius: 24));

    canvas.drawOval(
      Rect.fromCenter(center: Offset(c.dx, size.height - 5), width: 32, height: 7),
      Paint()..color = Colors.black.withValues(alpha: 0.16),
    );

    if (shape == 0) {
      final cup = Path()
        ..moveTo(c.dx - 13, c.dy - 14)
        ..lineTo(c.dx + 13, c.dy - 14)
        ..lineTo(c.dx + 9, c.dy + 3)
        ..lineTo(c.dx + 3, c.dy + 7)
        ..lineTo(c.dx + 11, c.dy + 15)
        ..lineTo(c.dx - 11, c.dy + 15)
        ..lineTo(c.dx - 3, c.dy + 7)
        ..lineTo(c.dx - 9, c.dy + 3)
        ..close();
      canvas.drawPath(cup, paint);
      canvas.drawPath(
        cup,
        Paint()
          ..color = Colors.white.withValues(alpha: 0.45)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.4,
      );
    } else if (shape == 1) {
      canvas.drawCircle(c, 15, paint);
      canvas.drawCircle(
        c,
        15,
        Paint()
          ..color = Colors.white.withValues(alpha: 0.5)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.6,
      );
      canvas.drawCircle(
        Offset(c.dx - 4, c.dy - 4),
        4,
        Paint()..color = Colors.white.withValues(alpha: 0.4),
      );
    } else if (shape == 2) {
      final rr = RRect.fromRectAndRadius(
        Rect.fromCenter(center: c, width: 28, height: 28),
        const Radius.circular(10),
      );
      canvas.drawRRect(rr, paint);
      final rocket = Path()
        ..moveTo(c.dx, c.dy - 10)
        ..lineTo(c.dx + 7, c.dy + 4)
        ..lineTo(c.dx, c.dy + 1)
        ..lineTo(c.dx - 7, c.dy + 4)
        ..close();
      canvas.drawPath(rocket, Paint()..color = Colors.white);
    } else {
      final crown = Path()
        ..moveTo(c.dx - 16, c.dy + 10)
        ..lineTo(c.dx - 18, c.dy - 8)
        ..lineTo(c.dx - 7, c.dy + 1)
        ..lineTo(c.dx, c.dy - 14)
        ..lineTo(c.dx + 7, c.dy + 1)
        ..lineTo(c.dx + 18, c.dy - 8)
        ..lineTo(c.dx + 16, c.dy + 10)
        ..close();
      canvas.drawPath(crown, paint);
      canvas.drawPath(
        crown,
        Paint()
          ..color = Colors.white.withValues(alpha: 0.5)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.4,
      );
    }

    if (locked) {
      canvas.drawCircle(Offset(c.dx + 12, c.dy + 9), 8, Paint()..color = const Color(0xFF1E1B4B));
      canvas.drawCircle(Offset(c.dx + 12, c.dy + 9), 3, Paint()..color = Colors.white);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
