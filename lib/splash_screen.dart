import 'package:flutter/material.dart';
import 'avatars.dart';
import 'main.dart';
import 'models.dart';

class SplashScreen extends StatefulWidget {
  final ProgressManager progress;
  const SplashScreen({super.key, required this.progress});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  double _opacity = 0.0;

  @override
  void initState() {
    super.initState();
    Future.delayed(const Duration(milliseconds: 80), () {
      if (mounted) setState(() => _opacity = 1.0);
    });
    Future.delayed(const Duration(milliseconds: 2200), () {
      if (!mounted) return;
      Navigator.pushReplacement(
        context,
        PageRouteBuilder(
          transitionDuration: const Duration(milliseconds: 450),
          pageBuilder: (_, __, ___) => AnimatedBuilder(
            animation: widget.progress,
            builder: (_, __) => widget.progress.isOnboarded
                ? HomeShell(progress: widget.progress)
                : OnboardingScreen(progress: widget.progress),
          ),
          transitionsBuilder: (_, anim, __, child) =>
              FadeTransition(opacity: anim, child: child),
        ),
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    final isLandscape =
        MediaQuery.of(context).orientation == Orientation.landscape;
    final assetPath = isLandscape
        ? 'assets/splash/splash_landscape.png'
        : 'assets/splash/splash_portrait.jpg';

    return Scaffold(
      backgroundColor: const Color(0xFF1E0A4E),
      body: AnimatedOpacity(
        duration: const Duration(milliseconds: 500),
        opacity: _opacity,
        child: SizedBox.expand(
          child: Image.asset(
            assetPath,
            fit: BoxFit.cover,
            errorBuilder: (_, __, ___) => const Center(
              child: Text(
                'BilsemGo',
                style: TextStyle(
                  fontSize: 36,
                  fontWeight: FontWeight.w900,
                  color: Colors.white,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
