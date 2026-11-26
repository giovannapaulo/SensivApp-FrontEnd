
import 'dart:async';

import 'package:flutter/material.dart';
import 'package:just_audio/just_audio.dart';

import '../core/app_theme.dart';
import '../models/conteudo.dart';

class PlayerAudioScreen extends StatefulWidget {
  final Conteudo item;
  final bool ehSom;

  const PlayerAudioScreen({
    super.key,
    required this.item,
    required this.ehSom,
  });

  @override
  State<PlayerAudioScreen> createState() => _PlayerAudioScreenState();
}

class _PlayerAudioScreenState extends State<PlayerAudioScreen> {
  final AudioPlayer player = AudioPlayer();

  bool carregando = true;
  String? erro;

  @override
  void initState() {
    super.initState();
    carregarAudio();
  }

  Future<void> carregarAudio() async {
    final url = widget.item.audioUrl?.trim();

    if (url == null || url.isEmpty || url == 'pendente') {
      if (!mounted) return;

      setState(() {
        carregando = false;
        erro = 'O áudio deste conteúdo ainda não está disponível.';
      });
      return;
    }

    final endereco = Uri.tryParse(url);

    if (endereco == null ||
        !endereco.hasScheme ||
        (endereco.scheme != 'https' && endereco.scheme != 'http')) {
      if (!mounted) return;

      setState(() {
        carregando = false;
        erro = 'O endereço do áudio não é uma URL pública válida.';
      });
      return;
    }

    try {
      await player.setUrl(url);

      if (!mounted) return;

      setState(() {
        carregando = false;
        erro = null;
      });

      // Mantém o comportamento antigo: começa a tocar ao abrir.
      unawaited(iniciarReproducao());
    } catch (e) {
      if (!mounted) return;

      setState(() {
        carregando = false;
        erro = 'Não foi possível carregar o áudio. Verifique a URL '
            'e as permissões do arquivo no Supabase.';
      });
    }
  }

  Future<void> iniciarReproducao() async {
    try {
      await player.play();
    } catch (e) {
      if (!mounted) return;

      setState(() {
        erro = 'Não foi possível reproduzir este áudio. '
            'Verifique se o arquivo está acessível no Supabase.';
      });
    }
  }

  Future<void> reproduzir() async {
    if (player.playing) {
      await player.pause();
      return;
    }

    if (player.processingState == ProcessingState.completed) {
      await player.seek(Duration.zero);
    }

    await iniciarReproducao();
  }

  Future<void> voltar() async {
    final atual = player.position.inSeconds;
    final novo = (atual - 10).clamp(0, 999999).toInt();

    await player.seek(Duration(seconds: novo));
  }

  Future<void> avancar() async {
    final atual = player.position.inSeconds;
    final duracao = player.duration?.inSeconds ?? atual + 10;
    final novo = (atual + 10).clamp(0, duracao).toInt();

    await player.seek(Duration(seconds: novo));
  }

  String formatarTempo(Duration duracao) {
    final minutos = duracao.inMinutes.remainder(60);
    final segundos = duracao.inSeconds.remainder(60);

    if (duracao.inHours > 0) {
      return '${duracao.inHours}:'
          '${minutos.toString().padLeft(2, '0')}:'
          '${segundos.toString().padLeft(2, '0')}';
    }

    return '$minutos:${segundos.toString().padLeft(2, '0')}';
  }

  @override
  void dispose() {
    player.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final icone = widget.ehSom
        ? Icons.headphones_rounded
        : Icons.self_improvement_rounded;

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        title: Text(widget.ehSom ? 'Sons relaxantes' : 'Meditações'),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(
            horizontal: 25,
            vertical: 16,
          ),
          child: Column(
            children: [
              const SizedBox(height: 12),

              // Capa menor para deixar os controles visíveis.
              Container(
                width: 145,
                height: 145,
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      Color(0xFFDCD0F5),
                      Color(0xFFDCE8FA),
                      Color(0xFFE9DDF5),
                    ],
                  ),
                  borderRadius: BorderRadius.circular(28),
                ),
                child: Icon(
                  icone,
                  size: 58,
                  color: AppTheme.lilasEscuro,
                ),
              ),

