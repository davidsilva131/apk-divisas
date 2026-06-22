import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'providers/currency_provider.dart';
import 'providers/calculator_provider.dart';
import 'models/conversion_mode.dart';
import 'theme/app_theme.dart';
import 'widgets/number_pad.dart';
import 'widgets/items_list.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const ConversorDivisasApp());
}

class ConversorDivisasApp extends StatefulWidget {
  const ConversorDivisasApp({super.key});

  @override
  State<ConversorDivisasApp> createState() => _ConversorDivisasAppState();
}

class _ConversorDivisasAppState extends State<ConversorDivisasApp> {
  ThemeMode _themeMode = ThemeMode.system;

  void _toggleTheme() {
    setState(() {
      _themeMode =
          _themeMode == ThemeMode.dark ? ThemeMode.light : ThemeMode.dark;
    });
  }

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => CurrencyProvider()),
        ChangeNotifierProvider(create: (_) => CalculatorProvider()),
      ],
      child: MaterialApp(
        title: 'Conversor Divisas',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.lightTheme,
        darkTheme: AppTheme.darkTheme,
        themeMode: _themeMode,
        home: HomeScreen(onToggleTheme: _toggleTheme, themeMode: _themeMode),
      ),
    );
  }
}

// ──────────────────────────────────────────────────────────
// Home Screen — Mode toggle (Simple | Calculator)
// ──────────────────────────────────────────────────────────

enum AppMode { simple, calculator }

class HomeScreen extends StatefulWidget {
  final VoidCallback onToggleTheme;
  final ThemeMode themeMode;

  const HomeScreen({
    super.key,
    required this.onToggleTheme,
    required this.themeMode,
  });

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  AppMode _appMode = AppMode.simple;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<CurrencyProvider>().fetchRates();
    });
  }

  @override
  Widget build(BuildContext context) {
    final isDark = widget.themeMode == ThemeMode.dark;

    return Scaffold(
      appBar: AppBar(
        title: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.currency_exchange_rounded,
              size: 22,
              color: Theme.of(context).colorScheme.primary,
            ),
            const SizedBox(width: 8),
            const Text('Conversor Divisas'),
          ],
        ),
        actions: [
          IconButton(
            icon: Icon(
              isDark ? Icons.light_mode_rounded : Icons.dark_mode_rounded,
              size: 22,
            ),
            tooltip: isDark ? 'Modo claro' : 'Modo oscuro',
            onPressed: widget.onToggleTheme,
          ),
          IconButton(
            icon: const Icon(Icons.refresh_rounded, size: 22),
            tooltip: 'Actualizar tasas',
            onPressed: () {
              context.read<CurrencyProvider>().fetchRates();
            },
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: () => context.read<CurrencyProvider>().fetchRates(),
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
          child: Column(
            children: [
              // Mode toggle
              _ModeToggle(
                currentMode: _appMode,
                onChanged: (mode) => setState(() => _appMode = mode),
              ),
              const SizedBox(height: 16),

              // Content based on mode
              if (_appMode == AppMode.simple)
                const _SimpleView()
              else
                const _CalculatorView(),

              const SizedBox(height: 20),
              _Footer(),
            ],
          ),
        ),
      ),
    );
  }
}

// ──────────────────────────────────────────────────────────
// Mode Toggle — Simple | Calculator
// ──────────────────────────────────────────────────────────

class _ModeToggle extends StatelessWidget {
  final AppMode currentMode;
  final ValueChanged<AppMode> onChanged;

