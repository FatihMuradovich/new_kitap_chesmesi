import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';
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
import 'package:readmore/readmore.dart';
import 'package:shimmer/shimmer.dart';

/// Yazar detayı: fotoğraf, ad, (varsa) açıklama ve yazarın satıştaki kitapları.
@RoutePage()
class AuthorDetailPage extends StatelessWidget {
  final AuthorModel author;

  const AuthorDetailPage({super.key, required this.author});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => di<BookByAuthorIdCubit>()..fetchBookByAuthorId(author.id),
      child: Scaffold(
        appBar: AppBar(title: Text(author.name)),
        body: CustomScrollView(
          slivers: [
            SliverToBoxAdapter(child: _AuthorHeader(author: author)),
            SliverPadding(
              padding: EdgeInsets.fromLTRB(12.w, 20.w, 12.w, 10.w),
              sliver: SliverToBoxAdapter(
                child: Text(
                  context.l10n.authorBooks,
                  style: TextStyle(
                    fontFamily: 'Poppins-regular',
                    fontSize: 16.sp,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
            _AuthorBooks(authorId: author.id),
          ],
        ),
      ),
    );
  }
}

class _AuthorHeader extends StatelessWidget {
  final AuthorModel author;

  const _AuthorHeader({required this.author});

  @override
  Widget build(BuildContext context) {
    final desc = author.desc?.trim() ?? '';
    return Padding(
      padding: EdgeInsets.fromLTRB(12.w, 20.w, 12.w, 0),
      child: Column(
        children: [
          AuthorAvatar(image: author.image, size: 140.w),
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
            SizedBox(height: 12.w),
            ReadMoreText(
              desc,
              trimLines: 5,
              trimMode: TrimMode.Line,
              trimCollapsedText: ' ${context.l10n.readMore}',
              trimExpandedText: ' ${context.l10n.showLess}',
              textAlign: TextAlign.justify,
              style: TextStyle(
                fontFamily: 'Poppins-regular',
                color: Colors.black54,
                fontSize: 12.sp,
              ),
              moreStyle: _linkStyle,
              lessStyle: _linkStyle,
            ),
          ],
        ],
      ),
    );
  }

  TextStyle get _linkStyle => TextStyle(
        fontFamily: 'Poppins-regular',
        fontSize: 12.sp,
        color: CustomColors.orangeColor,
      );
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

  /// Ana sayfa gibi yalnızca satıştaki kitaplar.
  List<BookModel> _availableBooks(List<BookModel> books) =>
      books.where((book) => book.status.toLowerCase() == 'available').toList();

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
