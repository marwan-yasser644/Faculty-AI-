import 'package:flutter/material.dart';
import '../theme/app_colors.dart';
import '../theme/app_text.dart';

class LanguageScreen extends StatefulWidget {
  const LanguageScreen({super.key});
  @override
  State<LanguageScreen> createState() => _LanguageScreenState();
}

class _LanguageScreenState extends State<LanguageScreen> {
  // TODO: اربطها بحالة اللغة الفعلية للتطبيق (Provider / Riverpod / إلخ)
  String _selected = 'ar';

  static const _languages = [
    (code: 'ar', label: 'العربية', sub: 'Arabic'),
    (code: 'en', label: 'English', sub: 'الإنجليزية'),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.appBg,
      body: Column(
        children: [
          _SubPageHeader(title: 'اللغة'),
          Expanded(
            child: Padding(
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
                    children: _languages.asMap().entries.map((entry) {
                      final i = entry.key;
                      final lang = entry.value;
                      final isSelected = _selected == lang.code;
                      return Column(
                        children: [
                          InkWell(
                            onTap: () => setState(() => _selected = lang.code),
                            child: Padding(
                              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  if (isSelected)
                                    const Icon(Icons.check_circle, color: AppColors.accent, size: 20)
                                  else
                                    Icon(Icons.circle_outlined,
                                        color: AppColors.border, size: 20),
                                  Expanded(
                                    child: Padding(
                                      padding: const EdgeInsets.symmetric(horizontal: 12),
                                      child: Column(
                                        crossAxisAlignment: CrossAxisAlignment.end,
                                        children: [
                                          Text(lang.label,
                                              style: AppText.cairo(
                                                  size: 15,
                                                  weight: FontWeight.w700,
                                                  color: AppColors.navy)),
                                          Text(lang.sub,
                                              style: AppText.cairo(
                                                  size: 11, color: AppColors.muted)),
                                        ],
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                          if (i != _languages.length - 1)
                            const Divider(height: 1, color: AppColors.border),
                        ],
                      );
                    }).toList(),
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