import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

class SectionHeader extends StatelessWidget {
  final String judul;
  final String? aksi;
  final VoidCallback? onAksi;
  const SectionHeader(this.judul, {super.key, this.aksi, this.onAksi});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 20, bottom: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(judul, style: Theme.of(context).textTheme.titleMedium),
          if (aksi != null)
            TextButton(
              onPressed: onAksi,
              child: Text(aksi!, style: const TextStyle(color: AppTheme.marun)),
            ),
        ],
      ),
    );
  }
}
