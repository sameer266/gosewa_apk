part of 'profile_bloc.dart';

sealed class ProfileState extends Equatable {
  const ProfileState();

  @override
  List<Object?> get props => [];
}

final class ProfileInitial extends ProfileState {}

class ProfileLoading extends ProfileState {}

class ProfileLoaded extends ProfileState {
  final Profile profile;
  final DashboardStats? stats;

  const ProfileLoaded(this.profile, {this.stats});

  // Return a copy with updated stats
  ProfileLoaded withStats(DashboardStats stats) =>
      ProfileLoaded(profile, stats: stats);

  @override
  List<Object?> get props => [profile, stats];
}

class ProfileError extends ProfileState {
  final String errorMessage;
  const ProfileError(this.errorMessage);
  @override
  List<Object?> get props => [errorMessage];
}

class NoInternetAccess extends ProfileState {}
