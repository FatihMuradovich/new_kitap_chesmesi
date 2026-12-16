import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:new_kitap_chesmesi/common/constants/base_url.dart';
import 'package:new_kitap_chesmesi/common/constants/custom_colors.dart';

/// Yuvarlak yazar fotoğrafı; fotoğraf yoksa ya da yüklenemezse kişi ikonu.
class AuthorAvatar extends StatelessWidget {
  final String? image;
  final double size;

  const AuthorAvatar({super.key, required this.image, required this.size});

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
