
import 'package:flutter/material.dart';
import '../screens/perfil_screen.dart';

class SensivAppBar extends StatelessWidget
    implements PreferredSizeWidget {
  const SensivAppBar({super.key});

  static const Color lilas = Color(0xFFB9A5E8);
  static const Color azul = Color(0xFFDCE8FA);

  @override
  Size get preferredSize => const Size.fromHeight(70);

  void _irParaHome(BuildContext context) {
    Navigator.pushNamedAndRemoveUntil(
      context,
      '/app',
      (route) => false,
    );
  }

  void _abrirPerfil(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => const PerfilScreen(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AppBar(
      backgroundColor: Colors.white,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      automaticallyImplyLeading: false,
      toolbarHeight: 70,
      titleSpacing: 20,
      title: InkWell(
        onTap: () => _irParaHome(context),
        borderRadius: BorderRadius.circular(12),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 38,
              height: 38,
              decoration: BoxDecoration(
                color: lilas.withOpacity(0.15),
                borderRadius: BorderRadius.circular(13),
              ),
              child: const Icon(
                Icons.spa_rounded,
                color: lilas,
                size: 23,
              ),
            ),
            const SizedBox(width: 10),
            const Text(
              'SensivApp',
              style: TextStyle(
                color: Color(0xFF51466B),
                fontSize: 19,
                fontWeight: FontWeight.w700,
                letterSpacing: 0.2,
              ),
            ),
          ],
        ),
      ),
      actions: [
        Padding(
          padding: const EdgeInsets.only(right: 18),
          child: Center(
            child: Material(
              color: azul.withOpacity(0.55),
              shape: const CircleBorder(),
              child: InkWell(
                customBorder: const CircleBorder(),
                onTap: () => _abrirPerfil(context),
                child: const Padding(
                  padding: EdgeInsets.all(10),
                  child: Icon(
                    Icons.person_outline_rounded,
                    color: Color(0xFF75649C),
                    size: 23,
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
