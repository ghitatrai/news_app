import 'package:carousel_slider/carousel_slider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:news_reader/core/widgets/article_card_shimmer.dart';
import 'package:shimmer/shimmer.dart'; // 🌟 Ensure this package is imported for Shimmer.fromColors
import 'package:smooth_page_indicator/smooth_page_indicator.dart';
import '../../../../../core/router/app_router.dart';
import '../../../../../core/theme/app_colors.dart';
import '../../../../../core/widgets/breaking_news_card.dart';
import '../../../../../core/widgets/error_widget.dart';
import '../../../../../core/widgets/news_card.dart';
import '../bloc/home_bloc.dart';
import '../bloc/home_event.dart';
import '../bloc/home_state.dart';

// Note: If CarouselShimmer and NewsListShimmer are custom widgets inside your project, 
// make sure their respective files are imported here if they live in separate paths.

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _carouselIndex = 0;
  final _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    context.read<HomeBloc>().add(const HomeStarted());
    _scrollController.addListener(_onScroll);
  }

  void _onScroll() {
    if (_scrollController.position.pixels >=
        _scrollController.position.maxScrollExtent - 200) {
      context.read<HomeBloc>().add(const HomeLoadMoreHeadlines());
    }
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: _buildAppBar(context),
      body: BlocBuilder<HomeBloc, HomeState>(
        builder: (context, state) {
          return switch (state.status) {
            // 🌟 Updated to render the custom structural skeleton layout instead of LoadingWidget
            HomeStatus.initial || HomeStatus.loading => _buildShimmer(),

            HomeStatus.failure => AppErrorWidget(
                message: state.errorMessage ?? 'Failed to load news',
                onRetry: () =>
                    context.read<HomeBloc>().add(const HomeRefreshed()),
              ),

            HomeStatus.success || HomeStatus.refreshing =>
              _buildContent(context, state),
          };
        },
      ),
    );
  }

  PreferredSizeWidget _buildAppBar(BuildContext context) {
    return AppBar(
      title: Row(
        children: [
          const Icon(Icons.newspaper_rounded, color: AppColors.primary),
          const SizedBox(width: 8),
          const Text(
            'NewsReader',
            style: TextStyle(fontWeight: FontWeight.bold),
          ),
        ],
      ),
      actions: [
        IconButton(
          icon: const Icon(Icons.search),
          onPressed: () =>
              Navigator.pushNamed(context, AppRouter.search),
        ),
        IconButton(
          icon: const Icon(Icons.bookmark_border),
          onPressed: () =>
              Navigator.pushNamed(context, AppRouter.favorites),
        ),
        IconButton(
          icon: const Icon(Icons.settings_outlined),
          onPressed: () =>
              Navigator.pushNamed(context, AppRouter.settings),
        ),
      ],
    );
  }

  // ─── Shimmer Skeleton Builder ──────────────────────────────────────────────
  Widget _buildShimmer() {
    return SingleChildScrollView(
      physics: const NeverScrollableScrollPhysics(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Breaking news header shimmer
          const Padding(
            padding: EdgeInsets.fromLTRB(16, 20, 16, 8),
            child: _ShimmerLine(width: 140, height: 20),
          ),
          const CarouselShimmer(),
          const SizedBox(height: 16),

          // Dots indicator shimmer
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: List.generate(
              5,
              (i) => Container(
                margin: const EdgeInsets.symmetric(horizontal: 3),
                width: i == 0 ? 20 : 8,
                height: 8,
                decoration: BoxDecoration(
                  color: Colors.grey[300],
                  borderRadius: BorderRadius.circular(4),
                ),
              ),
            ),
          ),
          const SizedBox(height: 8),

          // Headlines header shimmer
          const Padding(
            padding: EdgeInsets.fromLTRB(16, 16, 16, 8),
            child: _ShimmerLine(width: 160, height: 20),
          ),
          const NewsListShimmer(itemCount: 5),
        ],
      ),
    );
  }

  // ─── Main Content Grid/List ────────────────────────────────────────────────
  Widget _buildContent(BuildContext context, HomeState state) {
    return RefreshIndicator(
      onRefresh: () async {
        context.read<HomeBloc>().add(const HomeRefreshed());
        await Future.delayed(const Duration(seconds: 1));
      },
      child: CustomScrollView(
        controller: _scrollController,
        slivers: [
          if (state.isOffline)
            SliverToBoxAdapter(child: _buildOfflineBanner()),

          if (state.breakingNews.isNotEmpty) ...[
            const SliverToBoxAdapter(
              child: _SectionHeader(
                title: '🔥 Breaking News',
                showSeeAll: false,
              ),
            ),
            SliverToBoxAdapter(
              child: _buildCarousel(state),
            ),
            SliverToBoxAdapter(
              child: _buildCarouselDots(state),
            ),
          ],

          const SliverToBoxAdapter(
            child: _SectionHeader(title: '📰 Top Headlines'),
          ),

          SliverList(
            delegate: SliverChildBuilderDelegate(
              (context, index) {
                if (index >= state.topHeadlines.length) {
                  return state.hasReachedMax
                      ? const _EndOfListWidget()
                      : const Padding(
                          padding: EdgeInsets.all(16),
                          child: Center(
                            child: CircularProgressIndicator(),
                          ),
                        );
                }
                final article = state.topHeadlines[index];
                return NewsCard(
                  article: article,
                  onTap: () => Navigator.pushNamed(
                    context,
                    AppRouter.articleDetail,
                    arguments: article,
                  ),
                );
              },
              childCount: state.topHeadlines.length + 1,
            ),
          ),

          const SliverToBoxAdapter(child: SizedBox(height: 24)),
        ],
      ),
    );
  }

  Widget _buildCarousel(HomeState state) {
    return CarouselSlider(
      options: CarouselOptions(
        height: 220,
        viewportFraction: 0.92,
        enlargeCenterPage: true,
        autoPlay: true,
        autoPlayInterval: const Duration(seconds: 4),
        onPageChanged: (index, _) =>
            setState(() => _carouselIndex = index),
      ),
      items: state.breakingNews.map((article) {
        return BreakingNewsCard(
          article: article,
          onTap: () => Navigator.pushNamed(
            context,
            AppRouter.articleDetail,
            arguments: article,
          ),
        );
      }).toList(),
    );
  }

  Widget _buildCarouselDots(HomeState state) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: Center(
        child: AnimatedSmoothIndicator(
          activeIndex: _carouselIndex,
          count: state.breakingNews.length,
          effect: const WormEffect(
            activeDotColor: AppColors.primary,
            dotColor: Colors.grey,
            dotHeight: 8,
            dotWidth: 8,
          ),
        ),
      ),
    );
  }

  Widget _buildOfflineBanner() {
    return Container(
      margin: const EdgeInsets.all(16),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      decoration: BoxDecoration(
        color: AppColors.warning.withOpacity(0.15),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: AppColors.warning.withOpacity(0.3)),
      ),
      child: const Row(
        children: [
          Icon(Icons.wifi_off_rounded,
              size: 16, color: AppColors.warning),
          SizedBox(width: 8),
          Text(
            'You\'re offline — showing cached news',
            style: TextStyle(
              color: AppColors.warning,
              fontSize: 13,
            ),
          ),
        ],
      ),
    );
  }
}

