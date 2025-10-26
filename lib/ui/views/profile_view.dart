import 'dart:io';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:image_picker/image_picker.dart';

import '../../ui/viewmodels/profile_view_model.dart';
import '../widgets/custom_button.dart';
import '../widgets/image_picker_box.dart';
import '../widgets/custom_text_field.dart';
import '../../core/utils/themes.dart';

import 'login_view.dart';

class ProfileView extends StatefulWidget {
  const ProfileView({super.key});

  @override
  State<ProfileView> createState() => _ProfileViewState();
}

class _ProfileViewState extends State<ProfileView> {
  File? pickedImage;
  final oldPassCtrl = TextEditingController();
  final newPassCtrl = TextEditingController();
  final confirmPassCtrl = TextEditingController();
  final nameCtrl = TextEditingController();
  final emailCtrl = TextEditingController();

  bool obscureOld = true;
  bool obscureNew = true;
  bool obscureConfirm = true;

  final ImagePicker _picker = ImagePicker();

  @override
  void dispose() {
    oldPassCtrl.dispose();
    newPassCtrl.dispose();
    confirmPassCtrl.dispose();
    nameCtrl.dispose();
    emailCtrl.dispose();
    super.dispose();
  }

  Future<void> _pickImage() async {
    try {
      final XFile? file = await _picker.pickImage(source: ImageSource.gallery);
      if (file != null) setState(() => pickedImage = File(file.path));
    } catch (e) {
      debugPrint(" Error picking image: $e");
    }
  }

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => ProfileViewModel()..fetchProfileData(),
      child: Consumer<ProfileViewModel>(
        builder: (context, vm, child) {
          if (!vm.isLoading && vm.errorMessage == null) {
            // تحديث الحقول فقط عند التحميل الأولي
            if (nameCtrl.text.isEmpty && vm.name != null) nameCtrl.text = vm.name!;
            if (emailCtrl.text.isEmpty && vm.email != null) emailCtrl.text = vm.email!;
          }

          return Scaffold(
            appBar: AppBar(
              title: const Text('الملف الشخصي', style: TextStyle(fontFamily: 'Tajawal')),
              centerTitle: true,
              backgroundColor: Colors.transparent,
              elevation: 0,
              flexibleSpace: Container(
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    colors: [Color(0xFF5CC7A3), Color(0xFF265355)],
                    begin: Alignment.centerLeft,
                    end: Alignment.centerRight,
                  ),
                ),
              ),
            ),
            body: vm.isLoading
                ? const Center(child: CircularProgressIndicator())
                : vm.errorMessage != null && (vm.name == null && vm.email == null)
                ? Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    vm.errorMessage!,
                    style: const TextStyle(
                      color: Colors.red,
                      fontSize: 16,
                      fontFamily: 'Tajawal',
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 16),
                  ElevatedButton(
                    onPressed: () => vm.fetchProfileData(),
                    child: const Text('إعادة المحاولة', style: TextStyle(fontFamily: 'Tajawal')),
                  ),
                  const SizedBox(height: 16),
                  TextButton(
                    onPressed: () {
                      Navigator.pushReplacement(
                        context,
                        MaterialPageRoute(builder: (_) => const LoginView()),
                      );
                    },
                    child: const Text('العودة لتسجيل الدخول'),
                  )
                ],
              ),
            )
                : SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: Column(
                children: [
                  // الاسم
                  CustomTextField(
                    label: 'اسم المستخدم',
                    controller: nameCtrl,
                    enabled: true,
                  ),
                  const SizedBox(height: 24),

                  // البريد الالكتروني
                  CustomTextField(
                    label: 'البريد الإلكتروني',
                    controller: emailCtrl,
                    enabled: true,
                  ),
                  const SizedBox(height: 24),

                  // صورة شخصية
                  ImagePickerBox(
                    imageFile: pickedImage,
                    imageUrl: vm.image,
                    onTap: _pickImage,
                  ),
                  const SizedBox(height: 24),

                  // كلمة المرور القديمة
                  CustomTextField(
                    label: 'كلمة المرور القديمة',
                    controller: oldPassCtrl,
                    obscure: obscureOld,
                    suffixIcon: IconButton(
                      icon: Icon(obscureOld ? Icons.visibility : Icons.visibility_off),
                      onPressed: () => setState(() => obscureOld = !obscureOld),
                    ),
                  ),
                  const SizedBox(height: 24),

                  // كلمة المرور الجديدة
                  CustomTextField(
                    label: 'كلمة المرور الجديدة',
                    controller: newPassCtrl,
                    obscure: obscureNew,
                    suffixIcon: IconButton(
                      icon: Icon(obscureNew ? Icons.visibility : Icons.visibility_off),
                      onPressed: () => setState(() => obscureNew = !obscureNew),
                    ),
                  ),
                  const SizedBox(height: 24),

                  // تأكيد كلمة المرور الجديدة
                  CustomTextField(
                    label: 'تأكيد كلمة المرور الجديدة',
                    controller: confirmPassCtrl,
                    obscure: obscureConfirm,
                    suffixIcon: IconButton(
                      icon: Icon(obscureConfirm ? Icons.visibility : Icons.visibility_off),
                      onPressed: () => setState(() => obscureConfirm = !obscureConfirm),
                    ),
                  ),
                  const SizedBox(height: 48),

                  CustomButton(
                    text: vm.isUpdating ? "جاري الحفظ..." : "حفظ التغييرات",
                    loading: vm.isUpdating,
                    onPressed: vm.isUpdating
                        ? null
                        : () async {
                      //  تحقق من تطابق كلمة السر الجديدة
                      if (newPassCtrl.text.isNotEmpty &&
                          newPassCtrl.text != confirmPassCtrl.text) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text('كلمة المرور الجديدة غير متطابقة ')),
                        );
                        return;
                      }
                      //  وجود القديمة عند تغيير الجديدة
                      if (newPassCtrl.text.isNotEmpty && oldPassCtrl.text.isEmpty) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text('الرجاء إدخال كلمة المرور القديمة ')),
                        );
                        return;
                      }

                      final ok = await vm.updateProfile(
                        newImage: pickedImage,
                        username: nameCtrl.text.trim(),
                        email: emailCtrl.text.trim(),
                        oldPassword: oldPassCtrl.text.isEmpty ? null : oldPassCtrl.text,
                        newPassword: newPassCtrl.text.isEmpty ? null : newPassCtrl.text,
                        confirmPassword:
                        confirmPassCtrl.text.isEmpty ? null : confirmPassCtrl.text,
                      );

                      if (ok) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text('تم تحديث البيانات ')),
                        );
                        await vm.fetchProfileData();
                        setState(() => pickedImage = null);
                        oldPassCtrl.clear();
                        newPassCtrl.clear();
                        confirmPassCtrl.clear();
                      } else {
                        final msg = vm.errorMessage ?? 'فشل تحديث البيانات ';
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(content: Text(msg)),
                        );
                      }
                    },
                  ),

                  const SizedBox(height: 16),

                  TextButton(
                    onPressed: () async {
                      final ok = await vm.logout();
                      Navigator.pushReplacement(
                        context,
                        MaterialPageRoute(builder: (_) => const LoginView()),
                      );
                      if (!ok) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text('فشل تسجيل الخروج من السيرفر. تم مسح البيانات المحلية.'),
                          ),
                        );
                      }
                    },
                    child: const Text(
                      "تسجيل الخروج",
                      style: TextStyle(
                        color: Colors.red,
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        fontFamily: 'Tajawal',
                        decoration: TextDecoration.underline,
                        decorationColor: Colors.red,
                        decorationThickness: 2,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}