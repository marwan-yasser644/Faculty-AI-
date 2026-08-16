import 'package:flutter/material.dart';
import '../theme/app_colors.dart';
import '../theme/app_text.dart';

class ChangePasswordScreen extends StatefulWidget {
  const ChangePasswordScreen({super.key});
  @override
  State<ChangePasswordScreen> createState() => _ChangePasswordScreenState();
}

class _ChangePasswordScreenState extends State<ChangePasswordScreen> {
  final _currentCtrl = TextEditingController();
  final _newCtrl = TextEditingController();
  final _confirmCtrl = TextEditingController();

  bool _showCurrent = false;
  bool _showNew = false;
  bool _showConfirm = false;
  String? _error;

  @override
  void dispose() {
    _currentCtrl.dispose();
    _newCtrl.dispose();
    _confirmCtrl.dispose();
    super.dispose();
  }

  void _submit() {
    if (_currentCtrl.text.isEmpty || _newCtrl.text.isEmpty || _confirmCtrl.text.isEmpty) {
      setState(() => _error = 'يرجى تعبئة جميع الحقول.');
      return;
    }
    if (_newCtrl.text.length < 8) {
      setState(() => _error = 'كلمة المرور الجديدة يجب أن تكون 8 أحرف على الأقل.');
      return;
    }
    if (_newCtrl.text != _confirmCtrl.text) {
      setState(() => _error = 'كلمتا المرور غير متطابقتين.');
      return;
    }
    setState(() => _error = null);
    // TODO: نداء API لتغيير كلمة المرور، بعدين:
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.appBg,
      body: Column(
        children: [
          _SubPageHeader(title: 'تغيير كلمة المرور'),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Directionality(
                textDirection: TextDirection.rtl,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    if (_error != null) ...[
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: AppColors.danger.withOpacity(0.08),
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(color: AppColors.danger.withOpacity(0.25)),
                        ),
                        child: Text(_error!,
                            textAlign: TextAlign.center,
                            style: AppText.cairo(size: 12, color: AppColors.danger)),
                      ),
                      const SizedBox(height: 16),
                    ],
                    _field('كلمة المرور الحالية', _currentCtrl, _showCurrent,
                        () => setState(() => _showCurrent = !_showCurrent)),
                    const SizedBox(height: 16),
                    _field('كلمة المرور الجديدة', _newCtrl, _showNew,
                        () => setState(() => _showNew = !_showNew)),
                    const SizedBox(height: 16),
                    _field('تأكيد كلمة المرور الجديدة', _confirmCtrl, _showConfirm,
                        () => setState(() => _showConfirm = !_showConfirm)),
                    const SizedBox(height: 24),
                    SizedBox(
                      width: double.infinity,
                      height: 52,
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          gradient: AppColors.navyGradient,
                          borderRadius: BorderRadius.circular(12),
                          boxShadow: [
                            BoxShadow(
                                color: AppColors.navy.withOpacity(0.35),
                                blurRadius: 16,
                                offset: const Offset(0, 4)),
                          ],
                        ),
                        child: ElevatedButton(
                          onPressed: _submit,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.transparent,
                            shadowColor: Colors.transparent,
                            shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12)),
                          ),
                          child: Text('حفظ التغييرات',
                              style: AppText.cairo(
                                  size: 15, weight: FontWeight.w700, color: AppColors.white)),
                        ),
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

  Widget _field(String label, TextEditingController ctrl, bool show, VoidCallback toggle) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        Text(label, style: AppText.cairo(size: 13, weight: FontWeight.w600)),
        const SizedBox(height: 6),
        TextField(
          controller: ctrl,
          obscureText: !show,
          style: AppText.mono(size: 14),
          decoration: InputDecoration(
            hintText: '••••••••',
            hintStyle: AppText.mono(size: 14, color: Colors.grey.shade400),
            prefixIcon: const Icon(Icons.lock_outline, size: 18, color: Colors.grey),
            suffixIcon: IconButton(
              icon: Icon(show ? Icons.visibility_off_outlined : Icons.visibility_outlined,
                  size: 18, color: Colors.grey),
              onPressed: toggle,
            ),
            filled: true,
            fillColor: AppColors.white,
            contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: const BorderSide(color: AppColors.border, width: 1.5)),
            enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: const BorderSide(color: AppColors.border, width: 1.5)),
            focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: const BorderSide(color: AppColors.accent, width: 1.5)),
          ),
        ),
      ],
    );
  }
}

/// Header بيتكرر في كل شاشات الإعدادات الفرعية (تغيير كلمة المرور، اللغة، الإشعارات، المساعدة)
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