  const _ModeToggle({required this.currentMode, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerHighest.withValues(alpha: 0.4),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        children: [
          _toggleButton(
            context,
            'Simple',
            Icons.swap_horiz_rounded,
            currentMode == AppMode.simple,
            () => onChanged(AppMode.simple),
          ),
          _toggleButton(
            context,
            'Calculadora',
            Icons.calculate_rounded,
            currentMode == AppMode.calculator,
            () => onChanged(AppMode.calculator),
          ),
        ],
      ),
    );
  }

  Widget _toggleButton(
    BuildContext context,
    String label,
    IconData icon,
    bool isSelected,
    VoidCallback onTap,
  ) {
    final scheme = Theme.of(context).colorScheme;

    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          curve: Curves.easeOutCubic,
          padding: const EdgeInsets.symmetric(vertical: 12),
          decoration: BoxDecoration(
            color: isSelected ? scheme.primary : Colors.transparent,
            borderRadius: BorderRadius.circular(10),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                icon,
                size: 18,
                color: isSelected
                    ? scheme.onPrimary
                    : scheme.onSurfaceVariant,
              ),
              const SizedBox(width: 6),
              Text(
                label,
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                  color: isSelected
                      ? scheme.onPrimary
                      : scheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ──────────────────────────────────────────────────────────
// Simple View — Original converter (extracted)
// ──────────────────────────────────────────────────────────

class _SimpleView extends StatelessWidget {
  const _SimpleView();

  @override
  Widget build(BuildContext context) {
    return Consumer<CurrencyProvider>(
      builder: (context, provider, _) {
        return Column(
          children: [
            const _ConverterCard(),
            const SizedBox(height: 16),
            const _RatesSection(),
          ],
        );
      },
    );
  }
}

// ──────────────────────────────────────────────────────────
// Calculator View
// ──────────────────────────────────────────────────────────

class _CalculatorView extends StatelessWidget {
  const _CalculatorView();

  @override
  Widget build(BuildContext context) {
    return Consumer2<CalculatorProvider, CurrencyProvider>(
      builder: (context, calc, currency, _) {
        return Column(
          children: [
            // Mode selector (same as simple)
            const _CalculatorModeSelector(),
            const SizedBox(height: 16),

            // Current input display
            _InputDisplay(
              input: calc.currentInput,
              currency: currency.mode.sourceCurrency,
              hasError: calc.hasError,
            ),
            const SizedBox(height: 16),

            // Number pad
            NumberPad(
              onDigit: calc.addDigit,
              onDelete: calc.deleteDigit,
              onAdd: calc.addItem,
              onClear: calc.clearInput,
            ),
            const SizedBox(height: 16),

            // Items list + totals
            const ItemsList(),
            const SizedBox(height: 16),

            // Rates mini-section
            const _RatesSection(compact: true),
          ],
        );
      },
    );
  }
}

// ──────────────────────────────────────────────────────────
// Calculator Mode Selector
// ──────────────────────────────────────────────────────────

class _CalculatorModeSelector extends StatelessWidget {
  const _CalculatorModeSelector();

  @override
  Widget build(BuildContext context) {
    return Consumer<CurrencyProvider>(
      builder: (context, provider, _) {
        return Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(
                      Icons.swap_vert_rounded,
                      size: 16,
                      color: Theme.of(context).colorScheme.onSurfaceVariant,
                    ),
                    const SizedBox(width: 6),
                    Text(
                      'Dirección de conversión',
                      style: Theme.of(context).textTheme.labelSmall?.copyWith(
                            color:
                                Theme.of(context).colorScheme.onSurfaceVariant,
                            letterSpacing: 0.8,
                          ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    _ChipMode(
                      label: 'Bs → USD',
                      isSelected: provider.mode == ConversionMode.bsToUsd,
                      onTap: () =>
                          provider.setMode(ConversionMode.bsToUsd),
                    ),
                    _ChipMode(
                      label: 'USD → Bs',
                      isSelected: provider.mode == ConversionMode.usdToBs,
                      onTap: () =>
                          provider.setMode(ConversionMode.usdToBs),
                    ),
                    _ChipMode(
                      label: 'Bs → EUR',
                      isSelected: provider.mode == ConversionMode.bsToEur,
                      onTap: () =>
                          provider.setMode(ConversionMode.bsToEur),
                    ),
                    _ChipMode(
                      label: 'EUR → Bs',
                      isSelected: provider.mode == ConversionMode.eurToBs,
                      onTap: () =>
                          provider.setMode(ConversionMode.eurToBs),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _ChipMode extends StatelessWidget {
  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  const _ChipMode({
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: BoxDecoration(
          color: isSelected ? scheme.primary : scheme.surfaceContainerHighest.withValues(alpha: 0.4),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 12,
            fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
            color: isSelected ? scheme.onPrimary : scheme.onSurfaceVariant,
          ),
        ),
      ),
    );
  }
}

// ──────────────────────────────────────────────────────────
// Calculator Input Display
// ──────────────────────────────────────────────────────────

class _InputDisplay extends StatelessWidget {
  final String input;
  final String currency;
  final bool hasError;

  const _InputDisplay({
    required this.input,
    required this.currency,
    required this.hasError,
  });

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 24, horizontal: 20),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerHighest.withValues(alpha: 0.4),
        borderRadius: BorderRadius.circular(20),
        border: hasError
            ? Border.all(color: scheme.error, width: 1.5)
            : null,
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          // Currency badge
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(
              color: scheme.primaryContainer.withValues(alpha: 0.6),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Text(
              currency,
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w700,
                color: scheme.onPrimaryContainer,
              ),
            ),
          ),
          const SizedBox(width: 16),
          // Input value
          Expanded(
            child: Text(
              input.isEmpty ? '0' : input,
              textAlign: TextAlign.right,
              style: TextStyle(
                fontSize: 36,
                fontWeight: FontWeight.w700,
                fontFamily: 'monospace',
                letterSpacing: -0.5,
                color: input.isEmpty
                    ? scheme.onSurfaceVariant.withValues(alpha: 0.3)
                    : scheme.onSurface,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ──────────────────────────────────────────────────────────
// Simple View — Converter Card
// ──────────────────────────────────────────────────────────

class _ConverterCard extends StatelessWidget {
  const _ConverterCard();

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  Icons.swap_vert_rounded,
                  size: 18,
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                ),
                const SizedBox(width: 6),
                Text(
                  'Convertir',
                  style: Theme.of(context).textTheme.labelSmall?.copyWith(
                        color:
                            Theme.of(context).colorScheme.onSurfaceVariant,
                        letterSpacing: 0.8,
                      ),
                ),
              ],
            ),
            const SizedBox(height: 20),
            const _InputRow(),
            const SizedBox(height: 20),
            const _ModeSelector(),
            const SizedBox(height: 24),
            const _ResultDisplay(),
          ],
        ),
      ),
    );
  }
}

class _InputRow extends StatelessWidget {
  const _InputRow();

  @override
  Widget build(BuildContext context) {
    return Consumer<CurrencyProvider>(
      builder: (context, provider, _) {
        return Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Container(
              padding:
                  const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.primaryContainer,
                borderRadius: BorderRadius.circular(14),
              ),
              child: Text(
                provider.mode.sourceCurrency,
                style: TextStyle(
                  fontWeight: FontWeight.w700,
                  fontSize: 16,
                  color: Theme.of(context).colorScheme.onPrimaryContainer,
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: TextField(
                key: const Key('amount-input'),
                keyboardType:
                    TextInputType.numberWithOptions(decimal: true),
                style: Theme.of(context).textTheme.headlineMedium,
                decoration: InputDecoration(
                  hintText: '0',
                  hintStyle: TextStyle(
                    fontSize: 30,
                    fontWeight: FontWeight.w700,
                    color: Theme.of(context)
                        .colorScheme
                        .onSurfaceVariant
                        .withValues(alpha: 0.3),
                  ),
                  border: InputBorder.none,
                  enabledBorder: InputBorder.none,
                  focusedBorder: InputBorder.none,
                  filled: true,
                  fillColor: Theme.of(context)
                      .colorScheme
                      .surfaceContainerHighest
                      .withValues(alpha: 0.4),
                  contentPadding: const EdgeInsets.symmetric(
                      horizontal: 16, vertical: 12),
                ),
                onChanged: provider.setInput,
              ),
            ),
          ],
        );
      },
    );
  }
}

