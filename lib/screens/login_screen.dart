import 'package:flutter/material.dart';
import '../theme/app_colors.dart';
import '../theme/app_text.dart';
import '../core/main_screen.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});
  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  bool _ar = true;
  bool _showPass = false;
  bool _error = false;
  final _idCtrl   = TextEditingController();
  final _passCtrl = TextEditingController();

  @override
  void dispose() { _idCtrl.dispose(); _passCtrl.dispose(); super.dispose(); }

  void _submit() {
    if (_idCtrl.text.isEmpty || _passCtrl.text.isEmpty) {
      setState(() => _error = true); return;
    }
    Navigator.of(context).pushReplacement(
        MaterialPageRoute(builder: (_) => const MainScreen()));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Directionality(
        textDirection: _ar ? TextDirection.rtl : TextDirection.ltr,
        child: SingleChildScrollView(
          child: Column(
            children: [
              // ── Navy header ──────────────────────────────────
              Container(
                decoration: const BoxDecoration(gradient: AppColors.navyGradient),
                padding: const EdgeInsets.fromLTRB(24, 56, 24, 40),
                child: Column(
                  crossAxisAlignment:
                      _ar ? CrossAxisAlignment.end : CrossAxisAlignment.start,
                  children: [
                    // Language toggle
                    Align(
                      alignment: _ar ? Alignment.topLeft : Alignment.topRight,
                      child: GestureDetector(
                        onTap: () => setState(() => _ar = !_ar),
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
                          decoration: BoxDecoration(
                            color: Colors.white12,
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(color: Colors.white24),
                          ),
                          child: Row(mainAxisSize: MainAxisSize.min, children: [
                            Text('AR', style: AppText.sora(size: 12,
                                weight: _ar ? FontWeight.w700 : FontWeight.w400,
                                color: _ar ? AppColors.gold : Colors.white38)),
                            const Text(' | ',
                                style: TextStyle(color: Colors.white24, fontSize: 10)),
                            Text('EN', style: AppText.sora(size: 12,
                                weight: _ar ? FontWeight.w400 : FontWeight.w700,
                                color: _ar ? Colors.white38 : AppColors.gold)),
                          ]),
                        ),
                      ),
                    ),
                    const SizedBox(height: 20),
                    // Logos
                    Row(children: [
                      _Logo('assets/images/ksu_logo.png'),
                      const SizedBox(width: 12),
                      _Logo('assets/images/ai_logo.png'),
                    ]),
                    const SizedBox(height: 20),
                    Text(_ar ? 'تسجيل الدخول' : 'Sign In',
                        style: (_ar ? AppText.cairo : AppText.sora)(
                            size: 24, weight: FontWeight.w700, color: AppColors.white)),
                    const SizedBox(height: 4),
                    Text(
                      _ar ? 'مرحبًا بك في نظام الحضور الذكي'
                          : 'Welcome to KSU Smart Attendance',
                      style: (_ar ? AppText.cairo : AppText.sora)(
                          size: 13, color: Colors.white60),
                    ),
                  ],
                ),
              ),

              // ── Form card ────────────────────────────────────
              Transform.translate(
                offset: const Offset(0, -20),
                child: Container(
                  margin: const EdgeInsets.symmetric(horizontal: 16),
                  padding: const EdgeInsets.all(24),
                  decoration: BoxDecoration(
                    color: AppColors.white,
                    borderRadius: BorderRadius.circular(20),
                    boxShadow: [
                      BoxShadow(color: Colors.black.withOpacity(0.08),
                          blurRadius: 24, offset: const Offset(0, 4))
                    ],
                  ),
                  child: Column(
                    crossAxisAlignment:
                        _ar ? CrossAxisAlignment.end : CrossAxisAlignment.start,
                    children: [
                      // Error banner
                      if (_error) ...[
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: AppColors.danger.withOpacity(0.08),
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(color: AppColors.danger.withOpacity(0.25)),
                          ),
                          child: Text(
                            _ar ? 'يرجى إدخال رقم الطالب وكلمة المرور.'
                                : 'Please enter your Student ID and password.',
                            textAlign: TextAlign.center,
                            style: (_ar ? AppText.cairo : AppText.sora)(
                                size: 12, color: AppColors.danger),
                          ),
                        ),
                        const SizedBox(height: 16),
                      ],

                      // ID field
                      Text(_ar ? 'رقم الطالب' : 'Student ID',
                          style: (_ar ? AppText.cairo : AppText.sora)(
                              size: 13, weight: FontWeight.w600)),
                      const SizedBox(height: 6),
                      TextField(
                        controller: _idCtrl,
                        textDirection: TextDirection.ltr,
                        style: AppText.mono(size: 14),
                        decoration: _dec(
                          hint: '2023XXXXXXXX',
                          icon: Icons.person_outline,
                          err: _error && _idCtrl.text.isEmpty,
                        ),
                      ),
                      const SizedBox(height: 16),

                      // Password field
                      Text(_ar ? 'كلمة المرور' : 'Password',
                          style: (_ar ? AppText.cairo : AppText.sora)(
                              size: 13, weight: FontWeight.w600)),
                      const SizedBox(height: 6),
                      TextField(
                        controller: _passCtrl,
                        obscureText: !_showPass,
                        style: AppText.mono(size: 14),
                        decoration: _dec(
                          hint: '••••••••',
                          icon: Icons.lock_outline,
                          err: _error && _passCtrl.text.isEmpty,
                          suffix: IconButton(
                            icon: Icon(
                              _showPass ? Icons.visibility_off_outlined
                                        : Icons.visibility_outlined,
                              size: 18, color: Colors.grey,
                            ),
                            onPressed: () => setState(() => _showPass = !_showPass),
                          ),
                        ),
                      ),
                      const SizedBox(height: 12),

                      // Forgot password
                      Align(
                        alignment:
                            _ar ? Alignment.centerLeft : Alignment.centerRight,
                        child: TextButton(
                          onPressed: () {},
                          style: TextButton.styleFrom(padding: EdgeInsets.zero),
                          child: Text(
                            _ar ? 'هل نسيت كلمة المرور؟' : 'Forgot password?',
                            style: (_ar ? AppText.cairo : AppText.sora)(
                                size: 13, color: AppColors.accent,
                                weight: FontWeight.w500),
                          ),
                        ),
                      ),
                      const SizedBox(height: 20),

                      // Sign in button
                      SizedBox(
                        width: double.infinity, height: 52,
                        child: DecoratedBox(
                          decoration: BoxDecoration(
                            gradient: AppColors.navyGradient,
                            borderRadius: BorderRadius.circular(12),
                            boxShadow: [BoxShadow(
                                color: AppColors.navy.withOpacity(0.35),
                                blurRadius: 16, offset: const Offset(0, 4))],
                          ),
                          child: ElevatedButton(
                            onPressed: _submit,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.transparent,
                              shadowColor: Colors.transparent,
                              shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12)),
                            ),
                            child: Text(
                              _ar ? 'تسجيل الدخول' : 'Sign In',
                              style: (_ar ? AppText.cairo : AppText.sora)(
                                  size: 16, weight: FontWeight.w700,
                                  color: AppColors.white),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  InputDecoration _dec({
    required String hint, required IconData icon,
    required bool err, Widget? suffix,
  }) =>
      InputDecoration(
        hintText: hint,
        hintStyle: AppText.mono(size: 14, color: Colors.grey.shade400),
        prefixIcon: Icon(icon, size: 18,
            color: err ? AppColors.danger : Colors.grey),
        suffixIcon: suffix,
        filled: true, fillColor: AppColors.white,
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        border: _border(AppColors.border),
        enabledBorder: _border(err ? AppColors.danger : AppColors.border),
        focusedBorder: _border(AppColors.accent),
      );

  OutlineInputBorder _border(Color c) => OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: c, width: 1.5),
      );
}

class _Logo extends StatelessWidget {
  final String asset;
  const _Logo(this.asset);
  @override
  Widget build(BuildContext context) => Container(
        width: 52, height: 52,
        padding: const EdgeInsets.all(6),
        decoration: BoxDecoration(
          color: Colors.white15,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: Colors.white24, width: 1.5),
        ),
        child: Image.asset(asset, fit: BoxFit.contain),
      );
}
