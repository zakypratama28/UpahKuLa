import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_sizes.dart';
import '../../../app/theme/app_text.dart';
import '../../../core/format/tanggal.dart';
import '../../../core/widgets/app_layout.dart';
import '../../../domain/models/app_notification.dart';
import '../viewmodel/notification_viewmodel.dart';

class NotificationsView extends StatelessWidget {
  const NotificationsView({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<NotificationViewModel>(
      builder: (context, viewModel, _) {
        if (viewModel.isLoading) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }
        if (viewModel.error != null) {
          return const Scaffold(
            body: Center(child: Text('Notifikasi belum bisa dimuat.')),
          );
        }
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
                if (viewModel.unreadCount > 0)
                  Align(
                    alignment: Alignment.centerRight,
                    child: TextButton(
                      onPressed: viewModel.markAllRead,
                      child: const Text('Tandai semua dibaca'),
                    ),
                  ),
                if (viewModel.todayItems.isNotEmpty) ...[
                  const SectionLabel('Hari ini'),
                  const SizedBox(height: AppSpacing.xs),
                  _NotificationList(items: viewModel.todayItems),
                  const SizedBox(height: AppSpacing.md),
                ],
                if (viewModel.yesterdayItems.isNotEmpty) ...[
                  const SectionLabel('Kemarin'),
                  const SizedBox(height: AppSpacing.xs),
                  _NotificationList(items: viewModel.yesterdayItems),
                  const SizedBox(height: AppSpacing.md),
                ],
                Text(
                  'Pengingat di aplikasi ini tidak dikirim lewat server. '
                  'Semua riwayat tetap tersimpan di HP ini.',
                  style: AppTextStyles.small,
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _NotificationList extends StatelessWidget {
  const _NotificationList({required this.items});

  final List<AppNotification> items;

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
              item: items[index],
              showDivider: index > 0,
              onTap: () =>
                  context.read<NotificationViewModel>().markRead(items[index]),
            ),
        ],
      ),
    );
  }
}

class _NotificationRow extends StatelessWidget {
  const _NotificationRow({
    required this.item,
    required this.showDivider,
    required this.onTap,
  });

  final AppNotification item;
  final bool showDivider;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final style = _styleFor(item.type);
    return InkWell(
      onTap: () {
        onTap();
        if (item.route == '/tagihan') {
          context.go(item.route);
        } else {
          context.push(item.route);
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
                color: style.background,
                shape: BoxShape.circle,
              ),
              child: Icon(
                style.icon,
                color: style.foreground,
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
                        child: Text(item.title, style: AppTextStyles.amount),
                      ),
                      if (!item.isRead)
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
                  Text(item.body, style: AppTextStyles.small),
                  const SizedBox(height: AppSpacing.xxs),
                  Text(
                    '${formatTanggalBulan(item.createdAt)} · '
                    '${formatJam(item.createdAt)}',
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

  _NotificationStyle _styleFor(AppNotificationType type) {
    return switch (type) {
      AppNotificationType.warning => const _NotificationStyle(
        icon: Icons.warning_amber_rounded,
        background: AppColors.warningSoft,
        foreground: AppColors.warningText,
      ),
      AppNotificationType.bill => const _NotificationStyle(
        icon: Icons.calendar_month_rounded,
        background: AppColors.dangerSoft,
        foreground: AppColors.danger,
      ),
      AppNotificationType.info => const _NotificationStyle(
        icon: Icons.verified_user_outlined,
        background: AppColors.infoSoft,
        foreground: AppColors.info,
      ),
      AppNotificationType.success => const _NotificationStyle(
        icon: Icons.check_circle_outline_rounded,
        background: AppColors.primarySoft,
        foreground: AppColors.primary,
      ),
    };
  }
}

class _NotificationStyle {
  const _NotificationStyle({
    required this.icon,
    required this.background,
    required this.foreground,
  });

  final IconData icon;
  final Color background;
  final Color foreground;
}
