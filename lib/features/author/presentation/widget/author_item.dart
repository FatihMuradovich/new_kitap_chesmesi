import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:new_kitap_chesmesi/common/constants/base_url.dart';
import 'package:new_kitap_chesmesi/common/constants/custom_colors.dart';
import 'package:new_kitap_chesmesi/features/author/domain/model/author_model.dart';
import 'package:new_kitap_chesmesi/localization/localization.dart';

/// Ana sayfadaki yatay yazar listesinin kartı: yuvarlak fotoğraf, ad,
/// (varsa) kitap sayısı.
class AuthorItem extends StatelessWidget {
  final AuthorModel author;

  /// Verilmezse ana sayfadaki yatay listenin boyutu kullanılır.
  final double? avatarSize;

  const AuthorItem({super.key, required this.author, this.avatarSize});

  @override
  Widget build(BuildContext context) {
    final bookCount = author.bookCount;
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 6.w),
      child: Column(
        children: [
          _AuthorAvatar(image: author.image, size: avatarSize ?? 60.w),
          SizedBox(height: 6.w),
          // Büyük sistem yazısında yer kalmazsa ad kısalır, kart taşmaz.
          Flexible(
            child: Text(
              author.name,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.center,
              style: TextStyle(fontFamily: 'Poppins-regular', fontSize: 10.sp),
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
    );
  }
}

class _AuthorAvatar extends StatelessWidget {
  final String? image;
  final double size;

  const _AuthorAvatar({required this.image, required this.size});

  @override
  Widget build(BuildContext context) {
    final path = image;
    final fallback = Icon(
      Icons.person,
      size: size * 0.5,
      color: CustomColors.blueColor,
    );
    return Container(
      width: size,
      height: size,
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: Colors.grey[100],
      ),
      child: path == null || path.isEmpty
          ? fallback
          : CachedNetworkImage(
              imageUrl: '${BaseUrl.baseUrl}$path',
              fit: BoxFit.cover,
              errorWidget: (_, __, ___) => fallback,
            ),
    );
  }
}
