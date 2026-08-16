import 'package:flutter/material.dart';
import '../theme/app_colors.dart';
import '../theme/app_text.dart';
import 'login_screen.dart';
import 'change_password_screen.dart';
import 'language_screen.dart';
import 'notifications_screen.dart';
import 'help_screen.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  // TODO: استبدلها ببيانات الطالب الحقيقية بعد تسجيل الدخول
  static const _name = 'مروان ياسر';
  static const _studentId = '2023010456';
  static const _level = 'المستوى ٣';
  static const _department = 'الذكاء الاصطناعي';
  static const _section = 'شعبة A';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.appBg,
      body: SingleChildScrollView(
        child: Column(
          children: [
            // ── Header ────────────────────────────────────
            Container(
              width: double.infinity,
              decoration: const BoxDecoration(gradient: AppColors.navyGradient),
              padding: const EdgeInsets.fromLTRB(20, 56, 20, 32),
              child: Directionality(
                textDirection: TextDirection.rtl,
                child: Column(
                  children: [
                    Container(
                      width: 84,
                      height: 84,
                      decoration: BoxDecoration(
                        gradient: AppColors.goldGradient,
                        shape: BoxShape.circle,
                        boxShadow: [
                          BoxShadow(
                              color: AppColors.gold.withOpacity(0.4),
                              blurRadius: 16),
                        ],
                      ),
                      alignment: Alignment.center,
                      child: Text('م',
                          style: AppText.cairo(
                              size: 32,
                              weight: FontWeight.w700,
                              color: AppColors.navy)),
                    ),
                    const SizedBox(height: 12),
                    Text(_name,
                        style: AppText.cairo(
                            size: 18, weight: FontWeight.w700, color: AppColors.white)),
                    const SizedBox(height: 4),
                    Text(_studentId,
                        style: AppText.mono(size: 12, color: Colors.white60),
                        textDirection: TextDirection.ltr),
                  ],
                ),
              ),
            ),

            // ── Info card ───────────────────────────────────
            Transform.translate(
              offset: const Offset(0, -20),
              child: Container(
                margin: const EdgeInsets.symmetric(horizontal: 16),
                decoration: BoxDecoration(
                  color: AppColors.white,
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: [
                    BoxShadow(
                        color: Colors.black.withOpacity(0.06), blurRadius: 12),
                  ],
                ),
                padding: const EdgeInsets.symmetric(vertical: 6),
                child: Directionality(
                  textDirection: TextDirection.rtl,
                  child: Column(
                    children: [
                      _InfoRow(Icons.school_outlined, 'المستوى الدراسي', _level),
                      const Divider(height: 1, color: AppColors.border),
                      _InfoRow(Icons.apartment_outlined, 'القسم', _department),
                      const Divider(height: 1, color: AppColors.border),
                      _InfoRow(Icons.groups_outlined, 'الشعبة', _section),
                    ],
                  ),
                ),
              ),
            ),

            const SizedBox(height: 10),

            // ── Menu ────────────────────────────────────────
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Directionality(
                textDirection: TextDirection.rtl,
                child: Container(
                  decoration: BoxDecoration(
                    color: AppColors.white,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: const Color(0xFFF1F5F9), width: 1.5),
                  ),
                  child: Column(
                    children: [
                      _MenuTile(
                        icon: Icons.lock_outline,
                        label: 'تغيير كلمة المرور',
                        onTap: () => Navigator.push(context,
                            MaterialPageRoute(builder: (_) => const ChangePasswordScreen())),
                      ),
                      const Divider(height: 1, color: AppColors.border),
                      _MenuTile(
                        icon: Icons.language_outlined,
                        label: 'اللغة',
                        onTap: () => Navigator.push(context,
                            MaterialPageRoute(builder: (_) => const LanguageScreen())),
                      ),
                      const Divider(height: 1, color: AppColors.border),
                      _MenuTile(
                        icon: Icons.notifications_none,
                        label: 'الإشعارات',
                        onTap: () => Navigator.push(context,
                            MaterialPageRoute(builder: (_) => const NotificationsScreen())),
                      ),
                      const Divider(height: 1, color: AppColors.border),
                      _MenuTile(
                        icon: Icons.help_outline,
                        label: 'المساعدة',
                        onTap: () => Navigator.push(context,
                            MaterialPageRoute(builder: (_) => const HelpScreen())),
                      ),
                    ],
                  ),
                ),
              ),
            ),

            const SizedBox(height: 16),

            // ── Logout ──────────────────────────────────────
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: SizedBox(
                width: double.infinity,
                height: 50,
                child: OutlinedButton.icon(
                  onPressed: () => Navigator.of(context).pushAndRemoveUntil(
                      MaterialPageRoute(builder: (_) => const LoginScreen()),
                      (_) => false),
                  icon: const Icon(Icons.logout, size: 18, color: AppColors.danger),
                  label: Text('تسجيل الخروج',
                      style: AppText.cairo(
                          size: 14, weight: FontWeight.w700, color: AppColors.danger)),
                  style: OutlinedButton.styleFrom(
                    side: const BorderSide(color: AppColors.danger, width: 1.5),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12)),
                  ),
                ),
              ),
            ),

            const SizedBox(height: 100),
          ],
        ),
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  final IconData icon;
  final String label, value;
  const _InfoRow(this.icon, this.label, this.value);

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(value,
                style: AppText.cairo(
                    size: 13, weight: FontWeight.w700, color: AppColors.navy)),
            Row(children: [
              Text(label, style: AppText.cairo(size: 12, color: AppColors.muted)),
              const SizedBox(width: 8),
              Icon(icon, size: 16, color: AppColors.muted),
            ]),
          ],
        ),
      );
}

class _MenuTile extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;
  const _MenuTile({required this.icon, required this.label, required this.onTap});

  @override
  Widget build(BuildContext context) => InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Icon(Icons.chevron_left, size: 18, color: AppColors.muted),
              Expanded(
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    Text(label,
                        style: AppText.cairo(
                            size: 14, weight: FontWeight.w600, color: AppColors.ink)),
                    const SizedBox(width: 12),
                    Container(
                      width: 34,
                      height: 34,
                      decoration: BoxDecoration(
                        color: AppColors.light,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      alignment: Alignment.center,
                      child: Icon(icon, size: 17, color: AppColors.accent),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      );
}