// ─── Section Header Widget ────────────────────────────────────────────────────
class _SectionHeader extends StatelessWidget {
  final String title;
  final bool showSeeAll;
  final VoidCallback? onSeeAll;

  const _SectionHeader({
    required this.title,
    this.showSeeAll = true,
    this.onSeeAll,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 20, 16, 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            title,
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
          if (showSeeAll)
            TextButton(
              onPressed: onSeeAll,
              child: const Text('See all'),
            ),
        ],
      ),
    );
  }
}

// ─── End of List Widget ───────────────────────────────────────────────────────
class _EndOfListWidget extends StatelessWidget {
  const _EndOfListWidget();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(24),
      child: Center(
        child: Text(
          '— You\'re all caught up —',
          style: TextStyle(color: Colors.grey[500], fontSize: 13),
        ),
      ),
    );
  }
}

// ─── Dark-Mode Aware Shimmer Line Primitive ───────────────────────────
class _ShimmerLine extends StatelessWidget {
  final double width;
  final double height;
  const _ShimmerLine({required this.width, required this.height});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Shimmer.fromColors(
      baseColor: isDark ? Colors.grey[800]! : Colors.grey[300]!,
      highlightColor: isDark ? Colors.grey[700]! : Colors.grey[100]!,
      child: Container(
        width: width,
        height: height,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(6),
        ),
      ),
    );
  }
}