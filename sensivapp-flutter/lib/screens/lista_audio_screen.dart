
import 'package:flutter/material.dart';
import '../core/app_theme.dart';
import '../models/conteudo.dart';
import '../services/conteudo_service.dart';
import '../services/favorito_service.dart';
import '../widgets/app_card.dart';
import '../widgets/loading_widget.dart';
import 'player_audio_screen.dart';

class ListaAudioScreen extends StatefulWidget {
  final String tipo;

  const ListaAudioScreen({
    super.key,
    required this.tipo,
  });

  @override
  State<ListaAudioScreen> createState() => _ListaAudioScreenState();
}

class _ListaAudioScreenState extends State<ListaAudioScreen> {
  late Future<List<Conteudo>> futuro;
  Set<int> favoritos = {};

  bool get ehSom => widget.tipo == 'som';

  @override
  void initState() {
    super.initState();

    futuro = ehSom
        ? ConteudoService.listarSons()
        : ConteudoService.listarMeditacoes();

    carregarFavoritos();
  }

  Future<void> carregarFavoritos() async {
    try {
      final lista = ehSom
          ? await FavoritoService.listarSons()
          : await FavoritoService.listarMeditacoes();

      if (!mounted) return;

      setState(() {
        favoritos = lista.map((item) => item.id).toSet();
      });
    } catch (_) {}
  }

  Future<void> alternarFavorito(Conteudo item) async {
    final jaFavoritado = favoritos.contains(item.id);
    final tipo = ehSom ? 'som' : 'meditacao';

    try {
      if (jaFavoritado) {
        await FavoritoService.desfavoritar(tipo, item.id);
      } else {
        await FavoritoService.favoritar(tipo, item.id);
      }

      if (!mounted) return;

      setState(() {
        if (jaFavoritado) {
          favoritos.remove(item.id);
        } else {
          favoritos.add(item.id);
        }
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            jaFavoritado
                ? 'Removido dos favoritos.'
                : 'Adicionado aos favoritos.',
          ),
          duration: const Duration(seconds: 2),
        ),
      );
    } catch (_) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Não foi possível atualizar os favoritos.'),
        ),
      );
    }
  }

  void abrirPlayer(Conteudo item) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => PlayerAudioScreen(
          item: item,
          ehSom: ehSom,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final titulo = ehSom ? 'Sons relaxantes' : 'Meditações';

    return SafeArea(
      child: FutureBuilder<List<Conteudo>>(
        future: futuro,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return LoadingWidget(
              mensagem: 'Carregando $titulo...',
            );
          }

          if (snapshot.hasError) {
            return Center(
              child: TextButton(
                onPressed: () {
                  setState(() {
                    futuro = ehSom
                        ? ConteudoService.listarSons()
                        : ConteudoService.listarMeditacoes();
                  });
                },
                child: const Text('Erro ao carregar. Tentar novamente'),
              ),
            );
          }

          final itens = snapshot.data ?? [];

          return ListView(
            padding: const EdgeInsets.all(22),
            children: [
              Text(
                titulo,
                style: const TextStyle(
                  fontSize: 25,
                  fontWeight: FontWeight.bold,
                  color: AppTheme.texto,
                ),
              ),
              const SizedBox(height: 7),
              Text(
                ehSom
                    ? 'Encontre sons para criar um ambiente mais tranquilo.'
                    : 'Reserve alguns minutos para respirar e cuidar de você.',
                style: const TextStyle(
                  color: AppTheme.textoSecundario,
                  height: 1.4,
                ),
              ),
              const SizedBox(height: 22),
              if (itens.isEmpty)
                const AppCard(
                  child: Text('Nenhum conteúdo disponível no momento.'),
                ),
              ...itens.map((item) {
                final favoritado = favoritos.contains(item.id);

                return Padding(
                  padding: const EdgeInsets.only(bottom: 13),
                  child: AppCard(
                    onTap: () => abrirPlayer(item),
                    child: Row(
                      children: [
                        Container(
                          width: 54,
                          height: 54,
                          decoration: BoxDecoration(
                            color: ehSom
                                ? AppTheme.azulClaro
                                : AppTheme.lilas,
                            borderRadius: BorderRadius.circular(17),
                          ),
                          child: Icon(
                            ehSom
                                ? Icons.headphones_rounded
                                : Icons.self_improvement_rounded,
                            color: AppTheme.lilasEscuro,
                            size: 27,
                          ),
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                item.titulo,
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                  color: AppTheme.texto,
                                ),
                              ),
                              if (item.descricao.isNotEmpty) ...[
                                const SizedBox(height: 5),
                                Text(
                                  item.descricao,
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    fontSize: 12,
                                    height: 1.4,
                                    color: AppTheme.textoSecundario,
                                  ),
                                ),
                              ],
                            ],
                          ),
                        ),
                        IconButton(
                          onPressed: () => alternarFavorito(item),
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
                        IconButton.filled(
                          style: IconButton.styleFrom(
                            backgroundColor: AppTheme.lilas,
                            foregroundColor: AppTheme.lilasEscuro,
                          ),
                          onPressed: () => abrirPlayer(item),
                          icon: const Icon(Icons.play_arrow_rounded),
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
