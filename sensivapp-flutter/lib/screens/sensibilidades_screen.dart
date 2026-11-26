import 'package:flutter/material.dart';
import '../core/app_theme.dart';
import '../services/api_service.dart';
import '../widgets/app_card.dart';
import '../widgets/loading_widget.dart';

class SensibilidadesScreen extends StatefulWidget {
  const SensibilidadesScreen({super.key});

  @override
  State<SensibilidadesScreen> createState() => _SensibilidadesScreenState();
}

class _SensibilidadesScreenState extends State<SensibilidadesScreen> {
  List<dynamic> tags = [];
  List<dynamic> minhas = [];
  bool carregando = true;

  @override
  void initState() {
    super.initState();
    carregar();
  }

  Future<void> carregar() async {
    setState(() => carregando = true);

    try {
      final resultados = await Future.wait([
        ApiService.get('/sensibilidades/tags', autenticado: false),
        ApiService.get('/sensibilidades/minhas'),
      ]);

      tags = resultados[0] is List ? resultados[0] : [];
      minhas = resultados[1] is List ? resultados[1] : [];
    } catch (e) {
      mensagem(e.toString());
    } finally {
      if (mounted) setState(() => carregando = false);
    }
  }

  bool possui(int id) {
    return minhas.any(
      (item) => int.tryParse('${item['id_tag']}') == id,
    );
  }

  Future<void> alternar(Map tag) async {
    final id = int.tryParse('${tag['id_tag']}') ?? 0;

    try {
      if (possui(id)) {
        await ApiService.delete('/sensibilidades/$id');
      } else {
        await ApiService.post(
          '/sensibilidades/',
          {'id_tag': id},
        );
      }

      await carregar();
    } catch (e) {
      mensagem(e.toString());
    }
  }

  void mensagem(String texto) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(texto)),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Minhas sensibilidades')),
      body: carregando
          ? const LoadingWidget()
          : RefreshIndicator(
              onRefresh: carregar,
              child: ListView(
                padding: const EdgeInsets.all(22),
                children: [
                  const Text(
                    'O que pode afetar você?',
                    style: TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                      color: AppTheme.texto,
                    ),
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'Selecione as sensibilidades que deseja registrar. Você pode alterar suas escolhas quando quiser.',
                    style: TextStyle(
                      height: 1.45,
                      color: AppTheme.textoSecundario,
                    ),
                  ),
                  const SizedBox(height: 20),
                  if (tags.isEmpty)
                    const AppCard(
                      child: Text('Não há sensibilidades cadastradas.'),
                    ),
                  ...tags.map((item) {
                    final tag = Map<String, dynamic>.from(item);
                    final id = int.tryParse('${tag['id_tag']}') ?? 0;
                    final selecionada = possui(id);

                    return Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: AppCard(
                        cor: selecionada ? AppTheme.lilasClaro : Colors.white,
                        onTap: () => alternar(tag),
                        child: Row(
                          children: [
                            Icon(
                              selecionada
                                  ? Icons.check_circle_rounded
                                  : Icons.circle_outlined,
                              color: AppTheme.lilasEscuro,
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    tag['nome']?.toString() ?? '',
                                    style: const TextStyle(
                                      fontWeight: FontWeight.w600,
                                      color: AppTheme.texto,
                                    ),
                                  ),
                                  if ((tag['descricao'] ?? '')
                                      .toString()
                                      .isNotEmpty)
                                    Text(
                                      tag['descricao'].toString(),
                                      style: const TextStyle(
                                        fontSize: 12,
                                        color: AppTheme.textoSecundario,
                                      ),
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
              ),
            ),
    );
  }
}
