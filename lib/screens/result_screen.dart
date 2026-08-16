import 'package:flutter/material.dart';
import '../theme/app_colors.dart';
import '../theme/app_text.dart';
import '../core/main_screen.dart';
import 'qr_scanner_screen.dart';

enum ResultType { success, duplicate, expired, invalid }

class ResultScreen extends StatelessWidget {
  final ResultType type;
  const ResultScreen({super.key, required this.type});

  @override
  Widget build(BuildContext context) {
    final cfg = _cfg[type]!;
    return Scaffold(
      backgroundColor: AppColors.appBg,
      body: Directionality(
        textDirection: TextDirection.rtl,
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Column(
              children: [
                // Card
                Container(
                  width: double.infinity,
                  decoration: BoxDecoration(
                    color: AppColors.white,
                    borderRadius: BorderRadius.circular(24),
                    boxShadow: [BoxShadow(
                        color: Colors.black.withOpacity(0.08),
                        blurRadius: 32, offset: const Offset(0, 8))],
                  ),
                  padding: const EdgeInsets.all(28),
                  child: Column(
                    children: [
                      // Icon
                      _icon(type),
                      const SizedBox(height: 20),
                      // Title
                      Text(cfg.title,
                          textAlign: TextAlign.center,
                          style: AppText.cairo(size: 18,
                              weight: FontWeight.w700, color: AppColors.ink)),
                      // Sub
                      if (cfg.sub.isNotEmpty) ...[
                        const SizedBox(height: 10),
                        Text(cfg.sub,
                            textAlign: TextAlign.center,
                            style: AppText.cairo(size: 13, color: AppColors.muted)),
                      ],
                      // Course info for success / duplicate
                      if (cfg.showCourse) ...[
                        const SizedBox(height: 20),
                        _CourseInfo(accentColor: cfg.color),
                      ],
                      const SizedBox(height: 24),
                      // Button
                      SizedBox(
                        width: double.infinity, height: 52,
                        child: ElevatedButton(
                          onPressed: () {
                            if (type == ResultType.invalid) {
                              Navigator.of(context).pushReplacement(
                                  MaterialPageRoute(builder: (_) => const QRScannerScreen()));
                            } else {
                              Navigator.of(context).pushAndRemoveUntil(
                                  MaterialPageRoute(builder: (_) => const MainScreen()),
                                  (_) => false);
                            }
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: cfg.btnColor,
                            shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12)),
                            elevation: 0,
                          ),
                          child: Text(cfg.btn,
                              style: AppText.cairo(size: 16,
                                  weight: FontWeight.w700, color: AppColors.white)),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  static Widget _icon(ResultType t) {
    switch (t) {
      case ResultType.success:
        return Container(
          width: 80, height: 80,
          decoration: BoxDecoration(shape: BoxShape.circle, color: AppColors.success),
          child: const Icon(Icons.check, color: Colors.white, size: 40),
        );
      case ResultType.duplicate:
        return Container(
          width: 80, height: 80,
          decoration: BoxDecoration(shape: BoxShape.circle, color: AppColors.gold),
          child: const Icon(Icons.warning_amber_rounded, color: Colors.white, size: 40),
        );
      case ResultType.expired:
      case ResultType.invalid:
        return Container(
          width: 80, height: 80,
          decoration: BoxDecoration(shape: BoxShape.circle, color: AppColors.danger),
          child: Icon(
            t == ResultType.expired ? Icons.timer_off_outlined : Icons.close,
            color: Colors.white, size: 40),
        );
    }
  }

  static final _cfg = {
    ResultType.success: (
      title: 'تم تسجيل حضورك بنجاح',
      sub: '',
      btn: 'تم',
      btnColor: AppColors.success,
      color: AppColors.success,
      showCourse: true,
    ),
    ResultType.duplicate: (
      title: 'تم تسجيل حضورك مسبقًا لهذه المحاضرة',
      sub: 'لقد تم تسجيل حضورك بالفعل.',
      btn: 'العودة',
      btnColor: AppColors.navy,
      color: AppColors.gold,
      showCourse: true,
    ),
    ResultType.expired: (
      title: 'انتهت صلاحية جلسة الحضور',
      sub: 'يرجى التواصل مع المحاضر إذا كنت تعتقد أن هذا حدث بالخطأ.',
      btn: 'العودة',
      btnColor: AppColors.navy,
      color: AppColors.danger,
      showCourse: false,
    ),
    ResultType.invalid: (
      title: 'رمز QR غير صالح',
      sub: 'تأكد من استخدام رمز الحضور الخاص بالمحاضرة الحالية.',
      btn: 'إعادة المحاولة',
      btnColor: AppColors.navy,
      color: AppColors.danger,
      showCourse: false,
    ),
  };
}

class _CourseInfo extends StatelessWidget {
  final Color accentColor;
  const _CourseInfo({required this.accentColor});

  static const _rows = [
    ('المقرر', 'علوم البيانات', false),
    ('الكود',  'DS201',         true),
    ('التاريخ','15 أغسطس 2026', false),
    ('الوقت',  '10:42 ص',       true),
    ('المحاضر','د. أحمد محمد',  false),
  ];

  @override
  Widget build(BuildContext context) => Container(
        width: double.infinity,
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: accentColor.withOpacity(0.06),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: accentColor.withOpacity(0.2)),
        ),
        child: Column(
          children: _rows.map((r) => Padding(
            padding: const EdgeInsets.symmetric(vertical: 4),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(r.$2,
                    style: r.$3
                        ? AppText.mono(size: 12, color: AppColors.ink)
                        : AppText.cairo(size: 12,
                            weight: FontWeight.w600, color: AppColors.ink)),
                Text(r.$1,
                    style: AppText.cairo(size: 12, color: AppColors.muted)),
              ],
            ),
          )).toList(),
        ),
      );
}