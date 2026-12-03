import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'providers/foco_provider.dart';
import 'routes/app_routes.dart';
import 'themes/app_theme.dart';

void main() {
  // Asegura que los bindings esten listos antes de inicializar SharedPreferences
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const AppState());
}

class AppState extends StatelessWidget {
  const AppState({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(
          create: (_) => FocoProvider(),
          // false para cargar peliculas y watchlist apenas arranca la app
          lazy: false,
        ),
      ],
      child: const FocoApp(),
    );
  }
}

class FocoApp extends StatelessWidget {
  const FocoApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'foco',
      initialRoute: AppRoutes.initialRoute,
      routes: AppRoutes.routes,
      theme: AppTheme.lightTheme,
    );
  }
}
