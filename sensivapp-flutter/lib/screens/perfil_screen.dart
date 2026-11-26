
import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../providers/auth_provider.dart';
import '../widgets/sensiv_app_bar.dart';

class PerfilScreen extends StatefulWidget {
  const PerfilScreen({super.key});

  @override
  State<PerfilScreen> createState() => _PerfilScreenState();
}

class _PerfilScreenState extends State<PerfilScreen> {
  final ImagePicker _imagePicker = ImagePicker();

  bool _enviandoFoto = false;
  Uint8List? _fotoLocal;
  String? _emailFotoCarregada;

  static const Color roxo = Color(0xFF9B8ACB);
  static const Color azul = Color(0xFF9CC9DC);
  static const Color fundo = Color(0xFFF9F8FC);
  static const Color texto = Color(0xFF49445A);

  static const Duration validadeFoto = Duration(hours: 24);

  String _chaveFoto(String email) {
    return 'sensivapp_foto_${email.toLowerCase().trim()}';
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();

    final usuario = context.read<AuthProvider>().usuario;
    final email = usuario?.email;

    if (email != null &&
        email.isNotEmpty &&
        email != _emailFotoCarregada) {
      _emailFotoCarregada = email;
      _carregarFotoLocal(email);
    }
  }

  Future<void> _carregarFotoLocal(String email) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final dados = prefs.getString(_chaveFoto(email));

      if (dados == null) return;

      final partes = dados.split('|');
      if (partes.length != 2) {
        await prefs.remove(_chaveFoto(email));
        return;
      }

      final dataSalva = int.tryParse(partes[0]);
      if (dataSalva == null) {
        await prefs.remove(_chaveFoto(email));
        return;
      }

      final idade = DateTime.now().millisecondsSinceEpoch - dataSalva;

      if (idade > validadeFoto.inMilliseconds) {
        await prefs.remove(_chaveFoto(email));
        return;
      }

      final bytes = base64Decode(partes[1]);

      if (!mounted) return;

