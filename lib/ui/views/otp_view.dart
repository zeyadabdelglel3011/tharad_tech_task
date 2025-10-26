import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../../core/utils/themes.dart';
import '../viewmodels/otp_view_model.dart';
import '../widgets/custom_button.dart';
import 'login_view.dart'; // 💡 استيراد شاشة الدخول
import 'profile_view.dart';

class OtpView extends StatelessWidget {
  final String email;

  const OtpView({super.key, required this.email});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => OtpViewModel()..startTimer(),
      child: _OtpBody(email: email),
    );
  }
}

class _OtpBody extends StatefulWidget {
  final String email;
  const _OtpBody({required this.email});

  @override
  State<_OtpBody> createState() => _OtpBodyState();
}

class _OtpBodyState extends State<_OtpBody> {
  final _controllers = List.generate(4, (_) => TextEditingController());
  final _focusNodes = List.generate(4, (_) => FocusNode());

  String get otp => _controllers.map((c) => c.text).join();

  @override
  void dispose() {
    for (var c in _controllers) c.dispose();
    for (var f in _focusNodes) f.dispose();
    super.dispose();
  }

  Widget _buildPinField(int i) {
    return SizedBox(
      width: 60,
      child: TextField(
        controller: _controllers[i],
        focusNode: _focusNodes[i],
        textAlign: TextAlign.center,
        keyboardType: TextInputType.number,
        inputFormatters: [
          FilteringTextInputFormatter.digitsOnly,
          LengthLimitingTextInputFormatter(1),
        ],
        onChanged: (val) {
          if (val.isEmpty && i > 0) _focusNodes[i - 1].requestFocus();
          if (val.isNotEmpty && i < 3) _focusNodes[i + 1].requestFocus();


          if (val.isNotEmpty && i == 3) _focusNodes[i].unfocus();
        },
        decoration: InputDecoration(
          filled: true,
          fillColor: Colors.grey.shade100,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide.none,
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<OtpViewModel>();

    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 40),
            child: Column(
              children: [
                Image.asset('assets/images/tharad_logo.png', height: 60),
                const SizedBox(height: 24),
                const Text('رمز التحقق',
                    style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
                const SizedBox(height: 12),
                Text('تم إرسال رمز التحقق إلى بريدك الإلكتروني: ${widget.email}',
                    textAlign: TextAlign.center,
                    style: const TextStyle(color: Colors.black54)),
                const SizedBox(height: 30),

                Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: List.generate(4, (i) => _buildPinField(i))),

                const SizedBox(height: 20),

                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    Text('00:${vm.seconds.toString().padLeft(2, '0')}'),
                    TextButton(
                      onPressed: (vm.canResend && !vm.isResending)
                          ? () async {
                        final ok = await vm.resendOtp(widget.email);
                        if (ok && mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(content: Text('تم إعادة الإرسال ')),
                          );
                        }
                      }
                          : null,
                      child: vm.isResending
                          ? const SizedBox(
                        width: 16,
                        height: 16,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                          : Text(
                        'إعادة إرسال الرمز',
                        style: TextStyle(
                          color: vm.canResend
                              ? AppTheme.primaryColor
                              : Colors.grey,
                        ),
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 16),

                CustomButton(
                  text: vm.isVerifying ? 'جاري التحقق...' : 'تأكيد',
                  loading: vm.isVerifying,
                  onPressed: vm.isVerifying
                      ? null
                      : () async {
                    final ok = await vm.verifyOtp(widget.email, otp);
                    if (ok && mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('تم التحقق بنجاح ')),
                      );

                      Navigator.pushReplacement(
                        context,
                        MaterialPageRoute(builder: (_) => const LoginView()),
                      );
                    } else {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('رمز التحقق غير صحيح ')),
                      );
                    }
                  },
                ),

                TextButton(
                  onPressed: () {
                    Navigator.pushReplacement(
                      context,
                      MaterialPageRoute(builder: (_) => const LoginView()),
                    );
                  },
                  child: const Text('تسجيل الدخول', style: TextStyle(color: AppTheme.secondaryColor)),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}