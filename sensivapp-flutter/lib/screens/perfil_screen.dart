import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../core/app_theme.dart';
import '../providers/auth_provider.dart';
import '../widgets/app_card.dart';
import 'contatos_screen.dart';
import 'favoritos_screen.dart';
import 'sensibilidades_screen.dart';

class PerfilScreen extends StatelessWidget {
  const PerfilScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final usuario = context.watch<AuthProvider>().usuario;

    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.all(22),
        children: [
          const Text(
            'Meu perfil',
            style: TextStyle(
              fontSize: 25,
              fontWeight: FontWeight.bold,
              color: AppTheme.texto,
            ),
          ),
          const SizedBox(height: 25),
          Center(
            child: Container(
              width: 94,
              height: 94,
              decoration: const BoxDecoration(
                color: AppTheme.lilasClaro,
                shape: BoxShape.circle,
              ),
              child: usuario?.urlFoto != null && usuario!.urlFoto!.isNotEmpty
                  ? ClipOval(
                      child: Image.network(
                        usuario.urlFoto!,
                        fit: BoxFit.cover,
                        errorBuilder: (_, __, ___) => const Icon(
                          Icons.person_rounded,
                          size: 48,
                          color: AppTheme.lilasEscuro,
                        ),
                      ),
                    )
                  : const Icon(
                      Icons.person_rounded,
                      size: 48,
                      color: AppTheme.lilasEscuro,
                    ),
            ),
          ),
          const SizedBox(height: 14),
          Center(
            child: Text(
              usuario?.nome ?? 'Paciente',
              style: const TextStyle(
                fontSize: 21,
                fontWeight: FontWeight.bold,
                color: AppTheme.texto,
              ),
            ),
          ),
          const SizedBox(height: 5),
          Center(
            child: Text(
              usuario?.email ?? '',
              style: const TextStyle(color: AppTheme.textoSecundario),
            ),
          ),
          const SizedBox(height: 30),
          _item(
            context,
            Icons.favorite_border_rounded,
            'Meus favoritos',
            'Artigos, sons e meditações salvos',
            () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => const FavoritosScreen(),
                ),
              );
            },
          ),
          _item(
            context,
            Icons.spa_outlined,
            'Minhas sensibilidades',
            'Gerencie suas sensibilidades',
            () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => const SensibilidadesScreen(),
                ),
              );
            },
          ),
          _item(
            context,
            Icons.emergency_outlined,
            'Contatos de emergência',
            'Pessoas que podem ajudar você',
            () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => const ContatosScreen(),
                ),
              );
            },
          ),
          _item(
            context,
            Icons.info_outline_rounded,
            'Sobre o SensivApp',
            'Um espaço de acolhimento e informação',
            () {
              showAboutDialog(
                context: context,
                applicationName: 'SensivApp',
                applicationVersion: '1.0.0',
                applicationLegalese: 'Cuidado, acolhimento e informação.',
              );
            },
          ),
          const SizedBox(height: 25),
          OutlinedButton.icon(
            onPressed: () async {
              final confirmar = await showDialog<bool>(
                context: context,
                builder: (context) => AlertDialog(
                  title: const Text('Sair da conta?'),
                  content: const Text(
                    'Você precisará entrar novamente para acessar seus dados.',
                  ),
                  actions: [
                    TextButton(
                      onPressed: () => Navigator.pop(context, false),
                      child: const Text('Cancelar'),
                    ),
                    TextButton(
                      onPressed: () => Navigator.pop(context, true),
                      child: const Text('Sair'),
                    ),
                  ],
                ),
              );

              if (confirmar == true && context.mounted) {
                await context.read<AuthProvider>().logout();
                if (context.mounted) {
                  Navigator.of(context).pushNamedAndRemoveUntil(
                    '/login',
                    (route) => false,
                  );
                }
              }
            },
            icon: const Icon(Icons.logout_rounded),
            label: const Text('Sair da conta'),
            style: OutlinedButton.styleFrom(
              foregroundColor: Colors.redAccent,
              side: const BorderSide(color: Color(0xFFFFDADA)),
              minimumSize: const Size(double.infinity, 52),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _item(
    BuildContext context,
    IconData icone,
    String titulo,
    String subtitulo,
    VoidCallback acao,
  ) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: AppCard(
        onTap: acao,
        child: Row(
          children: [
            Container(
              width: 45,
              height: 45,
              decoration: const BoxDecoration(
                color: AppTheme.lilasClaro,
                shape: BoxShape.circle,
              ),
              child: Icon(icone, color: AppTheme.lilasEscuro),
            ),
            const SizedBox(width: 13),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    titulo,
                    style: const TextStyle(
                      fontWeight: FontWeight.w600,
                      color: AppTheme.texto,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    subtitulo,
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
    );
  }
}
