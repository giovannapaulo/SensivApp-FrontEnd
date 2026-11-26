import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../core/app_theme.dart';
import '../providers/auth_provider.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    iniciar();
  }

  Future<void> iniciar() async {
    await Future.delayed(const Duration(milliseconds: 900));

    if (!mounted) return;

    await context.read<AuthProvider>().verificarLogin();

    if (!mounted) return;

    final autenticado = context.read<AuthProvider>().autenticado;

    Navigator.pushReplacementNamed(
      context,
      autenticado ? '/app' : '/login',
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 92,
              height: 92,
              decoration: const BoxDecoration(
                color: AppTheme.lilasClaro,
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.spa_rounded,
                color: AppTheme.lilasEscuro,
                size: 48,
              ),
            ),
            const SizedBox(height: 22),
            const Text(
              'SensivApp',
              style: TextStyle(
                fontSize: 29,
                fontWeight: FontWeight.bold,
                color: AppTheme.texto,
                letterSpacing: 0.3,
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              'Um espaço para cuidar de você.',
              style: TextStyle(color: AppTheme.textoSecundario),
            ),
            const SizedBox(height: 35),
            const SizedBox(
              width: 25,
              height: 25,
              child: CircularProgressIndicator(
                strokeWidth: 2.5,
                color: AppTheme.lilasEscuro,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
