import 'package:flutter/material.dart';

import '../data/local_database.dart';
import '../model/simplex_problem.dart';
import 'objective_screen.dart';
import 'shared.dart';

class ConfigScreen extends StatefulWidget {
  const ConfigScreen({super.key});

  @override
  State<ConfigScreen> createState() => _ConfigScreenState();
}

class _ConfigScreenState extends State<ConfigScreen> {
  final _formKey = GlobalKey<FormState>();
  final _varCtrl = TextEditingController(text: '2');
  final _restCtrl = TextEditingController(text: '3');

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final problem = await LocalDatabase.instance.loadProblem();
    _varCtrl.text = problem.qtdVariaveis.toString();
    _restCtrl.text = problem.qtdRestricoes.toString();
  }

  @override
  void dispose() {
    _varCtrl.dispose();
    _restCtrl.dispose();
    super.dispose();
  }

  Future<void> _next() async {
    if (!_formKey.currentState!.validate()) return;
    final qtdVariaveis = int.parse(_varCtrl.text);
    final qtdRestricoes = int.parse(_restCtrl.text);
    final problem = SimplexProblem(
      qtdVariaveis: qtdVariaveis,
      qtdRestricoes: qtdRestricoes,
      objetivo: List.filled(qtdVariaveis, 0),
      restricoes: List.generate(qtdRestricoes, (_) => List.filled(qtdVariaveis, 0)),
      termosIndependentes: List.filled(qtdRestricoes, 0),
    );
    await LocalDatabase.instance.saveProblem(problem);
    if (!mounted) return;
    Navigator.push(context, MaterialPageRoute(builder: (_) => const ObjectiveScreen()));
  }

  String? _validateInt(String? value) {
    final number = int.tryParse(value ?? '');
    if (number == null || number <= 0 || number > 10) return 'Informe um inteiro entre 1 e 10.';
    return null;
  }

  @override
  Widget build(BuildContext context) {
    return PageShell(
      title: 'Simplex - Configuração',
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text('Defina o tamanho do problema de maximização.'),
            const SizedBox(height: 16),
            TextFormField(controller: _varCtrl, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'Quantidade de variáveis'), validator: _validateInt),
            const SizedBox(height: 12),
            TextFormField(controller: _restCtrl, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'Quantidade de restrições'), validator: _validateInt),
            const SizedBox(height: 24),
            AppButtonRow(onNext: _next, nextText: 'Salvar e continuar'),
          ],
        ),
      ),
    );
  }
}