class _ModeSelector extends StatelessWidget {
  const _ModeSelector();

  @override
  Widget build(BuildContext context) {
    return Consumer<CurrencyProvider>(
      builder: (context, provider, _) {
        return Column(
          children: [
            _ModeButton(
              label: 'Bolívares a Dólares',
              icon: Icons.south_america_rounded,
              isSelected: provider.mode == ConversionMode.bsToUsd,
              onTap: () => provider.setMode(ConversionMode.bsToUsd),
            ),
            const SizedBox(height: 8),
            _ModeButton(
              label: 'Dólares a Bolívares',
              icon: Icons.attach_money_rounded,
              isSelected: provider.mode == ConversionMode.usdToBs,
              onTap: () => provider.setMode(ConversionMode.usdToBs),
            ),
            const SizedBox(height: 8),
            _ModeButton(
              label: 'Bolívares a Euros',
              icon: Icons.south_america_rounded,
              isSelected: provider.mode == ConversionMode.bsToEur,
              onTap: () => provider.setMode(ConversionMode.bsToEur),
            ),
            const SizedBox(height: 8),
            _ModeButton(
              label: 'Euros a Bolívares',
              icon: Icons.euro_rounded,
              isSelected: provider.mode == ConversionMode.eurToBs,
              onTap: () => provider.setMode(ConversionMode.eurToBs),
            ),
          ],
        );
      },
    );
  }
}

