
import 'package:flutter/material.dart';
import '../core/app_theme.dart';
import '../models/conteudo.dart';
import '../services/conteudo_service.dart';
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

  @override
  void initState() {
    super.initState();
    futuro = ConteudoService.listarArtigos();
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
                              Text(
                                artigo.titulo,
                                style: const TextStyle(
                                  fontSize: 17,
                                  fontWeight: FontWeight.bold,
                                  color: AppTheme.texto,
                                ),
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
