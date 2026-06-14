import 'dart:convert';

import 'package:http/http.dart' as http;

import '../model/simplex_problem.dart';
import '../model/simplex_result.dart';

class SimplexApi {
  SimplexApi({this.baseUrl = 'http://217.216.90.4:8080'});

  final String baseUrl;

  Future<SimplexResult> resolver(SimplexProblem problem) async {
    final uri = Uri.parse('$baseUrl/api/simplex/resolver');
    final response = await http.post(
      uri,
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode(problem.toJson()),
    );

    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw Exception('Falha no endpoint Java: ${response.statusCode}');
    }

    return SimplexResult.fromJson(jsonDecode(response.body) as Map<String, dynamic>);
  }
}
