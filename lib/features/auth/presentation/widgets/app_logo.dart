import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

/// The Mojma'ak wordmark, shown above the Login/Sign Up titles.
class AppLogo extends StatelessWidget {
  const AppLogo({super.key, this.height = 64});

  final double height;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: SvgPicture.asset('assets/images/logo.svg', height: height),
    );
  }
}
