import 'dart:convert';
import 'dart:io';

import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import '../model/simplex_problem.dart';

class LocalDatabase {
  LocalDatabase._();

  static final LocalDatabase instance = LocalDatabase._();
  Database? _db;

  Future<Database> get database async {
    if (_db != null) return _db!;

    if (Platform.isWindows || Platform.isLinux || Platform.isMacOS) {
      sqfliteFfiInit();
      databaseFactory = databaseFactoryFfi;
    }

    final path = join(await getDatabasesPath(), 'simplex_fase5.db');
    _db = await openDatabase(
      path,
      version: 1,
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE problem_data (
            id INTEGER PRIMARY KEY,
            qtd_variaveis INTEGER NOT NULL,
            qtd_restricoes INTEGER NOT NULL,
            objetivo TEXT NOT NULL,
            restricoes TEXT NOT NULL,
            termos TEXT NOT NULL,
            ultimo_resultado TEXT
          )
        ''');
      },
    );
    return _db!;
  }

  Future<void> saveProblem(SimplexProblem problem, {String? lastResult}) async {
    final db = await database;
    await db.insert(
      'problem_data',
      {
        'id': 1,
        'qtd_variaveis': problem.qtdVariaveis,
        'qtd_restricoes': problem.qtdRestricoes,
        'objetivo': jsonEncode(problem.objetivo),
        'restricoes': jsonEncode(problem.restricoes),
        'termos': jsonEncode(problem.termosIndependentes),
        'ultimo_resultado': lastResult,
      },
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<SimplexProblem> loadProblem() async {
    final db = await database;
    final rows = await db.query('problem_data', where: 'id = ?', whereArgs: [1], limit: 1);
    if (rows.isEmpty) return SimplexProblem.empty();

    final row = rows.first;
    final objetivo = (jsonDecode(row['objetivo'] as String) as List).map((e) => (e as num).toDouble()).toList();
    final restricoes = (jsonDecode(row['restricoes'] as String) as List)
        .map((linha) => (linha as List).map((e) => (e as num).toDouble()).toList())
        .toList();
    final termos = (jsonDecode(row['termos'] as String) as List).map((e) => (e as num).toDouble()).toList();

    return SimplexProblem(
      qtdVariaveis: row['qtd_variaveis'] as int,
      qtdRestricoes: row['qtd_restricoes'] as int,
      objetivo: objetivo,
      restricoes: restricoes,
      termosIndependentes: termos,
    );
  }

  Future<void> clear() async {
    final db = await database;
    await db.delete('problem_data');
  }
}
