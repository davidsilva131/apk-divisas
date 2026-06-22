/// Conversion modes for the currency converter.
enum ConversionMode {
  bsToUsd,
  usdToBs,
  bsToEur,
  eurToBs,
}

/// Extension providing labels and metadata for [ConversionMode].
extension ConversionModeLabel on ConversionMode {
  String get label {
    switch (this) {
      case ConversionMode.bsToUsd:
        return 'Bs → USD';
      case ConversionMode.usdToBs:
        return 'USD → Bs';
      case ConversionMode.bsToEur:
        return 'Bs → EUR';
      case ConversionMode.eurToBs:
        return 'EUR → Bs';
    }
  }

  String get sourceCurrency {
    switch (this) {
      case ConversionMode.bsToUsd:
      case ConversionMode.bsToEur:
        return 'Bs';
      case ConversionMode.usdToBs:
        return 'USD';
      case ConversionMode.eurToBs:
        return 'EUR';
    }
  }

  String get targetCurrency {
    switch (this) {
      case ConversionMode.bsToUsd:
        return 'USD';
      case ConversionMode.usdToBs:
        return 'Bs';
      case ConversionMode.bsToEur:
        return 'EUR';
      case ConversionMode.eurToBs:
        return 'Bs';
    }
  }
}
