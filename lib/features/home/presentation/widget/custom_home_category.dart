import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

/// Ana sayfa bölüm başlığı. [onTap] verilmezse ok gösterilmez.
class CustomHomeCategory extends StatelessWidget {
  final String title;
  final VoidCallback? onTap;

  const CustomHomeCategory({super.key, required this.title, this.onTap});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(left: 12, right: 12),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            title,
            style: TextStyle(fontFamily: 'Poppins-regular', fontSize: 16.sp),
          ),
          if (onTap != null)
            GestureDetector(
              onTap: onTap,
              child: Icon(
                Icons.chevron_right,
                size: 20.sp,
              ),
            ),
        ],
      ),
    );
  }
}
