import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_sizes.dart';
import '../../../app/theme/app_text.dart';

class NotificationsView extends StatefulWidget {
  const NotificationsView({super.key});

  @override
  State<NotificationsView> createState() => _NotificationsViewState();
}

class _NotificationsViewState extends State<NotificationsView> {
  bool _read = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.lg,
            AppSpacing.sm,
            AppSpacing.lg,
            AppSpacing.xxl,
          ),
          children: [
            Row(
              children: [
                IconButton(
                  onPressed: () => context.pop(),
                  tooltip: 'Kembali',
                  icon: const Icon(Icons.arrow_back_ios_new_rounded),
                ),
                Expanded(
                  child: Text('Notifikasi', style: AppTextStyles.screenTitle),
                ),
                TextButton(
                  onPressed: _read ? null : () => setState(() => _read = true),
                  child: const Text('Tandai dibaca'),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.xs),
            if (!_read) ...[
              Text('BARU', style: AppTextStyles.label),
              const SizedBox(height: AppSpacing.xs),
            ],
            _NotificationCard(
              icon: Icons.warning_amber_rounded,
              title: 'Peringatan dini',
              body:
                  'Uangmu diperkirakan habis sebelum gajian. Lihat 3 langkah '
                  'yang bisa dicoba.',
              time: 'Hari ini · 07.00',
              unread: !_read,
              onTap: () => context.push('/warning'),
            ),
            const SizedBox(height: AppSpacing.xs),
            _NotificationCard(
              icon: Icons.calendar_month_rounded,
              title: 'Tagihan H-3',
              body: 'Listrik token Rp185.000 jatuh tempo dalam 3 hari.',
              time: 'Hari ini · 07.00',
              unread: !_read,
              onTap: () => context.push('/bills'),
            ),
            const SizedBox(height: AppSpacing.md),
            Text('SEBELUMNYA', style: AppTextStyles.label),
            const SizedBox(height: AppSpacing.xs),
            _NotificationCard(
              icon: Icons.verified_user_rounded,
              title: 'Kontak OJK diperbarui',
              body: 'Nomor WhatsApp dan alamat ojk.go.id sudah diperbarui.',
              time: '20 Nov · 09.15',
              onTap: () => context.push('/legality'),
            ),
            const SizedBox(height: AppSpacing.xs),
            _NotificationCard(
              icon: Icons.check_circle_rounded,
              title: 'Kos bulanan lunas',
              body: 'Pengeluaran Rp1.800.000 dicatat otomatis.',
              time: '1 Nov · 08.30',
            ),
          ],
        ),
      ),
    );
  }
}

class _NotificationCard extends StatelessWidget {
  const _NotificationCard({
    required this.icon,
    required this.title,
    required this.body,
    required this.time,
    this.unread = false,
    this.onTap,
  });

  final IconData icon;
  final String title;
  final String body;
  final String time;
  final bool unread;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(AppRadii.card),
      child: Container(
        padding: const EdgeInsets.all(AppSpacing.md),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(AppRadii.card),
          border: Border.all(
            color: unread ? AppColors.primaryBorder : AppColors.border,
          ),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: AppSizes.avatar,
              height: AppSizes.avatar,
              decoration: BoxDecoration(
                color: AppColors.primarySoft,
                borderRadius: BorderRadius.circular(AppRadii.avatar),
              ),
              child: Icon(icon, color: AppColors.primary, size: AppSizes.icon),
            ),
            const SizedBox(width: AppSpacing.sm),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(title, style: AppTextStyles.cardHeading),
                      ),
                      if (unread)
                        Container(
                          width: 8,
                          height: 8,
                          decoration: const BoxDecoration(
                            color: AppColors.danger,
                            shape: BoxShape.circle,
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 2),
                  Text(body, style: AppTextStyles.bodyMuted),
                  const SizedBox(height: AppSpacing.xxs),
                  Text(time, style: AppTextStyles.small),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
