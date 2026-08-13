import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../Bloc/NotificationBloc/notification_bloc.dart';
import '../../Bloc/NotificationBloc/notification_event.dart';
import '../../Bloc/NotificationBloc/notification_state.dart';
import '../../Config/AppColors/app_colors.dart';
import '../../Config/AppConstants/app_constants.dart';
import '../../Config/Widgets/empty_state.dart';
import '../../Config/Widgets/shimmer_box.dart';
import '../../Models/notification_model.dart';
import '../../Repository/Notification/notification_repository.dart';
import '../../Utils/Enums/enums.dart';
import '../../Utils/Extensions/context_extension.dart';
import '../../Utils/Extensions/date_extension.dart';
import '../../Utils/Helpers/service_locator.dart';

class NotificationsScreen extends StatelessWidget {
  const NotificationsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) =>
      NotificationBloc(repository: getIt<NotificationRepository>())
        ..add(const NotificationsRequested()),
      child: const _NotificationsView(),
    );
  }
}

class _NotificationsView extends StatelessWidget {
  const _NotificationsView();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Notifications'),
        actions: [
          BlocBuilder<NotificationBloc, NotificationState>(
            buildWhen: (p, c) =>
            p.hasUnread != c.hasUnread ||
                p.notifications.isEmpty != c.notifications.isEmpty,
            builder: (context, state) {
              if (state.notifications.isEmpty) return const SizedBox.shrink();

              return PopupMenuButton<String>(
                icon: const Icon(Icons.more_vert_rounded),
                onSelected: (value) {
                  final bloc = context.read<NotificationBloc>();
                  if (value == 'read') {
                    bloc.add(const NotificationsAllMarkedAsRead());
                  } else {
                    bloc.add(const NotificationsCleared());
                  }
                },
                itemBuilder: (_) => [
                  if (state.hasUnread)
                    const PopupMenuItem(
                      value: 'read',
                      child: Row(
                        children: [
                          Icon(Icons.done_all_rounded, size: 19),
                          SizedBox(width: 10),
                          Text('Mark all as read'),
                        ],
                      ),
                    ),
                  const PopupMenuItem(
                    value: 'clear',
                    child: Row(
                      children: [
                        Icon(Icons.delete_outline_rounded,
                            size: 19, color: AppColors.error),
                        SizedBox(width: 10),
                        Text('Clear all',
                            style: TextStyle(color: AppColors.error)),
                      ],
                    ),
                  ),
                ],
              );
            },
          ),
        ],
      ),
      body: BlocBuilder<NotificationBloc, NotificationState>(
        builder: (context, state) {
          if (state.isLoading) {
            return ListView.builder(
              padding: const EdgeInsets.all(AppConstants.spaceMd),
              itemCount: 5,
              itemBuilder: (_, __) => const Padding(
                padding: EdgeInsets.only(bottom: AppConstants.spaceMd),
                child: ShimmerBox(
                    height: 76, radius: AppConstants.radiusLg),
              ),
            );
          }

          if (state.status == Status.failure) {
            return EmptyState(
              icon: Icons.cloud_off_rounded,
              title: 'Something went wrong',
              message: state.message,
              actionLabel: 'Try Again',
              onAction: () => context
                  .read<NotificationBloc>()
                  .add(const NotificationsRequested()),
            );
          }

          if (state.notifications.isEmpty) {
            return const EmptyState(
              icon: Icons.notifications_off_rounded,
              title: 'No notifications',
              message:
              'Booking updates, flight reminders, and offers will appear here.',
            );
          }

          return RefreshIndicator(
            onRefresh: () async {
              context
                  .read<NotificationBloc>()
                  .add(const NotificationsRequested());
              await context
                  .read<NotificationBloc>()
                  .stream
                  .firstWhere((s) => s.status != Status.loading);
            },
            child: ListView.builder(
              padding: const EdgeInsets.all(AppConstants.spaceMd),
              itemCount: state.notifications.length,
              itemBuilder: (_, index) {
                final n = state.notifications[index];
                return _NotificationTile(notification: n);
              },
            ),
          );
        },
      ),
    );
  }
}

class _NotificationTile extends StatelessWidget {
  final NotificationModel notification;
  const _NotificationTile({required this.notification});

  @override
  Widget build(BuildContext context) {
    return Dismissible(
      key: ValueKey(notification.id),
      direction: DismissDirection.endToStart,
      background: Container(
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: AppConstants.spaceLg),
        margin: const EdgeInsets.only(bottom: AppConstants.spaceMd),
        decoration: BoxDecoration(
          color: AppColors.error,
          borderRadius: BorderRadius.circular(AppConstants.radiusLg),
        ),
        child: const Icon(Icons.delete_rounded, color: Colors.white),
      ),
      onDismissed: (_) => context
          .read<NotificationBloc>()
          .add(NotificationDeleted(notification.id)),
      child: GestureDetector(
        onTap: notification.read
            ? null
            : () => context
            .read<NotificationBloc>()
            .add(NotificationMarkedAsRead(notification.id)),
        child: Container(
          margin: const EdgeInsets.only(bottom: AppConstants.spaceMd),
          padding: const EdgeInsets.all(AppConstants.spaceMd),
          decoration: BoxDecoration(
            color: context.cardColor,
            borderRadius: BorderRadius.circular(AppConstants.radiusLg),
            border: Border.all(
              color: notification.read
                  ? context.borderColor
                  : AppColors.accent.withValues(alpha: 0.4),
            ),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: notification.type.color.withValues(alpha: 0.12),
                  borderRadius:
                  BorderRadius.circular(AppConstants.radiusSm),
                ),
                child: Icon(notification.type.icon,
                    size: 20, color: notification.type.color),
              ),
              const SizedBox(width: AppConstants.spaceMd),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            notification.title,
                            style: context.text.titleMedium?.copyWith(
                              fontSize: 14,
                              fontWeight: notification.read
                                  ? FontWeight.w500
                                  : FontWeight.w600,
                            ),
                          ),
                        ),
                        if (!notification.read)
                          Container(
                            width: 8,
                            height: 8,
                            decoration: const BoxDecoration(
                                color: AppColors.accent,
                                shape: BoxShape.circle),
                          ),
                      ],
                    ),
                    const SizedBox(height: 3),
                    Text(notification.message,
                        style: context.text.bodyMedium
                            ?.copyWith(height: 1.4)),
                    const SizedBox(height: 6),
                    Text(notification.createdAt.timeAgo,
                        style: context.text.bodySmall),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}