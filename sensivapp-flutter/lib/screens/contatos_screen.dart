import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import '../core/app_theme.dart';
import '../models/contato.dart';
import '../services/contato_service.dart';
import '../widgets/app_card.dart';
import '../widgets/loading_widget.dart';

class ContatosScreen extends StatefulWidget {
  const ContatosScreen({super.key});

  @override
  State<ContatosScreen> createState() => _ContatosScreenState();
}

class _ContatosScreenState extends State<ContatosScreen> {
  List<Contato> contatos = [];
  bool carregando = true;

  @override
  void initState() {
    super.initState();
    carregar();
  }

  Future<void> carregar() async {
    setState(() => carregando = true);

    try {
      contatos = await ContatoService.listar();
    } catch (e) {
      mensagem(e.toString().replaceFirst('Exception: ', ''));
    } finally {
      if (mounted) setState(() => carregando = false);
    }
  }

  void mensagem(String texto) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(texto)),
    );
  }

  Future<void> ligar(String telefone) async {
    final numero = telefone.replaceAll(RegExp(r'[^0-9+]'), '');
    final uri = Uri(scheme: 'tel', path: numero);

    if (await canLaunchUrl(uri)) {
      await launchUrl(uri);
    } else {
      mensagem('Não foi possível abrir o aplicativo de telefone.');
    }
  }

  Future<void> abrirFormulario({Contato? contato}) async {
    final nomeController = TextEditingController(text: contato?.nome ?? '');
    final telefoneController =
        TextEditingController(text: contato?.telefone ?? '');
    final parentescoController =
        TextEditingController(text: contato?.parentesco ?? '');
    bool principal = contato?.principal ?? false;

    await showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(26)),
      ),
      builder: (context) {
        return StatefulBuilder(
          builder: (context, atualizar) {
            return Padding(
              padding: EdgeInsets.fromLTRB(
                22,
                24,
                22,
                MediaQuery.of(context).viewInsets.bottom + 24,
              ),
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      contato == null ? 'Novo contato' : 'Editar contato',
                      style: const TextStyle(
                        fontSize: 21,
                        fontWeight: FontWeight.bold,
                        color: AppTheme.texto,
                      ),
                    ),
                    const SizedBox(height: 20),
                    TextField(
                      controller: nomeController,
                      decoration: const InputDecoration(
                        labelText: 'Nome',
                        prefixIcon: Icon(Icons.person_outline),
                      ),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: telefoneController,
                      keyboardType: TextInputType.phone,
                      decoration: const InputDecoration(
                        labelText: 'Telefone',
                        prefixIcon: Icon(Icons.phone_outlined),
                      ),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: parentescoController,
                      decoration: const InputDecoration(
                        labelText: 'Parentesco ou relação',
                        prefixIcon: Icon(Icons.people_outline),
                      ),
                    ),
                    CheckboxListTile(
                      contentPadding: EdgeInsets.zero,
                      value: principal,
                      activeColor: AppTheme.lilasEscuro,
                      title: const Text('Contato principal'),
                      onChanged: (valor) {
                        atualizar(() => principal = valor ?? false);
                      },
                    ),
                    const SizedBox(height: 12),
                    ElevatedButton(
                      onPressed: () async {
                        if (nomeController.text.trim().length < 2 ||
                            telefoneController.text.trim().length < 8) {
                          mensagem('Confira o nome e o telefone.');
                          return;
                        }

                        try {
                          if (contato == null) {
                            await ContatoService.criar(
                              nome: nomeController.text.trim(),
                              telefone: telefoneController.text.trim(),
                              parentesco: parentescoController.text.trim(),
                              principal: principal,
                            );
                          } else {
                            await ContatoService.atualizar(
                              id: contato.id,
                              nome: nomeController.text.trim(),
                              telefone: telefoneController.text.trim(),
                              parentesco: parentescoController.text.trim(),
                              principal: principal,
                            );
                          }

                          if (context.mounted) {
                            Navigator.pop(context);
                          }
                          await carregar();
                        } catch (e) {
                          mensagem(e.toString());
                        }
                      },
                      child: const Text('Salvar contato'),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );

    nomeController.dispose();
    telefoneController.dispose();
    parentescoController.dispose();
  }

  Future<void> excluir(Contato contato) async {
    final confirmar = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Excluir contato?'),
        content: Text('Deseja remover ${contato.nome} dos seus contatos?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancelar'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Excluir'),
          ),
        ],
      ),
    );

    if (confirmar != true) return;

    try {
      await ContatoService.excluir(contato.id);
      await carregar();
    } catch (e) {
      mensagem(e.toString());
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(title: const Text('Contatos de emergência')),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => abrirFormulario(),
        backgroundColor: AppTheme.lilasEscuro,
        foregroundColor: Colors.white,
        icon: const Icon(Icons.add),
        label: const Text('Adicionar'),
      ),
      body: carregando
          ? const LoadingWidget()
          : RefreshIndicator(
              onRefresh: carregar,
              child: ListView(
                padding: const EdgeInsets.all(22),
                children: [
                  const Text(
                    'Pessoas de confiança',
                    style: TextStyle(
                      fontSize: 23,
                      fontWeight: FontWeight.bold,
                      color: AppTheme.texto,
                    ),
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'Cadastre pessoas que poderão ser contatadas em uma emergência.',
                    style: TextStyle(
                      height: 1.4,
                      color: AppTheme.textoSecundario,
                    ),
                  ),
                  const SizedBox(height: 22),
                  if (contatos.isEmpty)
                    const AppCard(
                      cor: AppTheme.azulClaro,
                      child: Text(
                        'Você ainda não cadastrou contatos de emergência.',
                        style: TextStyle(color: AppTheme.texto),
                      ),
                    ),
                  ...contatos.map((contato) {
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: AppCard(
                        child: Column(
                          children: [
                            Row(
                              children: [
                                Container(
                                  width: 48,
                                  height: 48,
                                  decoration: const BoxDecoration(
                                    color: AppTheme.lilasClaro,
                                    shape: BoxShape.circle,
                                  ),
                                  child: const Icon(
                                    Icons.person_outline,
                                    color: AppTheme.lilasEscuro,
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        contato.nome,
                                        style: const TextStyle(
                                          fontWeight: FontWeight.bold,
                                          color: AppTheme.texto,
                                        ),
                                      ),
                                      Text(
                                        contato.telefone,
                                        style: const TextStyle(
                                          color: AppTheme.textoSecundario,
                                        ),
                                      ),
                                      if (contato.parentesco.isNotEmpty)
                                        Text(
                                          contato.parentesco,
                                          style: const TextStyle(
                                            fontSize: 12,
                                            color: AppTheme.textoSecundario,
                                          ),
                                        ),
                                    ],
                                  ),
                                ),
                                if (contato.principal)
                                  const Icon(
                                    Icons.star_rounded,
                                    color: Color(0xFFD5A33B),
                                  ),
                              ],
                            ),
                            const Divider(height: 24),
                            Row(
                              children: [
                                TextButton.icon(
                                  onPressed: () => ligar(contato.telefone),
                                  icon: const Icon(Icons.call_outlined),
                                  label: const Text('Ligar'),
                                ),
                                const Spacer(),
                                IconButton(
                                  onPressed: () =>
                                      abrirFormulario(contato: contato),
                                  icon: const Icon(Icons.edit_outlined),
                                ),
                                IconButton(
                                  onPressed: () => excluir(contato),
                                  icon: const Icon(
                                    Icons.delete_outline,
                                    color: Colors.redAccent,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    );
                  }),
                  const SizedBox(height: 70),
                ],
              ),
            ),
    );
  }
}
