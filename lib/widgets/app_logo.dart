import 'package:flutter/material.dart';

class AppLogo extends StatelessWidget {
  final double size;
  final bool showText;

  const AppLogo({super.key, this.size = 80, this.showText = false});

  @override
  Widget build(BuildContext context) {
    const brandGreen = Color(0xFF1BE785);

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: size,
          height: size,
          decoration: BoxDecoration(
            color: const Color(0xFF111418),
            borderRadius: BorderRadius.circular(size * 0.22),
            border: Border.all(
              color: brandGreen.withValues(alpha: 0.4),
              width: 2,
            ),
            boxShadow: [
              BoxShadow(
                color: brandGreen.withValues(alpha: 0.25),
                blurRadius: 14,
                spreadRadius: 2,
              ),
            ],
          ),
          child: Stack(
            alignment: Alignment.center,
            children: [
              // Ascending chart bars
              Padding(
                padding: EdgeInsets.symmetric(
                  horizontal: size * 0.18,
                  vertical: size * 0.2,
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Container(
                      width: size * 0.1,
                      height: size * 0.3,
                      decoration: BoxDecoration(
                        color: brandGreen.withValues(alpha: 0.6),
                        borderRadius: BorderRadius.circular(3),
                      ),
                    ),
                    Container(
                      width: size * 0.1,
                      height: size * 0.45,
                      decoration: BoxDecoration(
                        color: brandGreen.withValues(alpha: 0.75),
                        borderRadius: BorderRadius.circular(3),
                      ),
                    ),
                    Container(
                      width: size * 0.1,
                      height: size * 0.6,
                      decoration: BoxDecoration(
                        color: brandGreen.withValues(alpha: 0.9),
                        borderRadius: BorderRadius.circular(3),
                      ),
                    ),
                    Container(
                      width: size * 0.1,
                      height: size * 0.8,
                      decoration: BoxDecoration(
                        color: brandGreen,
                        borderRadius: BorderRadius.circular(3),
                      ),
                    ),
                  ],
                ),
              ),
              // Upward trending arrow curve
              Positioned(
                top: size * 0.12,
                right: size * 0.12,
                child: Icon(
                  Icons.trending_up,
                  color: Colors.white,
                  size: size * 0.42,
                ),
              ),
            ],
          ),
        ),
        if (showText) ...[
          const SizedBox(height: 12),
          RichText(
            textAlign: TextAlign.center,
            text: const TextSpan(
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.w900,
                letterSpacing: 0.8,
              ),
              children: [
                TextSpan(text: 'Stock ', style: TextStyle(color: Color(0xFF0D2B5E))),
                TextSpan(text: 'Syn Pro', style: TextStyle(color: brandGreen)),
              ],
            ),
          ),
        ],
      ],
    );
  }
}
