import 'package:flutter/material.dart';

import '../data/local_database.dart';
import '../model/simplex_problem.dart';
import 'restrictions_screen.dart';
import 'shared.dart';

class ObjectiveScreen extends StatefulWidget {
  const ObjectiveScreen({super.key});

  @override
  State<ObjectiveScreen> createState() => _ObjectiveScreenState();
}

class _ObjectiveScreenState extends State<ObjectiveScreen> {
  final _formKey = GlobalKey<FormState>();
  SimplexProblem? _problem;
  final List<TextEditingController> _controllers = [];

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final problem = await LocalDatabase.instance.loadProblem();
    _problem = problem;
    _controllers.clear();
    for (var i = 0; i < problem.qtdVariaveis; i++) {
      final value = i < problem.objetivo.length ? problem.objetivo[i] : 0;
      _controllers.add(TextEditingController(text: value == 0 ? '' : value.toString()));
    }
    setState(() {});
  }

  @override
  void dispose() {
    for (final controller in _controllers) {
      controller.dispose();
    }
    super.dispose();
  }

  Future<void> _next() async {
    if (_problem == null || !_formKey.currentState!.validate()) return;
    final objetivo = _controllers.map((e) => double.parse(e.text.replaceAll(',', '.'))).toList();
    final updated = SimplexProblem(
      qtdVariaveis: _problem!.qtdVariaveis,
      qtdRestricoes: _problem!.qtdRestricoes,
      objetivo: objetivo,
      restricoes: _problem!.restricoes,
      termosIndependentes: _problem!.termosIndependentes,
    );
    await LocalDatabase.instance.saveProblem(updated);
    if (!mounted) return;
    Navigator.push(context, MaterialPageRoute(builder: (_) => const RestrictionsScreen()));
  }

  String? _validateNumber(String? value) {
    if (double.tryParse((value ?? '').replaceAll(',', '.')) == null) return 'Valor numérico obrigatório.';
    return null;
  }

  @override
  Widget build(BuildContext context) {
    if (_problem == null) return const PageShell(title: 'Função objetivo', child: Center(child: CircularProgressIndicator()));
    return PageShell(
      title: 'Função objetivo',
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text('Informe os coeficientes da função: Maximizar Z.'),
            const SizedBox(height: 16),
            for (var i = 0; i < _controllers.length; i++)
              Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: TextFormField(controller: _controllers[i], keyboardType: TextInputType.number, decoration: InputDecoration(labelText: 'Coeficiente de x${i + 1}'), validator: _validateNumber),
              ),
            const SizedBox(height: 16),
            AppButtonRow(onBack: () => Navigator.pop(context), onNext: _next, nextText: 'Continuar'),
          ],
        ),
      ),
    );
  }
}
