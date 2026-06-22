import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:news_reader/features/article_detail/presentation/screens/article_detail_screen.dart';
import 'package:news_reader/features/categories/domain/entities/category_entity.dart';
import 'package:news_reader/features/categories/presentation/bloc/categories_bloc.dart';
import 'package:news_reader/features/categories/presentation/screens/categories_screen.dart';
import 'package:news_reader/features/categories/presentation/screens/category_news_screen.dart';
import 'package:news_reader/features/favorites/presentation/bloc/favorites_bloc.dart';
import 'package:news_reader/features/favorites/presentation/screens/favorites_screen.dart';
import 'package:news_reader/features/home/domain/entities/article_entity.dart';
import 'package:news_reader/features/home/presentation/screens/main_screen.dart';
import 'package:news_reader/features/search/presentation/bloc/search_bloc.dart';
import 'package:news_reader/features/search/presentation/screens/search_screen.dart';
import 'package:news_reader/features/settings/presentation/bloc/theme_bloc.dart';
import 'package:news_reader/features/settings/presentation/screens/settings_screen.dart';
import '../../features/auth/presentation/bloc/auth_bloc.dart';
import '../../features/auth/presentation/screens/splash_screen.dart';
import '../../features/auth/presentation/screens/onboarding_screen.dart';
import '../../features/auth/presentation/screens/login_screen.dart';
import '../../features/auth/presentation/screens/register_screen.dart';
import '../../features/auth/presentation/screens/forgot_password_screen.dart';
import '../di/injection_container.dart';

class AppRouter {
  static const String splash          = '/';
  static const String onboarding      = '/onboarding';
  static const String login           = '/login';
  static const String register        = '/register';
  static const String forgotPass      = '/forgot-password';
  static const String home            = '/home';
  static const String category        = '/category';
  static const String search          = '/search';
  static const String articleDetail   = '/article-detail';
  static const String favorites       = '/favorites';
  static const String settings        = '/settings';
  static const String categories      = '/categories';

  static Route<dynamic> generateRoute(RouteSettings settings) {
    switch (settings.name) {
      case splash:
        return MaterialPageRoute(
          builder: (_) => BlocProvider.value(
            value: sl<AuthBloc>(),
            child: const SplashScreen(),
          ),
        );

      case onboarding:
        return MaterialPageRoute(
          builder: (_) => BlocProvider.value(
            value: sl<AuthBloc>(), // 🌟 Fixed: directly read from dependency injection
            child: const OnboardingScreen(),
          ),
        );

      case login:
        return MaterialPageRoute(
          builder: (_) => BlocProvider.value(
            value: sl<AuthBloc>(), // 🌟 Fixed: use .value so it doesn't auto-dispose the bloc on exit
            child: const LoginScreen(),
          ),
        );

      case register:
        return MaterialPageRoute(
          builder: (_) => BlocProvider.value(
            value: sl<AuthBloc>(), // 🌟 Fixed: directly read from dependency injection
            child: const RegisterScreen(),
          ),
        );

      case forgotPass:
        return MaterialPageRoute(
          builder: (_) => BlocProvider.value(
            value: sl<AuthBloc>(), // 🌟 Fixed: directly read from dependency injection
            child: const ForgotPasswordScreen(),
          ),
        );

      case AppRouter.home:
        return MaterialPageRoute(
          builder: (_) => const MainScreen(),
        );

      case AppRouter.search:
        return MaterialPageRoute(
          builder: (_) => MultiBlocProvider(
            providers: [
              BlocProvider(create: (_) => sl<SearchBloc>()),
              BlocProvider.value(value: sl<FavoritesBloc>()),
            ],
            child: const SearchScreen(),
          ),
        );

      case AppRouter.settings:
        return MaterialPageRoute(
          builder: (_) => BlocProvider.value(
            value: sl<ThemeBloc>(),
            child: const SettingsScreen(),
          ),
        );

      case articleDetail:
        final article = settings.arguments as ArticleEntity;
        return MaterialPageRoute(
          builder: (_) => BlocProvider.value(
            value: sl<FavoritesBloc>(),
            child: ArticleDetailScreen(article: article),
          ),
        );

      case favorites:
        return MaterialPageRoute(
          builder: (_) => BlocProvider.value(
            value: sl<FavoritesBloc>(),
            child: const FavoritesScreen(),
          ),
        );

      case AppRouter.category:
        final cat = settings.arguments as CategoryEntity;
        return MaterialPageRoute(
          builder: (_) => MultiBlocProvider(
            providers: [
              BlocProvider.value(value: sl<FavoritesBloc>()),
              BlocProvider(create: (_) => sl<CategoriesBloc>()),
            ],
            child: CategoryNewsScreen(category: cat),
          ),
        );

      case AppRouter.categories:
        return MaterialPageRoute(
          builder: (_) => const CategoriesScreen(),
        );

      default:
        return MaterialPageRoute(
          builder: (_) => const Scaffold(
            body: Center(child: Text('Page not found')),
          ),
        );
    }
  }
}