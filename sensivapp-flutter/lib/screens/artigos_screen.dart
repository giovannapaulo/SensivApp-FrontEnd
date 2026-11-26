
import 'package:flutter/material.dart';
import '../core/app_theme.dart';
import '../models/conteudo.dart';
import '../services/conteudo_service.dart';
import '../services/favorito_service.dart';
import '../widgets/app_card.dart';
import '../widgets/loading_widget.dart';
import 'artigo_detalhe_screen.dart';

class ArtigosScreen extends StatefulWidget {
  const ArtigosScreen({super.key});

  @override
  State<ArtigosScreen> createState() => _ArtigosScreenState();
}

class _ArtigosScreenState extends State<ArtigosScreen> {
  late Future<List<Conteudo>> futuro;
  Set<int> favoritos = {};

  @override
  void initState() {
    super.initState();
    futuro = ConteudoService.listarArtigos();
    carregarFavoritos();
  }

  Future<void> carregarFavoritos() async {
    try {
      final lista = await FavoritoService.listarArtigos();
      if (!mounted) return;

      setState(() {
        favoritos = lista.map((item) => item.id).toSet();
      });
    } catch (_) {}
  }

  Future<void> alternarFavorito(Conteudo artigo) async {
    final jaFavoritado = favoritos.contains(artigo.id);

    try {
      if (jaFavoritado) {
        await FavoritoService.desfavoritar('artigo', artigo.id);
      } else {
        await FavoritoService.favoritar('artigo', artigo.id);
      }

      if (!mounted) return;

      setState(() {
        if (jaFavoritado) {
          favoritos.remove(artigo.id);
        } else {
          favoritos.add(artigo.id);
        }
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            jaFavoritado
                ? 'Artigo removido dos favoritos.'
                : 'Artigo adicionado aos favoritos.',
          ),
          duration: const Duration(seconds: 2),
        ),
      );
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Não foi possível atualizar os favoritos.'),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: FutureBuilder<List<Conteudo>>(
        future: futuro,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const LoadingWidget(mensagem: 'Carregando artigos...');
          }

          if (snapshot.hasError) {
            return Center(
              child: TextButton(
                onPressed: () {
                  setState(() {
                    futuro = ConteudoService.listarArtigos();
                  });
                },
                child: const Text('Erro ao carregar. Tentar novamente'),
              ),
            );
          }

          final artigos = snapshot.data ?? [];

          return ListView(
            padding: const EdgeInsets.all(22),
            children: [
              const Text(
                'Artigos',
                style: TextStyle(
                  fontSize: 25,
                  fontWeight: FontWeight.bold,
                  color: AppTheme.texto,
                ),
              ),
              const SizedBox(height: 7),
              const Text(
                'Informação e acolhimento no seu ritmo.',
                style: TextStyle(color: AppTheme.textoSecundario),
              ),
              const SizedBox(height: 22),
              if (artigos.isEmpty)
                const AppCard(
                  child: Text('Nenhum artigo disponível no momento.'),
                ),
              ...artigos.map((artigo) {
                final favoritado = favoritos.contains(artigo.id);

                return Padding(
                  padding: const EdgeInsets.only(bottom: 15),
                  child: AppCard(
                    padding: EdgeInsets.zero,
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => ArtigoDetalheScreen(artigo: artigo),
                        ),
                      );
                    },
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        ClipRRect(
                          borderRadius: const BorderRadius.vertical(
                            top: Radius.circular(22),
                          ),
                          child: Container(
                            height: 155,
                            width: double.infinity,
                            decoration: const BoxDecoration(
                              gradient: LinearGradient(
                                begin: Alignment.topLeft,
                                end: Alignment.bottomRight,
                                colors: [
                                  Color(0xFFDCD0F5),
                                  Color(0xFFDCE8FA),
                                  Color(0xFFE9DDF5),
                                ],
                              ),
                            ),
                            child: const Padding(
                              padding: EdgeInsets.only(left: 22),
                              child: Align(
                                alignment: Alignment.centerLeft,
                                child: Icon(
                                  Icons.menu_book_rounded,
                                  size: 42,
                                  color: AppTheme.lilasEscuro,
                                ),
                              ),
                            ),
                          ),
                        ),
                        Padding(
                          padding: const EdgeInsets.all(17),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              if (artigo.categoria.isNotEmpty)
                                Text(
                                  artigo.categoria.toUpperCase(),
                                  style: const TextStyle(
                                    fontSize: 10,
                                    letterSpacing: 1,
                                    fontWeight: FontWeight.bold,
                                    color: AppTheme.lilasEscuro,
                                  ),
                                ),
                              const SizedBox(height: 7),
                              Row(
                                children: [
                                  Expanded(
                                    child: Text(
                                      artigo.titulo,
                                      style: const TextStyle(
                                        fontSize: 17,
                                        fontWeight: FontWeight.bold,
                                        color: AppTheme.texto,
                                      ),
                                    ),
                                  ),
                                  IconButton(
                                    onPressed: () => alternarFavorito(artigo),
                                    icon: Icon(
                                      favoritado
                                          ? Icons.favorite_rounded
                                          : Icons.favorite_border_rounded,
                                      color: AppTheme.lilasEscuro,
                                    ),
                                    tooltip: favoritado
                                        ? 'Remover dos favoritos'
                                        : 'Adicionar aos favoritos',
                                  ),
                                ],
                              ),
                              const SizedBox(height: 7),
                              Text(
                                artigo.descricao,
                                maxLines: 3,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  height: 1.45,
                                  color: AppTheme.textoSecundario,
                                ),
                              ),
                              const SizedBox(height: 12),
                              const Row(
                                children: [
                                  Text(
                                    'Ler artigo',
                                    style: TextStyle(
                                      color: AppTheme.lilasEscuro,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                  SizedBox(width: 5),
                                  Icon(
                                    Icons.arrow_forward_rounded,
                                    size: 16,
                                    color: AppTheme.lilasEscuro,
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              }),
            ],
          );
        },
      ),
    );
  }
}
