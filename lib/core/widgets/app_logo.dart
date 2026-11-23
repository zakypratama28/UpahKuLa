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
          child: const SizedBox(
            width: AppSizes.logoMark,
            height: AppSizes.logoMark,
            child: CustomPaint(painter: _LogoMarkPainter()),
          ),
        ),
      ),
    );
  }
}

class _LogoMarkPainter extends CustomPainter {
  const _LogoMarkPainter();

  static const double _viewBox = 24;
  static const double _strokeWidth = 2.4;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    canvas.scale(size.width / _viewBox);

    final mainStroke = Paint()
      ..color = AppColors.primary
      ..style = PaintingStyle.stroke
      ..strokeWidth = _strokeWidth
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    final path = Path()
      ..moveTo(6, 4)
      ..lineTo(6, 12)
      ..arcToPoint(
        const Offset(18, 12),
        radius: const Radius.circular(6),
        clockwise: false,
      )
      ..lineTo(18, 4);
    canvas.drawPath(path, mainStroke);

    final footStroke = Paint()
      ..color = AppColors.logoMarkFaint
      ..style = PaintingStyle.stroke
      ..strokeWidth = _strokeWidth
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(const Offset(6, 20), const Offset(18, 20), footStroke);

    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
