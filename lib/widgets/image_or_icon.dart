import 'package:flutter/material.dart';

class ImageOrIcon extends StatelessWidget {
  final String assetPath;
  final IconData fallbackIcon;
  final Color? backgroundColor;
  final double size;

  const ImageOrIcon({super.key, required this.assetPath, required this.fallbackIcon, this.backgroundColor, this.size = 48});

  @override
  Widget build(BuildContext context) {
    final bg = backgroundColor ?? Colors.blue.shade50;
    return Container(
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(8)),
      child: Image.asset(
        assetPath,
        width: size,
        height: size,
        fit: BoxFit.contain,
        errorBuilder: (context, error, stackTrace) => Icon(fallbackIcon, color: Colors.lightBlue, size: size),
      ),
    );
  }
}
