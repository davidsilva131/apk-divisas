import 'package:flutter/material.dart';

/// Numeric keypad widget for the calculator mode.
class NumberPad extends StatelessWidget {
  final void Function(String) onDigit;
  final VoidCallback onDelete;
  final VoidCallback onAdd;
  final VoidCallback onClear;

  const NumberPad({
    super.key,
    required this.onDigit,
    required this.onDelete,
    required this.onAdd,
    required this.onClear,
  });

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return Column(
      children: [
        // Row 1: 1 2 3 ←
        Row(
          children: [
            _key(context, '1'),
            _key(context, '2'),
            _key(context, '3'),
            _actionKey(context, Icons.backspace_rounded, onDelete,
                color: scheme.surfaceContainerHighest.withValues(alpha: 0.5)),
          ],
        ),
        const SizedBox(height: 8),
        // Row 2: 4 5 6 ✕
        Row(
          children: [
            _key(context, '4'),
            _key(context, '5'),
            _key(context, '6'),
            _actionKey(context, Icons.close_rounded, onClear,
                color: scheme.error.withValues(alpha: 0.15),
                iconColor: scheme.error),
          ],
        ),
        const SizedBox(height: 8),
        // Row 3: 7 8 9 +
        Row(
          children: [
            _key(context, '7'),
            _key(context, '8'),
            _key(context, '9'),
            _actionKey(
              context,
              Icons.add_rounded,
              onAdd,
              color: scheme.primary,
              iconColor: scheme.onPrimary,
              isPrimary: true,
            ),
          ],
        ),
        const SizedBox(height: 8),
        // Row 4: . 0 ⌫ (empty or + extended)
        Row(
          children: [
            _key(context, '.'),
            _key(context, '0'),
            Expanded(
              child: AspectRatio(
                aspectRatio: 1.6,
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 4),
                  child: Material(
                    color: scheme.primary,
                    borderRadius: BorderRadius.circular(14),
                    child: InkWell(
                      onTap: onAdd,
                      borderRadius: BorderRadius.circular(14),
                      child: Center(
                        child: Text(
                          'Agregar',
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w700,
                            color: scheme.onPrimary,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _key(BuildContext context, String label) {
    final scheme = Theme.of(context).colorScheme;

    return Expanded(
      child: AspectRatio(
        aspectRatio: 1.1,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 4),
          child: Material(
            color: scheme.surfaceContainerHighest.withValues(alpha: 0.4),
            borderRadius: BorderRadius.circular(14),
            child: InkWell(
              onTap: () => onDigit(label),
              borderRadius: BorderRadius.circular(14),
              child: Center(
                child: Text(
                  label,
                  style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.w600,
                    color: scheme.onSurface,
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _actionKey(
    BuildContext context,
    IconData icon,
    VoidCallback onTap, {
    required Color color,
    Color? iconColor,
    bool isPrimary = false,
  }) {
    final scheme = Theme.of(context).colorScheme;

    return Expanded(
      child: AspectRatio(
        aspectRatio: 1.1,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 4),
          child: Material(
            color: color,
            borderRadius: BorderRadius.circular(14),
            child: InkWell(
              onTap: onTap,
              borderRadius: BorderRadius.circular(14),
              child: Center(
                child: Icon(
                  icon,
                  size: 24,
                  color: iconColor ?? scheme.onSurface,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
