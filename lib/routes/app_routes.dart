import 'package:flutter/material.dart';

import '../screens/screens.dart';

/// Configuración centralizada de rutas nombradas para la navegación de foco.
class AppRoutes {
  static const String initialRoute = '/home';

  /// Mapa de rutas registradas para MaterialApp.
  static Map<String, WidgetBuilder> get routes => {
    '/home': (_) => const HomeScreen(),
    '/details': (_) => const DetailsScreen(),
    '/watchlist': (_) => const WatchlistScreen(),
    '/about': (_) => const AboutScreen(),
    '/trailer': (_) => const TrailerScreen(),
  };
}
