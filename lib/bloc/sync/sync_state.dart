import 'package:equatable/equatable.dart';

abstract class SyncState extends Equatable {
  const SyncState();

  @override
  List<Object?> get props => [];
}

class SyncInitial extends SyncState {}

class SyncInProgress extends SyncState {
  final String message;

  const SyncInProgress(this.message);

  @override
  List<Object> get props => [message];
}

class SyncSuccess extends SyncState {
  final String message;

  const SyncSuccess(this.message);

  @override
  List<Object> get props => [message];
}

class SyncError extends SyncState {
  final String message;

  const SyncError(this.message);

  @override
  List<Object> get props => [message];
}

