import 'package:flutter/material.dart';
import '../theme/app_colors.dart';
import '../theme/app_text.dart';

class AnnouncementsScreen extends StatelessWidget {
  const AnnouncementsScreen({super.key});

  static const _items = [
    (
      lecturer: 'د. أحمد محمد',
      course: 'DS201',
      allCourses: false,
      message: 'مفيش محاضرة اليوم بسبب ظرف طارئ، هنعوضها الأسبوع الجاي.',
      time: 'منذ ساعتين',
    ),
    (
      lecturer: 'د. سارة علي',
      course: '',
      allCourses: true,
      message: 'يرجى إحضار اللابتوب في محاضرة الغد، هنعمل تطبيق عملي.',
      time: 'أمس',
    ),
    (
      lecturer: 'د. ياسر خالد',
      course: 'ML101',
      allCourses: false,
      message: 'تم رفع ملزمة المحاضرة على المنصة، راجعوها قبل الامتحان.',
      time: 'منذ يومين',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.appBg,
      body: Column(
        children: [
          // ── Header ──────────────────────────────────────
          Container(
            width: double.infinity,
            decoration: const BoxDecoration(gradient: AppColors.navyGradient),
            padding: const EdgeInsets.fromLTRB(20, 56, 20, 24),
            child: Directionality(
              textDirection: TextDirection.rtl,
              child: Text('الإعلانات',
                  style: AppText.cairo(
                      size: 20, weight: FontWeight.w700, color: AppColors.white)),
            ),
          ),

          // ── List ────────────────────────────────────────
          Expanded(
            child: _items.isEmpty
                ? const _EmptyState()
                : ListView.separated(
                    padding: const EdgeInsets.all(16),
                    itemCount: _items.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 10),
                    itemBuilder: (_, i) => _AnnouncementCard(_items[i]),
                  ),
          ),
        ],
      ),
    );
  }
}

class _AnnouncementCard extends StatelessWidget {
  final ({
    String lecturer,
    String course,
    bool allCourses,
    String message,
    String time,
  }) a;
  const _AnnouncementCard(this.a);

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Container(
        decoration: BoxDecoration(
          color: AppColors.white,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: const Color(0xFFF1F5F9), width: 1.5),
          boxShadow: [
            BoxShadow(color: Colors.black.withOpacity(0.03), blurRadius: 8),
          ],
        ),
        padding: const EdgeInsets.all(14),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Avatar
            Container(
              width: 38,
              height: 38,
              decoration: const BoxDecoration(
                gradient: AppColors.navyGradient,
                shape: BoxShape.circle,
              ),
              alignment: Alignment.center,
              child: const Icon(Icons.chat_bubble_outline,
                  color: AppColors.white, size: 16),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      _Pill(
                        a.allCourses ? 'كل طلابي' : a.course,
                        a.allCourses ? AppColors.muted : AppColors.accent,
                      ),
                      Text(a.lecturer,
                          style: AppText.cairo(
                              size: 13,
                              weight: FontWeight.w700,
                              color: AppColors.navy)),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(a.message,
                      textAlign: TextAlign.right,
                      style: AppText.cairo(size: 13, color: AppColors.ink, height: 1.6)),
                  const SizedBox(height: 8),
                  Text(a.time,
                      style: AppText.cairo(size: 10, color: AppColors.muted)),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Pill extends StatelessWidget {
  final String label;
  final Color color;
  const _Pill(this.label, this.color);
  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
        decoration: BoxDecoration(
          color: color.withOpacity(0.1),
          borderRadius: BorderRadius.circular(20),
        ),
        child: Text(label,
            style: AppText.cairo(
                size: 10, weight: FontWeight.w600, color: color)),
      );
}

class _EmptyState extends StatelessWidget {
  const _EmptyState();
  @override
  Widget build(BuildContext context) => Center(
        child: Directionality(
          textDirection: TextDirection.rtl,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.notifications_off_outlined,
                  size: 48, color: AppColors.muted.withOpacity(0.4)),
              const SizedBox(height: 12),
              Text('لا توجد إعلانات حتى الآن',
                  style: AppText.cairo(size: 13, color: AppColors.muted)),
            ],
          ),
        ),
      );
}