import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../theme/app_colors.dart';
import 'login_screen.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _ctrl;
  late Animation<double> _progress;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 2500));
    _progress =
        CurvedAnimation(parent: _ctrl, curve: Curves.easeInOut);
    _ctrl.forward();

    Future.delayed(const Duration(milliseconds: 2800), () {
      if (!mounted) return;
      Navigator.of(context).pushReplacement(
          MaterialPageRoute(builder: (_) => const LoginScreen()));
    });
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(gradient: AppColors.splashGradient),
        child: Stack(
          children: [
            // Decorative circles
            Positioned(
              top: -120, right: -120,
              child: _Circle(size: 340, color: Colors.blue.withOpacity(0.12)),
            ),
            Positioned(
              bottom: -80, left: -80,
              child: _Circle(size: 260, color: AppColors.gold.withOpacity(0.08)),
            ),
            SafeArea(
              child: Column(
                children: [
                  const Spacer(),
                  // Logos row
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      _LogoBox(asset: 'assets/images/ksu_logo.png'),
                      const SizedBox(width: 4),
                      Container(width: 1.5, height: 48, color: Colors.white24),
                      const SizedBox(width: 4),
                      _LogoBox(asset: 'assets/images/ai_logo.png'),
                    ],
                  ),
                  const SizedBox(height: 20),
                  Text('KAFRELSHEIKH UNIVERSITY',
                      style: GoogleFonts.sora(
                          fontSize: 11, color: Colors.white60, letterSpacing: 2)),
                  const SizedBox(height: 4),
                  Text('FACULTY OF ARTIFICIAL INTELLIGENCE',
                      style: GoogleFonts.sora(
                          fontSize: 9, color: Colors.white38, letterSpacing: 1.5)),
                  const SizedBox(height: 20),
                  Container(
                      width: 48, height: 2,
                      decoration: BoxDecoration(
                          color: AppColors.gold,
                          borderRadius: BorderRadius.circular(2))),
                  const SizedBox(height: 24),
                  Text('نظام الحضور الذكي',
                      textDirection: TextDirection.rtl,
                      style: GoogleFonts.cairo(
                          fontSize: 28, fontWeight: FontWeight.w700,
                          color: Colors.white)),
                  const SizedBox(height: 8),
                  Text('KSU Smart Attendance',
                      style: GoogleFonts.sora(
                          fontSize: 16, fontWeight: FontWeight.w500,
                          color: Colors.white70, letterSpacing: 0.5)),
                  const Spacer(),
                  // Progress
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 48),
                    child: Column(
                      children: [
                        AnimatedBuilder(
                          animation: _progress,
                          builder: (_, __) => ClipRRect(
                            borderRadius: BorderRadius.circular(2),
                            child: LinearProgressIndicator(
                              value: _progress.value,
                              backgroundColor: Colors.white12,
                              valueColor:
                                  const AlwaysStoppedAnimation(AppColors.gold),
                              minHeight: 2,
                            ),
                          ),
                        ),
                        const SizedBox(height: 12),
                        Text('جارٍ التحميل...',
                            textDirection: TextDirection.rtl,
                            style: GoogleFonts.cairo(
                                fontSize: 11, color: Colors.white38)),
                      ],
                    ),
                  ),
                  const SizedBox(height: 48),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Circle extends StatelessWidget {
  final double size;
  final Color color;
  const _Circle({required this.size, required this.color});
  @override
  Widget build(BuildContext context) =>
      Container(width: size, height: size,
          decoration: BoxDecoration(shape: BoxShape.circle, color: color));
}

class _LogoBox extends StatelessWidget {
  final String asset;
  const _LogoBox({required this.asset});
  @override
  Widget build(BuildContext context) => Container(
        width: 80, height: 80,
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: Colors.white12,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: Colors.white24, width: 1.5),
        ),
        child: Image.asset(asset, fit: BoxFit.contain),
      );
}