class _ModeButton extends StatelessWidget {
  final String label;
  final IconData icon;
  final bool isSelected;
  final VoidCallback onTap;

  const _ModeButton({
    required this.label,
    required this.icon,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        curve: Curves.easeOutCubic,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        decoration: BoxDecoration(
          color: isSelected
              ? scheme.primary
              : scheme.surfaceContainerHighest.withValues(alpha: 0.4),
          borderRadius: BorderRadius.circular(14),
        ),
        child: Row(
          children: [
            Icon(
              icon,
              size: 20,
              color: isSelected ? scheme.onPrimary : scheme.onSurfaceVariant,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                label,
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                  color: isSelected ? scheme.onPrimary : scheme.onSurface,
                ),
              ),
            ),
            Icon(
              isSelected ? Icons.check_circle_rounded : Icons.circle_outlined,
              size: 20,
              color: isSelected
                  ? scheme.onPrimary
                  : scheme.onSurfaceVariant.withValues(alpha: 0.5),
            ),
          ],
        ),
      ),
    );
  }
}

class _ResultDisplay extends StatelessWidget {
  const _ResultDisplay();

  @override
  Widget build(BuildContext context) {
    return Consumer<CurrencyProvider>(
      builder: (context, provider, _) {
        final result = provider.result;
        final scheme = Theme.of(context).colorScheme;

        return Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(vertical: 28, horizontal: 20),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: result != null
                  ? [scheme.primary, scheme.primary.withValues(alpha: 0.8)]
                  : [
                      scheme.surfaceContainerHighest.withValues(alpha: 0.4),
                      scheme.surfaceContainerHighest.withValues(alpha: 0.2),
                    ],
            ),
            borderRadius: BorderRadius.circular(20),
          ),
          child: AnimatedSwitcher(
            duration: const Duration(milliseconds: 300),
            child: _buildContent(context, provider, result, scheme),
          ),
        );
      },
    );
  }

  Widget _buildContent(
    BuildContext context,
    CurrencyProvider provider,
    double? result,
    ColorScheme scheme,
  ) {
    if (result != null) {
      final input = double.tryParse(provider.inputValue) ?? 0;
      final mode = provider.mode;

      return Column(
        key: const ValueKey('result'),
        children: [
          Text(
            '$input ${mode.sourceCurrency}',
            style: TextStyle(
              fontSize: 15,
              color: scheme.onPrimary.withValues(alpha: 0.8),
            ),
          ),
          const SizedBox(height: 6),
          Icon(
            Icons.arrow_downward_rounded,
            color: scheme.onPrimary.withValues(alpha: 0.7),
            size: 22,
          ),
          const SizedBox(height: 6),
          Text(
            _format(result),
            style: TextStyle(
              fontSize: 36,
              fontWeight: FontWeight.w800,
              color: scheme.onPrimary,
              letterSpacing: -0.5,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            mode.targetCurrency,
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: scheme.onPrimary.withValues(alpha: 0.8),
            ),
          ),
        ],
      );
    }

    if (provider.inputValue.isNotEmpty) {
      return Text(
        key: const ValueKey('invalid'),
        'Ingresa un monto válido',
        style: TextStyle(fontSize: 16, color: scheme.error),
      );
    }

    return Column(
      key: const ValueKey('empty'),
      children: [
        Icon(
          Icons.swap_horiz_rounded,
          size: 36,
          color: scheme.onSurfaceVariant.withValues(alpha: 0.4),
        ),
        const SizedBox(height: 8),
        Text(
          'Ingresa un monto para convertir',
          style: TextStyle(
            fontSize: 14,
            color: scheme.onSurfaceVariant.withValues(alpha: 0.6),
          ),
        ),
      ],
    );
  }

  String _format(double value) {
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

// ──────────────────────────────────────────────────────────
// Rates Section — shared by both modes
// ──────────────────────────────────────────────────────────

class _RatesSection extends StatelessWidget {
  final bool compact;

  const _RatesSection({this.compact = false});

  @override
  Widget build(BuildContext context) {
    return Consumer<CurrencyProvider>(
      builder: (context, provider, _) {
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.only(left: 4, bottom: 12),
              child: Row(
                children: [
                  Icon(
                    Icons.trending_up_rounded,
                    size: 16,
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                  ),
                  const SizedBox(width: 6),
                  Text(
                    'Tasas de cambio (BCV)',
                    style:
                        Theme.of(context).textTheme.labelSmall?.copyWith(
                              color: Theme.of(context)
                                  .colorScheme
                                  .onSurfaceVariant,
                              letterSpacing: 0.8,
                            ),
                  ),
                  const Spacer(),
                  if (provider.rate != null)
                    Text(
                      provider.lastUpdatedText,
                      style: Theme.of(context).textTheme.labelSmall?.copyWith(
                            color: Theme.of(context)
                                .colorScheme
                                .onSurfaceVariant
                                .withValues(alpha: 0.6),
                          ),
                    ),
                ],
              ),
            ),
            if (provider.isLoading)
              const _LoadingCard()
            else if (provider.rate != null) ...[
              _RateCard(
                icon: Icons.attach_money_rounded,
                currency: 'USD',
                name: 'Dólar',
                value: provider.rate!.usdRate,
                compact: compact,
              ),
              if (!compact) const SizedBox(height: 10),
              if (!compact)
                _RateCard(
                  icon: Icons.euro_rounded,
                  currency: 'EUR',
                  name: 'Euro',
                  value: provider.rate!.eurRate,
                  compact: compact,
                ),
              if (compact)
                Padding(
                  padding: const EdgeInsets.only(top: 10),
                  child: _RateCard(
                    icon: Icons.euro_rounded,
                    currency: 'EUR',
                    name: 'Euro',
                    value: provider.rate!.eurRate,
                    compact: compact,
                  ),
                ),
            ] else
              _ErrorCard(message: provider.error),
          ],
        );
      },
    );
  }
}

