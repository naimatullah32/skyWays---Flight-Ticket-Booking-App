import 'package:equatable/equatable.dart';

abstract class NotificationEvent extends Equatable {
  const NotificationEvent();
  @override
  List<Object?> get props => [];
}

class NotificationsRequested extends NotificationEvent {
  const NotificationsRequested();
}

class NotificationMarkedAsRead extends NotificationEvent {
  final String id;
  const NotificationMarkedAsRead(this.id);
  @override
  List<Object?> get props => [id];
}

class NotificationsAllMarkedAsRead extends NotificationEvent {
  const NotificationsAllMarkedAsRead();
}

class NotificationDeleted extends NotificationEvent {
  final String id;
  const NotificationDeleted(this.id);
  @override
  List<Object?> get props => [id];
}

class NotificationsCleared extends NotificationEvent {
  const NotificationsCleared();
}