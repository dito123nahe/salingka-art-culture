import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';

import '../theme/app_theme.dart';
import 'salingka_loading.dart';

class ShimmerBox extends StatelessWidget {
  final double height;
  final double? width;
  final double radius;

  const ShimmerBox({
    super.key,
    required this.height,
    this.width,
    this.radius = 14,
  });

  @override
  Widget build(BuildContext context) {
    final dark = AppTheme.isDark(context);
    final base = dark ? const Color(0xFF2B2222) : const Color(0xFFEDE2D6);
    final highlight = dark
        ? const Color(0xFF3E3030)
        : const Color(0xFFFAF3EB);

    return Container(
      height: height,
      width: width,
      decoration: BoxDecoration(
        color: base,
        borderRadius: BorderRadius.circular(radius),
      ),
    )
        .animate(onPlay: (c) => c.repeat())
        .shimmer(duration: 1200.ms, color: highlight);
  }
}

class HomeShimmer extends StatelessWidget {
  const HomeShimmer({super.key});

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: const [
        SalingkaLoading(
          compact: true,
          pesan: 'Menyiapkan beranda sanggar...',
        ),
        SizedBox(height: 16),
        ShimmerBox(height: 205, radius: 22),
        SizedBox(height: 14),
        Row(
          children: [
            Expanded(child: ShimmerBox(height: 76, radius: 16)),
            SizedBox(width: 10),
            Expanded(child: ShimmerBox(height: 76, radius: 16)),
            SizedBox(width: 10),
            Expanded(child: ShimmerBox(height: 76, radius: 16)),
            SizedBox(width: 10),
            Expanded(child: ShimmerBox(height: 76, radius: 16)),
          ],
        ),
        SizedBox(height: 18),
        Row(
          children: [
            Expanded(child: ShimmerBox(height: 112, radius: 18)),
            SizedBox(width: 12),
            Expanded(child: ShimmerBox(height: 112, radius: 18)),
          ],
        ),
        SizedBox(height: 20),
        ShimmerBox(height: 132, radius: 18),
        SizedBox(height: 12),
        ShimmerBox(height: 132, radius: 18),
      ],
    );
  }
}

class ListShimmer extends StatelessWidget {
  final int count;
  final double itemHeight;

  const ListShimmer({super.key, this.count = 4, this.itemHeight = 128});

  @override
  Widget build(BuildContext context) {
    return ListView.separated(
      padding: const EdgeInsets.all(16),
      itemCount: count + 1,
      separatorBuilder: (_, _) => const SizedBox(height: 12),
      itemBuilder: (_, i) {
        if (i == 0) {
          return const SalingkaLoading(
            compact: true,
            pesan: 'Memuat data sanggar...',
          );
        }
        return ShimmerBox(height: itemHeight, radius: 18);
      },
    );
  }
}
