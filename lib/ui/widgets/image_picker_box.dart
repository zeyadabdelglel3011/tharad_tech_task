import 'dart:io';
import 'package:flutter/material.dart';
import '../../core/utils/themes.dart';

class ImagePickerBox extends StatelessWidget {
  final File? imageFile;
  final String? imageUrl;
  final VoidCallback onTap;

  const ImagePickerBox({
    super.key,
    this.imageFile,
    this.imageUrl,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    Widget displayImage;

    if (imageFile != null) {
      displayImage = ClipRRect(
        borderRadius: BorderRadius.circular(10),
        child: Image.file(
          imageFile!,
          fit: BoxFit.cover,
          width: double.infinity,
          height: 170,
        ),
      );
    } else if (imageUrl != null && imageUrl!.isNotEmpty) {
      displayImage = ClipRRect(
        borderRadius: BorderRadius.circular(10),
        child: Image.network(
          imageUrl!,
          fit: BoxFit.cover,
          width: double.infinity,
          height: 170,
        ),
      );
    } else {
      displayImage = Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: const [
          Icon(Icons.add_a_photo_outlined, color: AppTheme.primaryColor, size: 36),
          SizedBox(height: 8),
          Text(
            'إضافة صورة شخصية',
            style: TextStyle(
              fontFamily: 'Tajawal',
              fontSize: 15,
              fontWeight: FontWeight.w500,
              color: AppTheme.primaryColor,
            ),
          ),
          SizedBox(height: 6),
          Text(
            'الملفات المسموح بها: JPEG , PNG\nالحد الأقصى: 5MB',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontFamily: 'Tajawal',
              fontSize: 14,
              color: Colors.black45,
            ),
          ),
        ],
      );
    }

    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: 170,
        width: double.infinity,
        decoration: BoxDecoration(
          color: Colors.grey.shade50,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: AppTheme.primaryColor,
            width: 2,
            style: BorderStyle.solid,
          ),
        ),
        child: Center(child: displayImage),
      ),
    );
  }
}
