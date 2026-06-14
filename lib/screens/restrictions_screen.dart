import 'package:flutter/material.dart';

import '../data/local_database.dart';
import '../model/simplex_problem.dart';
import 'review_screen.dart';
import 'shared.dart';

class RestrictionsScreen extends StatefulWidget {
  const RestrictionsScreen({super.key});

  @override
  State<RestrictionsScreen> createState() => _RestrictionsScreenState();
}

class _RestrictionsScreenState extends State<RestrictionsScreen> {
  final _formKey = GlobalKey<FormState>();
  SimplexProblem? _problem;
  final List<List<TextEditingController>> _coefCtrls = [];
  final List<TextEditingController> _termCtrls = [];

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final problem = await LocalDatabase.instance.loadProblem();
    _problem = problem;
    _coefCtrls.clear();
    _termCtrls.clear();
    for (var i = 0; i < problem.qtdRestricoes; i++) {
      final line = <TextEditingController>[];
      for (var j = 0; j < problem.qtdVariaveis; j++) {
        final value = problem.restricoes.length > i && problem.restricoes[i].length > j ? problem.restricoes[i][j] : 0;
        line.add(TextEditingController(text: value == 0 ? '' : value.toString()));
      }
      _coefCtrls.add(line);
      final term = problem.termosIndependentes.length > i ? problem.termosIndependentes[i] : 0;
      _termCtrls.add(TextEditingController(text: term == 0 ? '' : term.toString()));
    }
    setState(() {});
  }

  @override
  void dispose() {
    for (final line in _coefCtrls) {
      for (final controller in line) {
        controller.dispose();
      }
    }
    for (final controller in _termCtrls) {
      controller.dispose();
    }
    super.dispose();
  }

  Future<void> _next() async {
    if (_problem == null || !_formKey.currentState!.validate()) return;
    final restricoes = _coefCtrls.map((line) => line.map((e) => double.parse(e.text.replaceAll(',', '.'))).toList()).toList();
    final termos = _termCtrls.map((e) => double.parse(e.text.replaceAll(',', '.'))).toList();
    final updated = SimplexProblem(
      qtdVariaveis: _problem!.qtdVariaveis,
      qtdRestricoes: _problem!.qtdRestricoes,
      objetivo: _problem!.objetivo,
      restricoes: restricoes,
      termosIndependentes: termos,
    );
    await LocalDatabase.instance.saveProblem(updated);
    if (!mounted) return;
    Navigator.push(context, MaterialPageRoute(builder: (_) => const ReviewScreen()));
  }

  String? _validateNumber(String? value) {
    if (double.tryParse((value ?? '').replaceAll(',', '.')) == null) return 'Obrigatório.';
    return null;
  }

  String? _validateTerm(String? value) {
    final number = double.tryParse((value ?? '').replaceAll(',', '.'));
    if (number == null || number < 0) return 'Informe valor maior ou igual a zero.';
    return null;
  }

  @override
  Widget build(BuildContext context) {
    if (_problem == null) return const PageShell(title: 'Restrições', child: Center(child: CircularProgressIndicator()));
    return PageShell(
      title: 'Restrições',
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text('Informe os coeficientes. Nesta versão todas as restrições são do tipo <=.'),
            const SizedBox(height: 16),
            for (var i = 0; i < _coefCtrls.length; i++)
              Card(
                margin: const EdgeInsets.only(bottom: 12),
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Restrição ${i + 1}', style: Theme.of(context).textTheme.titleMedium),
                      const SizedBox(height: 8),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          for (var j = 0; j < _coefCtrls[i].length; j++)
                            SizedBox(width: 110, child: TextFormField(controller: _coefCtrls[i][j], keyboardType: TextInputType.number, decoration: InputDecoration(labelText: 'x${j + 1}'), validator: _validateNumber)),
                          const Text('<='),
                          SizedBox(width: 120, child: TextFormField(controller: _termCtrls[i], keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'b'), validator: _validateTerm)),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            const SizedBox(height: 16),
            AppButtonRow(onBack: () => Navigator.pop(context), onNext: _next, nextText: 'Continuar'),
          ],
        ),
      ),
    );
  }
}
