import 'package:flutter/material.dart';
import '../core/app_theme.dart';

class LoadingWidget extends StatelessWidget {
  final String mensagem;

  const LoadingWidget({
    super.key,
    this.mensagem = 'Carregando...',
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const SizedBox(
            width: 30,
            height: 30,
            child: CircularProgressIndicator(
              strokeWidth: 3,
              color: AppTheme.lilasEscuro,
            ),
          ),
          const SizedBox(height: 15),
          Text(
            mensagem,
            style: const TextStyle(color: AppTheme.textoSecundario),
          ),
        ],
      ),
    );
  }
}
