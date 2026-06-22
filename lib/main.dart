import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'app.dart';
import 'core/di/injection_container.dart';

void main() async {
  // 1. Must be called before any asynchronous initialization work
  WidgetsFlutterBinding.ensureInitialized();

  // 2. Lock app orientation exclusively to portrait mode
  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]);

  // 3. Configure Flutter's engine image cache (Allocating 100 MB max)
  PaintingBinding.instance.imageCache.maximumSizeBytes = 1024 * 1024 * 100;

  // 4. Initialize Dependency Injection layers (repositories, blocs, usecases)
  await initDependencies();

  // 5. Mount and execute the root app widget
  runApp(const NewsReaderApp());
}