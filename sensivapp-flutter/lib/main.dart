import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:provider/provider.dart';

import 'core/app_theme.dart';
import 'providers/auth_provider.dart';
import 'screens/splash_screen.dart';
import 'screens/login_screen.dart';
import 'screens/cadastro_screen.dart';
import 'screens/main_navigation_screen.dart';
import 'screens/favoritos_screen.dart';
import 'screens/sensibilidades_screen.dart';
import 'screens/contatos_screen.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const SensivApp());
}

class SensivApp extends StatelessWidget {
  const SensivApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => AuthProvider(),
      child: MaterialApp(
        title: 'SensivApp',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.theme,
        locale: const Locale('pt', 'BR'),
        supportedLocales: const [
          Locale('pt', 'BR'),
          Locale('en', 'US'),
        ],
        localizationsDelegates: const [
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
        home: const SplashScreen(),
        routes: {
         '/login': (_) => const LoginScreen(),
         '/cadastro': (_) => const CadastroScreen(),
         '/app': (_) => const MainNavigationScreen(),
        '/favoritos': (_) => const FavoritosScreen(),
        '/sensibilidades': (_) => const SensibilidadesScreen(),
        '/contatos': (_) => const ContatosScreen(),
        },
      ),
    );
  }
}
