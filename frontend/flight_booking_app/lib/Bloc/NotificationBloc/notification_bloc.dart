import 'package:flutter_bloc/flutter_bloc.dart';

import '../../Data/Exceptions/app_exceptions.dart';
import '../../Repository/Notification/notification_repository.dart';
import '../../Utils/Enums/enums.dart';
import 'notification_event.dart';
import 'notification_state.dart';

class NotificationBloc extends Bloc<NotificationEvent, NotificationState> {
  final NotificationRepository _repository;

  NotificationBloc({required NotificationRepository repository})
      : _repository = repository,
        super(const NotificationState()) {
    on<NotificationsRequested>(_onRequested);
    on<NotificationMarkedAsRead>(_onMarkedAsRead);
    on<NotificationsAllMarkedAsRead>(_onAllMarkedAsRead);
    on<NotificationDeleted>(_onDeleted);
    on<NotificationsCleared>(_onCleared);
  }

  Future<void> _onRequested(
      NotificationsRequested e, Emitter<NotificationState> emit) async {
    emit(state.copyWith(status: Status.loading));
    try {
      final result = await _repository.getNotifications();
      emit(state.copyWith(
        status: result.items.isEmpty ? Status.empty : Status.success,
        notifications: result.items,
        unreadCount: result.unreadCount,
      ));
    } on AppException catch (ex) {
      emit(state.copyWith(status: Status.failure, message: ex.message));
    } catch (_) {
      emit(state.copyWith(
          status: Status.failure, message: 'Unable to load notifications'));
    }
  }

  /// Optimistic update — UI turant badalti hai, API background me
  Future<void> _onMarkedAsRead(
      NotificationMarkedAsRead e, Emitter<NotificationState> emit) async {
    final updated = state.notifications
        .map((n) => n.id == e.id ? n.copyWith(read: true) : n)
        .toList();

    emit(state.copyWith(
      notifications: updated,
      unreadCount: updated.where((n) => !n.read).length,
    ));

    try {
      await _repository.markAsRead(e.id);
    } catch (_) {
      // Fail ho to wapas load kar lo
      add(const NotificationsRequested());
    }
  }

  Future<void> _onAllMarkedAsRead(
      NotificationsAllMarkedAsRead e, Emitter<NotificationState> emit) async {
    final updated =
    state.notifications.map((n) => n.copyWith(read: true)).toList();
    emit(state.copyWith(notifications: updated, unreadCount: 0));

    try {
      await _repository.markAllAsRead();
    } catch (_) {
      add(const NotificationsRequested());
    }
  }

  Future<void> _onDeleted(
      NotificationDeleted e, Emitter<NotificationState> emit) async {
    final updated = state.notifications.where((n) => n.id != e.id).toList();
    emit(state.copyWith(
      notifications: updated,
      unreadCount: updated.where((n) => !n.read).length,
      status: updated.isEmpty ? Status.empty : Status.success,
    ));

    try {
      await _repository.deleteNotification(e.id);
    } catch (_) {
      add(const NotificationsRequested());
    }
  }

  Future<void> _onCleared(
      NotificationsCleared e, Emitter<NotificationState> emit) async {
    emit(state.copyWith(
        notifications: [], unreadCount: 0, status: Status.empty));
    try {
      await _repository.clearAll();
    } catch (_) {
      add(const NotificationsRequested());
    }
  }
}