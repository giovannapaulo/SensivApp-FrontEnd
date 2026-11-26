
import 'package:flutter/material.dart';
import 'package:speech_to_text/speech_to_text.dart' as stt;
import 'package:intl/intl.dart';
import '../core/app_theme.dart';
import '../models/sintoma.dart';
import '../services/sintoma_service.dart';
import '../widgets/app_card.dart';
import '../widgets/loading_widget.dart';
import '../widgets/erro_widget.dart';

class DiarioScreen extends StatefulWidget {
  const DiarioScreen({super.key});

  @override
  State<DiarioScreen> createState() => _DiarioScreenState();
}

class _DiarioScreenState extends State<DiarioScreen> {
  final TextEditingController textoController = TextEditingController();
  final stt.SpeechToText reconhecimento = stt.SpeechToText();

  List<Sintoma> registros = [];
  bool carregando = true;
  bool gravando = false;
  bool salvando = false;
  bool vozDisponivel = false;
  int nivel = 3;

  @override
  void initState() {
    super.initState();
    carregarRegistros();
    iniciarReconhecimento();
  }

  Future<void> iniciarReconhecimento() async {
    try {
      vozDisponivel = await reconhecimento.initialize(
        onStatus: (status) {
          if (status == 'notListening' && mounted) {
            setState(() => gravando = false);
          }
        },
        onError: (_) {
          if (mounted) setState(() => gravando = false);
        },
      );
      if (mounted) setState(() {});
    } catch (_) {
      vozDisponivel = false;
    }
  }

  Future<void> alternarGravacao() async {
    if (!vozDisponivel) {
      await iniciarReconhecimento();
    }

    if (!vozDisponivel) {
      mensagem(
        'O reconhecimento de voz não está disponível neste dispositivo.',
      );
      return;
    }

    if (gravando) {
      await reconhecimento.stop();
      setState(() => gravando = false);
      return;
    }

    setState(() => gravando = true);

    await reconhecimento.listen(
      localeId: 'pt_BR',
      listenMode: stt.ListenMode.dictation,
      onResult: (resultado) {
        setState(() {
          textoController.text = resultado.recognizedWords;
          textoController.selection = TextSelection.fromPosition(
            TextPosition(offset: textoController.text.length),
          );
        });
      },
    );
  }

  Future<void> carregarRegistros() async {
    setState(() => carregando = true);

    try {
      registros = await SintomaService.listar();
    } catch (e) {
      mensagem(e.toString().replaceFirst('Exception: ', ''));
    } finally {
      if (mounted) setState(() => carregando = false);
    }
  }

  Future<void> salvarRegistro() async {
    if (textoController.text.trim().isEmpty) {
      mensagem('Conte um pouco sobre como você está se sentindo.');
      return;
    }

    setState(() => salvando = true);

    try {
      await SintomaService.criar(
        nivel: nivel,
        anotacoes: textoController.text.trim(),
        origem: gravando ? 'voz' : 'manual',
      );

      textoController.clear();
      await carregarRegistros();

      if (mounted) {
        mensagem('Seu registro foi salvo com sucesso.');
      }
    } catch (e) {
      mensagem(e.toString().replaceFirst('Exception: ', ''));
    } finally {
      if (mounted) setState(() => salvando = false);
    }
  }

