import 'package:flutter/material.dart';

class BksdaLogo extends StatelessWidget {
  final double size;

  const BksdaLogo({super.key, this.size = 90});

  @override
  Widget build(BuildContext context) {
    return Image.asset(
      'assets/images/logo_bksda.png',
      width: size,
      height: size,
      fit: BoxFit.contain,
    );
  }
}
