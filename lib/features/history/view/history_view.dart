import 'package:flutter/material.dart';

import '../../../core/widgets/placeholder_view.dart';

class HistoryView extends StatelessWidget {
  const HistoryView({super.key});

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      body: PlaceholderView(
        title: 'Riwayat',
        message:
            'Riwayat lengkap dan pengeditan catatan akan hadir di rilis '
            'berikutnya.',
        icon: Icons.receipt_long_rounded,
      ),
    );
  }
}
