import 'package:flutter/material.dart';

import '../../../core/widgets/placeholder_view.dart';

class BillsView extends StatelessWidget {
  const BillsView({super.key});

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      body: PlaceholderView(
        title: 'Tagihan',
        message:
            'Pengingat tagihan dan jatuh tempo akan hadir di rilis berikutnya.',
        icon: Icons.calendar_month_rounded,
      ),
    );
  }
}
