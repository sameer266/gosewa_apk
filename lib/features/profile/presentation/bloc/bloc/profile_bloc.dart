import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gosewabooking/features/auth/domain/repository/auth_repository.dart';
import 'package:gosewabooking/features/auth/domain/services/auth_services.dart';
import 'package:gosewabooking/features/profile/data/models/user_profile.dart';
import 'package:gosewabooking/core/network/connection_checker.dart';
import 'package:internet_connection_checker_plus/internet_connection_checker_plus.dart';

part 'profile_event.dart';
part 'profile_state.dart';

class ProfileBloc extends Bloc<ProfileEvent, ProfileState> {
  final AuthRepository authRepository = AuthServices();

  ProfileBloc() : super(ProfileInitial()) {
    on<FetchProfile>(_onFetchProfile);
    on<FetchDashboardStats>(_onFetchDashboardStats);
  }

  // Fetch profile, then automatically kick off stats fetch
  Future<void> _onFetchProfile(
      FetchProfile event, Emitter<ProfileState> emit) async {
    try {
      emit(ProfileLoading());
      if (await ConnectionCheckerImpl(InternetConnection()).isConnected) {
        final Either<String, Profile> result =
            await authRepository.getUserProfile();
        await result.fold(
          (failure) async => emit(ProfileError(failure)),
          (profile) async {
            // Emit profile first so UI can show name/phone immediately
            emit(ProfileLoaded(profile));
            // Then fetch stats — keeps profile, adds counts
            await _fetchStats(profile, emit);
          },
        );
      } else {
        emit(NoInternetAccess());
      }
    } catch (e) {
      emit(ProfileError(e.toString()));
    }
  }

  // Can also be triggered manually (e.g. pull-to-refresh on profile tab)
  Future<void> _onFetchDashboardStats(
      FetchDashboardStats event, Emitter<ProfileState> emit) async {
    final currentState = state;
    if (currentState is ProfileLoaded) {
      await _fetchStats(currentState.profile, emit);
    }
  }

  Future<void> _fetchStats(
      Profile profile, Emitter<ProfileState> emit) async {
    try {
      if (await ConnectionCheckerImpl(InternetConnection()).isConnected) {
        final Either<String, DashboardStats> result =
            await authRepository.getDashboardStats();
        result.fold(
          (_) {}, // non-fatal — silently ignore stats failure
          (stats) => emit(ProfileLoaded(profile, stats: stats)),
        );
      }
    } catch (_) {
      // Non-fatal — stats error should never break the profile page
    }
  }
}
