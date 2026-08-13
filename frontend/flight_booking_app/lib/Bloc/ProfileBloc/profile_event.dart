import 'package:equatable/equatable.dart';

abstract class ProfileEvent extends Equatable {
  const ProfileEvent();
  @override
  List<Object?> get props => [];
}

class ProfileRequested extends ProfileEvent {
  const ProfileRequested();
}

class ProfileUpdated extends ProfileEvent {
  final String name;
  final String phone;
  const ProfileUpdated({required this.name, required this.phone});
  @override
  List<Object?> get props => [name, phone];
}

class ProfilePasswordChanged extends ProfileEvent {
  final String currentPassword;
  final String newPassword;
  const ProfilePasswordChanged({
    required this.currentPassword,
    required this.newPassword,
  });
  @override
  List<Object?> get props => [currentPassword, newPassword];
}

class ProfileStatusReset extends ProfileEvent {
  const ProfileStatusReset();
}