import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../../core/di/injection_container.dart';
import '../../../../../core/router/app_router.dart';
import '../../../../../core/widgets/error_widget.dart';
import '../../../../../core/widgets/news_card.dart';
import '../../../categories/domain/entities/category_entity.dart';
import '../../../favorites/presentation/bloc/favorites_bloc.dart';
import '../../../favorites/presentation/bloc/favorites_event.dart';
import '../../../favorites/presentation/bloc/favorites_state.dart';
import '../bloc/categories_bloc.dart';
import '../bloc/categories_event.dart';
import '../bloc/categories_state.dart';

class CategoryNewsScreen extends StatelessWidget {
  final CategoryEntity category;

  const CategoryNewsScreen({super.key, required this.category});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => sl<CategoriesBloc>()
        ..add(CategoryNewsRequested(category: category.id)),
      child: Scaffold(
        appBar: AppBar(
          title: Row(
            children: [
              Icon(category.icon, color: category.color),
              const SizedBox(width: 8),
              Text(
                category.label,
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
            ],
          ),
        ),
        body: BlocBuilder<CategoriesBloc, CategoriesState>(
          builder: (context, state) {
            return switch (state.status) {
              CategoriesStatus.initial ||
              CategoriesStatus.loading =>
                const Center(child: CircularProgressIndicator()),

              CategoriesStatus.failure => AppErrorWidget(
                  message: state.errorMessage ?? 'Failed to load news',
                  onRetry: () => context
                      .read<CategoriesBloc>()
                      .add(const CategoryNewsRefreshed()),
                ),

              CategoriesStatus.success => RefreshIndicator(
                  onRefresh: () async => context
                      .read<CategoriesBloc>()
                      .add(const CategoryNewsRefreshed()),
                  child: BlocBuilder<FavoritesBloc, FavoritesState>(
                    builder: (context, favState) {
                      return ListView.builder(
                        padding: const EdgeInsets.symmetric(vertical: 8),
                        itemCount: state.articles.length,
                        itemBuilder: (context, index) {
                          final article = state.articles[index];
                          return NewsCard(
                            article: article,
                            isFavorite: favState.isFavorite(article.id),
                            onTap: () => Navigator.pushNamed(
                              context,
                              AppRouter.articleDetail,
                              arguments: article,
                            ),
                            onFavoriteTap: () => context
                                .read<FavoritesBloc>()
                                .add(FavoriteToggled(article: article)),
                          );
                        },
                      );
                    },
                  ),
                ),
            };
          },
        ),
      ),
    );
  }
}