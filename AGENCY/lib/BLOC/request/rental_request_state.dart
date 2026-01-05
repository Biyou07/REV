import 'package:equatable/equatable.dart';
import '../../entities/rental_request.dart';

abstract class RequestsState extends Equatable {
  const RequestsState();

  @override
  List<Object?> get props => [];
}

class RequestsInitial extends RequestsState {
  const RequestsInitial();
}

class RequestsLoading extends RequestsState {
  const RequestsLoading();
}

class RequestsLoaded extends RequestsState {
  final List<RentalRequest> requests;
  final DateTime lastUpdated;

  const RequestsLoaded({required this.requests, required this.lastUpdated});

  @override
  List<Object?> get props => [requests, lastUpdated];

  RequestsLoaded copyWith({
    List<RentalRequest>? requests,
    DateTime? lastUpdated,
  }) {
    return RequestsLoaded(
      requests: requests ?? this.requests,
      lastUpdated: lastUpdated ?? this.lastUpdated,
    );
  }
}

class RequestsError extends RequestsState {
  final String message;

  const RequestsError({required this.message});

  @override
  List<Object?> get props => [message];
}

class RequestActionLoading extends RequestsState {
  final List<RentalRequest> requests;
  final String requestId;
  final String action;

  const RequestActionLoading({
    required this.requests,
    required this.requestId,
    required this.action,
  });

  @override
  List<Object?> get props => [requests, requestId, action];
}

class RequestActionSuccess extends RequestsState {
  final List<RentalRequest> requests;
  final String message;
  final DateTime lastUpdated;

  const RequestActionSuccess({
    required this.requests,
    required this.message,
    required this.lastUpdated,
  });

  @override
  List<Object?> get props => [requests, message, lastUpdated];
}

class RequestActionError extends RequestsState {
  final List<RentalRequest> requests;
  final String message;

  const RequestActionError({required this.requests, required this.message});

  @override
  List<Object?> get props => [requests, message];
}
