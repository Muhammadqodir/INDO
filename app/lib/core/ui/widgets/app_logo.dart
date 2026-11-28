import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

/// Black & white INDO wordmark (never recolor the logo).
class AppLogo extends StatelessWidget {
  const AppLogo({super.key, this.height = 20});

  final double height;

  @override
  Widget build(BuildContext context) {
    return SvgPicture.asset(
      'assets/brand/logo.svg',
      height: height,
      semanticsLabel: 'INDO',
    );
  }
}
