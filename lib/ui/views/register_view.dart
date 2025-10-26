
import 'dart:io';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import '../../../../core/utils/themes.dart';
import '../../core/network/auth_services.dart';
import '../widgets/custom_button.dart';
import '../widgets/custom_text_field.dart';
import '../widgets/image_picker_box.dart';
import 'login_view.dart';
import 'otp_view.dart';

class RegisterView extends StatefulWidget {
  const RegisterView({super.key});

  @override
  State<RegisterView> createState() => _RegisterViewState();
}

class _RegisterViewState extends State<RegisterView> {
  final _formKey = GlobalKey<FormState>();
  final _nameCtrl = TextEditingController();
  final _emailCtrl = TextEditingController();
  final _passwordCtrl = TextEditingController();
  final _confirmCtrl = TextEditingController();

  bool _obscure = true;
  bool _confirmObscure = true;
  bool _acceptTerms = false;
  File? _pickedImage;

  final _picker = ImagePicker();
  final AuthServices _authServices = AuthServices();

  //  Pick image
  Future<void> _pickImage(ImageSource source) async {
    final picked = await _picker.pickImage(source: source, imageQuality: 75);
    if (picked != null) {
      setState(() {
        _pickedImage = File(picked.path);
      });
    }
  }

  //  Show bottom sheet
  void _showImagePickerOptions() {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) => SafeArea(
        child: Wrap(
          children: [
            ListTile(
              leading: const Icon(Icons.photo_library),
              title: const Text('اختيار من المعرض', style: TextStyle(fontFamily: 'Tajawal')),
              onTap: () {
                Navigator.pop(context);
                _pickImage(ImageSource.gallery);
              },
            ),
            ListTile(
              leading: const Icon(Icons.camera_alt),
              title: const Text('التقاط صورة بالكاميرا', style: TextStyle(fontFamily: 'Tajawal')),
              onTap: () {
                Navigator.pop(context);
                _pickImage(ImageSource.camera);
              },
            ),
          ],
        ),
      ),
    );
  }

  //  Register API
  Future<void> _register() async {
    if (!_formKey.currentState!.validate()) return;
    if (!_acceptTerms) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('يجب الموافقة على الشروط والأحكام')),
      );
      return;
    }
    if (_pickedImage == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('الرجاء اختيار صورة شخصية')),
      );
      return;
    }

    try {
      final registerData = {
        'username': _nameCtrl.text.trim(),
        'email': _emailCtrl.text.trim(),
        'password': _passwordCtrl.text.trim(),
        'password_confirmation': _confirmCtrl.text.trim(),
        'image': await MultipartFile.fromFile(
          _pickedImage!.path,
          filename: _pickedImage!.path.split('/').last,
        ),
      };

      debugPrint(' Sending register request...');
      final response = await _authServices.register(registerData);

      debugPrint(' Status Code: ${response.statusCode}');
      debugPrint(' Response Data: ${response.data}');

      if (response.statusCode == 200 || response.statusCode == 201) {
        final isOtpRequired = response.data['message'].toString().contains("verify OTP");

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('تم إنشاء الحساب بنجاح  - ${isOtpRequired ? 'تحقق OTP مطلوب' : 'يمكنك تسجيل الدخول'}')),
        );

        Future.delayed(const Duration(seconds: 1), () {
          if (isOtpRequired) {
            Navigator.pushReplacement(
              context,
              MaterialPageRoute(builder: (_) => OtpView(email: _emailCtrl.text.trim())),
            );
          } else {
            Navigator.pushReplacement(
              context,
              MaterialPageRoute(builder: (_) => const LoginView()),
            );
          }
        });
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('حدث خطأ: ${response.data.toString()}')),
        );
      }
    } on DioException catch (e) {
      debugPrint(' DioError (Register): ${e.type}');
      debugPrint(' Status Code: ${e.response?.statusCode}');
      debugPrint(' Response Data: ${e.response?.data}');
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('خطأ في التسجيل: ${e.response?.data['message'] ?? 'حدث خطأ'}')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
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
                    SizedBox(height: height * 0.04),

                    const Text(
                      'إنشاء حساب جديد',
                      style: TextStyle(
                        fontFamily: 'Tajawal',
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                        color: Colors.black,
                      ),
                    ),
                    SizedBox(height: height * 0.04),

                    ImagePickerBox(
                      imageFile: _pickedImage,
                      onTap: _showImagePickerOptions,
                    ),
                    SizedBox(height: height * 0.03),

                    CustomTextField(
                      label: 'الاسم الكامل',
                      controller: _nameCtrl,
                      prefixIcon: Icons.person_outline,
                      validator: (v) => v == null || v.isEmpty ? 'الاسم مطلوب' : null,
                    ),
                    SizedBox(height: height * 0.02),

                    CustomTextField(
                      label: 'البريد الإلكتروني',
                      controller: _emailCtrl,
                      prefixIcon: Icons.email_outlined,
                      validator: (v) => v == null || v.isEmpty ? 'أدخل البريد الإلكتروني' : null,
                    ),
                    SizedBox(height: height * 0.02),

                    CustomTextField(
                      label: 'كلمة المرور',
                      controller: _passwordCtrl,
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
                      v == null || v.length < 8 ? 'كلمة المرور يجب أن تكون 8 أحرف على الأقل' : null,
                    ),
                    SizedBox(height: height * 0.02),

                    CustomTextField(
                      label: 'تأكيد كلمة المرور',
                      controller: _confirmCtrl,
                      obscure: _confirmObscure,
                      prefixIcon: Icons.lock_outline,
                      suffixIcon: IconButton(
                        icon: Icon(
                          _confirmObscure ? Icons.visibility : Icons.visibility_off,
                          color: AppTheme.secondaryColor,
                        ),
                        onPressed: () => setState(() => _confirmObscure = !_confirmObscure),
                      ),
                      validator: (v) {
                        if (v != _passwordCtrl.text) return 'كلمة المرور غير متطابقة';
                        return null;
                      },
                    ),
                    SizedBox(height: height * 0.015),

                    Row(
                      children: [
                        Checkbox(
                          value: _acceptTerms,
                          activeColor: AppTheme.primaryColor,
                          onChanged: (val) => setState(() => _acceptTerms = val ?? false),
                        ),
                        const Expanded(
                          child: Text(
                            'أوافق على الشروط والأحكام',
                            style: TextStyle(
                              fontFamily: 'Tajawal',
                              fontSize: 14,
                              color: AppTheme.secondaryColor,
                            ),
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: height * 0.02),

                    CustomButton(
                      text: 'إنشاء حساب',
                      onPressed: _register,
                      height: height * 0.065,
                    ),
                    SizedBox(height: height * 0.02),

                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Text('لديك حساب بالفعل؟', style: TextStyle(fontFamily: 'Tajawal')),
                        TextButton(
                          onPressed: () {
                            Navigator.pushReplacement(
                              context,
                              MaterialPageRoute(builder: (_) => const LoginView()),
                            );
                          },
                          child: const Text(
                            'تسجيل الدخول',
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