import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/calculator_provider.dart';
import '../providers/currency_provider.dart';
import '../models/conversion_mode.dart';

/// Displays the list of added items, subtotal/IVA/total, and converted result.
class ItemsList extends StatelessWidget {
  const ItemsList({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer2<CalculatorProvider, CurrencyProvider>(
      builder: (context, calc, currency, _) {
        final scheme = Theme.of(context).colorScheme;

        if (calc.itemCount == 0 && calc.currentInput.isEmpty) {
          return const SizedBox.shrink();
        }

        return Card(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Header
                Row(
                  children: [
                    Text(
                      'Items (${calc.itemCount})',
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: scheme.onSurfaceVariant,
                        letterSpacing: 0.5,
                      ),
                    ),
                    const Spacer(),
                    if (calc.itemCount > 0)
                      GestureDetector(
                        onTap: calc.clearAll,
                        child: Text(
                          'Limpiar todo',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: scheme.error,
                          ),
                        ),
                      ),
                  ],
                ),

                // Items list
                if (calc.itemCount > 0) ...[
                  const SizedBox(height: 12),
                  ...List.generate(calc.itemCount, (index) {
                    return _ItemRow(
                      index: index,
                      value: calc.items[index],
                      currency: currency.mode.sourceCurrency,
                      onRemove: () => calc.removeItem(index),
                    );
                  }),
                  const SizedBox(height: 8),
                  Divider(
                    height: 1,
                    color: scheme.onSurfaceVariant.withValues(alpha: 0.15),
                  ),
                  const SizedBox(height: 16),
                ],

                // Totals
                _TotalsSection(
                  subtotal: calc.subtotal,
                  iva: calc.iva,
                  total: calc.total,
                  showIva: calc.showIva,
                  sourceCurrency: currency.mode.sourceCurrency,
                  targetCurrency: currency.mode.targetCurrency,
                  usdRate: currency.rate?.usdRate ?? 0,
                  eurRate: currency.rate?.eurRate ?? 0,
                  mode: currency.mode,
                  hasRates: currency.rate != null,
                ),

                // IVA toggle
                const SizedBox(height: 16),
                _IvaToggle(
                  showIva: calc.showIva,
                  onToggle: calc.toggleIva,
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

// ──────────────────────────────────────────────────────────
// Item Row
// ──────────────────────────────────────────────────────────

class _ItemRow extends StatelessWidget {
  final int index;
  final double value;
  final String currency;
  final VoidCallback onRemove;

  const _ItemRow({
    required this.index,
    required this.value,
    required this.currency,
    required this.onRemove,
  });

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        children: [
          // Index badge
          Container(
            width: 28,
            height: 28,
            decoration: BoxDecoration(
              color: scheme.primaryContainer.withValues(alpha: 0.5),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Center(
              child: Text(
                '${index + 1}',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: scheme.primary,
                ),
              ),
            ),
          ),
          const SizedBox(width: 12),
          // Value
          Expanded(
            child: Text(
              _format(value),
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w500,
                fontFamily: 'monospace',
                color: scheme.onSurface,
              ),
            ),
          ),
          Text(
            currency,
            style: TextStyle(
              fontSize: 13,
              color: scheme.onSurfaceVariant.withValues(alpha: 0.6),
            ),
          ),
          const SizedBox(width: 8),
          // Delete button
          GestureDetector(
            onTap: onRemove,
            child: Padding(
              padding: const EdgeInsets.all(4),
              child: Icon(
                Icons.close_rounded,
                size: 18,
                color: scheme.error.withValues(alpha: 0.6),
              ),
            ),
          ),
        ],
      ),
    );
  }

  String _format(double value) {
    final parts = value.toStringAsFixed(2).split('.');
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

// ──────────────────────────────────────────────────────────
// Totals + Conversion
// ──────────────────────────────────────────────────────────

class _TotalsSection extends StatelessWidget {
  final double subtotal;
  final double iva;
  final double total;
  final bool showIva;
  final String sourceCurrency;
  final String targetCurrency;
  final double usdRate;
  final double eurRate;
  final ConversionMode mode;
  final bool hasRates;

  const _TotalsSection({
    required this.subtotal,
    required this.iva,
    required this.total,
    required this.showIva,
    required this.sourceCurrency,
    required this.targetCurrency,
    required this.usdRate,
    required this.eurRate,
    required this.mode,
    required this.hasRates,
  });

  double _convert(double value) {
    switch (mode) {
      case ConversionMode.bsToUsd:
        return usdRate > 0 ? value / usdRate : 0;
      case ConversionMode.usdToBs:
        return value * usdRate;
      case ConversionMode.bsToEur:
        return eurRate > 0 ? value / eurRate : 0;
      case ConversionMode.eurToBs:
        return value * eurRate;
    }
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final convertedTotal = _convert(total);
    final convertedSubtotal = _convert(subtotal);
    final convertedIva = _convert(iva);

    return Column(
      children: [
        // Subtotal
        _TotalRow(
          label: 'Subtotal',
          value: _format(subtotal),
          currency: sourceCurrency,
          convertedValue: hasRates ? _format(convertedSubtotal) : null,
          convertedCurrency: hasRates ? targetCurrency : null,
        ),
        if (showIva) ...[
          const SizedBox(height: 10),
          _TotalRow(
            label: 'IVA (16%)',
            value: _format(iva),
            currency: sourceCurrency,
            convertedValue: hasRates ? _format(convertedIva) : null,
            convertedCurrency: hasRates ? targetCurrency : null,
            isAccent: true,
          ),
        ],
        const SizedBox(height: 16),
        // Total — gradient highlight
        Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 18),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                scheme.primary,
                scheme.primary.withValues(alpha: 0.8),
              ],
            ),
            borderRadius: BorderRadius.circular(16),
          ),
          child: Column(
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Total',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: scheme.onPrimary.withValues(alpha: 0.8),
                    ),
                  ),
                  Text(
                    '$sourceCurrency ${_format(total)}',
                    style: TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.w700,
                      fontFamily: 'monospace',
                      color: scheme.onPrimary,
                    ),
                  ),
                ],
              ),
              if (hasRates) ...[
                const SizedBox(height: 8),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      '→ $targetCurrency',
                      style: TextStyle(
                        fontSize: 13,
                        color: scheme.onPrimary.withValues(alpha: 0.7),
                      ),
                    ),
                    Text(
                      _format(convertedTotal),
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w600,
                        fontFamily: 'monospace',
                        color: scheme.onPrimary,
                      ),
                    ),
                  ],
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }

  String _format(double value) {
    final parts = value.toStringAsFixed(2).split('.');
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

class _TotalRow extends StatelessWidget {
  final String label;
  final String value;
  final String currency;
  final String? convertedValue;
  final String? convertedCurrency;
  final bool isAccent;

  const _TotalRow({
    required this.label,
    required this.value,
    required this.currency,
    this.convertedValue,
    this.convertedCurrency,
    this.isAccent = false,
  });

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return Row(
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: 14,
            color: isAccent
                ? scheme.primary
                : scheme.onSurfaceVariant,
            fontWeight: isAccent ? FontWeight.w600 : FontWeight.w500,
          ),
        ),
        const Spacer(),
        Column(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Text(
              '$currency $value',
              style: TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w600,
                fontFamily: 'monospace',
                color: scheme.onSurface,
              ),
            ),
            if (convertedValue != null) ...[
              const SizedBox(height: 2),
              Text(
                '$convertedCurrency $convertedValue',
                style: TextStyle(
                  fontSize: 12,
                  color: scheme.onSurfaceVariant.withValues(alpha: 0.6),
                ),
              ),
            ],
          ],
        ),
      ],
    );
  }
}

// ──────────────────────────────────────────────────────────
// IVA Toggle
// ──────────────────────────────────────────────────────────

class _IvaToggle extends StatelessWidget {
  final bool showIva;
  final VoidCallback onToggle;

  const _IvaToggle({required this.showIva, required this.onToggle});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return GestureDetector(
      onTap: onToggle,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        decoration: BoxDecoration(
          color: showIva
              ? scheme.primaryContainer.withValues(alpha: 0.3)
              : scheme.surfaceContainerHighest.withValues(alpha: 0.3),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          children: [
            Icon(
              showIva ? Icons.receipt_long_rounded : Icons.receipt_outlined,
              size: 18,
              color: showIva ? scheme.primary : scheme.onSurfaceVariant,
            ),
            const SizedBox(width: 8),
            Text(
              'Calcular con IVA (16%)',
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: showIva ? scheme.primary : scheme.onSurfaceVariant,
              ),
            ),
            const Spacer(),
            AnimatedSwitcher(
              duration: const Duration(milliseconds: 200),
              child: Icon(
                showIva
                    ? Icons.toggle_on_rounded
                    : Icons.toggle_off_outlined,
                key: ValueKey(showIva),
                size: 28,
                color: showIva ? scheme.primary : scheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
