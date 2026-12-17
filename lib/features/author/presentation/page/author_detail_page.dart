import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:new_kitap_chesmesi/app/di.dart';
import 'package:new_kitap_chesmesi/common/constants/custom_colors.dart';
import 'package:new_kitap_chesmesi/common/widgets/error_retry_view.dart';
import 'package:new_kitap_chesmesi/features/author/domain/model/author_model.dart';
import 'package:new_kitap_chesmesi/features/author/presentation/widget/author_avatar.dart';
import 'package:new_kitap_chesmesi/features/book/domain/model/book_model.dart';
import 'package:new_kitap_chesmesi/features/book/presentation/cubit/getBookByAuthorId/book_by_author_id_cubit.dart';
import 'package:new_kitap_chesmesi/features/book/presentation/widget/book_item.dart';
import 'package:new_kitap_chesmesi/localization/localization.dart';
import 'package:shimmer/shimmer.dart';

/// Yazar detayı: renkli başlık, fotoğraf, ad, açıklama ve yazarın satıştaki
/// kitapları.
@RoutePage()
class AuthorDetailPage extends StatelessWidget {
  final AuthorModel author;

  const AuthorDetailPage({super.key, required this.author});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => di<BookByAuthorIdCubit>()..fetchBookByAuthorId(author.id),
      child: Scaffold(
        body: CustomScrollView(
          slivers: [
            _AuthorAppBar(author: author),
            SliverToBoxAdapter(child: _AuthorHeader(author: author)),
            const SliverToBoxAdapter(child: _BooksHeading()),
            _AuthorBooks(authorId: author.id),
          ],
        ),
      ),
    );
  }
}

/// Başlık çubuğu ile fotoğraflı renkli alan tek parça: açıkken fotoğraf
/// renkli alanın alt kenarından beyaz alana taşar; kaydırınca fotoğraf solar
/// ve çubuk sayfayla birlikte yukarı kayar.
class _AuthorAppBar extends StatelessWidget {
  final AuthorModel author;

  const _AuthorAppBar({required this.author});

