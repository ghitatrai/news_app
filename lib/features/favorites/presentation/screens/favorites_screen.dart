import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../../core/router/app_router.dart';
import '../../../../../core/widgets/empty_state_widget.dart';
import '../../../../../core/widgets/news_card.dart';
import '../bloc/favorites_bloc.dart';
import '../bloc/favorites_event.dart';
import '../bloc/favorites_state.dart';

class FavoritesScreen extends StatefulWidget {
  const FavoritesScreen({super.key});

  @override
  State<FavoritesScreen> createState() => _FavoritesScreenState();
}

class _FavoritesScreenState extends State<FavoritesScreen> {
  @override
  void initState() {
    super.initState();
    context.read<FavoritesBloc>().add(const FavoritesLoaded());
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Saved Articles',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
      ),
      body: BlocBuilder<FavoritesBloc, FavoritesState>(
        builder: (context, state) {
          if (state.status == FavoritesStatus.loading) {
            return const Center(child: CircularProgressIndicator());
          }

          if (state.favorites.isEmpty) {
            return EmptyStateWidget(
              icon: Icons.bookmark_border_rounded,
              title: 'No Saved Articles',
              subtitle: 'Articles you save will appear here.\nTap the bookmark icon on any article.',
              actionLabel: 'Browse News',
              onAction: () => Navigator.pop(context),
            );
          }

          return ListView.builder(
            padding: const EdgeInsets.symmetric(vertical: 8),
            itemCount: state.favorites.length,
            itemBuilder: (context, index) {
              final article = state.favorites[index];
              return Dismissible(
                key: Key(article.id),
                direction: DismissDirection.endToStart,
                background: Container(
                  alignment: Alignment.centerRight,
                  padding: const EdgeInsets.only(right: 20),
                  margin: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.red,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: const Icon(Icons.delete_outline,
                      color: Colors.white, size: 28),
                ),
                onDismissed: (_) => context
                    .read<FavoritesBloc>()
                    .add(FavoriteRemoved(articleId: article.id)),
                child: NewsCard(
                  article: article,
                  isFavorite: true,
                  onTap: () => Navigator.pushNamed(
                    context,
                    AppRouter.articleDetail,
                    arguments: article,
                  ),
                  onFavoriteTap: () => context
                      .read<FavoritesBloc>()
                      .add(FavoriteToggled(article: article)),
                ),
              );
            },
          );
        },
      ),
    );
  }
}