  Future<void> editarRegistro(Sintoma registro) async {
    final controller = TextEditingController(
      text: registro.anotacoes,
    );

    int nivelEdicao = registro.nivel;
    bool atualizando = false;

    await showDialog(
      context: context,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (context, atualizarDialog) {
            return AlertDialog(
              backgroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(22),
              ),
              title: const Text(
                'Editar registro',
                style: TextStyle(
                  color: AppTheme.texto,
                  fontSize: 19,
                  fontWeight: FontWeight.bold,
                ),
              ),
              content: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Nível de sobrecarga',
                      style: TextStyle(
                        color: AppTheme.textoSecundario,
                        fontSize: 13,
                      ),
                    ),
                    const SizedBox(height: 10),
                    Row(
                      children: List.generate(5, (index) {
                        final valor = index + 1;
                        final selecionado = nivelEdicao == valor;

                        return Expanded(
                          child: Padding(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 2,
                            ),
                            child: GestureDetector(
                              onTap: () {
                                atualizarDialog(() {
                                  nivelEdicao = valor;
                                });
                              },
                              child: AnimatedContainer(
                                duration: const Duration(milliseconds: 180),
                                height: 42,
                                decoration: BoxDecoration(
                                  color: selecionado
                                      ? corNivel(valor)
                                      : Colors.white,
                                  borderRadius: BorderRadius.circular(11),
                                  border: Border.all(
                                    color: selecionado
                                        ? corNivel(valor)
                                        : AppTheme.borda,
                                  ),
                                ),
                                child: Center(
                                  child: Text(
                                    '$valor',
                                    style: TextStyle(
                                      fontWeight: FontWeight.bold,
                                      color: selecionado
                                          ? Colors.white
                                          : AppTheme.texto,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ),
                        );
                      }),
                    ),
                    const SizedBox(height: 10),
                    Text(
                      'Intensidade: ${nomeNivel(nivelEdicao)}',
                      style: TextStyle(
                        color: corNivel(nivelEdicao),
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 18),
                    const Text(
                      'Anotações',
                      style: TextStyle(
                        color: AppTheme.textoSecundario,
                        fontSize: 13,
                      ),
                    ),
                    const SizedBox(height: 8),
                    TextField(
                      controller: controller,
                      minLines: 4,
                      maxLines: 7,
                      decoration: const InputDecoration(
                        hintText: 'Edite suas anotações...',
                        filled: true,
                        fillColor: Colors.white,
                        alignLabelWithHint: true,
                      ),
                    ),
                  ],
                ),
              ),
              actions: [
                TextButton(
                  onPressed: atualizando
                      ? null
                      : () => Navigator.pop(dialogContext),
                  child: const Text(
                    'Cancelar',
                    style: TextStyle(
                      color: AppTheme.textoSecundario,
                    ),
                  ),
                ),
                ElevatedButton(
                  onPressed: atualizando
                      ? null
                      : () async {
                          if (controller.text.trim().isEmpty) {
                            mensagem('A anotação não pode ficar vazia.');
                            return;
                          }

                          atualizarDialog(() {
                            atualizando = true;
                          });

                          try {
                            await SintomaService.atualizar(
                              id: registro.id,
                              nivel: nivelEdicao,
                              anotacoes: controller.text.trim(),
                            );

                            if (!mounted) return;

                            Navigator.pop(dialogContext);
                            await carregarRegistros();

                            if (mounted) {
                              mensagem('Registro atualizado com sucesso.');
                            }
                          } catch (e) {
                            atualizarDialog(() {
                              atualizando = false;
                            });

                            mensagem(
                              e.toString().replaceFirst('Exception: ', ''),
                            );
                          }
                        },
                  child: atualizando
                      ? const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(
                            color: Colors.white,
                            strokeWidth: 2,
                          ),
                        )
                      : const Text('Salvar alterações'),
                ),
              ],
            );
          },
        );
      },
    );

    controller.dispose();
  }

  Future<void> excluirRegistro(Sintoma registro) async {
    final confirmar = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          backgroundColor: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(22),
          ),
          title: const Text(
            'Excluir registro?',
            style: TextStyle(
              color: AppTheme.texto,
              fontWeight: FontWeight.bold,
            ),
          ),
          content: const Text(
            'Tem certeza de que deseja excluir este registro do diário? '
            'Essa ação não poderá ser desfeita.',
            style: TextStyle(
              color: AppTheme.textoSecundario,
              height: 1.4,
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: const Text(
                'Cancelar',
                style: TextStyle(
                  color: AppTheme.textoSecundario,
                ),
              ),
            ),
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, true),
              child: const Text(
                'Excluir',
                style: TextStyle(
                  color: Colors.redAccent,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ],
        );
      },
    );

    if (confirmar != true) return;

    try {
      await SintomaService.excluir(registro.id);

      await carregarRegistros();

      if (mounted) {
        mensagem('Registro excluído com sucesso.');
      }
    } catch (e) {
      mensagem(e.toString().replaceFirst('Exception: ', ''));
    }
  }

  Color corNivel(int valor) {
    if (valor <= 2) return const Color(0xFF5EAA78);
    if (valor == 3) return const Color(0xFFD5A33B);
    return const Color(0xFFD76A6A);
  }

  Color fundoNivel(int valor) {
    if (valor <= 2) return AppTheme.verde;
    if (valor == 3) return AppTheme.amarelo;
    return AppTheme.vermelho;
  }

  String nomeNivel(int valor) {
    if (valor <= 2) return 'Leve';
    if (valor == 3) return 'Moderado';
    return 'Grave';
  }

  void mensagem(String texto) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(texto),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  @override
  void dispose() {
    textoController.dispose();
    reconhecimento.stop();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: RefreshIndicator(
        color: AppTheme.lilasEscuro,
        onRefresh: carregarRegistros,
        child: ListView(
          padding: const EdgeInsets.all(22),
          children: [
            const Text(
              'Diário de sintomas',
              style: TextStyle(
                fontSize: 25,
                fontWeight: FontWeight.bold,
                color: AppTheme.texto,
              ),
            ),
            const SizedBox(height: 7),
            const Text(
              'Um espaço seguro para registrar como você está.',
              style: TextStyle(color: AppTheme.textoSecundario),
            ),
            const SizedBox(height: 24),
            AppCard(
              cor: AppTheme.lilasClaro,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Como você está se sentindo?',
                    style: TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.bold,
                      color: AppTheme.texto,
                    ),
                  ),
                  const SizedBox(height: 17),
                  const Text(
                    'Nível de sobrecarga',
                    style: TextStyle(color: AppTheme.textoSecundario),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: List.generate(5, (index) {
                      final valor = index + 1;
                      final selecionado = nivel == valor;

                      return Expanded(
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 3),
                          child: GestureDetector(
                            onTap: () => setState(() => nivel = valor),
                            child: AnimatedContainer(
                              duration: const Duration(milliseconds: 180),
                              height: 47,
                              decoration: BoxDecoration(
                                color: selecionado
                                    ? corNivel(valor)
                                    : Colors.white,
                                borderRadius: BorderRadius.circular(13),
                                border: Border.all(
                                  color: selecionado
                                      ? corNivel(valor)
                                      : AppTheme.borda,
                                ),
                              ),
                              child: Center(
                                child: Text(
                                  '$valor',
                                  style: TextStyle(
                                    fontWeight: FontWeight.bold,
                                    color: selecionado
                                        ? Colors.white
                                        : AppTheme.texto,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                      );
                    }),
                  ),
                  const SizedBox(height: 12),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 13,
                      vertical: 8,
                    ),
                    decoration: BoxDecoration(
                      color: fundoNivel(nivel),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      'Intensidade: ${nomeNivel(nivel)}',
                      style: TextStyle(
                        color: corNivel(nivel),
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),
                  TextField(
                    controller: textoController,
                    minLines: 4,
                    maxLines: 7,
                    decoration: const InputDecoration(
                      hintText: 'Escreva aqui o que está sentindo...',
                      filled: true,
                      fillColor: Colors.white,
                      alignLabelWithHint: true,
                    ),
                  ),
                  const SizedBox(height: 13),
                  OutlinedButton.icon(
                    onPressed: alternarGravacao,
                    icon: Icon(
                      gravando ? Icons.stop_rounded : Icons.mic_none_rounded,
                    ),
                    label: Text(
                      gravando ? 'Parar gravação' : 'Registrar por voz',
                    ),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: AppTheme.lilasEscuro,
                      side: const BorderSide(color: AppTheme.lilasEscuro),
                      minimumSize: const Size(double.infinity, 48),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(15),
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  ElevatedButton(
                    onPressed: salvando ? null : salvarRegistro,
                    child: salvando
                        ? const SizedBox(
                            width: 22,
                            height: 22,
                            child: CircularProgressIndicator(
                              color: Colors.white,
                              strokeWidth: 2,
                            ),
                          )
                        : const Text('Salvar registro'),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 28),
            const Text(
              'Seus registros anteriores',
              style: TextStyle(
                fontSize: 19,
                fontWeight: FontWeight.bold,
                color: AppTheme.texto,
              ),
            ),
            const SizedBox(height: 14),
            if (carregando)
              const SizedBox(
                height: 120,
                child: LoadingWidget(),
              )
            else if (registros.isEmpty)
              const AppCard(
                child: Text(
                  'Você ainda não possui registros. Quando quiser, pode começar por aqui.',
                  style: TextStyle(color: AppTheme.textoSecundario),
                ),
              )
            else
              ...registros.map((registro) {
                final data = registro.data == null
                    ? 'Data não informada'
                    : DateFormat('dd/MM/yyyy • HH:mm').format(
                        registro.data!.toLocal(),
                      );

                return Padding(
                  padding: const EdgeInsets.only(bottom: 11),
                  child: AppCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 11,
                                vertical: 6,
                              ),
                              decoration: BoxDecoration(
                                color: fundoNivel(registro.nivel),
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: Text(
                                nomeNivel(registro.nivel),
                                style: TextStyle(
                                  color: corNivel(registro.nivel),
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                            const Spacer(),
                            Text(
                              data,
                              style: const TextStyle(
                                fontSize: 11,
                                color: AppTheme.textoSecundario,
                              ),
                            ),
                            const SizedBox(width: 3),
                            IconButton(
                              onPressed: () => editarRegistro(registro),
                              icon: const Icon(
                                Icons.edit_outlined,
                                size: 18,
                              ),
                              color: AppTheme.lilasEscuro,
                              tooltip: 'Editar registro',
                              visualDensity: VisualDensity.compact,
                              padding: const EdgeInsets.all(5),
                              constraints: const BoxConstraints(
                                minWidth: 30,
                                minHeight: 30,
                              ),
                            ),
                            IconButton(
                              onPressed: () => excluirRegistro(registro),
                              icon: const Icon(
                                Icons.delete_outline_rounded,
                                size: 18,
                              ),
                              color: Colors.redAccent,
                              tooltip: 'Excluir registro',
                              visualDensity: VisualDensity.compact,
                              padding: const EdgeInsets.all(5),
                              constraints: const BoxConstraints(
                                minWidth: 30,
                                minHeight: 30,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        Text(
                          registro.anotacoes.isEmpty
                              ? 'Sem anotações.'
                              : registro.anotacoes,
                          style: const TextStyle(
                            color: AppTheme.texto,
                            height: 1.5,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          registro.origem == 'voz'
                              ? 'Registro por voz'
                              : 'Registro manual',
                          style: const TextStyle(
                            fontSize: 11,
                            color: AppTheme.textoSecundario,
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              }),
          ],
        ),
      ),
    );
  }
}
