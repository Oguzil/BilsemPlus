import 'package:flutter/material.dart';
import 'models.dart';
import 'quiz_screen.dart';

class BilsemGamesScreen extends StatelessWidget {
  final ProgressManager progress;
  const BilsemGamesScreen({super.key, required this.progress});

  @override
  Widget build(BuildContext context) {
    final worlds = [
      ('Matris Kalesi', 'Matris • 10 seviye', 'matrix', Icons.castle_rounded, const Color(0xFFDDD6FE)),
      ('Gölge Vadisi', 'Gölge • 10 seviye', 'shadow', Icons.contrast_rounded, const Color(0xFFE2E8F0)),
      ('Küp Kasabası', 'Üstten Görünüm • 10 seviye', 'top_view', Icons.view_in_ar_rounded, const Color(0xFFBAE6FD)),
      ('Döndürme Sarayı', 'Döndürme & Küp • 10 seviye', 'rotation', Icons.widgets_rounded, const Color(0xFFE9D5FF)),
      ('Kâğıt Adası', 'Kağıt Katlama • 10 seviye', 'paper_fold', Icons.description_rounded, const Color(0xFFFDE68A)),
      ('Şifre Mağarası', 'Sayı, Terazi & Şifre • 10 seviye', 'number_cipher', Icons.lock_open_rounded, const Color(0xFFBBF7D0)),
      ('Hafıza Denizi', 'Görsel Hafıza • 10 seviye', 'memory_grid', Icons.water_rounded, const Color(0xFFA5F3FC)),
      ('Şekil Ormanı', 'Kural & Oklar • 10 seviye', 'logic_shapes', Icons.park_rounded, const Color(0xFFFECDD3)),
      ('Yapboz Tepesi', 'Desen Tamamlama • 10 seviye', 'pattern_fill', Icons.extension_rounded, const Color(0xFFD9F99D)),
    ];

    return Scaffold(
      backgroundColor: const Color(0xFFFFFBF0),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        foregroundColor: const Color(0xFF1E1B4B),
        title: const Text('BİLSEM Oyunları', style: TextStyle(fontWeight: FontWeight.w900)),
      ),
      body: GridView.builder(
        padding: const EdgeInsets.all(16),
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 2,
          mainAxisSpacing: 14,
          crossAxisSpacing: 14,
          childAspectRatio: 1.08,
        ),
        itemCount: worlds.length,
        itemBuilder: (_, i) {
          final w = worlds[i];
          return InkWell(
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => QuizScreen(
                  title: w.$1,
                  progress: progress,
                  questionCount: 10,
                  filterTopicId: w.$3,
                ),
              ),
            ),
            borderRadius: BorderRadius.circular(24),
            child: Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: w.$5,
                borderRadius: BorderRadius.circular(24),
                boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.08), blurRadius: 8, offset: const Offset(0, 4))],
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(w.$4, size: 42, color: const Color(0xFF312E81)),
                  const SizedBox(height: 10),
                  Text(w.$1, textAlign: TextAlign.center, style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 15, color: Color(0xFF1E1B4B))),
                  const SizedBox(height: 2),
                  Text(w.$2, textAlign: TextAlign.center, style: const TextStyle(fontSize: 11, color: Color(0xFF334155), fontWeight: FontWeight.w600)),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
