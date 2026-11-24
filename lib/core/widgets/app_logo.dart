import 'package:flutter/material.dart';

import '../../app/theme/app_colors.dart';
import '../../app/theme/app_sizes.dart';

class AppLogo extends StatelessWidget {
  const AppLogo({super.key, this.size = AppSizes.logo});

  final double size;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: 'Logo UpahKu',
      child: ExcludeSemantics(
        child: Container(
          width: size,
          height: size,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(AppRadii.logo),
          ),
          child: Icon(
            Icons.verified_user_rounded,
            color: AppColors.primary,
            size: size * 0.58,
          ),
        ),
      ),
    );
  }
}
