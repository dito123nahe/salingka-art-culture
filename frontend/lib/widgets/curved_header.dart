import 'package:flutter/material.dart';

import '../theme/app_theme.dart';
import 'minang_pattern.dart';

class CurvedHeader extends StatelessWidget {
  final String judul;
  final String? subjudul;
  final List<Widget> aksi;
  final Widget? bawah;
  const CurvedHeader({
    super.key,
    required this.judul,
    this.subjudul,
    this.aksi = const [],
    this.bawah,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        gradient: AppTheme.headerGradient,
        borderRadius: const BorderRadius.vertical(bottom: Radius.circular(28)),
        boxShadow: [
          BoxShadow(
            color: AppTheme.marun.withValues(alpha: 0.25),
            blurRadius: 14,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Stack(
        children: [
          Positioned.fill(
            child: CustomPaint(
              painter: SongketPatternPainter(color: AppTheme.emasTerang),
            ),
          ),
          Padding(
            padding: EdgeInsets.fromLTRB(
              20,
              MediaQuery.of(context).padding.top + 14,
              14,
              22,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            judul,
                            style: Theme.of(context).textTheme.headlineSmall
                                ?.copyWith(color: Colors.white),
                          ),
                          if (subjudul != null) ...[
                            const SizedBox(height: 2),
                            Text(
                              subjudul!,
                              style: const TextStyle(
                                color: Colors.white70,
                                fontSize: 13,
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                    ...aksi,
                  ],
                ),
                if (bawah != null) ...[const SizedBox(height: 14), bawah!],
              ],
            ),
          ),
          Positioned(
            left: 28,
            right: 28,
            bottom: 0,
            child: Container(
              height: 3,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    Colors.transparent,
                    AppTheme.emas.withValues(alpha: 0.85),
                    Colors.transparent,
                  ],
                ),
                borderRadius: BorderRadius.circular(4),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
