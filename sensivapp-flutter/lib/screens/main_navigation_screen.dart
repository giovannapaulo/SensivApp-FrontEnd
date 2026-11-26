
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:url_launcher/url_launcher.dart';

import '../core/app_theme.dart';
import '../models/contato.dart';
import '../services/contato_service.dart';

import 'home_screen.dart';
import 'diario_screen.dart';
import 'artigos_screen.dart';
import 'lista_audio_screen.dart';
import 'perfil_screen.dart';
import 'contatos_screen.dart';

class MainNavigationScreen extends StatefulWidget {
  const MainNavigationScreen({super.key});

  @override
  State<MainNavigationScreen> createState() => _MainNavigationScreenState();
}

class _MainNavigationScreenState extends State<MainNavigationScreen> {
  int abaAtual = 0;

  void mudarAba(int indice) {
    setState(() => abaAtual = indice);
  }

  Future<void> abrirEmergencia() async {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.white,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      builder: (context) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(22, 15, 22, 25),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 42,
                  height: 5,
                  decoration: BoxDecoration(
                    color: AppTheme.borda,
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
                const SizedBox(height: 22),
                const Icon(
                  Icons.favorite_rounded,
                  color: AppTheme.lilasEscuro,
                  size: 34,
                ),
                const SizedBox(height: 10),
                const Text(
                  'Como podemos ajudar?',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: AppTheme.texto,
                  ),
                ),
                const SizedBox(height: 7),
                const Text(
                  'Escolha o apoio que precisa neste momento.',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: AppTheme.textoSecundario),
                ),
                const SizedBox(height: 22),
                _opcaoEmergencia(
                  icone: Icons.call_rounded,
                  titulo: 'Emergência',
                  descricao: 'Entrar em contato com uma pessoa de confiança',
                  cor: const Color(0xFFFFE4E4),
                  corIcone: Colors.redAccent,
                  acao: () async {
                    Navigator.pop(context);
                    await ligarContato();
                  },
                ),
                const SizedBox(height: 11),
                _opcaoEmergencia(
                  icone: Icons.headphones_rounded,
                  titulo: 'Sons relaxantes',
                  descricao: 'Ouvir sons para ajudar a se acalmar',
                  cor: AppTheme.azulClaro,
                  corIcone: AppTheme.azulEscuro,
                  acao: () {
                    Navigator.pop(context);
                    mudarAba(3);
                  },
                ),
                const SizedBox(height: 11),
                _opcaoEmergencia(
                  icone: Icons.self_improvement_rounded,
                  titulo: 'Meditações',
                  descricao: 'Acessar exercícios de respiração e meditação',
                  cor: AppTheme.lilasClaro,
                  corIcone: AppTheme.lilasEscuro,
                  acao: () {
                    Navigator.pop(context);
                    mudarAba(4);
                  },
                ),
                const SizedBox(height: 15),
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text(
                    'Fechar',
                    style: TextStyle(color: AppTheme.textoSecundario),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _opcaoEmergencia({
    required IconData icone,
    required String titulo,
    required String descricao,
    required Color cor,
    required Color corIcone,
    required VoidCallback acao,
  }) {
    return Material(
      color: cor,
      borderRadius: BorderRadius.circular(18),
      child: InkWell(
        onTap: acao,
        borderRadius: BorderRadius.circular(18),
        child: Padding(
          padding: const EdgeInsets.all(15),
          child: Row(
            children: [
              Icon(icone, color: corIcone, size: 28),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      titulo,
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        color: AppTheme.texto,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      descricao,
                      style: const TextStyle(
                        fontSize: 12,
                        color: AppTheme.textoSecundario,
                      ),
                    ),
                  ],
                ),
              ),
              const Icon(
                Icons.chevron_right_rounded,
                color: AppTheme.textoSecundario,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> ligarContato() async {
    try {
      final contatos = await ContatoService.listar();

      if (!mounted) return;

      if (contatos.isEmpty) {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => const ContatosScreen(),
          ),
        );
        return;
      }

      final Contato contato = contatos.firstWhere(
        (item) => item.principal,
        orElse: () => contatos.first,
      );

      final telefone = contato.telefone.replaceAll(RegExp(r'[^0-9+]'), '');
      final uri = Uri(scheme: 'tel', path: telefone);

      if (await canLaunchUrl(uri)) {
        await launchUrl(uri);
      } else {
        mensagem('Não foi possível abrir o aplicativo de telefone.');
      }
    } catch (e) {
      mensagem('Não foi possível acessar seus contatos.');
    }
  }

  void mensagem(String texto) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(texto)),
    );
  }

  Widget telaAtual() {
    switch (abaAtual) {
      case 0:
        return HomeScreen(mudarAba: mudarAba);
      case 1:
        return const DiarioScreen();
      case 2:
        return const ArtigosScreen();
      case 3:
        return const ListaAudioScreen(tipo: 'som');
      case 4:
        return const ListaAudioScreen(tipo: 'meditacao');
      case 5:
        return const PerfilScreen();
      default:
        return HomeScreen(mudarAba: mudarAba);
    }
  }

  @override
  Widget build(BuildContext context) {
    return CallbackShortcuts(
      bindings: {
        const SingleActivator(LogicalKeyboardKey.f9): abrirEmergencia,
      },
      child: Focus(
        autofocus: true,
        child: Scaffold(
          backgroundColor: Colors.white,
          body: Stack(
            children: [
              Positioned.fill(
                child: AnimatedSwitcher(
                  duration: const Duration(milliseconds: 280),
                  switchInCurve: Curves.easeOutCubic,
                  switchOutCurve: Curves.easeInCubic,
                  transitionBuilder: (child, animation) {
                    final deslocamento = Tween<Offset>(
                      begin: const Offset(0.025, 0),
                      end: Offset.zero,
                    ).animate(animation);

                    return FadeTransition(
                      opacity: animation,
                      child: SlideTransition(
                        position: deslocamento,
                        child: child,
                      ),
                    );
                  },
                  child: KeyedSubtree(
                    key: ValueKey(abaAtual),
                    child: telaAtual(),
                  ),
                ),
              ),
              Positioned(
                right: 18,
                bottom: 82,
                child: FloatingActionButton(
                  heroTag: 'botaoEmergencia',
                  onPressed: abrirEmergencia,
                  backgroundColor: const Color(0xFFE97979),
                  foregroundColor: Colors.white,
                  elevation: 3,
                  tooltip: 'Menu de emergência (F9)',
                  child: const Icon(Icons.favorite_rounded),
                ),
              ),
            ],
          ),
          bottomNavigationBar: Container(
            decoration: BoxDecoration(
              color: Colors.white,
              border: Border(
                top: BorderSide(
                  color: AppTheme.borda.withOpacity(0.8),
                ),
              ),
            ),
            child: NavigationBar(
              height: 68,
              selectedIndex: abaAtual,
              backgroundColor: Colors.white,
              indicatorColor: AppTheme.lilas,
              onDestinationSelected: mudarAba,
              destinations: const [
                NavigationDestination(
                  icon: Icon(Icons.home_outlined),
                  selectedIcon: Icon(Icons.home_rounded),
                  label: 'Início',
                ),
                NavigationDestination(
                  icon: Icon(Icons.edit_note_outlined),
                  selectedIcon: Icon(Icons.edit_note_rounded),
                  label: 'Diário',
                ),
                NavigationDestination(
                  icon: Icon(Icons.menu_book_outlined),
                  selectedIcon: Icon(Icons.menu_book_rounded),
                  label: 'Artigos',
                ),
                NavigationDestination(
                  icon: Icon(Icons.headphones_outlined),
                  selectedIcon: Icon(Icons.headphones_rounded),
                  label: 'Sons',
                ),
                NavigationDestination(
                  icon: Icon(Icons.spa_outlined),
                  selectedIcon: Icon(Icons.spa_rounded),
                  label: 'Meditar',
                ),
                NavigationDestination(
                  icon: Icon(Icons.person_outline),
                  selectedIcon: Icon(Icons.person_rounded),
                  label: 'Perfil',
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
