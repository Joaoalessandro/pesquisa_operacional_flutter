import 'dart:convert';

import 'package:flutter/material.dart';

import '../data/local_database.dart';
import '../model/simplex_problem.dart';
import '../model/simplex_result.dart';
import '../service/simplex_api.dart';
import 'config_screen.dart';
import 'shared.dart';

class ResultScreen extends StatefulWidget {
  const ResultScreen({super.key});

  @override
  State<ResultScreen> createState() => _ResultScreenState();
}

class _ResultScreenState extends State<ResultScreen> {
  bool _loading = true;
  String? _error;
  SimplexResult? _result;

  @override
  void initState() {
    super.initState();
    _send();
  }

  Future<void> _send() async {
    setState(() {
      _loading = true;
      _error = null;
    });

    try {
      final problem = await LocalDatabase.instance.loadProblem();
      final result = await SimplexApi().resolver(problem);
      await LocalDatabase.instance.saveProblem(problem, lastResult: jsonEncode(result.toJson()));
      if (!mounted) return;
      setState(() => _result = result);
    } catch (e) {
      if (!mounted) return;
      setState(() => _error = e.toString());
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _newProblem() async {
    await LocalDatabase.instance.clear();
    if (!mounted) return;
    Navigator.pushAndRemoveUntil(context, MaterialPageRoute(builder: (_) => const ConfigScreen()), (_) => false);
  }

  String _formatCell(dynamic value) {
    if (value is num) return value.toStringAsFixed(2);
    return value.toString();
  }

  Widget _tableCard(SimplexTable table) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(table.titulo, style: Theme.of(context).textTheme.titleMedium),
            if (table.numero > 0) ...[
              const SizedBox(height: 4),
              Text('Entra: ${table.variavelEntra} | Sai: ${table.variavelSai} | Pivô: ${table.elementoPivo?.toStringAsFixed(2)}'),
            ],
            const SizedBox(height: 8),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: DataTable(
                columnSpacing: 20,
                columns: [
                  for (final head in table.cabecalho) DataColumn(label: Text(head)),
                ],
                rows: [
                  for (final row in table.linhas)
                    DataRow(
                      cells: [
                        for (final cell in row) DataCell(Text(_formatCell(cell))),
                      ],
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _body() {
    if (_loading) return const Center(child: CircularProgressIndicator());
    if (_error != null) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Text('Não foi possível chamar o endpoint Java.'),
          const SizedBox(height: 8),
          Text(_error!),
          const SizedBox(height: 16),
          FilledButton(onPressed: _send, child: const Text('Tentar novamente')),
        ],
      );
    }

    final result = _result!;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(result.mensagem, style: Theme.of(context).textTheme.titleLarge),
        const SizedBox(height: 12),
        for (final entry in result.variaveis.entries) ListTile(title: Text(entry.key), trailing: Text(entry.value.toStringAsFixed(2))),
        ListTile(title: const Text('Valor máximo de Z'), trailing: Text(result.valorZ.toStringAsFixed(2))),
        const SizedBox(height: 12),
        Text('Tabelas do Simplex', style: Theme.of(context).textTheme.titleMedium),
        const SizedBox(height: 8),
        if (result.tabelas.isEmpty)
          const Text('O endpoint não retornou as tabelas do processamento.')
        else
          for (final table in result.tabelas) _tableCard(table),
        const SizedBox(height: 16),
        FilledButton(onPressed: _newProblem, child: const Text('Novo problema')),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return PageShell(title: 'Resultado', child: _body());
  }
}
