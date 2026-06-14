class SimplexProblem {
  final int qtdVariaveis;
  final int qtdRestricoes;
  final List<double> objetivo;
  final List<List<double>> restricoes;
  final List<double> termosIndependentes;

  const SimplexProblem({
    required this.qtdVariaveis,
    required this.qtdRestricoes,
    required this.objetivo,
    required this.restricoes,
    required this.termosIndependentes,
  });

  Map<String, dynamic> toJson() {
    return {
      'tipo': 'maximizacao',
      'qtdVariaveis': qtdVariaveis,
      'qtdRestricoes': qtdRestricoes,
      'objetivo': objetivo,
      'restricoes': restricoes,
      'termosIndependentes': termosIndependentes,
      'sinais': List.generate(qtdRestricoes, (_) => '<='),
    };
  }

  factory SimplexProblem.empty() {
    return const SimplexProblem(
      qtdVariaveis: 2,
      qtdRestricoes: 3,
      objetivo: [40, 30],
      restricoes: [
        [2, 1],
        [1, 1],
        [1, 2],
      ],
      termosIndependentes: [100, 80, 90],
    );
  }
}
