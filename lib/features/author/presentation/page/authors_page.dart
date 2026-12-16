import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:new_kitap_chesmesi/app/di.dart';
import 'package:new_kitap_chesmesi/app/router/app_router.dart';
import 'package:new_kitap_chesmesi/app/router/app_router.gr.dart';
import 'package:new_kitap_chesmesi/common/widgets/error_retry_view.dart';
import 'package:new_kitap_chesmesi/features/author/domain/model/author_model.dart';
import 'package:new_kitap_chesmesi/features/author/presentation/cubit/authors_cubit.dart';
import 'package:new_kitap_chesmesi/features/author/presentation/widget/author_item.dart';
import 'package:new_kitap_chesmesi/localization/localization.dart';
import 'package:shimmer/shimmer.dart';

/// Tüm yazarlar: iki sütunlu ızgara, sona yaklaşınca sonraki sayfa yüklenir.
@RoutePage()
class AuthorsPage extends StatelessWidget {
  const AuthorsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => di<AuthorsCubit>()..fetchAuthors(),
      child: Scaffold(
        appBar: AppBar(title: Text(context.l10n.authors)),
        body: BlocBuilder<AuthorsCubit, AuthorsState>(
          builder: (context, state) => switch (state) {
            AuthorsInitial() || AuthorsLoading() => const _AuthorsShimmer(),
            AuthorsError() => ErrorRetryView(
                onRetry: context.read<AuthorsCubit>().fetchAuthors,
              ),
            AuthorsLoaded() => _AuthorsGrid(state: state),
          },
        ),
      ),
    );
  }
}

SliverGridDelegate get _gridDelegate =>
    SliverGridDelegateWithFixedCrossAxisCount(
      crossAxisCount: 2,
      mainAxisExtent: 140.w,
      mainAxisSpacing: 12,
      crossAxisSpacing: 12,
    );

EdgeInsets get _gridPadding => EdgeInsets.all(12.w);

class _AuthorsGrid extends StatelessWidget {
  final AuthorsLoaded state;

  const _AuthorsGrid({required this.state});

  /// Sona bu kadar piksel kala sonraki sayfa istenir.
  static const double _loadMoreThreshold = 300;

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<AuthorsCubit>();
    // Yalnızca kullanıcının kaydırması tetikler: hata sonrası liste boyu
    // değişince kendiliğinden yeniden istek atılmaz. 20 yazar her ekranı
    // doldurduğundan ilk sayfa için ayrıca tetikleyici gerekmez.
    return NotificationListener<ScrollUpdateNotification>(
      onNotification: (notification) {
        if (notification.metrics.extentAfter < _loadMoreThreshold) {
          cubit.loadMore();
        }
        return false;
      },
      child: CustomScrollView(
        slivers: [
          SliverPadding(
            padding: _gridPadding,
            sliver: SliverGrid.builder(
              gridDelegate: _gridDelegate,
              itemCount: state.authors.length,
              itemBuilder: (context, index) => _gridItem(state.authors[index]),
            ),
          ),
          if (state.isLoadingMore)
            SliverToBoxAdapter(
              child: Padding(
                padding: EdgeInsets.only(bottom: 20.w),
                child: const Center(child: CircularProgressIndicator()),
              ),
            ),
        ],
      ),
    );
  }

  Widget _gridItem(AuthorModel author) => AuthorItem(
        author: author,
        avatarSize: 110.w,
        onTap: () => di<AppRouter>().push(AuthorDetailRoute(author: author)),
      );
}

class _AuthorsShimmer extends StatelessWidget {
  const _AuthorsShimmer();

  @override
  Widget build(BuildContext context) {
    return Shimmer.fromColors(
      baseColor: Colors.grey[300]!,
      highlightColor: Colors.grey[100]!,
      child: GridView.builder(
        padding: _gridPadding,
        physics: const NeverScrollableScrollPhysics(),
        gridDelegate: _gridDelegate,
        itemCount: 8,
        itemBuilder: (_, __) => Column(
          children: [
            CircleAvatar(radius: 55.w, backgroundColor: Colors.grey[300]),
            SizedBox(height: 8.w),
            Container(width: 90.w, height: 12.w, color: Colors.grey[300]),
          ],
        ),
      ),
    );
  }
}