  static final _gradient = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [CustomColors.orangeColor, const Color(0xFFE68A00)],
  );

  @override
  Widget build(BuildContext context) {
    final avatarSize = 112.w;
    final avatarTopGap = 6.w;
    // Fotoğrafın renkli alanın altında, beyaz alana taşan kısmı.
    final avatarOverhang = avatarSize * 0.3;
    final expandedHeight = kToolbarHeight + avatarTopGap + avatarSize;

    return SliverAppBar(
      pinned: false,
      expandedHeight: expandedHeight,
      // Uygulama teması ikonları siyah yapıyor; renkli alanda beyaz olmalı.
      iconTheme: const IconThemeData(color: Colors.white),
      systemOverlayStyle: SystemUiOverlayStyle.light,
      // Renkli alanın altında kalan, fotoğrafın taştığı şerit beyaz görünür.
      backgroundColor: Colors.white,
      surfaceTintColor: Colors.transparent,
      scrolledUnderElevation: 1,
      flexibleSpace: LayoutBuilder(
        builder: (context, constraints) {
          final topInset = MediaQuery.paddingOf(context).top;
          final minHeight = topInset + kToolbarHeight;
          final maxHeight = topInset + expandedHeight;
          // 0: tamamen açık, 1: tamamen kapalı.
          final collapse =
              ((maxHeight - constraints.maxHeight) / (maxHeight - minHeight))
                  .clamp(0.0, 1.0);

          return Stack(
            children: [
              Positioned(
                top: 0,
                left: 0,
                right: 0,
                bottom: avatarOverhang * (1 - collapse),
                child: DecoratedBox(
                  decoration: BoxDecoration(gradient: _gradient),
                ),
              ),
              Positioned(
                bottom: 0,
                left: 0,
                right: 0,
                child: Opacity(
                  opacity: 1 - collapse,
                  child: Center(child: _framedAvatar(avatarSize)),
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _framedAvatar(double size) {
    return Container(
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(color: Colors.white, width: 4),
        boxShadow: const [
          BoxShadow(
            color: Color(0x2E000000),
            blurRadius: 14,
            offset: Offset(0, 4),
          ),
        ],
      ),
      child: AuthorAvatar(
        image: author.image,
        size: size - 8,
        initialsOf: author.name,
      ),
    );
  }
}

/// Ana sayfa gibi yalnızca satıştaki kitaplar.
List<BookModel> _availableBooks(List<BookModel> books) =>
    books.where((book) => book.status.toLowerCase() == 'available').toList();

class _AuthorHeader extends StatelessWidget {
  final AuthorModel author;

  const _AuthorHeader({required this.author});

  @override
  Widget build(BuildContext context) {
    final desc = author.desc?.trim() ?? '';
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 16.w),
      child: Column(
        children: [
          SizedBox(height: 12.w),
          Text(
            author.name,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontFamily: 'Poppins-regular',
              fontSize: 18.sp,
              fontWeight: FontWeight.bold,
            ),
          ),
          if (desc.isNotEmpty) ...[
            SizedBox(height: 20.w),
            Text(
              desc,
              style: TextStyle(
                fontFamily: 'Poppins-regular',
                fontSize: 12.sp,
                height: 1.5,
                color: const Color(0xFF424242),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

/// "Kitaplary · 4": sayı yalnızca kitaplar yüklendiğinde görünür.
class _BooksHeading extends StatelessWidget {
  const _BooksHeading();

  @override
  Widget build(BuildContext context) {
    // Yalnızca sayı değişince yeniden çizilir.
    final count = context.select<BookByAuthorIdCubit, int?>(
      (cubit) => switch (cubit.state) {
        BookByAuthorIdLoaded(:final books) => _availableBooks(books).length,
        _ => null,
      },
    );
    return Padding(
      padding: EdgeInsets.fromLTRB(16.w, 20.w, 16.w, 10.w),
      child: Text.rich(
        TextSpan(
          text: context.l10n.authorBooks,
          children: [
            if (count != null && count > 0)
              TextSpan(
                text: ' · $count',
                style: const TextStyle(
                  fontWeight: FontWeight.normal,
                  color: Color(0xFF9E9E9E),
                ),
              ),
          ],
        ),
        style: TextStyle(
          fontFamily: 'Poppins-regular',
          fontSize: 14.sp,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }
}

/// Kitaplar ayrı yüklenir; hata olursa yalnızca bu bölüm "tekrar dene" gösterir.
class _AuthorBooks extends StatelessWidget {
  final int authorId;

  const _AuthorBooks({required this.authorId});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<BookByAuthorIdCubit, BookByAuthorIdState>(
      builder: (context, state) {
        if (state is BookByAuthorIdError) {
          return SliverToBoxAdapter(
            child: ErrorRetryView(
              onRetry: () => context
                  .read<BookByAuthorIdCubit>()
                  .fetchBookByAuthorId(authorId),
            ),
          );
        }
        if (state is! BookByAuthorIdLoaded) {
          return _grid(
              itemCount: 4, itemBuilder: (_, __) => const _BookShimmer());
        }

        final books = _availableBooks(state.books);
        if (books.isEmpty) {
          return SliverToBoxAdapter(
            child: Padding(
              padding: EdgeInsets.symmetric(vertical: 40.w),
              child: Text(
                context.l10n.authorHasNoBooks,
                textAlign: TextAlign.center,
                style:
                    TextStyle(fontFamily: 'Poppins-regular', fontSize: 14.sp),
              ),
            ),
          );
        }
        return _grid(
          itemCount: books.length,
          itemBuilder: (_, index) =>
              BookItem(margin: false, book: books[index]),
        );
      },
    );
  }

  Widget _grid({
    required int itemCount,
    required NullableIndexedWidgetBuilder itemBuilder,
  }) {
    return SliverPadding(
      padding: EdgeInsets.fromLTRB(12.w, 0, 12.w, 20.w),
      sliver: SliverGrid.builder(
        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 2,
          mainAxisExtent: 245.w,
          mainAxisSpacing: 10,
          crossAxisSpacing: 10,
        ),
        itemCount: itemCount,
        itemBuilder: itemBuilder,
      ),
    );
  }
}

class _BookShimmer extends StatelessWidget {
  const _BookShimmer();

  @override
  Widget build(BuildContext context) {
    return Shimmer.fromColors(
      baseColor: Colors.grey[300]!,
      highlightColor: Colors.grey[100]!,
      child: Container(
        decoration: BoxDecoration(
          color: Colors.grey[300],
          borderRadius: BorderRadius.circular(5),
        ),
      ),
    );
  }
}
