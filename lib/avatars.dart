import 'package:flutter/material.dart';
import 'models.dart';

class AvatarMeta {
  final String label;
  final List<Color> bgColors;
  final IconData icon;
  final Color iconColor;

  const AvatarMeta({
    required this.label,
    required this.bgColors,
    required this.icon,
    required this.iconColor,
  });
}

const kStyledAvatars = [
  AvatarMeta(label: 'Kaşif', bgColors: [Color(0xFF8B5CF6), Color(0xFF5B21B6)], icon: Icons.explore_rounded, iconColor: Colors.white),
  AvatarMeta(label: 'Astronot', bgColors: [Color(0xFF38BDF8), Color(0xFF1D4ED8)], icon: Icons.rocket_launch_rounded, iconColor: Colors.white),
  AvatarMeta(label: 'Bilge', bgColors: [Color(0xFFF59E0B), Color(0xFFB45309)], icon: Icons.auto_awesome_rounded, iconColor: Colors.white),
  AvatarMeta(label: 'Pilot', bgColors: [Color(0xFF34D399), Color(0xFF047857)], icon: Icons.airplanemode_active_rounded, iconColor: Colors.white),
  AvatarMeta(label: 'Ressam', bgColors: [Color(0xFFF472B6), Color(0xFFBE185D)], icon: Icons.palette_rounded, iconColor: Colors.white),
  AvatarMeta(label: 'Mucit', bgColors: [Color(0xFFA78BFA), Color(0xFF4C1D95)], icon: Icons.lightbulb_rounded, iconColor: Color(0xFFFEF08A)),
  AvatarMeta(label: 'Kaptan', bgColors: [Color(0xFF60A5FA), Color(0xFF1E40AF)], icon: Icons.shield_rounded, iconColor: Colors.white),
  AvatarMeta(label: 'Şampiyon', bgColors: [Color(0xFFFB923C), Color(0xFFC2410C)], icon: Icons.emoji_events_rounded, iconColor: Color(0xFFFEF08A)),
];

class StyledAvatar extends StatelessWidget {
  final int index;
  final double size;
  final bool selected;

  const StyledAvatar({
    super.key,
    required this.index,
    this.size = 52,
    this.selected = false,
  });

  @override
  Widget build(BuildContext context) {
    final meta = kStyledAvatars[index % kStyledAvatars.length];
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: LinearGradient(
          colors: meta.bgColors,
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        border: Border.all(
          color: selected ? const Color(0xFFFACC15) : Colors.white,
          width: selected ? 4 : 2.5,
        ),
        boxShadow: [
          BoxShadow(
            color: meta.bgColors.last.withValues(alpha: 0.35),
            blurRadius: 8,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Icon(meta.icon, color: meta.iconColor, size: size * 0.54),
    );
  }
}

class OnboardingScreen extends StatefulWidget {
  final ProgressManager progress;
  const OnboardingScreen({super.key, required this.progress});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final TextEditingController _nameCtrl = TextEditingController();
  int _selectedIdx = 0;

  @override
  void initState() {
    super.initState();
    _nameCtrl.text = widget.progress.userName == 'Kaşif' ? '' : widget.progress.userName;
    _selectedIdx = widget.progress.avatarIndex;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFFFBF0),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(24),
          children: [
            const SizedBox(height: 20),
            Center(child: StyledAvatar(index: _selectedIdx, size: 96, selected: true)),
            const SizedBox(height: 16),
            const Text(
              'BilsemGo’ya Hoş Geldin!',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 26, fontWeight: FontWeight.w900, color: Color(0xFF3B0764)),
            ),
            const SizedBox(height: 6),
            const Text(
              'Adını yaz ve sana en yakışan avatarı seç.',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 14, color: Color(0xFF64748B), fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 22),
            TextField(
              controller: _nameCtrl,
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
              decoration: InputDecoration(
                hintText: 'Örn: Defne',
                filled: true,
                fillColor: Colors.white,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(18),
                  borderSide: const BorderSide(color: Color(0xFFD8B4FE), width: 2),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(18),
                  borderSide: const BorderSide(color: Color(0xFFD8B4FE), width: 2),
                ),
              ),
            ),
            const SizedBox(height: 22),
            const Text(
              'Avatarını Seç',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.w900, color: Color(0xFF3B0764)),
            ),
            const SizedBox(height: 12),
            GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 4,
                mainAxisSpacing: 14,
                crossAxisSpacing: 10,
                childAspectRatio: 0.85,
              ),
              itemCount: kStyledAvatars.length,
              itemBuilder: (_, i) => GestureDetector(
                onTap: () => setState(() => _selectedIdx = i),
                child: Column(
                  children: [
                    StyledAvatar(index: i, size: 58, selected: _selectedIdx == i),
                    const SizedBox(height: 4),
                    Text(
                      kStyledAvatars[i].label,
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: _selectedIdx == i ? FontWeight.w900 : FontWeight.w600,
                        color: const Color(0xFF334155),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 26),
            SizedBox(
              height: 56,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF7C3AED),
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
                ),
                onPressed: () {
                  widget.progress.completeOnboarding(_nameCtrl.text, _selectedIdx);
                },
                child: const Text('Kaydet ve Başla 🚀', style: TextStyle(fontSize: 17, fontWeight: FontWeight.w900)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
