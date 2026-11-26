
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
    final url = widget.item.audioUrl;

    if (url == null || url.isEmpty || url == 'pendente') {
      setState(() {
        carregando = false;
        erro = 'O áudio deste conteúdo ainda não está disponível.';
      });
      return;
    }

    try {
      await player.setUrl(url);
    } catch (e) {
      if (!mounted) return;
      setState(() {
        erro = 'Não foi possível carregar este áudio.';
      });
    } finally {
      if (mounted) {
        setState(() => carregando = false);
      }
    }
  }

  Future<void> reproduzir() async {
    if (player.playing) {
      await player.pause();
    } else {
      await player.play();
    }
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
      return '${duracao.inHours}:${minutos.toString().padLeft(2, '0')}:${segundos.toString().padLeft(2, '0')}';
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
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 25, vertical: 20),
          child: Column(
            children: [
              const Spacer(),
              Container(
                width: double.infinity,
                height: 260,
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
                  borderRadius: BorderRadius.circular(30),
                ),
                child: Icon(
                  icone,
                  size: 85,
                  color: AppTheme.lilasEscuro,
                ),
              ),
              const SizedBox(height: 35),
              Text(
                widget.item.titulo,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 23,
                  fontWeight: FontWeight.bold,
                  color: AppTheme.texto,
                ),
              ),
              const SizedBox(height: 12),
              if (widget.item.descricao.isNotEmpty)
                Text(
                  widget.item.descricao,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 14,
                    height: 1.5,
                    color: AppTheme.textoSecundario,
                  ),
                ),
              const SizedBox(height: 30),

              if (carregando)
                const Padding(
                  padding: EdgeInsets.all(20),
                  child: CircularProgressIndicator(
                    color: AppTheme.lilasEscuro,
                  ),
                )
              else if (erro != null)
                Container(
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

                    final valor = posicao.inMilliseconds
                        .toDouble()
                        .clamp(0.0, duracao.inMilliseconds.toDouble());

                    return Column(
                      children: [
                        Slider(
                          value: valor,
                          max: duracao.inMilliseconds > 0
                              ? duracao.inMilliseconds.toDouble()
                              : 1,
                          activeColor: AppTheme.lilasEscuro,
                          inactiveColor: AppTheme.lilasClaro,
                          onChanged: duracao.inMilliseconds > 0
                              ? (valor) {
                                  player.seek(
                                    Duration(milliseconds: valor.toInt()),
                                  );
                                }
                              : null,
                        ),
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 8),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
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
                StreamBuilder<PlayerState>(
                  stream: player.playerStateStream,
                  builder: (context, snapshot) {
                    final estado = snapshot.data;
                    final tocando = estado?.playing ?? false;

                    return Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        IconButton(
                          onPressed: voltar,
                          icon: const Icon(Icons.replay_10_rounded),
                          iconSize: 38,
                          color: AppTheme.lilasEscuro,
                        ),
                        const SizedBox(width: 22),
                        Container(
                          width: 76,
                          height: 76,
                          decoration: const BoxDecoration(
                            color: AppTheme.lilas,
                            shape: BoxShape.circle,
                          ),
                          child: IconButton(
                            onPressed: reproduzir,
                            icon: Icon(
                              tocando
                                  ? Icons.pause_rounded
                                  : Icons.play_arrow_rounded,
                              size: 43,
                            ),
                            color: AppTheme.lilasEscuro,
                          ),
                        ),
                        const SizedBox(width: 22),
                        IconButton(
                          onPressed: avancar,
                          icon: const Icon(Icons.forward_10_rounded),
                          iconSize: 38,
                          color: AppTheme.lilasEscuro,
                        ),
                      ],
                    );
                  },
                ),
              ],
              const Spacer(),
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
