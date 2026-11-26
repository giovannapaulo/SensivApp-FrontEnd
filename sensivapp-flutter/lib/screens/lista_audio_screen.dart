
import 'package:flutter/material.dart';
import '../core/app_theme.dart';
import '../models/conteudo.dart';
import '../services/conteudo_service.dart';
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

  bool get ehSom => widget.tipo == 'som';

  @override
  void initState() {
    super.initState();
    futuro = ehSom
        ? ConteudoService.listarSons()
        : ConteudoService.listarMeditacoes();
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
                        const SizedBox(width: 8),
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
