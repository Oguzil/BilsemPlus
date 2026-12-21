import 'package:flutter/material.dart';
import 'avatars.dart';
import 'models.dart';

class LeaderboardScreen extends StatefulWidget {
  final ProgressManager progress;
  const LeaderboardScreen({super.key, required this.progress});

  @override
  State<LeaderboardScreen> createState() => _LeaderboardScreenState();
}

class _LeaderboardScreenState extends State<LeaderboardScreen> {
  bool _weekly = false;

  @override
  Widget build(BuildContext context) {
    final entries = widget.progress.buildLeaderboard(weekly: _weekly);
    final userRank = entries.indexWhere((e) => e.isUser) + 1;

    return Scaffold(
      backgroundColor: const Color(0xFFFFFBF0),
      appBar: AppBar(
        backgroundColor: const Color(0xFF6D28D9),
        foregroundColor: Colors.white,
        title: const Text('Sınıf Sıralaması', style: TextStyle(fontWeight: FontWeight.w900)),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(14),
            child: Row(
              children: [
                Expanded(
                  child: ChoiceChip(
                    label: const Center(child: Text('Günlük')),
                    selected: !_weekly,
                    onSelected: (_) => setState(() => _weekly = false),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: ChoiceChip(
                    label: const Center(child: Text('Haftalık')),
                    selected: _weekly,
                    onSelected: (_) => setState(() => _weekly = true),
                  ),
                ),
              ],
            ),
          ),
          Container(
            margin: const EdgeInsets.symmetric(horizontal: 14),
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(color: const Color(0xFFEDE9FE), borderRadius: BorderRadius.circular(16)),
            child: Text(
              'Senin sıran: #$userRank / ${entries.length} • 6–7 yaş simüle antrenman grubu',
              style: const TextStyle(fontWeight: FontWeight.w800, color: Color(0xFF4C1D95), fontSize: 12),
            ),
          ),
          const SizedBox(height: 10),
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.symmetric(horizontal: 14),
              itemCount: entries.length,
              itemBuilder: (_, i) {
                final e = entries[i];
                final xp = _weekly ? e.weeklyXp : e.dailyXp;
                return Container(
                  margin: const EdgeInsets.only(bottom: 8),
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
                  decoration: BoxDecoration(
                    color: e.isUser ? const Color(0xFFEDE9FE) : Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color: e.isUser ? const Color(0xFF7C3AED) : const Color(0xFFF1F5F9),
                      width: e.isUser ? 2 : 1,
                    ),
                  ),
                  child: Row(
                    children: [
                      SizedBox(
                        width: 30,
                        child: Text('#${i + 1}', style: const TextStyle(fontWeight: FontWeight.w900, color: Color(0xFF5B21B6))),
                      ),
                      StyledAvatar(index: e.avatarIndex, size: 38),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(e.name, style: const TextStyle(fontWeight: FontWeight.w800)),
                            Text('${e.age} yaş • %${(e.accuracy * 100).round()} isabet', style: const TextStyle(fontSize: 11, color: Color(0xFF64748B))),
                          ],
                        ),
                      ),
                      Text('$xp XP', style: const TextStyle(fontWeight: FontWeight.w900, color: Color(0xFF6D28D9))),
                    ],
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
