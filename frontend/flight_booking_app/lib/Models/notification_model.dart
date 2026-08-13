import 'package:equatable/equatable.dart';
import 'package:flutter/material.dart';

import '../Config/AppColors/app_colors.dart';

enum NotificationType { booking, reminder, offer, general }

extension NotificationTypeX on NotificationType {
  IconData get icon => switch (this) {
    NotificationType.booking => Icons.confirmation_number_rounded,
    NotificationType.reminder => Icons.alarm_rounded,
    NotificationType.offer => Icons.local_offer_rounded,
    NotificationType.general => Icons.info_rounded,
  };

  Color get color => switch (this) {
    NotificationType.booking => AppColors.success,
    NotificationType.reminder => AppColors.warning,
    NotificationType.offer => AppColors.accent,
    NotificationType.general => AppColors.info,
  };

  static NotificationType fromString(String? value) => switch (value) {
    'booking' => NotificationType.booking,
    'reminder' => NotificationType.reminder,
    'offer' => NotificationType.offer,
    _ => NotificationType.general,
  };
}

class NotificationModel extends Equatable {
  final String id;
  final String title;
  final String message;
  final NotificationType type;
  final bool read;
  final DateTime createdAt;

  const NotificationModel({
    required this.id,
    required this.title,
    required this.message,
    required this.type,
    required this.read,
    required this.createdAt,
  });

  factory NotificationModel.fromJson(Map<String, dynamic> json) {
    return NotificationModel(
      id: json['_id']?.toString() ?? '',
      title: json['title']?.toString() ?? '',
      message: json['message']?.toString() ?? '',
      type: NotificationTypeX.fromString(json['type']?.toString()),
      read: json['read'] == true,
      createdAt:
      DateTime.tryParse(json['createdAt']?.toString() ?? '')?.toLocal() ??
          DateTime.now(),
    );
  }

  NotificationModel copyWith({bool? read}) => NotificationModel(
    id: id,
    title: title,
    message: message,
    type: type,
    read: read ?? this.read,
    createdAt: createdAt,
  );

  @override
  List<Object?> get props => [id, read];
}