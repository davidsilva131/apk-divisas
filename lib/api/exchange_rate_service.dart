import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/exchange_rate.dart';

/// Service to fetch exchange rates from Banco de Venezuela API.
class ExchangeRateService {
  static const String _apiUrl =
      'https://www.bancodevenezuela.com/files/tasas/tasas2.json';

  static const Duration _timeout = Duration(seconds: 15);

  /// Fetches exchange rates. Returns `null` on failure.
  /// [errorMessage] is populated with details if the fetch fails.
  Future<ExchangeRate?> fetchRates({void Function(String)? onError}) async {
    try {
      final uri = Uri.parse(_apiUrl);
      final response = await http
          .get(uri)
          .timeout(_timeout);

      if (response.statusCode == 200) {
        try {
          final json = jsonDecode(response.body) as Map<String, dynamic>;
          final rate = ExchangeRate.fromJson(json);
          if (rate.usdRate <= 0 || rate.eurRate <= 0) {
            onError?.call('Tasas inválidas recibidas del servidor');
            return null;
          }
          return rate;
        } catch (e) {
          onError?.call('Error al procesar las tasas: ${e.runtimeType}');
          return null;
        }
      } else {
        onError?.call('HTTP ${response.statusCode} al consultar BDV');
        return null;
      }
    } on http.ClientException catch (e) {
      onError?.call('Error de conexión: ${e.message}');
      return null;
    } on Exception catch (e) {
      onError?.call('Error inesperado: $e');
      return null;
    }
  }
}
