import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:tharad_tech_task/ui/views/profile_view.dart';

import '../../core/utils/themes.dart';

import '../viewmodels/login_view_model.dart';
import '../widgets/custom_button.dart';
import '../widgets/custom_text_field.dart';
import 'otp_view.dart';
import 'register_view.dart';

class LoginView extends StatefulWidget {
  const LoginView({super.key});

  @override
  State<LoginView> createState() => _LoginViewState();
}

class _LoginViewState extends State<LoginView> {
  final _emailCtrl = TextEditingController();
  final _passCtrl = TextEditingController();
  final _formKey = GlobalKey<FormState>();
  bool _rememberMe = false;
  bool _obscure = true;

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<LoginViewModel>();
    final size = MediaQuery.of(context).size;
    final height = size.height;
    final width = size.width;
    final isTablet = width > 600;

    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: EdgeInsets.only(top: height * 0.012, left: 24, right: 24),
            child: ConstrainedBox(
              constraints: BoxConstraints(maxWidth: isTablet ? 500 : double.infinity),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Image.asset('assets/images/tharad_logo.png', height: height * 0.07),
                    SizedBox(height: height * 0.09),
                    const Text(
                      'تسجيل الدخول',
                      style: TextStyle(
                        fontFamily: 'Tajawal',
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                        color: Colors.black,
                      ),
                    ),
                    SizedBox(height: height * 0.04),

                    CustomTextField(
                      label: 'البريد الإلكتروني',
                      controller: _emailCtrl,
                      prefixIcon: Icons.email_outlined,
                      validator: (v) =>
                      v == null || v.isEmpty ? 'أدخل البريد الإلكتروني' : null,
                    ),
                    SizedBox(height: height * 0.02),

                    CustomTextField(
                      label: 'كلمة المرور',
                      controller: _passCtrl,
                      obscure: _obscure,
                      prefixIcon: Icons.lock_outline,
                      suffixIcon: IconButton(
                        icon: Icon(
                          _obscure ? Icons.visibility : Icons.visibility_off,
                          color: AppTheme.secondaryColor,
                        ),
                        onPressed: () => setState(() => _obscure = !_obscure),
                      ),
                      validator: (v) =>
                      v == null || v.isEmpty ? 'أدخل كلمة المرور' : null,
                    ),
                    SizedBox(height: height * 0.01),

                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Row(
                          children: [
                            Checkbox(
                              value: _rememberMe,
                              activeColor: AppTheme.primaryColor,
                              onChanged: (v) => setState(() => _rememberMe = v ?? false),
                            ),
                            const Text('تذكرني', style: TextStyle(fontFamily: 'Tajawal')),
                          ],
                        ),
                        TextButton(
                          onPressed: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => OtpView(email: _emailCtrl.text.trim()),
                              ),
                            );
                          },
                          child: const Text(
                            'هل نسيت كلمة المرور؟',
                            style: TextStyle(
                              color: AppTheme.secondaryColor,
                              fontFamily: 'Tajawal',
                            ),
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: height * 0.02),

                    CustomButton(
                      text: vm.isLoading ? 'جاري الدخول...' : 'تسجيل الدخول',
                      onPressed: vm.isLoading
                          ? null
                          : () async {
                        if (!_formKey.currentState!.validate()) return;
                        final result = await vm.login(
                          _emailCtrl.text.trim(),
                          _passCtrl.text.trim(),
                        );
                        if (!mounted) return;

                        if (result["success"]) {
                          final msg = result["data"]["message"] ?? "";
                          if (msg.toString().contains("verify your OTP")) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(content: Text('تحقق OTP مطلوب ')),
                            );
                            Navigator.pushReplacement(
                              context,
                              MaterialPageRoute(
                                builder: (_) => OtpView(email: _emailCtrl.text.trim()),
                              ),
                            );
                          } else {
                            // نجاح تسجيل الدخول العادي
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(content: Text('تم تسجيل الدخول بنجاح ')),
                            );
                            Navigator.pushReplacement(
                              context,
                              MaterialPageRoute(builder: (_) => const ProfileView()),
                            );
                          }
                        } else {
                          // فشل تسجيل الدخول
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(content: Text(result["message"] ?? "فشل")),
                          );
                        }
                      },
                      height: height * 0.065,
                      loading: vm.isLoading,
                    ),
                    SizedBox(height: height * 0.02),

                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Text('ليس لديك حساب؟',
                            style: TextStyle(fontFamily: 'Tajawal')),
                        TextButton(
                          onPressed: () {
                            Navigator.pushReplacement(
                              context,
                              MaterialPageRoute(builder: (_) => const RegisterView()),
                            );
                          },
                          child: const Text(
                            'إنشاء حساب جديد',
                            style: TextStyle(
                              color: AppTheme.secondaryColor,
                              fontWeight: FontWeight.bold,
                              fontFamily: 'Tajawal',
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}