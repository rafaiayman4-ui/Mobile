import 'package:flutter/material.dart';
import '../core/theme.dart';

class ServiceRow extends StatelessWidget {
  final String name;
  final String duration;
  final String price;
  final bool isSelected;
  final VoidCallback onSelect;

  const ServiceRow({
    super.key,
    required this.name,
    required this.duration,
    required this.price,
    this.isSelected = false,
    required this.onSelect,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onSelect,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        decoration: BoxDecoration(
          color: isSelected ? ShadcnTheme.muted.withOpacity(0.5) : Colors.transparent,
          border: const Border(bottom: BorderSide(color: ShadcnTheme.border)),
        ),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    name,
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: ShadcnTheme.foreground,
                    ),
                  ),
                  Text(
                    duration,
                    style: const TextStyle(
                      fontSize: 12,
                      color: ShadcnTheme.mutedForeground,
                    ),
                  ),
                ],
              ),
            ),
            Text(
              price,
              style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w700,
                color: ShadcnTheme.foreground,
              ),
            ),
            const SizedBox(width: 12),
            Container(
              height: 20,
              width: 20,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(
                  color: isSelected ? ShadcnTheme.primary : ShadcnTheme.border,
                  width: 2,
                ),
              ),
              child: isSelected
                  ? Center(
                      child: Container(
                        height: 10,
                        width: 10,
                        decoration: const BoxDecoration(
                          shape: BoxShape.circle,
                          color: ShadcnTheme.primary,
                        ),
                      ),
                    )
                  : null,
            ),
          ],
        ),
      ),
    );
  }
}

