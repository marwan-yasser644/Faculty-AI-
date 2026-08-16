import 'package:flutter/material.dart';
import '../theme/app_colors.dart';
import '../theme/app_text.dart';

class NotificationsScreen extends StatefulWidget {
  const NotificationsScreen({super.key});
  @override
  State<NotificationsScreen> createState() => _NotificationsScreenState();
}

class _NotificationsScreenState extends State<NotificationsScreen> {
  // TODO: اربطها بتفضيلات المستخدم الحقيقية (تُحفظ عبر API)
  bool _attendanceReminders = true;
  bool _newAnnouncements = true;
  bool _sessionStarting = true;
  bool _generalUpdates = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.appBg,
      body: Column(
        children: [
          _SubPageHeader(title: 'الإشعارات'),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(16),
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
                      _ToggleRow(
                        icon: Icons.event_available_outlined,
                        title: 'تذكير بالحضور',
                        subtitle: 'تنبيه قبل بداية كل محاضرة',
                        value: _attendanceReminders,
                        onChanged: (v) => setState(() => _attendanceReminders = v),
                      ),
                      const Divider(height: 1, color: AppColors.border),
                      _ToggleRow(
                        icon: Icons.campaign_outlined,
                        title: 'إعلانات جديدة',
                        subtitle: 'عند إرسال المحاضر لرسالة جديدة',
                        value: _newAnnouncements,
                        onChanged: (v) => setState(() => _newAnnouncements = v),
                      ),
                      const Divider(height: 1, color: AppColors.border),
                      _ToggleRow(
                        icon: Icons.qr_code_scanner,
                        title: 'بدء جلسة الحضور',
                        subtitle: 'عند فتح جلسة تسجيل حضور لمقرراتك',
                        value: _sessionStarting,
                        onChanged: (v) => setState(() => _sessionStarting = v),
                      ),
                      const Divider(height: 1, color: AppColors.border),
                      _ToggleRow(
                        icon: Icons.info_outline,
                        title: 'تحديثات عامة',
                        subtitle: 'أخبار وتحديثات النظام',
                        value: _generalUpdates,
                        onChanged: (v) => setState(() => _generalUpdates = v),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ToggleRow extends StatelessWidget {
  final IconData icon;
  final String title, subtitle;
  final bool value;
  final ValueChanged<bool> onChanged;
  const _ToggleRow({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.value,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      child: Row(
        children: [
          Switch(
            value: value,
            onChanged: onChanged,
            activeColor: AppColors.accent,
          ),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(title,
                      style: AppText.cairo(
                          size: 14, weight: FontWeight.w700, color: AppColors.navy)),
                  const SizedBox(height: 2),
                  Text(subtitle,
                      style: AppText.cairo(size: 11, color: AppColors.muted)),
                ],
              ),
            ),
          ),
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
    );
  }
}

class _SubPageHeader extends StatelessWidget {
  final String title;
  const _SubPageHeader({required this.title});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      decoration: const BoxDecoration(gradient: AppColors.navyGradient),
      padding: const EdgeInsets.fromLTRB(12, 52, 20, 20),
      child: Directionality(
        textDirection: TextDirection.rtl,
        child: Row(
          children: [
            IconButton(
              onPressed: () => Navigator.of(context).pop(),
              icon: const Icon(Icons.arrow_forward_ios, size: 18, color: AppColors.white),
            ),
            const SizedBox(width: 4),
            Text(title,
                style: AppText.cairo(
                    size: 18, weight: FontWeight.w700, color: AppColors.white)),
          ],
        ),
      ),
    );
  }
}