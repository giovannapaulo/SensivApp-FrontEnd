import 'package:flutter/material.dart';
import '../core/app_theme.dart';

class ErroWidget extends StatelessWidget {
  final String mensagem;
  final VoidCallback tentarNovamente;

  const ErroWidget({
    super.key,
    required this.mensagem,
    required this.tentarNovamente,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(25),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.cloud_off_rounded,
              size: 45,
              color: AppTheme.lilasEscuro,
            ),
            const SizedBox(height: 15),
            const Text(
              'Não foi possível carregar',
              style: TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 17,
                color: AppTheme.texto,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              mensagem,
              textAlign: TextAlign.center,
              style: const TextStyle(color: AppTheme.textoSecundario),
            ),
            const SizedBox(height: 18),
            TextButton.icon(
              onPressed: tentarNovamente,
              icon: const Icon(Icons.refresh),
              label: const Text('Tentar novamente'),
            ),
          ],
        ),
      ),
    );
  }
}
