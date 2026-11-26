import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_sizes.dart';
import '../../../app/theme/app_text.dart';
import '../../../core/widgets/app_layout.dart';
import '../viewmodel/notifications_viewmodel.dart';

class NotificationsView extends ConsumerWidget {
  const NotificationsView({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settings = ref.watch(notificationSettingsProvider);
    final controller = ref.read(notificationSettingsProvider.notifier);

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
            AppPageHeader(
              title: 'Notifikasi',
              onBack: () => context.pop(),
              action: TextButton(
                onPressed: () => context.push('/pengaturan'),
                child: const Text('Atur'),
              ),
            ),
            const SizedBox(height: AppSpacing.sm),
            if (!settings.read)
              Align(
                alignment: Alignment.centerRight,
                child: TextButton(
                  onPressed: controller.markAllRead,
                  child: const Text('Tandai semua dibaca'),
                ),
              ),
            const SectionLabel('Hari ini'),
            const SizedBox(height: AppSpacing.xs),
            _NotificationList(
              read: settings.read,
              items: [
                const _NotificationData(
                  icon: Icons.warning_amber_rounded,
                  background: AppColors.warningSoft,
                  foreground: AppColors.warningText,
                  title: 'Peringatan dini',
                  body:
                      'Uangmu diperkirakan habis sebelum gajian. Lihat tiga '
                      'langkah yang bisa dicoba.',
                  time: 'Hari ini · 07.00',
                  route: '/peringatan',
                ),
                if (settings.notificationsEnabled &&
                    settings.billRemindersEnabled)
                  const _NotificationData(
                    icon: Icons.calendar_month_rounded,
                    background: AppColors.dangerSoft,
                    foreground: AppColors.danger,
                    title: 'Tagihan H-3',
                    body: 'Listrik token Rp185.000 jatuh tempo dalam 3 hari.',
                    time: 'Hari ini · 07.00',
                    route: '/tagihan',
                  ),
              ],
            ),
            const SizedBox(height: AppSpacing.md),
            const SectionLabel('Kemarin'),
            const SizedBox(height: AppSpacing.xs),
            _NotificationList(
              read: settings.read,
              items: const [
                _NotificationData(
                  icon: Icons.verified_user_outlined,
                  background: AppColors.infoSoft,
                  foreground: AppColors.info,
                  title: 'Kontak OJK diperbarui',
                  body: 'Nomor WhatsApp dan alamat ojk.go.id sudah diperbarui.',
                  time: '20 Nov · 09.15',
                  route: '/legalitas',
                ),
                _NotificationData(
                  icon: Icons.check_circle_outline_rounded,
                  background: AppColors.primarySoft,
                  foreground: AppColors.primary,
                  title: 'Kos bulanan lunas',
                  body: 'Pengeluaran Rp1.800.000 dicatat otomatis.',
                  time: '19 Nov · 08.30',
                  route: '/tagihan',
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.md),
            Text(
              'Pengingat di aplikasi ini tidak dikirim lewat server. '
              'Semua riwayat tetap tersimpan di HP ini.',
              style: AppTextStyles.small,
            ),
          ],
        ),
      ),
    );
  }
}

class _NotificationList extends StatelessWidget {
  const _NotificationList({required this.items, required this.read});

  final List<_NotificationData> items;
  final bool read;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppRadii.card),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        children: [
          for (var index = 0; index < items.length; index++)
            _NotificationRow(
              data: items[index],
              showDivider: index > 0,
              unread: !read,
            ),
        ],
      ),
    );
  }
}

class _NotificationRow extends StatelessWidget {
  const _NotificationRow({
    required this.data,
    required this.showDivider,
    required this.unread,
  });

  final _NotificationData data;
  final bool showDivider;
  final bool unread;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: () {
        if (data.route == '/tagihan') {
          context.go(data.route);
        } else {
          context.push(data.route);
        }
      },
      child: Container(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.sm + AppSpacing.xxs,
          vertical: AppSpacing.sm,
        ),
        decoration: BoxDecoration(
          border: showDivider
              ? const Border(top: BorderSide(color: AppColors.borderSoft))
              : null,
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: AppSizes.avatar,
              height: AppSizes.avatar,
              decoration: BoxDecoration(
                color: data.background,
                shape: BoxShape.circle,
              ),
              child: Icon(
                data.icon,
                color: data.foreground,
                size: AppSizes.iconSmall,
              ),
            ),
            const SizedBox(width: AppSpacing.sm),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(data.title, style: AppTextStyles.amount),
                      ),
                      if (unread)
                        Container(
                          width: AppSizes.dot,
                          height: AppSizes.dot,
                          decoration: const BoxDecoration(
                            color: AppColors.dangerStrong,
                            shape: BoxShape.circle,
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.xxs / 2),
                  Text(data.body, style: AppTextStyles.small),
                  const SizedBox(height: AppSpacing.xxs),
                  Text(
                    data.time,
                    style: AppTextStyles.small.copyWith(
                      color: AppColors.textFaint,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _NotificationData {
  const _NotificationData({
    required this.icon,
    required this.background,
    required this.foreground,
    required this.title,
    required this.body,
    required this.time,
    required this.route,
  });

  final IconData icon;
  final Color background;
  final Color foreground;
  final String title;
  final String body;
  final String time;
  final String route;
}
