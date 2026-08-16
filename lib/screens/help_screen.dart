import 'package:flutter/material.dart';
import '../theme/app_colors.dart';
import '../theme/app_text.dart';

class HelpScreen extends StatelessWidget {
  const HelpScreen({super.key});

  static const _faqs = [
    (
      q: 'إزاي أسجل حضوري في المحاضرة؟',
      a: 'من الشاشة الرئيسية اضغط على زر "مسح رمز الحضور"، ووجّه الكاميرا نحو رمز QR اللي هيعرضه المحاضر في بداية المحاضرة.',
    ),
    (
      q: 'ظهرلي "تم تسجيل حضورك مسبقًا"، ده يعني إيه؟',
      a: 'ده معناه إن حضورك اتسجل بالفعل لنفس الجلسة من قبل، مفيش داعي تعيد المسح.',
    ),
    (
      q: 'نسيت كلمة المرور، أعمل إيه؟',
      a: 'اضغط على "هل نسيت كلمة المرور؟" في شاشة تسجيل الدخول، أو تواصل مع إدارة الكلية لإعادة تعيينها.',
    ),
    (
      q: 'رمز QR طلع "غير صالح"، السبب إيه؟',
      a: 'يحصل ده لو الرمز مش خاص بالمحاضرة الحالية أو حصل خطأ في المسح. جرب تاني، ولو استمرت المشكلة كلم المحاضر.',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.appBg,
      body: Column(
        children: [
          _SubPageHeader(title: 'المساعدة'),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Directionality(
                textDirection: TextDirection.rtl,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text('الأسئلة الشائعة',
                        style: AppText.cairo(
                            size: 14, weight: FontWeight.w700, color: AppColors.navy)),
                    const SizedBox(height: 10),
                    Container(
                      decoration: BoxDecoration(
                        color: AppColors.white,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: const Color(0xFFF1F5F9), width: 1.5),
                      ),
                      child: Theme(
                        data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
                        child: Column(
                          children: _faqs.asMap().entries.map((entry) {
                            final i = entry.key;
                            final faq = entry.value;
                            return Column(
                              children: [
                                ExpansionTile(
                                  iconColor: AppColors.accent,
                                  collapsedIconColor: AppColors.muted,
                                  title: Text(faq.q,
                                      textAlign: TextAlign.right,
                                      style: AppText.cairo(
                                          size: 13, weight: FontWeight.w600, color: AppColors.ink)),
                                  children: [
                                    Padding(
                                      padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                                      child: Text(faq.a,
                                          textAlign: TextAlign.right,
                                          style: AppText.cairo(
                                              size: 12, color: AppColors.muted, height: 1.6)),
                                    ),
                                  ],
                                ),
                                if (i != _faqs.length - 1)
                                  const Divider(height: 1, color: AppColors.border),
                              ],
                            );
                          }).toList(),
                        ),
                      ),
                    ),
                    const SizedBox(height: 20),
                    Text('تواصل معنا',
                        style: AppText.cairo(
                            size: 14, weight: FontWeight.w700, color: AppColors.navy)),
                    const SizedBox(height: 10),
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: AppColors.light,
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          _ContactRow(Icons.email_outlined, 'support@kfu.edu.eg'),
                          const SizedBox(height: 10),
                          _ContactRow(Icons.phone_outlined, '0473xxxxxxx'),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ContactRow extends StatelessWidget {
  final IconData icon;
  final String text;
  const _ContactRow(this.icon, this.text);

  @override
  Widget build(BuildContext context) => Row(
        mainAxisAlignment: MainAxisAlignment.end,
        children: [
          Text(text,
              style: AppText.mono(size: 13, color: AppColors.navy),
              textDirection: TextDirection.ltr),
          const SizedBox(width: 8),
          Icon(icon, size: 16, color: AppColors.accent),
        ],
      );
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