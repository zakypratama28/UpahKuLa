import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../app/theme/app_sizes.dart';
import '../../../core/widgets/placeholder_view.dart';

class CalculatorView extends StatelessWidget {
  const CalculatorView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          onPressed: () => context.pop(),
          tooltip: 'Kembali',
          icon: const Icon(Icons.arrow_back_ios_new_rounded),
        ),
        title: const Text('Kalkulator'),
      ),
      body: const SafeArea(
        child: Padding(
          padding: EdgeInsets.all(AppSpacing.screen),
          child: PlaceholderView(
            title: 'Kalkulator biaya pinjaman',
            message:
                'Hitung biaya sebenarnya sebelum meminjam. Layar ini menyusul '
                'setelah alur pencatatan selesai.',
            icon: Icons.calculate_rounded,
          ),
        ),
      ),
    );
  }
}
