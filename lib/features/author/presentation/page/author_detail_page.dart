import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:new_kitap_chesmesi/app/di.dart';
import 'package:new_kitap_chesmesi/common/widgets/error_retry_view.dart';
import 'package:new_kitap_chesmesi/features/author/domain/model/author_book_stats.dart';
import 'package:new_kitap_chesmesi/features/author/domain/model/author_model.dart';
import 'package:new_kitap_chesmesi/features/author/presentation/widget/author_avatar.dart';
import 'package:new_kitap_chesmesi/features/book/domain/model/book_model.dart';
import 'package:new_kitap_chesmesi/features/book/presentation/cubit/getBookByAuthorId/book_by_author_id_cubit.dart';
import 'package:new_kitap_chesmesi/features/book/presentation/widget/book_item.dart';
import 'package:new_kitap_chesmesi/localization/localization.dart';
import 'package:shimmer/shimmer.dart';

/// Yazar detayı: degrade başlık, fotoğraf, ad, istatistikler, açıklama ve
/// yazarın satıştaki kitapları.
@RoutePage()
class AuthorDetailPage extends StatelessWidget {
  final AuthorModel author;

  const AuthorDetailPage({super.key, required this.author});

  static const _gradientTop = Color(0xFF445872);
  static const _gradientBottom = Color(0xFF282846);

  /// Degrade başlık çubuğuyla fotoğrafın arkası arasında bölünür; ortak renk
  /// iki parçanın birleştiği yerde kesinti olmamasını sağlar.
  static final _gradientMiddle =
      Color.lerp(_gradientTop, _gradientBottom, 0.6)!;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => di<BookByAuthorIdCubit>()..fetchBookByAuthorId(author.id),
      child: Scaffold(
        appBar: AppBar(
          title: Text(context.l10n.author),
          foregroundColor: Colors.white,
          // Uygulama teması ikonları siyah yapıyor; koyu degradede beyaz olmalı.
          iconTheme: const IconThemeData(color: Colors.white),
          titleTextStyle: TextStyle(
            fontFamily: 'Poppins-regular',
            fontSize: 20,
            color: Colors.white,
          ),
          systemOverlayStyle: SystemUiOverlayStyle.light,
          backgroundColor: _gradientTop,
          surfaceTintColor: Colors.transparent,
          flexibleSpace: _gradient(_gradientTop, _gradientMiddle),
        ),
        body: CustomScrollView(
          slivers: [
            SliverToBoxAdapter(
              child: _AuthorHeader(
                author: author,
                background: _gradient(_gradientMiddle, _gradientBottom),
              ),
            ),
            const SliverToBoxAdapter(child: _BooksHeading()),
            _AuthorBooks(authorId: author.id),
          ],
        ),
      ),
    );
  }

  Widget _gradient(Color from, Color to) => DecoratedBox(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [from, to],
          ),
        ),
      );
}

/// Yüklendiğinde istatistikleri, aksi halde `null` verir.
AuthorBookStats? _statsOf(BookByAuthorIdState state) =>
    state is BookByAuthorIdLoaded ? AuthorBookStats.from(state.books) : null;

class _AuthorHeader extends StatelessWidget {
  final AuthorModel author;
  final Widget background;

  const _AuthorHeader({required this.author, required this.background});

  @override
  Widget build(BuildContext context) {
    final desc = author.desc?.trim() ?? '';
    final avatarSize = 112.w;
    return Column(
      children: [
        // Fotoğrafın üst kısmı degradenin üstünde durur.
        Stack(
          alignment: Alignment.topCenter,
          children: [
            SizedBox(
              height: avatarSize * 0.75,
              width: double.infinity,
              child: background,
            ),
            Padding(
              padding: EdgeInsets.only(top: 6.w),
              child: Container(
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
                  size: avatarSize - 8,
                  initialsOf: author.name,
                ),
              ),
            ),
          ],
        ),
        Padding(
          padding: EdgeInsets.symmetric(horizontal: 16.w),
          child: Column(
            children: [
              SizedBox(height: 12.w),
              Text(
                author.name,
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontFamily: 'Poppins-regular',
                  fontSize: 24.sp,
                  fontWeight: FontWeight.bold,
                ),
              ),
              BlocBuilder<BookByAuthorIdCubit, BookByAuthorIdState>(
                builder: (context, state) {
                  final stats = _statsOf(state);
                  if (stats == null || stats.count == 0) {
                    return const SizedBox.shrink();
                  }
                  return Padding(
                    padding: EdgeInsets.only(top: 16.w),
                    child: _AuthorStats(stats: stats),
                  );
                },
              ),
              if (desc.isNotEmpty) ...[
                SizedBox(height: 14.w),
                _ExpandableBio(text: desc),
              ],
            ],
          ),
        ),
      ],
    );
  }
}

