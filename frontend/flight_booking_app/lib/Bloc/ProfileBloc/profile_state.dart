import 'package:equatable/equatable.dart';

import '../../Models/booking_stats_model.dart';
import '../../Models/user_model/user_model.dart';
import '../../Utils/Enums/enums.dart';

enum ProfileAction { none, load, update, changePassword }

class ProfileState extends Equatable {
  final Status status;
  final ProfileAction action;
  final UserModel? user;
  final BookingStatsModel stats;
  final String message;

  const ProfileState({
    this.status = Status.initial,
    this.action = ProfileAction.none,
    this.user,
    this.stats = BookingStatsModel.empty,
    this.message = '',
  });

  bool get isLoading => status == Status.loading;

  ProfileState copyWith({
    Status? status,
    ProfileAction? action,
    UserModel? user,
    BookingStatsModel? stats,
    String? message,
  }) {
    return ProfileState(
      status: status ?? this.status,
      action: action ?? this.action,
      user: user ?? this.user,
      stats: stats ?? this.stats,
      message: message ?? this.message,
    );
  }

  @override
  List<Object?> get props => [status, action, user, stats, message];
}