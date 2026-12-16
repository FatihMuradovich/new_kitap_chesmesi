import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:new_kitap_chesmesi/features/author/domain/model/author_model.dart';
import 'package:new_kitap_chesmesi/features/author/presentation/widget/author_avatar.dart';
import 'package:new_kitap_chesmesi/localization/localization.dart';

/// Ana sayfadaki yatay yazar listesinin kartı: yuvarlak fotoğraf, ad,
/// (varsa) kitap sayısı.
class AuthorItem extends StatelessWidget {
  final AuthorModel author;

  /// Verilmezse ana sayfadaki yatay listenin boyutu kullanılır.
  final double? avatarSize;
  final VoidCallback? onTap;

  const AuthorItem({
    super.key,
    required this.author,
    this.avatarSize,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final bookCount = author.bookCount;
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: 6.w),
        child: Column(
          children: [
            AuthorAvatar(image: author.image, size: avatarSize ?? 60.w),
            SizedBox(height: 6.w),
            // Büyük sistem yazısında yer kalmazsa ad kısalır, kart taşmaz.
            Flexible(
              child: Text(
                author.name,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.center,
                style:
                    TextStyle(fontFamily: 'Poppins-regular', fontSize: 10.sp),
              ),
            ),
            if (bookCount != null)
              Text(
                context.l10n.authorBookCount(bookCount),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontFamily: 'Poppins-regular',
                  fontSize: 11.sp,
                  color: Colors.grey[600],
                ),
              ),
          ],
        ),
      ),
    );
  }
}
