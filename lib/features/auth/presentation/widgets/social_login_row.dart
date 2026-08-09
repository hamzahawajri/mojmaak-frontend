import 'package:flutter/material.dart';

import '../../../../core/theme/app_theme.dart';

/// Visual-only stand-ins for social login. OAuth isn't implemented, so
/// these intentionally do nothing when tapped.
class SocialLoginRow extends StatelessWidget {
  const SocialLoginRow({super.key});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        _SocialIconButton(icon: Icons.facebook, color: const Color(0xFF1877F2)),
        const SizedBox(width: 20),
        _SocialIconButton(
          color: AppColors.gray700,
          child: Text(
            'G',
            style: AppTheme.almarai(fontSize: 18, fontWeight: FontWeight.bold),
          ),
        ),
        const SizedBox(width: 20),
        _SocialIconButton(icon: Icons.apple, color: AppColors.textPrimary),
      ],
    );
  }
}

class _SocialIconButton extends StatelessWidget {
  const _SocialIconButton({this.icon, this.child, required this.color});

  final IconData? icon;
  final Widget? child;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      // Non-functional stub: no OAuth flow is wired up yet.
      onTap: () {},
      customBorder: const CircleBorder(),
      child: Container(
        width: 48,
        height: 48,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: AppColors.inputBackground,
          border: Border.all(color: AppColors.inputBackground),
        ),
        child: child ?? Icon(icon, color: color, size: 22),
      ),
    );
  }
}
