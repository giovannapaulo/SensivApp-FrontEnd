
import 'package:flutter/material.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'package:flutter_markdown/flutter_markdown.dart';
import '../core/app_theme.dart';
import '../models/conteudo.dart';

class ArtigoDetalheScreen extends StatefulWidget {
  final Conteudo artigo;

  const ArtigoDetalheScreen({
    super.key,
    required this.artigo,
  });

  @override
  State<ArtigoDetalheScreen> createState() => _ArtigoDetalheScreenState();
}

class _ArtigoDetalheScreenState extends State<ArtigoDetalheScreen> {
  final FlutterTts tts = FlutterTts();

  bool lendo = false;
  bool pausado = false;
  int inicioPalavra = -1;
  int fimPalavra = -1;

  @override
  void initState() {
    super.initState();

    tts.setLanguage('pt-BR');
    tts.setSpeechRate(0.45);
    tts.setPitch(1.0);

    tts.setProgressHandler((texto, inicio, fim, palavra) {
      if (!mounted) return;
      setState(() {
        inicioPalavra = inicio;
        fimPalavra = fim;
      });
    });

    tts.setCompletionHandler(() {
      if (!mounted) return;
      setState(() {
        lendo = false;
        pausado = false;
        inicioPalavra = -1;
        fimPalavra = -1;
      });
    });

    tts.setCancelHandler(() {
      if (!mounted) return;
      setState(() {
        lendo = false;
        pausado = false;
      });
    });
  }

  Future<void> iniciarLeitura() async {
    if (widget.artigo.conteudo.trim().isEmpty) return;

    await tts.stop();

    setState(() {
      lendo = true;
      pausado = false;
      inicioPalavra = -1;
      fimPalavra = -1;
    });

    await tts.speak(widget.artigo.conteudo);
  }

  Future<void> pausarLeitura() async {
    await tts.pause();
    setState(() => pausado = true);
  }

  Future<void> retomarLeitura() async {
    await tts.speak(widget.artigo.conteudo);
    setState(() {
      lendo = true;
      pausado = false;
    });
  }

  Future<void> pararLeitura() async {
    await tts.stop();
    setState(() {
      lendo = false;
      pausado = false;
      inicioPalavra = -1;
      fimPalavra = -1;
    });
  }

  List<TextSpan> montarTextoDestacado(String texto) {
    if (inicioPalavra < 0 ||
        fimPalavra <= inicioPalavra ||
        inicioPalavra >= texto.length) {
      return [TextSpan(text: texto)];
    }

    final inicio = inicioPalavra.clamp(0, texto.length);
    final fim = fimPalavra.clamp(inicio, texto.length);

    return [
      if (inicio > 0) TextSpan(text: texto.substring(0, inicio)),
      TextSpan(
        text: texto.substring(inicio, fim),
        style: const TextStyle(
          backgroundColor: AppTheme.lilas,
          color: AppTheme.texto,
          fontWeight: FontWeight.bold,
        ),
      ),
      if (fim < texto.length) TextSpan(text: texto.substring(fim)),
    ];
  }

  @override
  void dispose() {
    tts.stop();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final artigo = widget.artigo;

    final conteudoFormatado = artigo.conteudo
        .replaceAll(r'\n', '\n')
        .replaceAll(r'\r', '');

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: const Text('Leitura'),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(22, 12, 22, 35),
        children: [
          if (artigo.imagemUrl != null && artigo.imagemUrl!.isNotEmpty)
            ClipRRect(
              borderRadius: BorderRadius.circular(22),
              child: Image.network(
                artigo.imagemUrl!,
                height: 190,
                fit: BoxFit.cover,
                errorBuilder: (_, __, ___) => const SizedBox.shrink(),
              ),
            ),
          const SizedBox(height: 22),
          if (artigo.categoria.isNotEmpty)
            Text(
              artigo.categoria.toUpperCase(),
              style: const TextStyle(
                color: AppTheme.lilasEscuro,
                fontWeight: FontWeight.bold,
                letterSpacing: 1,
                fontSize: 11,
              ),
            ),
          const SizedBox(height: 8),
          Text(
            artigo.titulo,
            style: const TextStyle(
              fontSize: 25,
              height: 1.25,
              fontWeight: FontWeight.bold,
              color: AppTheme.texto,
            ),
          ),
          const SizedBox(height: 12),
          if (artigo.descricao.isNotEmpty)
            Text(
              artigo.descricao,
              style: const TextStyle(
                fontSize: 15,
                height: 1.5,
                color: AppTheme.textoSecundario,
              ),
            ),
          const SizedBox(height: 20),
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: AppTheme.azulClaro,
              borderRadius: BorderRadius.circular(18),
            ),
            child: Row(
              children: [
                const Icon(
                  Icons.volume_up_rounded,
                  color: AppTheme.azulEscuro,
                ),
                const SizedBox(width: 10),
                const Expanded(
                  child: Text(
                    'Ouça o conteúdo em voz alta',
                    style: TextStyle(
                      fontWeight: FontWeight.w600,
                      color: AppTheme.texto,
                    ),
                  ),
                ),
                if (!lendo)
                  IconButton(
                    onPressed: iniciarLeitura,
                    icon: const Icon(Icons.play_circle_fill_rounded),
                    color: AppTheme.lilasEscuro,
                  )
                else ...[
                  IconButton(
                    onPressed: pausado ? retomarLeitura : pausarLeitura,
                    icon: Icon(
                      pausado ? Icons.play_arrow_rounded : Icons.pause_rounded,
                    ),
                    color: AppTheme.lilasEscuro,
                  ),
                  IconButton(
                    onPressed: pararLeitura,
                    icon: const Icon(Icons.stop_rounded),
                    color: AppTheme.lilasEscuro,
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(height: 24),
          MarkdownBody(
            data: conteudoFormatado,
            selectable: true,
            styleSheet: MarkdownStyleSheet(
              p: const TextStyle(
                fontSize: 16,
                height: 1.85,
                color: AppTheme.texto,
              ),
              h1: const TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: AppTheme.texto,
              ),
              h2: const TextStyle(
                fontSize: 21,
                fontWeight: FontWeight.bold,
                color: AppTheme.texto,
              ),
              h3: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: AppTheme.texto,
              ),
              listBullet: const TextStyle(
                fontSize: 16,
                color: AppTheme.texto,
              ),
              blockquote: const TextStyle(
                fontSize: 16,
                height: 1.7,
                color: AppTheme.textoSecundario,
              ),
              blockquoteDecoration: BoxDecoration(
                color: AppTheme.azulClaro,
                borderRadius: BorderRadius.circular(10),
              ),
              horizontalRuleDecoration: const BoxDecoration(
                border: Border(
                  top: BorderSide(
                    color: AppTheme.azulClaro,
                    width: 1.5,
                  ),
                ),
              ),
              blockSpacing: 16,
              listIndent: 24,
            ),
          ),
        ],
      ),
    );
  }
}
