import 'package:flutter/material.dart';
import '../core/app_theme.dart';
import '../models/conteudo.dart';
import '../services/favorito_service.dart';
import '../widgets/app_card.dart';
import '../widgets/loading_widget.dart';
import 'artigo_detalhe_screen.dart';
import 'lista_audio_screen.dart';

class FavoritosScreen extends StatefulWidget {
  const FavoritosScreen({super.key});

  @override
  State<FavoritosScreen> createState() => _FavoritosScreenState();
}

class _FavoritosScreenState extends State<FavoritosScreen> {
  bool carregando = true;
  List<Conteudo> artigos = [];
  List<Conteudo> sons = [];
  List<Conteudo> meditacoes = [];

  @override
  void initState() {
    super.initState();
    carregar();
  }

  Future<void> carregar() async {
    setState(() => carregando = true);

    try {
      final resultados = await Future.wait([
        FavoritoService.listarArtigos(),
        FavoritoService.listarSons(),
        FavoritoService.listarMeditacoes(),
      ]);

      artigos = resultados[0];
      sons = resultados[1];
      meditacoes = resultados[2];
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(e.toString())),
        );
      }
    } finally {
      if (mounted) setState(() => carregando = false);
    }
  }

  Widget secao(String titulo, List<Conteudo> itens) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: 22),
        Text(
          titulo,
          style: const TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: AppTheme.texto,
          ),
        ),
        const SizedBox(height: 10),
        if (itens.isEmpty)
          const Text(
            'Nenhum favorito nesta categoria.',
            style: TextStyle(color: AppTheme.textoSecundario),
          ),
        ...itens.map(
          (item) => Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: AppCard(
              child: Row(
                children: [
                  const Icon(
                    Icons.favorite_rounded,
                    color: AppTheme.lilasEscuro,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      item.titulo,
                      style: const TextStyle(
                        fontWeight: FontWeight.w600,
                        color: AppTheme.texto,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Meus favoritos')),
      body: carregando
          ? const LoadingWidget()
          : RefreshIndicator(
              onRefresh: carregar,
              child: ListView(
                padding: const EdgeInsets.all(22),
                children: [
                  secao('Artigos', artigos),
                  secao('Sons relaxantes', sons),
                  secao('Meditações', meditacoes),
                ],
              ),
            ),
    );
  }
}
