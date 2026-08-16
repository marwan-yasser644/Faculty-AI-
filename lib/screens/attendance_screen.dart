import 'package:flutter/material.dart';
import 'dart:math' as math;
import '../theme/app_colors.dart';
import '../theme/app_text.dart';

class AttendanceScreen extends StatefulWidget {
  const AttendanceScreen({super.key});
  @override
  State<AttendanceScreen> createState() => _AttendanceScreenState();
}

class _AttendanceScreenState extends State<AttendanceScreen> {
  String _filter = 'كل المقررات';
  static const _filters = ['كل المقررات', 'هذا الشهر', 'آخر 30 يوم', 'حسب المقرر'];

  static const _records = [
    (course: 'علوم البيانات',    code: 'DS201', date: '15 أغسطس 2026', time: '10:00 ص', present: true),
    (course: 'الشبكات العصبية', code: 'NN302', date: '14 أغسطس 2026', time: '12:30 م', present: true),
    (course: 'تعلم الآلة',       code: 'ML101', date: '13 أغسطس 2026', time: '2:30 م',  present: false),
    (course: 'علوم البيانات',    code: 'DS201', date: '12 أغسطس 2026', time: '10:00 ص', present: true),
    (course: 'الشبكات العصبية', code: 'NN302', date: '11 أغسطس 2026', time: '12:30 م', present: true),
    (course: 'تعلم الآلة',       code: 'ML101', date: '10 أغسطس 2026', time: '2:30 م',  present: true),
    (course: 'علوم البيانات',    code: 'DS201', date: '9 أغسطس 2026',  time: '10:00 ص', present: false),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.appBg,
      body: Column(
        children: [
          // Header
          Container(
            decoration: const BoxDecoration(gradient: AppColors.navyGradient),
            padding: const EdgeInsets.fromLTRB(20, 56, 20, 24),
            child: Directionality(
              textDirection: TextDirection.rtl,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text('سجل الحضور',
                      style: AppText.cairo(size: 20,
                          weight: FontWeight.w700, color: AppColors.white)),
                  const SizedBox(height: 20),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      // Stats
                      Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        _StatRow('إجمالي الحصص', '26', AppColors.light),
                        const SizedBox(height: 8),
                        _StatRow('حاضر', '24', AppColors.success),
                        const SizedBox(height: 8),
                        _StatRow('غائب', '2', AppColors.danger),
                      ]),
                      // Ring
                      CustomPaint(
                        size: const Size(110, 110),
                        painter: _RingPainter(0.92),
                        child: SizedBox(
                          width: 110, height: 110,
                          child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                            Text('92%', style: AppText.sora(size: 22, weight: FontWeight.w800, color: AppColors.white)),
                            Text('نسبة الحضور', style: AppText.cairo(size: 9, color: Colors.white60)),
                          ]),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),

          // Filters
          SizedBox(
            height: 52,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
              itemCount: _filters.length,
              separatorBuilder: (_, __) => const SizedBox(width: 8),
              itemBuilder: (_, i) {
                final f = _filters[i];
                final isActive = _filter == f;
                return GestureDetector(
                  onTap: () => setState(() => _filter = f),
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                    decoration: BoxDecoration(
                      color: isActive ? AppColors.accent : AppColors.white,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(
                          color: isActive ? AppColors.accent : AppColors.border,
                          width: 1.5),
                    ),
                    child: Text(f,
                        style: AppText.cairo(size: 12, weight: FontWeight.w600,
                            color: isActive ? AppColors.white : AppColors.muted)),
                  ),
                );
              },
            ),
          ),

          // List
          Expanded(
            child: ListView.separated(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
              itemCount: _records.length,
              separatorBuilder: (_, __) => const SizedBox(height: 8),
              itemBuilder: (_, i) {
                final r = _records[i];
                return Directionality(
                  textDirection: TextDirection.rtl,
                  child: Container(
                    decoration: BoxDecoration(
                      color: AppColors.white,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: const Color(0xFFF1F5F9), width: 1.5),
                    ),
                    padding: const EdgeInsets.all(14),
                    child: Row(
                      children: [
                        // Status icon
                        Container(
                          width: 36, height: 36,
                          decoration: BoxDecoration(
                            color: r.present
                                ? AppColors.success.withOpacity(0.1)
                                : AppColors.danger.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Icon(
                            r.present ? Icons.check : Icons.close,
                            color: r.present ? AppColors.success : AppColors.danger,
                            size: 18,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
                            Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
                                decoration: BoxDecoration(
                                  color: (r.present ? AppColors.success : AppColors.danger).withOpacity(0.1),
                                  borderRadius: BorderRadius.circular(20),
                                ),
                                child: Text(r.present ? 'حاضر' : 'غائب',
                                    style: AppText.cairo(size: 11, weight: FontWeight.w600,
                                        color: r.present ? AppColors.success : AppColors.danger)),
                              ),
                              Text(r.course,
                                  style: AppText.cairo(size: 14, weight: FontWeight.w700, color: AppColors.navy)),
                            ]),
                            const SizedBox(height: 2),
                            Text(r.code,
                                style: AppText.mono(size: 11, color: AppColors.muted),
                                textDirection: TextDirection.ltr),
                            const SizedBox(height: 4),
                            Text('${r.date} · ${r.time}',
                                style: AppText.cairo(size: 11, color: Colors.grey.shade400)),
                          ]),
                        ),
                      ],
                    ),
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

class _StatRow extends StatelessWidget {
  final String label, val;
  final Color color;
  const _StatRow(this.label, this.val, this.color);
  @override
  Widget build(BuildContext context) => Row(children: [
        Container(width: 8, height: 8,
            decoration: BoxDecoration(shape: BoxShape.circle, color: color)),
        const SizedBox(width: 8),
        Text(label, style: AppText.cairo(size: 11, color: Colors.white60)),
        const SizedBox(width: 8),
        Text(val, style: AppText.sora(size: 13, weight: FontWeight.w700, color: AppColors.white)),
      ]);
}

class _RingPainter extends CustomPainter {
  final double progress;
  const _RingPainter(this.progress);

  @override
  void paint(Canvas canvas, Size size) {
    final cx = size.width / 2, cy = size.height / 2, r = (size.width - 16) / 2;
    final bg = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 10
      ..color = Colors.white24;
    final fg = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 10
      ..strokeCap = StrokeCap.round
      ..color = AppColors.accent;
    canvas.drawCircle(Offset(cx, cy), r, bg);
    canvas.drawArc(
      Rect.fromCircle(center: Offset(cx, cy), radius: r),
      -math.pi / 2,
      2 * math.pi * progress,
      false, fg,
    );
  }

  @override
  bool shouldRepaint(_) => false;
}