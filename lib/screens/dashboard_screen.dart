import 'package:flutter/material.dart';
import '../theme/app_colors.dart';
import '../theme/app_text.dart';
import 'qr_scanner_screen.dart';

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key});

  static const _courses = [
    (name: 'علوم البيانات',    code: 'DS201', time: '10:00 – 12:00', room: 'قاعة 204', prof: 'د. أحمد محمد',  status: 'active'),
    (name: 'الشبكات العصبية', code: 'NN302', time: '12:30 – 2:00',  room: 'قاعة 108', prof: 'د. سارة علي',   status: 'upcoming'),
    (name: 'تعلم الآلة',       code: 'ML101', time: '2:30 – 4:00',   room: 'معمل 3',    prof: 'د. ياسر خالد', status: 'upcoming'),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.appBg,
      body: Stack(
        children: [
          CustomScrollView(
            slivers: [
              SliverToBoxAdapter(child: _buildHeader()),
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
                sliver: SliverGrid(
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2, crossAxisSpacing: 10,
                    mainAxisSpacing: 10, childAspectRatio: 1.7,
                  ),
                  delegate: SliverChildListDelegate([
                    _StatCard('92%',       'نسبة الحضور',    gradient: AppColors.navyGradient, tc: AppColors.white),
                    _StatCard('24',        'الحصص الحاضرة',  gradient: AppColors.goldGradient, tc: AppColors.navy),
                    _StatCard('2',         'الغياب',          color: AppColors.white,           tc: AppColors.navy),
                    _StatCard('المستوى ٣', 'المستوى الحالي', color: AppColors.light,           tc: AppColors.navy),
                  ]),
                ),
              ),
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(16, 20, 16, 110),
                sliver: SliverToBoxAdapter(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          TextButton(onPressed: () {},
                              child: Text('عرض الكل',
                                  style: AppText.cairo(size: 12, color: AppColors.accent))),
                          Text('جدول اليوم',
                              style: AppText.cairo(size: 16,
                                  weight: FontWeight.w700, color: AppColors.navy)),
                        ],
                      ),
                      const SizedBox(height: 8),
                      ..._courses.map((c) => Padding(
                            padding: const EdgeInsets.only(bottom: 10),
                            child: _CourseCard(c),
                          )),
                    ],
                  ),
                ),
              ),
            ],
          ),

          // QR FAB button
          Positioned(
            bottom: 80, left: 16, right: 16,
            child: GestureDetector(
              onTap: () => Navigator.push(context,
                  MaterialPageRoute(builder: (_) => const QRScannerScreen())),
              child: Container(
                height: 58,
                decoration: BoxDecoration(
                  gradient: AppColors.goldGradient,
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: [BoxShadow(
                      color: AppColors.gold.withOpacity(0.4),
                      blurRadius: 20, offset: const Offset(0, 6))],
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(Icons.qr_code_scanner, color: AppColors.navy, size: 24),
                    const SizedBox(width: 10),
                    Text('مسح رمز الحضور',
                        style: AppText.cairo(size: 16,
                            weight: FontWeight.w700, color: AppColors.navy)),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHeader() {
    return Container(
      decoration: const BoxDecoration(gradient: AppColors.navyGradient),
      padding: const EdgeInsets.fromLTRB(20, 56, 20, 24),
      child: Directionality(
        textDirection: TextDirection.rtl,
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            // Bell
            Container(
              width: 40, height: 40,
              decoration: BoxDecoration(
                color: Colors.white12,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.white24),
              ),
              child: Stack(
                alignment: Alignment.center,
                children: [
                  const Icon(Icons.notifications_none,
                      color: AppColors.white, size: 20),
                  Positioned(
                    top: 8, right: 8,
                    child: Container(
                      width: 8, height: 8,
                      decoration: BoxDecoration(
                        color: AppColors.gold, shape: BoxShape.circle,
                        border: Border.all(color: AppColors.navy2, width: 1.5),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            // Name + avatar
            Row(children: [
              Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
                Text('مرحبًا بك 👋',
                    style: AppText.cairo(size: 11, color: Colors.white60)),
                Text('مروان ياسر',
                    style: AppText.cairo(size: 15,
                        weight: FontWeight.w700, color: AppColors.white)),
              ]),
              const SizedBox(width: 12),
              Container(
                width: 44, height: 44,
                decoration: BoxDecoration(
                  gradient: AppColors.goldGradient, shape: BoxShape.circle,
                  boxShadow: [BoxShadow(
                      color: AppColors.gold.withOpacity(0.4), blurRadius: 8)],
                ),
                alignment: Alignment.center,
                child: Text('م',
                    style: AppText.cairo(size: 18,
                        weight: FontWeight.w700, color: AppColors.navy)),
              ),
            ]),
          ],
        ),
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  final String value, label;
  final Gradient? gradient;
  final Color? color;
  final Color tc;
  const _StatCard(this.value, this.label,
      {this.gradient, this.color, required this.tc});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        gradient: gradient,
        color: color,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [BoxShadow(
            color: Colors.black.withOpacity(0.06), blurRadius: 8)],
      ),
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.end,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(value,
              style: AppText.sora(size: 22, weight: FontWeight.w800, color: tc)),
          const SizedBox(height: 4),
          Text(label,
              style: AppText.cairo(size: 11, weight: FontWeight.w600,
                  color: tc.withOpacity(0.8))),
        ],
      ),
    );
  }
}

class _CourseCard extends StatelessWidget {
  final ({String name, String code, String time, String room, String prof, String status}) c;
  const _CourseCard(this.c);

  @override
  Widget build(BuildContext context) {
    final isActive = c.status == 'active';
    final statusColor = isActive ? AppColors.success : AppColors.accent;
    final statusLabel = isActive ? 'جارية' : 'قادمة';

    return Directionality(
      textDirection: TextDirection.rtl,
      child: Container(
        decoration: BoxDecoration(
          color: AppColors.white,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
              color: isActive
                  ? AppColors.accent.withOpacity(0.25)
                  : const Color(0xFFF1F5F9),
              width: 1.5),
          boxShadow: [
            BoxShadow(
                color: Colors.black.withOpacity(isActive ? 0.08 : 0.03),
                blurRadius: 8)
          ],
        ),
        padding: const EdgeInsets.all(14),
        child: Row(
          children: [
            Container(
              width: 4, height: 70,
              decoration: BoxDecoration(
                color: isActive ? AppColors.accent : AppColors.border,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      _Pill(statusLabel, statusColor),
                      Text(c.name,
                          style: AppText.cairo(size: 14,
                              weight: FontWeight.w700, color: AppColors.navy)),
                    ],
                  ),
                  const SizedBox(height: 2),
                  Text(c.code,
                      style: AppText.mono(size: 11, color: AppColors.muted),
                      textDirection: TextDirection.ltr),
                  const SizedBox(height: 6),
                  _Row(Icons.access_time_outlined, c.time),
                  const SizedBox(height: 2),
                  _Row(Icons.room_outlined, c.room),
                  const SizedBox(height: 2),
                  _Row(Icons.person_outline, c.prof),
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
            style: AppText.cairo(size: 10,
                weight: FontWeight.w600, color: color)),
      );
}

class _Row extends StatelessWidget {
  final IconData icon;
  final String text;
  const _Row(this.icon, this.text);
  @override
  Widget build(BuildContext context) => Row(
        mainAxisAlignment: MainAxisAlignment.end,
        children: [
          Text(text, style: AppText.cairo(size: 11, color: AppColors.muted)),
          const SizedBox(width: 4),
          Icon(icon, size: 12, color: AppColors.muted),
        ],
      );
}