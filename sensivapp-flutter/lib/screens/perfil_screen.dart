
import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../providers/auth_provider.dart';
import '../widgets/sensiv_app_bar.dart';
import 'contatos_screen.dart';
import 'favoritos_screen.dart';
import 'sensibilidades_screen.dart';

class PerfilScreen extends StatefulWidget {
  const PerfilScreen({super.key});

  @override
  State<PerfilScreen> createState() => _PerfilScreenState();
}

class _PerfilScreenState extends State<PerfilScreen> {
  final ImagePicker _picker = ImagePicker();

  bool _carregandoFoto = false;
  Uint8List? _fotoLocal;

  static const String _chaveFoto = 'sensivapp_foto_local';
  static const String _chaveDataFoto = 'sensivapp_foto_data';

  final List<String> _tarefas = [
    'Beber água',
    'Fazer uma pausa para descansar',
    'Praticar uma respiração tranquila',
    'Registrar como estou me sentindo',
    'Ouvir uma música relaxante',
  ];

  final List<bool> _tarefasConcluidas = [
    false,
    false,
    false,
    false,
    false,
  ];

  static const Color roxo = Color(0xFF9B83C8);
  static const Color roxoEscuro = Color(0xFF77619F);
  static const Color lilas = Color(0xFFEDE5F8);
  static const Color azul = Color(0xFFE3EFFA);
  static const Color rosa = Color(0xFFF8E8F0);
  static const Color texto = Color(0xFF514B5D);

  @override
  void initState() {
    super.initState();
    _carregarFotoLocal();
  }

  Future<void> _carregarFotoLocal() async {
    try {
      final prefs = await SharedPreferences.getInstance();

      final imagemSalva = prefs.getString(_chaveFoto);
      final dataSalva = prefs.getInt(_chaveDataFoto);

      if (imagemSalva == null || dataSalva == null) return;

      const vinteQuatroHoras = 24 * 60 * 60 * 1000;
      final agora = DateTime.now().millisecondsSinceEpoch;

      if (agora - dataSalva >= vinteQuatroHoras) {
        await prefs.remove(_chaveFoto);
        await prefs.remove(_chaveDataFoto);
        return;
      }

      if (!mounted) return;

      setState(() {
        _fotoLocal = base64Decode(imagemSalva);
      });
    } catch (e) {
      debugPrint('Erro ao carregar foto local: $e');
    }
  }

