class SimplexTable {
  final int numero;
  final String titulo;
  final String? variavelEntra;
  final String? variavelSai;
  final double? elementoPivo;
  final List<String> cabecalho;
  final List<List<dynamic>> linhas;

  const SimplexTable({
    required this.numero,
    required this.titulo,
    required this.cabecalho,
    required this.linhas,
    this.variavelEntra,
    this.variavelSai,
    this.elementoPivo,
  });

  factory SimplexTable.fromJson(Map<String, dynamic> json) {
    final rawHeader = json['cabecalho'] as List<dynamic>? ?? [];
    final rawRows = json['linhas'] as List<dynamic>? ?? [];

    return SimplexTable(
      numero: (json['numero'] as num?)?.toInt() ?? 0,
      titulo: json['titulo']?.toString() ?? 'Tabela',
      variavelEntra: json['variavelEntra']?.toString(),
      variavelSai: json['variavelSai']?.toString(),
      elementoPivo: (json['elementoPivo'] as num?)?.toDouble(),
      cabecalho: rawHeader.map((item) => item.toString()).toList(),
      linhas: rawRows.map((row) => (row as List<dynamic>).toList()).toList(),
    );
  }
}

class SimplexResult {
  final String status;
  final String mensagem;
  final Map<String, double> variaveis;
  final double valorZ;
  final List<SimplexTable> tabelas;

  const SimplexResult({
    required this.status,
    required this.mensagem,
    required this.variaveis,
    required this.valorZ,
    required this.tabelas,
  });

  Map<String, dynamic> toJson() {
    return {
      'status': status,
      'mensagem': mensagem,
      'variaveis': variaveis,
      'valorZ': valorZ,
      'tabelas': tabelas
          .map((table) => {
                'numero': table.numero,
                'titulo': table.titulo,
                'variavelEntra': table.variavelEntra,
                'variavelSai': table.variavelSai,
                'elementoPivo': table.elementoPivo,
                'cabecalho': table.cabecalho,
                'linhas': table.linhas,
              })
          .toList(),
    };
  }

  factory SimplexResult.fromJson(Map<String, dynamic> json) {
    final rawVars = json['variaveis'] as Map<String, dynamic>? ?? {};
    final rawTables = json['tabelas'] as List<dynamic>? ?? [];

    return SimplexResult(
      status: json['status']?.toString() ?? 'SEM_STATUS',
      mensagem: json['mensagem']?.toString() ?? 'Sem mensagem retornada.',
      variaveis: rawVars.map((key, value) => MapEntry(key, (value as num).toDouble())),
      valorZ: (json['valorZ'] as num?)?.toDouble() ?? 0,
      tabelas: rawTables.map((item) => SimplexTable.fromJson(item as Map<String, dynamic>)).toList(),
    );
  }
}
