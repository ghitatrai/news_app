import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:dio/dio.dart';
import 'package:get_it/get_it.dart';
import 'package:news_reader/features/auth/di/auth_di.dart';
import 'package:news_reader/features/categories/di/categories_di.dart';
import 'package:news_reader/features/favorites/di/favorites_di.dart';
import 'package:news_reader/features/home/di/home_di.dart';
import 'package:news_reader/features/search/di/search_di.dart';
import 'package:news_reader/features/settings/di/settings_di.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../network/dio_client.dart';
import '../network/network_info.dart';
import '../storage/local_storage.dart';

final sl = GetIt.instance; // sl = Service Locator

Future<void> initDependencies() async {
  // ─── External ────────────────────────────────────────────────────────────
  print("⚙️ DI: Initializing SharedPreferences...");
  final sharedPreferences = await SharedPreferences.getInstance();
  sl.registerLazySingleton<SharedPreferences>(() => sharedPreferences);
  print("⚙️ DI: SharedPreferences Registered!");

  // Connectivity
  sl.registerLazySingleton<Connectivity>(() => Connectivity());

  // ─── Core ─────────────────────────────────────────────────────────────────

  // Local Storage
  sl.registerLazySingleton<LocalStorage>(
    () => LocalStorage(prefs: sl<SharedPreferences>()),
  );

  // Network Info
  sl.registerLazySingleton<NetworkInfo>(
    () => NetworkInfoImpl(connectivity: sl<Connectivity>()),
  );

  // Dio Client
  sl.registerLazySingleton<DioClient>(
    () => DioClient(localStorage: sl<LocalStorage>()),
  );

  // ─── Features ─────────────────────────────────────────────────────────────
  print("⚙️ DI: Initializing feature scopes...");
  
  initAuth();
  initHome();
  initCategories();
  initSearch();
  initFavorites();
  initSettings();

  print("⚙️ DI: Feature registration functions called!");
  
  // 🌟 Verify all registrations are ready
  await sl.allReady();
  print("✅ DI: All components are completely ready!");
}