  Future<void> _escolherFoto(ImageSource origem) async {
    try {
      final XFile? imagem = await _picker.pickImage(
        source: origem,
        imageQuality: 80,
        maxWidth: 800,
      );

      if (imagem == null) return;

      setState(() => _carregandoFoto = true);

      final Uint8List bytes = await imagem.readAsBytes();

      final prefs = await SharedPreferences.getInstance();

      await prefs.setString(
        _chaveFoto,
        base64Encode(bytes),
      );

      await prefs.setInt(
        _chaveDataFoto,
        DateTime.now().millisecondsSinceEpoch,
      );

      if (!mounted) return;

      setState(() {
        _fotoLocal = bytes;
        _carregandoFoto = false;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Foto salva no dispositivo por 24 horas!'),
          backgroundColor: roxoEscuro,
        ),
      );
    } catch (e) {
      if (!mounted) return;

      setState(() => _carregandoFoto = false);

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Não foi possível salvar a foto: $e'),
          backgroundColor: Colors.redAccent,
        ),
      );
    }
  }

  void _mostrarOpcoesFoto() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(24),
        ),
      ),
      builder: (context) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text(
                  'Alterar foto de perfil',
                  style: TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.w600,
                    color: texto,
                  ),
                ),
                const SizedBox(height: 18),
                ListTile(
                  leading: const Icon(
                    Icons.photo_library_outlined,
                    color: roxo,
                  ),
                  title: const Text('Escolher da galeria'),
                  onTap: () {
                    Navigator.pop(context);
                    _escolherFoto(ImageSource.gallery);
                  },
                ),
                ListTile(
                  leading: const Icon(
                    Icons.camera_alt_outlined,
                    color: roxo,
                  ),
                  title: const Text('Tirar uma foto'),
                  onTap: () {
                    Navigator.pop(context);
                    _escolherFoto(ImageSource.camera);
                  },
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  void _abrirTela(Widget tela) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => tela,
      ),
    );
  }

  void _mostrarTarefas() {
    showDialog(
      context: context,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (context, atualizarDialog) {
            final concluidas =
                _tarefasConcluidas.where((item) => item).length;

            return AlertDialog(
              backgroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(22),
              ),
              title: const Text(
                'Minhas tarefas',
                style: TextStyle(
                  color: roxoEscuro,
                  fontWeight: FontWeight.bold,
                  fontSize: 20,
                ),
              ),
              content: SizedBox(
                width: double.maxFinite,
                child: SingleChildScrollView(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Align(
                        alignment: Alignment.centerLeft,
                        child: Text(
                          '$concluidas de ${_tarefas.length} concluídas',
                          style: const TextStyle(
                            color: texto,
                            fontSize: 13,
                          ),
                        ),
                      ),
                      const SizedBox(height: 10),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(10),
                        child: LinearProgressIndicator(
                          value: concluidas / _tarefas.length,
                          minHeight: 7,
                          backgroundColor: lilas,
                          color: roxo,
                        ),
                      ),
                      const SizedBox(height: 12),
                      ...List.generate(_tarefas.length, (index) {
                        return CheckboxListTile(
                          contentPadding: EdgeInsets.zero,
                          controlAffinity:
                              ListTileControlAffinity.leading,
                          activeColor: roxo,
                          title: Text(
                            _tarefas[index],
                            style: TextStyle(
                              fontSize: 14,
                              color: texto,
                              decoration: _tarefasConcluidas[index]
                                  ? TextDecoration.lineThrough
                                  : TextDecoration.none,
                            ),
                          ),
                          value: _tarefasConcluidas[index],
                          onChanged: (valor) {
                            atualizarDialog(() {
                              _tarefasConcluidas[index] =
                                  valor ?? false;
                            });
                          },
                        );
                      }),
                    ],
                  ),
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(dialogContext),
                  child: const Text(
                    'Fechar',
                    style: TextStyle(color: roxoEscuro),
                  ),
                ),
              ],
            );
          },
        );
      },
    );
  }

  Future<void> _sair() async {
    await context.read<AuthProvider>().logout();

    if (!mounted) return;

    Navigator.pushNamedAndRemoveUntil(
      context,
      '/login',
      (route) => false,
    );
  }

  Widget _cardAcesso({
    required IconData icone,
    required String titulo,
    required Color cor,
    required VoidCallback aoClicar,
  }) {
    return Material(
      color: cor,
      borderRadius: BorderRadius.circular(18),
      child: InkWell(
        onTap: aoClicar,
        borderRadius: BorderRadius.circular(18),
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: 12,
            vertical: 17,
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                icone,
                color: roxoEscuro,
                size: 27,
              ),
              const SizedBox(height: 9),
              Text(
                titulo,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: texto,
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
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
    Color cor = roxoEscuro,
  }) {
    return SizedBox(
      width: double.infinity,
      child: OutlinedButton.icon(
        onPressed: aoClicar,
        icon: Icon(icone, size: 19),
        label: Text(titulo),
        style: OutlinedButton.styleFrom(
          foregroundColor: cor,
          side: BorderSide(
            color: cor.withValues(alpha: 0.25),
          ),
          backgroundColor: Colors.white,
          padding: const EdgeInsets.symmetric(vertical: 12),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(13),
          ),
          textStyle: const TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final usuario = auth.usuario;

    final String nome = usuario?.nome ?? 'Usuário';
    final String email = usuario?.email ?? '';

    return Scaffold(
      appBar: const SensivAppBar(),
      backgroundColor: const Color(0xFFFAF9FC),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(18, 16, 18, 28),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [
                      Color(0xFFE9DDF7),
                      Color(0xFFDCE9F8),
                    ],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(23),
                ),
                child: Column(
                  children: [
                    Stack(
                      alignment: Alignment.bottomRight,
                      children: [
                        GestureDetector(
                          onTap: _carregandoFoto
                              ? null
                              : _mostrarOpcoesFoto,
                          child: CircleAvatar(
                            radius: 43,
                            backgroundColor: Colors.white,
                            backgroundImage: _fotoLocal != null
                                ? MemoryImage(_fotoLocal!)
                                : null,
                            child: _carregandoFoto
                                ? const CircularProgressIndicator(
                                    color: roxo,
                                  )
                                : _fotoLocal == null
                                    ? const Icon(
                                        Icons.person_outline,
                                        size: 45,
                                        color: roxo,
                                      )
                                    : null,
                          ),
                        ),
                        if (!_carregandoFoto)
                          GestureDetector(
                            onTap: _mostrarOpcoesFoto,
                            child: Container(
                              padding: const EdgeInsets.all(7),
                              decoration: const BoxDecoration(
                                color: roxo,
                                shape: BoxShape.circle,
                              ),
                              child: const Icon(
                                Icons.camera_alt,
                                size: 15,
                                color: Colors.white,
                              ),
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: 13),
                    Text(
                      nome,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: texto,
                      ),
                    ),
                    if (email.isNotEmpty) ...[
                      const SizedBox(height: 4),
                      Text(
                        email,
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          fontSize: 13,
                          color: texto,
                        ),
                      ),
                    ],
                    const SizedBox(height: 9),
                    TextButton.icon(
                      onPressed: _mostrarOpcoesFoto,
                      icon: const Icon(Icons.edit, size: 15),
                      label: const Text('Alterar foto'),
                      style: TextButton.styleFrom(
                        foregroundColor: roxoEscuro,
                        visualDensity: VisualDensity.compact,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 25),
              const Text(
                'Meu espaço',
                style: TextStyle(
                  color: texto,
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 13),
              GridView.count(
                crossAxisCount: 2,
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                crossAxisSpacing: 12,
                mainAxisSpacing: 12,
                childAspectRatio: 1.55,
                children: [
                  _cardAcesso(
                    icone: Icons.music_note_rounded,
                    titulo: 'Sons favoritos',
                    cor: lilas,
                    aoClicar: () => _abrirTela(
                      const FavoritosScreen(),
                    ),
                  ),
                  _cardAcesso(
                    icone: Icons.spa_outlined,
                    titulo: 'Meditações favoritas',
                    cor: azul,
                    aoClicar: () => _abrirTela(
                      const FavoritosScreen(),
                    ),
                  ),
                  _cardAcesso(
                    icone: Icons.contact_phone_outlined,
                    titulo: 'Contatos',
                    cor: rosa,
                    aoClicar: () => _abrirTela(
                      const ContatosScreen(),
                    ),
                  ),
                  _cardAcesso(
                    icone: Icons.favorite_border,
                    titulo: 'Minhas sensibilidades',
                    cor: const Color(0xFFE9EAF8),
                    aoClicar: () => _abrirTela(
                      const SensibilidadesScreen(),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 25),
              const Text(
                'Outras opções',
                style: TextStyle(
                  color: texto,
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 12),
              _botaoSecundario(
                icone: Icons.check_circle_outline,
                titulo: 'Minhas tarefas',
                aoClicar: _mostrarTarefas,
              ),
              const SizedBox(height: 9),
              _botaoSecundario(
                icone: Icons.info_outline,
                titulo: 'Sobre o SensivApp',
                aoClicar: () {
                  showAboutDialog(
                    context: context,
                    applicationName: 'SensivApp',
                    applicationVersion: '1.0.0',
                    applicationLegalese:
                        'Um espaço de acolhimento e apoio ao bem-estar.',
                  );
                },
              ),
              const SizedBox(height: 9),
              _botaoSecundario(
                icone: Icons.logout,
                titulo: 'Sair da conta',
                cor: Colors.redAccent,
                aoClicar: _sair,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