              const SizedBox(height: 22),

              Text(
                widget.item.titulo,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                  color: AppTheme.texto,
                ),
              ),

              if (widget.item.descricao.isNotEmpty) ...[
                const SizedBox(height: 9),
                Text(
                  widget.item.descricao,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 13,
                    height: 1.5,
                    color: AppTheme.textoSecundario,
                  ),
                ),
              ],

              const SizedBox(height: 25),

              if (carregando)
                const Padding(
                  padding: EdgeInsets.all(20),
                  child: CircularProgressIndicator(
                    color: AppTheme.lilasEscuro,
                  ),
                )
              else if (erro != null)
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: AppTheme.azulClaro,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Row(
                    children: [
                      const Icon(
                        Icons.info_outline_rounded,
                        color: AppTheme.azulEscuro,
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          erro!,
                          style: const TextStyle(
                            color: AppTheme.texto,
                            height: 1.4,
                          ),
                        ),
                      ),
                    ],
                  ),
                )
              else ...[
                StreamBuilder<Duration>(
                  stream: player.positionStream,
                  builder: (context, snapshot) {
                    final posicao = snapshot.data ?? Duration.zero;
                    final duracao = player.duration ?? Duration.zero;

                    final maximo = duracao.inMilliseconds > 0
                        ? duracao.inMilliseconds.toDouble()
                        : 1.0;

                    final valor = posicao.inMilliseconds
                        .toDouble()
                        .clamp(0.0, maximo)
                        .toDouble();

                    return Column(
                      children: [
                        Slider(
                          value: valor,
                          max: maximo,
                          activeColor: AppTheme.lilasEscuro,
                          inactiveColor: AppTheme.lilasClaro,
                          onChanged: duracao.inMilliseconds > 0
                              ? (novoValor) {
                                  player.seek(
                                    Duration(
                                      milliseconds: novoValor.round(),
                                    ),
                                  );
                                }
                              : null,
                        ),
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 8),
                          child: Row(
                            mainAxisAlignment:
                                MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                formatarTempo(posicao),
                                style: const TextStyle(
                                  fontSize: 12,
                                  color: AppTheme.textoSecundario,
                                ),
                              ),
                              Text(
                                formatarTempo(duracao),
                                style: const TextStyle(
                                  fontSize: 12,
                                  color: AppTheme.textoSecundario,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    );
                  },
                ),

                const SizedBox(height: 20),

                // Controles de reprodução.
                StreamBuilder<PlayerState>(
                  stream: player.playerStateStream,
                  builder: (context, snapshot) {
                    final tocando = snapshot.data?.playing ?? false;

                    return Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        IconButton(
                          tooltip: 'Voltar 10 segundos',
                          onPressed: voltar,
                          icon: const Icon(Icons.replay_10_rounded),
                          iconSize: 35,
                          color: AppTheme.lilasEscuro,
                        ),

                        const SizedBox(width: 25),

                        Container(
                          width: 64,
                          height: 64,
                          decoration: const BoxDecoration(
                            color: AppTheme.lilas,
                            shape: BoxShape.circle,
                          ),
                          child: IconButton(
                            tooltip: tocando ? 'Pausar' : 'Reproduzir',
                            onPressed: reproduzir,
                            icon: Icon(
                              tocando
                                  ? Icons.pause_rounded
                                  : Icons.play_arrow_rounded,
                              size: 37,
                            ),
                            color: AppTheme.lilasEscuro,
                          ),
                        ),

                        const SizedBox(width: 25),

                        IconButton(
                          tooltip: 'Avançar 10 segundos',
                          onPressed: avancar,
                          icon: const Icon(Icons.forward_10_rounded),
                          iconSize: 35,
                          color: AppTheme.lilasEscuro,
                        ),
                      ],
                    );
                  },
                ),
              ],

              const SizedBox(height: 25),

              TextButton.icon(
                onPressed: () => Navigator.pop(context),
                icon: const Icon(Icons.arrow_back_rounded),
                label: const Text('Voltar para a lista'),
                style: TextButton.styleFrom(
                  foregroundColor: AppTheme.lilasEscuro,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
