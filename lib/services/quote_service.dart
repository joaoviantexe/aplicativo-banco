import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:flutter_dotenv/flutter_dotenv.dart';

class QuoteService {
  static const String _baseUrl = 'https://api.hgbrasil.com/finance';

  Future<Map<String, dynamic>> fetchQuotes() async {
    final String apiKey = dotenv.env['HGBRASIL_API_KEY'] ?? '';
    final url = Uri.parse('$_baseUrl?key=$apiKey&format=json');
    try {
      final response = await http.get(url);
      if (response.statusCode == 200) {
        final Map<String, dynamic> body = json.decode(response.body);
        final currencies = body['results']?['currencies'] as Map<String, dynamic>?;
        if (currencies == null) throw Exception('Resposta inválida da API de cotações.');
        return currencies;
      } else {
        throw Exception('Erro ao carregar cotações (${response.statusCode})');
      }
    } catch (e) {
      throw Exception('Falha na conexão: $e');
    }
  }
}
