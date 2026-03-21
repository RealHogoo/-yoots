import 'package:flutter/material.dart';

class ModeSelectButton extends StatelessWidget {
    const ModeSelectButton({
        super.key,
        required this.title,
        required this.isSelected,
        required this.onTap,
    });

    final String title;
    final bool isSelected;
    final VoidCallback onTap;

    @override
    Widget build(BuildContext context) {
        final colorScheme = Theme.of(context).colorScheme;

        return SizedBox(
            width: double.infinity,
            child: ElevatedButton(
                onPressed: onTap,
                style: ElevatedButton.styleFrom(
                    backgroundColor:
                        isSelected ? colorScheme.primary : colorScheme.surfaceContainerHighest,
                    foregroundColor: isSelected ? colorScheme.onPrimary : colorScheme.onSurface,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                ),
                child: Text(title),
            ),
        );
    }
}

