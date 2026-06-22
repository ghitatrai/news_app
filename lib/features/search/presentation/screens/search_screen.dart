import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../../core/router/app_router.dart';
import '../../../../../core/theme/app_colors.dart';
import '../../../../../core/widgets/news_card.dart';
import '../../../../../core/widgets/empty_state_widget.dart';
import '../../../favorites/presentation/bloc/favorites_bloc.dart';
import '../../../favorites/presentation/bloc/favorites_event.dart';
import '../../../favorites/presentation/bloc/favorites_state.dart';
import '../bloc/search_bloc.dart';
import '../bloc/search_event.dart';
import '../bloc/search_state.dart';

class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key});

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  final _controller = TextEditingController();
  final _focusNode = FocusNode();

  @override
  void initState() {
    super.initState();
    // 🌟 FIX: Trigger the dedicated event instead of using the anti-pattern bloc.emit()
    context.read<SearchBloc>().add(const LoadRecentSearches());
    _focusNode.requestFocus();
  }

  @override
  void dispose() {
    _controller.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        titleSpacing: 0,
        title: _SearchBar(
          controller: _controller,
          focusNode: _focusNode,
          onChanged: (q) => context
              .read<SearchBloc>()
              .add(SearchQueryChanged(query: q)),
          onSubmitted: (q) => context
              .read<SearchBloc>()
              .add(SearchSubmitted(query: q)),
          onCleared: () {
            _controller.clear();
            context.read<SearchBloc>().add(const SearchCleared());
          },
        ),
      ),
      body: BlocBuilder<SearchBloc, SearchState>(
        builder: (context, state) {
          return switch (state.status) {
            SearchStatus.idle   => _buildIdle(context, state),
            SearchStatus.loading => const Center(
                child: CircularProgressIndicator(),
              ),
            SearchStatus.success => _buildResults(context, state),
            SearchStatus.empty   => _buildEmpty(state.query),
            SearchStatus.failure => _buildError(context, state),
          };
        },
      ),
    );
  }

  // ─── Idle: Recent Searches ────────────────────────────────────────────────
  Widget _buildIdle(BuildContext context, SearchState state) {
    if (state.recentSearches.isEmpty) {
      return const EmptyStateWidget(
        icon: Icons.search_rounded,
        title: 'Search News',
        subtitle: 'Type to search for articles, topics, or sources.',
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 20, 16, 8),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Recent Searches',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 16,
                ),
              ),
              TextButton(
                onPressed: () => context
                    .read<SearchBloc>()
                    .add(const RecentSearchesCleared()),
                child: const Text('Clear all'),
              ),
            ],
          ),
        ),
        Expanded(
          child: ListView.builder(
            itemCount: state.recentSearches.length,
            itemBuilder: (context, index) {
              final query = state.recentSearches[index];
              return ListTile(
                leading: const Icon(Icons.history, color: Colors.grey),
                title: Text(query),
                trailing: const Icon(
                  Icons.north_west,
                  size: 16,
                  color: Colors.grey,
                ),
                onTap: () {
                  _controller.text = query;
                  // Move focus to the end of the text field upon tap selection
                  _controller.selection = TextSelection.fromPosition(
                    TextPosition(offset: query.length),
                  );
                  context
                      .read<SearchBloc>()
                      .add(RecentSearchTapped(query: query));
                },
              );
            },
          ),
        ),
      ],
    );
  }

  // ─── Results ──────────────────────────────────────────────────────────────
  Widget _buildResults(BuildContext context, SearchState state) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
          child: Text(
            '${state.results.length} results for "${state.query}"',
            style: TextStyle(color: Colors.grey[600], fontSize: 13),
          ),
        ),
        Expanded(
          child: BlocBuilder<FavoritesBloc, FavoritesState>(
            builder: (context, favState) {
              return ListView.builder(
                itemCount: state.results.length,
                itemBuilder: (context, index) {
                  final article = state.results[index];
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
      ],
    );
  }

  // ─── Empty ────────────────────────────────────────────────────────────────
  Widget _buildEmpty(String query) {
    return EmptyStateWidget(
      icon: Icons.search_off_rounded,
      title: 'No Results Found',
      subtitle: 'No articles found for "$query".\nTry different keywords.',
    );
  }

  // ─── Error ────────────────────────────────────────────────────────────────
  Widget _buildError(BuildContext context, SearchState state) {
    return EmptyStateWidget(
      icon: Icons.wifi_off_rounded,
      title: 'Search Failed',
      subtitle: state.errorMessage ?? 'Something went wrong.',
      actionLabel: 'Try Again',
      onAction: () => context
          .read<SearchBloc>()
          .add(SearchSubmitted(query: state.query)),
    );
  }
}

// ─── Search Bar Widget ────────────────────────────────────────────────────────
class _SearchBar extends StatelessWidget {
  final TextEditingController controller;
  final FocusNode focusNode;
  final ValueChanged<String> onChanged;
  final ValueChanged<String> onSubmitted;
  final VoidCallback onCleared;

  const _SearchBar({
    required this.controller,
    required this.focusNode,
    required this.onChanged,
    required this.onSubmitted,
    required this.onCleared,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(right: 16),
      child: TextField(
        controller: controller,
        focusNode: focusNode,
        onChanged: onChanged,
        onSubmitted: onSubmitted,
        textInputAction: TextInputAction.search,
        decoration: InputDecoration(
          hintText: 'Search articles, topics...',
          prefixIcon: const Icon(Icons.search),
          suffixIcon: BlocBuilder<SearchBloc, SearchState>(
            builder: (context, state) {
              return controller.text.isNotEmpty || state.query.isNotEmpty
                  ? IconButton(
                      icon: const Icon(Icons.close),
                      onPressed: onCleared,
                    )
                  : const SizedBox.shrink();
            },
          ),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide.none,
          ),
          filled: true,
          contentPadding: const EdgeInsets.symmetric(vertical: 0),
        ),
      ),
    );
  }
}