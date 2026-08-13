import 'package:equatable/equatable.dart';

import '../../Models/notification_model.dart';
import '../../Utils/Enums/enums.dart';

class NotificationState extends Equatable {
  final Status status;
  final List<NotificationModel> notifications;
  final int unreadCount;
  final String message;

  const NotificationState({
    this.status = Status.initial,
    this.notifications = const [],
    this.unreadCount = 0,
    this.message = '',
  });

  bool get isLoading => status == Status.loading;
  bool get hasUnread => unreadCount > 0;

  NotificationState copyWith({
    Status? status,
    List<NotificationModel>? notifications,
    int? unreadCount,
    String? message,
  }) {
    return NotificationState(
      status: status ?? this.status,
      notifications: notifications ?? this.notifications,
      unreadCount: unreadCount ?? this.unreadCount,
      message: message ?? this.message,
    );
  }

  @override
  List<Object?> get props => [status, notifications, unreadCount, message];
}