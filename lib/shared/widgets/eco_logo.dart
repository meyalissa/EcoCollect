import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text.dart';

class EcoLogo extends StatelessWidget {
  final double size;
  final bool showWordmark;
  final Color wordColor;

  const EcoLogo({
    super.key,
    this.size = 44,
    this.showWordmark = true,
    this.wordColor = AppColors.forestBlack,
  });

  @override
  Widget build(BuildContext context) {
    final mark = Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: AppColors.darkGreen,
        borderRadius: BorderRadius.circular(size * 0.32),
      ),
      child: Stack(
        alignment: Alignment.center,
        children: [
          Icon(Icons.recycling_rounded,
              color: AppColors.primaryGreen, size: size * 0.6),
          Positioned(
            right: size * 0.12,
            top: size * 0.12,
            child: Container(
              width: size * 0.18,
              height: size * 0.18,
              decoration: const BoxDecoration(
                color: AppColors.warmYellow,
                shape: BoxShape.circle,
              ),
            ),
          ),
        ],
      ),
    );
    if (!showWordmark) return mark;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        mark,
        SizedBox(width: size * 0.25),
        Text.rich(
          TextSpan(children: [
            TextSpan(text: 'Eco', style: TextStyle(color: wordColor)),
            const TextSpan(
                text: 'Collect', style: TextStyle(color: AppColors.darkGreen)),
          ]),
          style: AppText.h2.copyWith(
              fontSize: size * 0.5, fontWeight: FontWeight.w700),
        ),
      ],
    );
  }
}
