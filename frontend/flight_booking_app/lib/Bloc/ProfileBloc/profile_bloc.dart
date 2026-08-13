import 'package:flutter_bloc/flutter_bloc.dart';

import '../../Data/Exceptions/app_exceptions.dart';
import '../../Repository/Booking/booking_repository.dart';
import '../../Repository/Profile/profile_repository.dart';
import '../../Utils/Enums/enums.dart';
import 'profile_event.dart';
import 'profile_state.dart';

class ProfileBloc extends Bloc<ProfileEvent, ProfileState> {
  final ProfileRepository _profileRepo;
  final BookingRepository _bookingRepo;

  ProfileBloc({
    required ProfileRepository profileRepository,
    required BookingRepository bookingRepository,
  })  : _profileRepo = profileRepository,
        _bookingRepo = bookingRepository,
        super(const ProfileState()) {
    on<ProfileRequested>(_onRequested);
    on<ProfileUpdated>(_onUpdated);
    on<ProfilePasswordChanged>(_onPasswordChanged);
    on<ProfileStatusReset>(_onStatusReset);
  }

  Future<void> _onRequested(
      ProfileRequested e, Emitter<ProfileState> emit) async {
    emit(state.copyWith(status: Status.loading, action: ProfileAction.load));
    try {
      final userFuture = _profileRepo.getProfile();
      final statsFuture = _bookingRepo.getStats();

      final user = await userFuture;
      final stats = await statsFuture;

      emit(state.copyWith(
          status: Status.success, user: user, stats: stats));
    } on AppException catch (ex) {
      emit(state.copyWith(status: Status.failure, message: ex.message));
    } catch (_) {
      emit(state.copyWith(
          status: Status.failure, message: 'Unable to load profile'));
    }
  }

  Future<void> _onUpdated(ProfileUpdated e, Emitter<ProfileState> emit) async {
    emit(state.copyWith(status: Status.loading, action: ProfileAction.update));
    try {
      final user = await _profileRepo.updateProfile(
        name: e.name,
        phone: e.phone,
      );
      emit(state.copyWith(
        status: Status.success,
        action: ProfileAction.update,
        user: user,
        message: 'Profile updated successfully',
      ));
    } on AppException catch (ex) {
      emit(state.copyWith(
          status: Status.failure,
          action: ProfileAction.update,
          message: ex.message));
    }
  }

  Future<void> _onPasswordChanged(
      ProfilePasswordChanged e, Emitter<ProfileState> emit) async {
    emit(state.copyWith(
        status: Status.loading, action: ProfileAction.changePassword));
    try {
      final message = await _profileRepo.changePassword(
        currentPassword: e.currentPassword,
        newPassword: e.newPassword,
      );
      emit(state.copyWith(
        status: Status.success,
        action: ProfileAction.changePassword,
        message: message,
      ));
    } on AppException catch (ex) {
      emit(state.copyWith(
          status: Status.failure,
          action: ProfileAction.changePassword,
          message: ex.message));
    }
  }

  void _onStatusReset(ProfileStatusReset e, Emitter<ProfileState> emit) {
    emit(state.copyWith(status: Status.initial, message: ''));
  }
}