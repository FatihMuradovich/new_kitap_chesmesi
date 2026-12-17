import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:new_kitap_chesmesi/common/constants/base_url.dart';
import 'package:new_kitap_chesmesi/common/constants/custom_colors.dart';

/// "Maral Atmaca" → "MA": ilk iki kelimenin baş harfleri.
String authorInitials(String name) => name
    .trim()
    .split(RegExp(r'\s+'))
    .where((word) => word.isNotEmpty)
    .take(2)
    .map((word) => word.characters.first.toUpperCase())
    .join();

/// Yuvarlak yazar fotoğrafı. Fotoğraf yoksa ya da yüklenemezse [initialsOf]
/// verilmişse adın baş harfleri, verilmemişse kişi ikonu gösterilir.
class AuthorAvatar extends StatelessWidget {
  final String? image;
  final double size;
  final String? initialsOf;

  const AuthorAvatar({
    super.key,
    required this.image,
    required this.size,
    this.initialsOf,
  });

  @override
  Widget build(BuildContext context) {
    final path = image;
    final initials = authorInitials(initialsOf ?? '');
    final fallback = initials.isEmpty
        ? Icon(Icons.person, size: size * 0.5, color: CustomColors.blueColor)
        : Center(
            child: Text(
              initials,
              style: TextStyle(
                fontFamily: 'Poppins-regular',
                fontWeight: FontWeight.bold,
                fontSize: size * 0.34,
                color: Colors.white,
              ),
            ),
          );
    return Container(
      width: size,
      height: size,
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: initials.isEmpty ? Colors.grey[100] : CustomColors.blueColor,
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
