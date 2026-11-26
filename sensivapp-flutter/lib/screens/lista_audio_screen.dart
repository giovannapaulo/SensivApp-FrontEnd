import 'package:flutter/material.dart';
import 'package:just_audio/just_audio.dart';
import '../core/app_theme.dart';
import '../models/conteudo.dart';
import '../services/conteudo_service.dart';
import '../widgets/app_card.dart';
import '../widgets/loading_widget.dart';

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
  final AudioPlayer player = AudioPlayer();

  late Future<List<Conteudo>> futuro;
  int? tocandoId;
  bool carregandoAudio = false;
  bool reproduzindo = false;

  bool get ehSom => widget.tipo == 'som';

  @override
  void initState() {
    super.initState();
    futuro = ehSom
        ? ConteudoService.listarSons()
        : ConteudoService.listarMeditacoes();

    player.playerStateStream.listen((estado) {
      if (!mounted) return;
      setState(() {
        reproduzindo = estado.playing;
        if (estado.processingState == ProcessingState.completed) {
          tocandoId = null;
        }
      });
    });
  }

  Future<void> tocar(Conteudo item) async {
    if (item.audioUrl == null ||
        item.audioUrl!.isEmpty ||
        item.audioUrl == 'pendente') {
      mensagem('O áudio deste conteúdo ainda não está disponível.');
      return;
    }

    if (tocandoId == item.id && reproduzindo) {
      await player.pause();
      return;
    }

    if (tocandoId == item.id && !reproduzindo) {
      await player.play();
      return;
    }

    setState(() {
      carregandoAudio = true;
      tocandoId = item.id;
    });

    try {
      await player.setUrl(item.audioUrl!);
      await player.play();
    } catch (e) {
      mensagem('Não foi possível reproduzir este áudio.');
      setState(() => tocandoId = null);
    } finally {
      if (mounted) setState(() => carregandoAudio = false);
    }
  }

  Future<void> parar() async {
    await player.stop();
    setState(() {
      tocandoId = null;
      reproduzindo = false;
    });
  }

  void mensagem(String texto) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(texto),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  @override
  void dispose() {
    player.dispose();
    super.dispose();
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
              if (tocandoId != null)
                AppCard(
                  cor: AppTheme.lilasClaro,
                  child: Row(
                    children: [
                      const Icon(
                        Icons.graphic_eq_rounded,
                        color: AppTheme.lilasEscuro,
                        size: 27,
                      ),
                      const SizedBox(width: 12),
                      const Expanded(
                        child: Text(
                          'Áudio em reprodução',
                          style: TextStyle(
                            fontWeight: FontWeight.w600,
                            color: AppTheme.texto,
                          ),
                        ),
                      ),
                      IconButton(
                        onPressed: parar,
                        icon: const Icon(Icons.stop_circle_outlined),
                        color: AppTheme.lilasEscuro,
                      ),
                    ],
                  ),
                ),
              if (itens.isEmpty)
                const AppCard(
                  child: Text('Nenhum conteúdo disponível no momento.'),
                ),
              ...itens.map((item) {
                final selecionado = tocandoId == item.id;

                return Padding(
                  padding: const EdgeInsets.only(bottom: 13),
                  child: AppCard(
                    cor: selecionado ? AppTheme.lilasClaro : Colors.white,
                    child: Row(
                      children: [
                        Container(
                          width: 54,
                          height: 54,
                          decoration: BoxDecoration(
                            color: ehSom ? AppTheme.azulClaro : AppTheme.lilas,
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
                          onPressed: carregandoAudio && selecionado
                              ? null
                              : () => tocar(item),
                          icon: carregandoAudio && selecionado
                              ? const SizedBox(
                                  width: 18,
                                  height: 18,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                  ),
                                )
                              : Icon(
                                  selecionado && reproduzindo
                                      ? Icons.pause_rounded
                                      : Icons.play_arrow_rounded,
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