class _RateCard extends StatelessWidget {
  final IconData icon;
  final String currency;
  final String name;
  final double value;
  final bool compact;

  const _RateCard({
    required this.icon,
    required this.currency,
    required this.name,
    required this.value,
    this.compact = false,
  });

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return Card(
      child: Padding(
        padding: EdgeInsets.all(compact ? 12 : 16),
        child: Row(
          children: [
            Container(
              width: compact ? 36 : 44,
              height: compact ? 36 : 44,
              decoration: BoxDecoration(
                color: scheme.primaryContainer.withValues(alpha: 0.6),
                shape: BoxShape.circle,
              ),
              child: Icon(icon, size: compact ? 18 : 22, color: scheme.primary),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    name,
                    style: TextStyle(
                      fontSize: compact ? 13 : 14,
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    currency,
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: scheme.onSurfaceVariant.withValues(alpha: 0.6),
                    ),
                  ),
                ],
              ),
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  'Bs',
                  style: TextStyle(
                    fontSize: 12,
                    color: scheme.onSurfaceVariant.withValues(alpha: 0.6),
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  _formatRate(value),
                  style: TextStyle(
                    fontSize: compact ? 16 : 18,
                    fontWeight: FontWeight.w700,
                    fontFamily: 'monospace',
                    color: scheme.onSurface,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  String _formatRate(double value) {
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

class _LoadingCard extends StatelessWidget {
  const _LoadingCard();

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            const SizedBox(
              width: 24,
              height: 24,
              child: CircularProgressIndicator(strokeWidth: 2.5),
            ),
            const SizedBox(height: 14),
            Text(
              'Consultando tasas...',
              style: TextStyle(fontSize: 14, color: scheme.onSurfaceVariant),
            ),
          ],
        ),
      ),
    );
  }
}

class _ErrorCard extends StatelessWidget {
  final String? message;

  const _ErrorCard({this.message});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            Icon(Icons.cloud_off_rounded, size: 28, color: scheme.error),
            const SizedBox(height: 12),
            Text(
              message ?? 'No se pudieron cargar las tasas',
              style: TextStyle(fontSize: 14, color: scheme.onSurfaceVariant),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 12),
            TextButton.icon(
              onPressed: () {
                context.read<CurrencyProvider>().fetchRates();
              },
              icon: const Icon(Icons.refresh_rounded, size: 18),
              label: const Text('Reintentar'),
            ),
          ],
        ),
      ),
    );
  }
}

// ──────────────────────────────────────────────────────────
// Footer
// ──────────────────────────────────────────────────────────

class _Footer extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.verified_outlined,
              size: 14,
              color: Theme.of(context)
                  .colorScheme
                  .onSurfaceVariant
                  .withValues(alpha: 0.4),
            ),
            const SizedBox(width: 4),
            Text(
              'Fuente: Banco de Venezuela (BCV)',
              style: TextStyle(
                fontSize: 11,
                color: Theme.of(context)
                    .colorScheme
                    .onSurfaceVariant
                    .withValues(alpha: 0.4),
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
      ],
    );
  }
}
