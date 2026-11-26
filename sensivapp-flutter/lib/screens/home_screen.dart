
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../core/app_theme.dart';
import '../providers/auth_provider.dart';
import '../models/conteudo.dart';
import '../services/conteudo_service.dart';
import '../widgets/app_card.dart';
import '../widgets/loading_widget.dart';
import '../widgets/sensiv_app_bar.dart';

class HomeScreen extends StatefulWidget {
  final Function(int) mudarAba;

  const HomeScreen({
    super.key,
    required this.mudarAba,
  });

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  late Future<List<Conteudo>> dicasFuture;

  @override
  void initState() {
    super.initState();
    dicasFuture = ConteudoService.listarDicas();
  }

  @override
  Widget build(BuildContext context) {
    final usuario = context.watch<AuthProvider>().usuario;
    final primeiroNome = usuario?.nome.split(' ').first ?? 'Olá';

    return Column(
      children: [
        const SizedBox(
          height: 70,
          child: SensivAppBar(),
        ),
        Expanded(
          child: SafeArea(
            top: false,
            child: RefreshIndicator(
              color: AppTheme.lilasEscuro,
              onRefresh: () async {
                setState(() {
                  dicasFuture = ConteudoService.listarDicas();
                });
                await dicasFuture;
              },
              child: ListView(
                padding: const EdgeInsets.fromLTRB(22, 18, 22, 30),
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'Olá,',
                              style: TextStyle(
                                fontSize: 16,
                                color: AppTheme.textoSecundario,
                              ),
                            ),
                            const SizedBox(height: 3),
                            Text(
                              primeiroNome,
                              style: const TextStyle(
                                fontSize: 27,
                                fontWeight: FontWeight.bold,
                                color: AppTheme.texto,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Container(
                        width: 48,
                        height: 48,
                        decoration: const BoxDecoration(
                          color: AppTheme.lilasClaro,
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(
                          Icons.spa_rounded,
                          color: AppTheme.lilasEscuro,
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 25),

                  Container(
                    padding: const EdgeInsets.all(23),
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [
                          AppTheme.lilasClaro,
                          AppTheme.azulClaro,
                        ],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      borderRadius: BorderRadius.circular(25),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Seu espaço de acolhimento',
                          style: TextStyle(
                            fontSize: 21,
                            fontWeight: FontWeight.bold,
                            color: AppTheme.texto,
                          ),
                        ),
                        const SizedBox(height: 9),
                        const Text(
                          'Respeite seu tempo. Pequenos cuidados também fazem diferença.',
                          style: TextStyle(
                            height: 1.5,
                            color: AppTheme.texto,
                          ),
                        ),
                        const SizedBox(height: 17),
                        OutlinedButton(
                          onPressed: () => widget.mudarAba(1),
                          style: OutlinedButton.styleFrom(
                            foregroundColor: AppTheme.lilasEscuro,
                            side: const BorderSide(
                              color: AppTheme.lilasEscuro,
                            ),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(14),
                            ),
                          ),
                          child: const Text('Registrar como estou'),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 28),

                  const Text(
                    'O que você precisa hoje?',
                    style: TextStyle(
                      fontSize: 19,
                      fontWeight: FontWeight.bold,
                      color: AppTheme.texto,
                    ),
                  ),

                  const SizedBox(height: 15),

                  GridView.count(
                    crossAxisCount: 2,
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    crossAxisSpacing: 12,
                    mainAxisSpacing: 12,
                    childAspectRatio: 1.25,
                    children: [
                      _atalho(
                        'Diário de sintomas',
                        Icons.edit_note_rounded,
                        AppTheme.lilasClaro,
                        () => widget.mudarAba(1),
                      ),
                      _atalho(
                        'Artigos',
                        Icons.menu_book_rounded,
                        AppTheme.azulClaro,
                        () => widget.mudarAba(2),
                      ),
                      _atalho(
                        'Sons relaxantes',
                        Icons.headphones_rounded,
                        const Color(0xFFF1ECF9),
                        () => widget.mudarAba(3),
                      ),
                      _atalho(
                        'Meditações',
                        Icons.self_improvement_rounded,
                        const Color(0xFFEAF3F9),
                        () => widget.mudarAba(4),
                      ),
                    ],
                  ),

                  const SizedBox(height: 28),

                  const Text(
                    'Dicas para o seu dia',
                    style: TextStyle(
                      fontSize: 19,
                      fontWeight: FontWeight.bold,
                      color: AppTheme.texto,
                    ),
                  ),

                  const SizedBox(height: 14),

                  FutureBuilder<List<Conteudo>>(
                    future: dicasFuture,
                    builder: (context, snapshot) {
                      if (snapshot.connectionState ==
                          ConnectionState.waiting) {
                        return const SizedBox(
                          height: 150,
                          child: LoadingWidget(
                            mensagem: 'Buscando dicas...',
                          ),
                        );
                      }

                      if (snapshot.hasError) {
                        return AppCard(
                          cor: AppTheme.lilasClaro,
                          child: const Text(
                            'Não foi possível carregar as dicas agora.',
                            style: TextStyle(color: AppTheme.texto),
                          ),
                        );
                      }

                      final dicas = snapshot.data ?? [];

                      if (dicas.isEmpty) {
                        return const AppCard(
                          cor: AppTheme.lilasClaro,
                          child: Text(
                            'Novas dicas estarão disponíveis em breve.',
                          ),
                        );
                      }

                      final dicasExibidas = dicas.take(5).toList();

                      return SizedBox(
                        height: 175,
                        child: PageView.builder(
                          itemCount: dicasExibidas.length,
                          controller: PageController(
                            viewportFraction: 0.90,
                          ),
                          itemBuilder: (context, index) {
                            final dica = dicasExibidas[index];

                            return Container(
                              margin: const EdgeInsets.only(right: 12),
                              padding: const EdgeInsets.all(20),
                              decoration: BoxDecoration(
                                gradient: const LinearGradient(
                                  colors: [
                                    Color(0xFFE5D8F7),
                                    Color(0xFFF5DCEB),
                                    Color(0xFFDCEBFA),
                                  ],
                                  begin: Alignment.topLeft,
                                  end: Alignment.bottomRight,
                                ),
                                borderRadius: BorderRadius.circular(23),
                              ),
                              child: Column(
                                crossAxisAlignment:
                                    CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      Container(
                                        padding: const EdgeInsets.all(8),
                                        decoration: BoxDecoration(
                                          color: Colors.white.withOpacity(0.55),
                                          borderRadius:
                                              BorderRadius.circular(12),
                                        ),
                                        child: const Icon(
                                          Icons.lightbulb_outline_rounded,
                                          color: Color(0xFF8069A7),
                                          size: 22,
                                        ),
                                      ),
                                      const SizedBox(width: 10),
                                      Expanded(
                                        child: Text(
                                          dica.titulo,
                                          maxLines: 2,
                                          overflow: TextOverflow.ellipsis,
                                          style: const TextStyle(
                                            fontWeight: FontWeight.bold,
                                            fontSize: 15,
                                            color: AppTheme.texto,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 12),
                                  Expanded(
                                    child: Text(
                                      dica.descricao,
                                      maxLines: 3,
                                      overflow: TextOverflow.ellipsis,
                                      style: const TextStyle(
                                        height: 1.4,
                                        fontSize: 13,
                                        color: AppTheme.textoSecundario,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            );
                          },
                        ),
                      );
                    },
                  ),

                  const SizedBox(height: 20),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _atalho(
    String titulo,
    IconData icone,
    Color cor,
    VoidCallback acao,
  ) {
    return AppCard(
      cor: cor,
      onTap: acao,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Icon(
            icone,
            size: 29,
            color: AppTheme.lilasEscuro,
          ),
          Text(
            titulo,
            style: const TextStyle(
              fontWeight: FontWeight.w600,
              fontSize: 14,
              color: AppTheme.texto,
            ),
          ),
        ],
      ),
    );
  }
}
