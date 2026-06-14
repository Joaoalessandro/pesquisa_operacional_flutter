import 'package:flutter/material.dart';

import '../data/local_database.dart';
import '../model/simplex_problem.dart';
import 'result_screen.dart';
import 'shared.dart';

class ReviewScreen extends StatefulWidget {
  const ReviewScreen({super.key});

  @override
  State<ReviewScreen> createState() => _ReviewScreenState();
}

class _ReviewScreenState extends State<ReviewScreen> {
  SimplexProblem? _problem;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    _problem = await LocalDatabase.instance.loadProblem();
    setState(() {});
  }

  String _objective(SimplexProblem p) {
    final parts = <String>[];
    for (var i = 0; i < p.objetivo.length; i++) {
      parts.add('${p.objetivo[i]}x${i + 1}');
    }
    return 'Maximizar Z = ${parts.join(' + ')}';
  }

  String _restriction(SimplexProblem p, int row) {
    final parts = <String>[];
    for (var j = 0; j < p.qtdVariaveis; j++) {
      parts.add('${p.restricoes[row][j]}x${j + 1}');
    }
    return '${parts.join(' + ')} <= ${p.termosIndependentes[row]}';
  }

  @override
  Widget build(BuildContext context) {
    if (_problem == null) return const PageShell(title: 'Conferência', child: Center(child: CircularProgressIndicator()));
    final p = _problem!;
    return PageShell(
      title: 'Conferência',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Text('Confira os dados antes de enviar para o endpoint Java.'),
          const SizedBox(height: 16),
          Card(child: ListTile(title: const Text('Função objetivo'), subtitle: Text(_objective(p)))),
          for (var i = 0; i < p.qtdRestricoes; i++) Card(child: ListTile(title: Text('Restrição ${i + 1}'), subtitle: Text(_restriction(p, i)))),
          const SizedBox(height: 16),
          AppButtonRow(onBack: () => Navigator.pop(context), onNext: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const ResultScreen())), nextText: 'Gerar resultado'),
        ],
      ),
    );
  }
}
