import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

import '../../app/theme/app_colors.dart';
import '../../app/theme/app_sizes.dart';
import '../../app/theme/app_text.dart';

/// Factory Method: memilih tombol Material atau Cupertino sesuai platform.
class AdaptiveButton extends StatelessWidget {
  const AdaptiveButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.destructive = false,
  });

  final String label;
  final VoidCallback? onPressed;
  final bool destructive;

  bool _isCupertino(BuildContext context) {
    return switch (Theme.of(context).platform) {
      TargetPlatform.iOS || TargetPlatform.macOS => true,
      _ => false,
    };
  }

  @override
  Widget build(BuildContext context) {
    final background = destructive ? AppColors.dangerStrong : AppColors.primary;
    if (_isCupertino(context)) {
      return SizedBox(
        height: AppSizes.button,
        child: CupertinoButton(
          color: background,
          padding: EdgeInsets.zero,
          onPressed: onPressed,
          child: Text(
            label,
            style: AppTextStyles.button.copyWith(color: AppColors.onPrimary),
          ),
        ),
      );
    }
    return SizedBox(
      height: AppSizes.button,
      child: FilledButton(
        style: FilledButton.styleFrom(backgroundColor: background),
        onPressed: onPressed,
        child: Text(label),
      ),
    );
  }
}