class _AuthorStats extends StatelessWidget {
  final AuthorBookStats stats;

  const _AuthorStats({required this.stats});

  @override
  Widget build(BuildContext context) {
    final average = stats.averageRating;
    const divider = BorderSide(color: Color(0xFFEEEEEE));
    return Container(
      decoration: BoxDecoration(
        border: Border.fromBorderSide(divider),
        borderRadius: BorderRadius.circular(14),
      ),
      child: IntrinsicHeight(
        child: Row(
          children: [
            _cell('${stats.count}', context.l10n.authorBookCountLabel),
            if (average != null) ...[
              const VerticalDivider(width: 1, color: Color(0xFFEEEEEE)),
              _cell(
                '★ ${average.toStringAsFixed(1)}',
                context.l10n.averageRating,
                valueColor: const Color(0xFFF9A825),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _cell(String value, String label, {Color? valueColor}) {
    return Expanded(
      child: Padding(
        padding: EdgeInsets.symmetric(vertical: 10.w),
        child: Column(
          children: [
            Text(
              value,
              style: TextStyle(
                fontFamily: 'Poppins-regular',
                fontSize: 18.sp,
                fontWeight: FontWeight.bold,
                color: valueColor,
              ),
            ),
            Text(
              label,
              style: TextStyle(
                fontFamily: 'Poppins-regular',
                fontSize: 12.sp,
                color: const Color(0xFF757575),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Açıklama 3 satırı aşarsa kısaltılır; altındaki düğmeyle açılıp kapanır.
class _ExpandableBio extends StatefulWidget {
  final String text;

  const _ExpandableBio({required this.text});

  @override
  State<_ExpandableBio> createState() => _ExpandableBioState();
}

class _ExpandableBioState extends State<_ExpandableBio> {
  static const _collapsedLines = 3;
  bool _expanded = false;

  @override
  Widget build(BuildContext context) {
    // Ölçüm ile çizim aynı stili kullanmalı: temanın harf aralığı da dahil.
    final style = DefaultTextStyle.of(context).style.merge(TextStyle(
          fontFamily: 'Poppins-regular',
          fontSize: 14.sp,
          height: 1.5,
          color: const Color(0xFF424242),
        ));
    return LayoutBuilder(
      builder: (context, constraints) {
        final painter = TextPainter(
          text: TextSpan(text: widget.text, style: style),
          maxLines: _collapsedLines,
          textDirection: Directionality.of(context),
          textScaler: MediaQuery.textScalerOf(context),
        )..layout(maxWidth: constraints.maxWidth);
        final overflows = painter.didExceedMaxLines;
        painter.dispose();
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              widget.text,
              style: style,
              maxLines: _expanded ? null : _collapsedLines,
              overflow: _expanded ? null : TextOverflow.ellipsis,
            ),
            if (overflows)
              TextButton(
                onPressed: () => setState(() => _expanded = !_expanded),
                style: TextButton.styleFrom(
                  padding: EdgeInsets.symmetric(vertical: 4.w),
                  minimumSize: Size.zero,
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  foregroundColor: const Color(0xFF445872),
                ),
                child: Text(
                  _expanded ? context.l10n.showLess : context.l10n.readMore,
                  style: TextStyle(
                    fontFamily: 'Poppins-regular',
                    fontSize: 13.5.sp,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
          ],
        );
      },
    );
  }
}

/// "Kitaplary · 4": sayı yalnızca kitaplar yüklendiğinde görünür.
class _BooksHeading extends StatelessWidget {
  const _BooksHeading();

  @override
  Widget build(BuildContext context) {
    final count = _statsOf(context.watch<BookByAuthorIdCubit>().state)?.count;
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
          fontSize: 17.sp,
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
