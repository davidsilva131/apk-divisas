/// Represents exchange rates fetched from Banco de Venezuela.
class ExchangeRate {
  final double usdRate;
  final double eurRate;
  final DateTime lastUpdated;

  const ExchangeRate({
    required this.usdRate,
    required this.eurRate,
    required this.lastUpdated,
  });

  factory ExchangeRate.fromJson(Map<String, dynamic> json) {
    final menudeo = json['menudeo'] as Map<String, dynamic>?;
    final compra = menudeo?['compra'] as Map<String, dynamic>?;

    final usdStr = compra?['dolares'] as String? ?? '0';
    final eurStr = compra?['euros'] as String? ?? '0';

    return ExchangeRate(
      usdRate: _parseVenezuelanNumber(usdStr),
      eurRate: _parseVenezuelanNumber(eurStr),
      lastUpdated: DateTime.now(),
    );
  }

  /// Parses Venezuelan number format: "612,4332" → 612.4332
  static double _parseVenezuelanNumber(String value) {
    final cleaned = value
        .replaceAll('.', '')
        .replaceAll(',', '.');
    return double.tryParse(cleaned) ?? 0.0;
  }

  /// Formats a number in Venezuelan locale: 612.4332 → "612,4332"
  static String format(double value) {
    final parts = value.toStringAsFixed(4).split('.');
    final intPart = parts[0];
    final decPart = parts[1];
    final buffer = StringBuffer();
    for (int i = 0; i < intPart.length; i++) {
      if (i > 0 && (intPart.length - i) % 3 == 0) {
        buffer.write('.');
      }
      buffer.write(intPart[i]);
    }
    return '$buffer,$decPart';
  }
}