      setState(() {
        _fotoLocal = bytes;
      });
    } catch (_) {
      // Se a foto local estiver inválida, o perfil continua funcionando.
    }
  }

  Future<void> _escolherFoto(ImageSource origem) async {
    Navigator.of(context).pop();

    try {
      final XFile? imagem = await _imagePicker.pickImage(
        source: origem,
        imageQuality: 75,
        maxWidth: 700,
        maxHeight: 700,
      );

      if (imagem == null || !mounted) return;

      setState(() => _enviandoFoto = true);

      final bytes = await imagem.readAsBytes();

      final usuario = context.read<AuthProvider>().usuario;
      final email = usuario?.email;

      if (email == null || email.isEmpty) {
        throw Exception('Não foi possível identificar sua conta.');
      }

      // Salva a foto no próprio dispositivo/navegador por 24 horas.
      final prefs = await SharedPreferences.getInstance();

      final dados = '${DateTime.now().millisecondsSinceEpoch}|'
          '${base64Encode(bytes)}';

      final salvou = await prefs.setString(
        _chaveFoto(email),
        dados,
      );

      if (!salvou) {
        throw Exception('Não foi possível salvar a foto no dispositivo.');
      }

      if (!mounted) return;

      setState(() {
        _fotoLocal = bytes;
        _enviandoFoto = false;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Foto atualizada! Ela ficará salva por 24 horas.'),
          backgroundColor: Color(0xFF83B99A),
        ),
      );
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Não foi possível atualizar a foto: '
            '${e.toString().replaceFirst('Exception: ', '')}',
          ),
          backgroundColor: Colors.redAccent,
        ),
      );
    } finally {
      if (mounted) {
        setState(() => _enviandoFoto = false);
      }
    }
  }

  void _abrirOpcoesFoto() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(24),
        ),
      ),
      builder: (sheetContext) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(24, 20, 24, 28),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 38,
                  height: 4,
                  decoration: BoxDecoration(
                    color: Colors.grey.shade300,
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
                const SizedBox(height: 22),
                const Text(
                  'Foto de perfil',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                    color: texto,
                  ),
                ),
                const SizedBox(height: 20),
                _opcaoFoto(
                  icone: Icons.photo_library_outlined,
                  titulo: 'Escolher da galeria',
                  aoClicar: () => _escolherFoto(ImageSource.gallery),
                ),
                const SizedBox(height: 10),
                _opcaoFoto(
                  icone: Icons.camera_alt_outlined,
                  titulo: 'Tirar uma foto',
                  aoClicar: () => _escolherFoto(ImageSource.camera),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _opcaoFoto({
    required IconData icone,
    required String titulo,
    required VoidCallback aoClicar,
  }) {
    return InkWell(
      onTap: aoClicar,
      borderRadius: BorderRadius.circular(14),
      child: Container(
        padding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 15,
        ),
        decoration: BoxDecoration(
          color: fundo,
          borderRadius: BorderRadius.circular(14),
        ),
        child: Row(
          children: [
            Icon(icone, color: roxo, size: 23),
            const SizedBox(width: 14),
            Text(
              titulo,
              style: const TextStyle(
                color: texto,
                fontSize: 14,
                fontWeight: FontWeight.w600,
              ),
            ),
            const Spacer(),
            const Icon(Icons.chevron_right, color: Colors.grey),
          ],
        ),
      ),
    );
  }

  Future<void> _confirmarSaida() async {
    final confirmar = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          backgroundColor: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          title: const Text(
            'Sair da conta?',
            style: TextStyle(
              color: texto,
              fontWeight: FontWeight.w700,
            ),
          ),
          content: const Text(
            'Você precisará entrar novamente para acessar sua conta.',
            style: TextStyle(color: Colors.black54),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: const Text(
                'Cancelar',
                style: TextStyle(color: Colors.grey),
              ),
            ),
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, true),
              child: const Text(
                'Sair',
                style: TextStyle(
                  color: Colors.redAccent,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ],
        );
      },
    );

    if (confirmar != true || !mounted) return;

    await context.read<AuthProvider>().logout();

    if (!mounted) return;

    Navigator.pushNamedAndRemoveUntil(
      context,
      '/login',
      (route) => false,
    );
  }

  void _abrirTela(String rota) {
    try {
      Navigator.pushNamed(context, rota);
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Essa tela ainda não está disponível.'),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final usuario = context.watch<AuthProvider>().usuario;

    final nome = usuario?.nome ?? 'Usuário';
    final email = usuario?.email ?? '';
    final fotoUrl = usuario?.urlFoto;

    return Scaffold(
      backgroundColor: fundo,
      body: SafeArea(
        child: Column(
          children: [
            const SizedBox(
              height: 70,
              child: SensivAppBar(),
            ),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(22, 12, 22, 28),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Meu perfil',
                      style: TextStyle(
                        fontSize: 25,
                        fontWeight: FontWeight.w800,
                        color: texto,
                      ),
                    ),
                    const SizedBox(height: 5),
                    const Text(
                      'Gerencie suas informações pessoais',
                      style: TextStyle(
                        fontSize: 13,
                        color: Colors.black54,
                      ),
                    ),
                    const SizedBox(height: 22),

                    // CARTÃO DO PERFIL
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(
                          colors: [
                            Color(0xFFEAE5F7),
                            Color(0xFFE5F1F8),
                          ],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        ),
                        borderRadius: BorderRadius.circular(24),
                      ),
                      child: Row(
                        children: [
                          GestureDetector(
                            onTap: _enviandoFoto ? null : _abrirOpcoesFoto,
                            child: Stack(
                              children: [
                                Container(
                                  width: 76,
                                  height: 76,
                                  decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                    color: Colors.white,
                                    border: Border.all(
                                      color: Colors.white,
                                      width: 3,
                                    ),
                                  ),
                                  child: ClipOval(
                                    child: _enviandoFoto
                                        ? const Center(
                                            child: CircularProgressIndicator(
                                              color: roxo,
                                              strokeWidth: 2.5,
                                            ),
                                          )
                                        : _fotoLocal != null
                                            ? Image.memory(
                                                _fotoLocal!,
                                                fit: BoxFit.cover,
                                                errorBuilder: (
                                                  context,
                                                  error,
                                                  stackTrace,
                                                ) {
                                                  return const Icon(
                                                    Icons.person,
                                                    color: roxo,
                                                    size: 42,
                                                  );
                                                },
                                              )
                                            : (fotoUrl != null &&
                                                    fotoUrl.isNotEmpty)
                                                ? Image.network(
                                                    fotoUrl,
                                                    fit: BoxFit.cover,
                                                    errorBuilder: (
                                                      context,
                                                      error,
                                                      stackTrace,
                                                    ) {
                                                      return const Icon(
                                                        Icons.person,
                                                        color: roxo,
                                                        size: 42,
                                                      );
                                                    },
                                                  )
                                                : const Icon(
                                                    Icons.person,
                                                    color: roxo,
                                                    size: 42,
                                                  ),
                                  ),
                                ),
                                if (!_enviandoFoto)
                                  Positioned(
                                    right: 0,
                                    bottom: 0,
                                    child: Container(
                                      width: 25,
                                      height: 25,
                                      decoration: BoxDecoration(
                                        color: roxo,
                                        shape: BoxShape.circle,
                                        border: Border.all(
                                          color: Colors.white,
                                          width: 2,
                                        ),
                                      ),
                                      child: const Icon(
                                        Icons.camera_alt,
                                        color: Colors.white,
                                        size: 13,
                                      ),
                                    ),
                                  ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  nome,
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    fontSize: 18,
                                    fontWeight: FontWeight.w800,
                                    color: texto,
                                  ),
                                ),
                                const SizedBox(height: 5),
                                Text(
                                  email,
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    fontSize: 12,
                                    color: Color(0xFF777187),
                                  ),
                                ),
                                const SizedBox(height: 8),
                                GestureDetector(
                                  onTap: _enviandoFoto
                                      ? null
                                      : _abrirOpcoesFoto,
                                  child: const Text(
                                    'Alterar foto',
                                    style: TextStyle(
                                      fontSize: 12,
                                      color: Color(0xFF7968AA),
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 28),

                    const Text(
                      'Minha conta',
                      style: TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.w800,
                        color: texto,
                      ),
                    ),
                    const SizedBox(height: 14),

                    // ACESSOS PRINCIPAIS
                    GridView.count(
                      crossAxisCount: 2,
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      mainAxisSpacing: 12,
                      crossAxisSpacing: 12,
                      childAspectRatio: 1.55,
                      children: [
                        _cardPerfil(
                          icone: Icons.person_outline,
                          titulo: 'Dados pessoais',
                          cor: const Color(0xFFECE7F8),
                          corIcone: roxo,
                          aoClicar: () => _abrirTela('/dados-pessoais'),
                        ),
                        _cardPerfil(
                          icone: Icons.favorite_border,
                          titulo: 'Meus favoritos',
                          cor: const Color(0xFFF8EAF0),
                          corIcone: const Color(0xFFD99BB5),
                          aoClicar: () => _abrirTela('/favoritos'),
                        ),
                        _cardPerfil(
                          icone: Icons.sensors,
                          titulo: 'Minhas sensibilidades',
                          cor: const Color(0xFFE4F0F6),
                          corIcone: azul,
                          aoClicar: () => _abrirTela('/sensibilidades'),
                        ),
                        _cardPerfil(
                          icone: Icons.contacts_outlined,
                          titulo: 'Meus contatos',
                          cor: const Color(0xFFE9F1EA),
                          corIcone: const Color(0xFF8BB59A),
                          aoClicar: () => _abrirTela('/contatos'),
                        ),
                      ],
                    ),

                    const SizedBox(height: 12),

                    _botaoSecundario(
                      icone: Icons.task_alt,
                      titulo: 'Minhas tarefas',
                      aoClicar: () => _abrirTela('/tarefas'),
                    ),

                    const SizedBox(height: 10),

                    _botaoSecundario(
                      icone: Icons.logout,
                      titulo: 'Sair da conta',
                      corIcone: Colors.redAccent,
                      corTexto: Colors.redAccent,
                      aoClicar: _confirmarSaida,
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _cardPerfil({
    required IconData icone,
    required String titulo,
    required Color cor,
    required Color corIcone,
    required VoidCallback aoClicar,
  }) {
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(18),
      child: InkWell(
        onTap: aoClicar,
        borderRadius: BorderRadius.circular(18),
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                width: 35,
                height: 35,
                decoration: BoxDecoration(
                  color: cor,
                  borderRadius: BorderRadius.circular(11),
                ),
                child: Icon(
                  icone,
                  color: corIcone,
                  size: 20,
                ),
              ),
              const SizedBox(height: 9),
              Text(
                titulo,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: texto,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _botaoSecundario({
    required IconData icone,
    required String titulo,
    required VoidCallback aoClicar,
    Color corIcone = roxo,
    Color corTexto = texto,
  }) {
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(14),
      child: InkWell(
        onTap: aoClicar,
        borderRadius: BorderRadius.circular(14),
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: 15,
            vertical: 13,
          ),
          child: Row(
            children: [
              Icon(
                icone,
                color: corIcone,
                size: 19,
              ),
              const SizedBox(width: 12),
              Text(
                titulo,
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: corTexto,
                ),
              ),
              const Spacer(),
              const Icon(
                Icons.chevron_right,
                color: Colors.black26,
                size: 19,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
