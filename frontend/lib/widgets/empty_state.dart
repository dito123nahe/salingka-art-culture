import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';

import '../theme/app_theme.dart';
import 'icon_badge.dart';

class EmptyState extends StatelessWidget {
  final IconData icon;
  final String judul;
  final String? pesan;
  final String? aksiLabel;
  final VoidCallback? onAksi;

  const EmptyState({
    super.key,
    required this.icon,
    required this.judul,
    this.pesan,
    this.aksiLabel,
    this.onAksi,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            IconBadge(icon, size: 78, color: AppTheme.marun),
            const SizedBox(height: 16),
            Text(
              judul,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.titleMedium,
            ),
            if (pesan != null) ...[
              const SizedBox(height: 6),
              Text(
                pesan!,
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.bodySmall,
              ),
            ],
            if (aksiLabel != null && onAksi != null) ...[
              const SizedBox(height: 16),
              FilledButton.icon(
                onPressed: onAksi,
                icon: const Icon(Icons.add_rounded, size: 18),
                label: Text(aksiLabel!),
              ),
            ],
          ],
        ),
      ).animate().fadeIn(duration: 380.ms).slideY(begin: 0.08),
    );
  }
}
