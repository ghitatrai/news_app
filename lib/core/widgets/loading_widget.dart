import 'package:flutter/material.dart';
import 'package:shimmer/shimmer.dart';

class LoadingWidget extends StatelessWidget {
  const LoadingWidget({super.key});

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      physics: const NeverScrollableScrollPhysics(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Breaking news shimmer
          _ShimmerBox(height: 220, margin: const EdgeInsets.all(16),
              radius: 20),
          const SizedBox(height: 8),

          // Dots shimmer
          Center(
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: List.generate(
                5,
                (i) => _ShimmerBox(
                  height: 8,
                  width: 8,
                  margin: const EdgeInsets.symmetric(horizontal: 3),
                  radius: 4,
                ),
              ),
            ),
          ),
          const SizedBox(height: 24),

          // Section title
          _ShimmerBox(
              height: 20,
              width: 140,
              margin: const EdgeInsets.symmetric(horizontal: 16)),
          const SizedBox(height: 12),

          // News cards shimmer
          ...List.generate(
            5,
            (_) => Padding(
              padding:
                  const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
              child: Row(
                children: [
                  _ShimmerBox(height: 100, width: 100, radius: 12),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _ShimmerBox(height: 12, margin:
                            const EdgeInsets.only(bottom: 8)),
                        _ShimmerBox(height: 14),
                        const SizedBox(height: 6),
                        _ShimmerBox(height: 14, width: 200),
                        const SizedBox(height: 10),
                        _ShimmerBox(height: 10, width: 100),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ShimmerBox extends StatelessWidget {
  final double height;
  final double? width;
  final double radius;
  final EdgeInsets? margin;

  const _ShimmerBox({
    required this.height,
    this.width,
    this.radius = 8,
    this.margin,
  });

  @override
  Widget build(BuildContext context) {
    return Shimmer.fromColors(
      baseColor: Colors.grey[300]!,
      highlightColor: Colors.grey[100]!,
      child: Container(
        height: height,
        width: width,
        margin: margin,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(radius),
        ),
      ),
    );
  }
}