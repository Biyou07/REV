import 'dart:convert';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../entities/rental_request.dart';
import './rental_request_state.dart';

class RequestsCubit extends Cubit<RequestsState> {
  final List<RentalRequest> _requests = [];

  RequestsCubit() : super(const RequestsInitial());

  /// Load all rental requests from JSON asset
  Future<void> loadRequests() async {
    try {
      emit(const RequestsLoading());

      final String data = await rootBundle.loadString(
        'assets/data/requests.json',
      );
      final List<dynamic> jsonResult = json.decode(data);

      _requests.clear();
      _requests.addAll(
        jsonResult.map(
          (r) => RentalRequest.fromJson(r as Map<String, dynamic>),
        ),
      );

      emit(
        RequestsLoaded(
          requests: List.from(_requests),
          lastUpdated: DateTime.now(),
        ),
      );
    } catch (e) {
      emit(RequestsError(message: 'Failed to load requests: ${e.toString()}'));
    }
  }

  /// Approve a rental request
  Future<void> approveRequest(String requestId) async {
    try {
      final currentState = state;
      if (currentState is! RequestsLoaded) return;

      emit(
        RequestActionLoading(
          requests: currentState.requests,
          requestId: requestId,
          action: 'approve',
        ),
      );

      await Future.delayed(const Duration(milliseconds: 800));

      final index = _requests.indexWhere((r) => r.requestId == requestId);
      if (index == -1) throw Exception('Request not found');

      final request = _requests[index];
      if (!request.status.canApprove) throw Exception('Cannot approve request');

      _requests[index] = request.copyWith(
        status: RequestStatus.approved,
        updatedAt: DateTime.now(),
      );

      emit(
        RequestActionSuccess(
          requests: List.from(_requests),
          message: 'Request approved successfully',
          lastUpdated: DateTime.now(),
        ),
      );

      await Future.delayed(const Duration(milliseconds: 100));
      emit(
        RequestsLoaded(
          requests: List.from(_requests),
          lastUpdated: DateTime.now(),
        ),
      );
    } catch (e) {
      final currentRequests = _getCurrentRequests();
      emit(
        RequestActionError(
          requests: currentRequests,
          message: 'Failed to approve request: ${e.toString()}',
        ),
      );
      await Future.delayed(const Duration(milliseconds: 100));
      emit(
        RequestsLoaded(requests: currentRequests, lastUpdated: DateTime.now()),
      );
    }
  }

  /// Reject a rental request
  Future<void> rejectRequest(String requestId, String reason) async {
    try {
      final currentState = state;
      if (currentState is! RequestsLoaded) return;

      emit(
        RequestActionLoading(
          requests: currentState.requests,
          requestId: requestId,
          action: 'reject',
        ),
      );

      await Future.delayed(const Duration(milliseconds: 800));

      final index = _requests.indexWhere((r) => r.requestId == requestId);
      if (index == -1) throw Exception('Request not found');

      final request = _requests[index];
      if (!request.status.canReject) throw Exception('Cannot reject request');

      _requests[index] = request.copyWith(
        status: RequestStatus.rejected,
        rejectionReason: reason,
        updatedAt: DateTime.now(),
      );

      emit(
        RequestActionSuccess(
          requests: List.from(_requests),
          message: 'Request rejected',
          lastUpdated: DateTime.now(),
        ),
      );

      await Future.delayed(const Duration(milliseconds: 100));
      emit(
        RequestsLoaded(
          requests: List.from(_requests),
          lastUpdated: DateTime.now(),
        ),
      );
    } catch (e) {
      final currentRequests = _getCurrentRequests();
      emit(
        RequestActionError(
          requests: currentRequests,
          message: 'Failed to reject request: ${e.toString()}',
        ),
      );
      await Future.delayed(const Duration(milliseconds: 100));
      emit(
        RequestsLoaded(requests: currentRequests, lastUpdated: DateTime.now()),
      );
    }
  }

  /// Cancel a rental request
  Future<void> cancelRequest(String requestId) async {
    try {
      final currentState = state;
      if (currentState is! RequestsLoaded) return;

      emit(
        RequestActionLoading(
          requests: currentState.requests,
          requestId: requestId,
          action: 'cancel',
        ),
      );

      await Future.delayed(const Duration(milliseconds: 800));

      final index = _requests.indexWhere((r) => r.requestId == requestId);
      if (index == -1) throw Exception('Request not found');

      final request = _requests[index];
      if (!request.status.canCancel) throw Exception('Cannot cancel request');

      _requests[index] = request.copyWith(
        status: RequestStatus.cancelled,
        updatedAt: DateTime.now(),
      );

      emit(
        RequestActionSuccess(
          requests: List.from(_requests),
          message: 'Request cancelled',
          lastUpdated: DateTime.now(),
        ),
      );

      await Future.delayed(const Duration(milliseconds: 100));
      emit(
        RequestsLoaded(
          requests: List.from(_requests),
          lastUpdated: DateTime.now(),
        ),
      );
    } catch (e) {
      final currentRequests = _getCurrentRequests();
      emit(
        RequestActionError(
          requests: currentRequests,
          message: 'Failed to cancel request: ${e.toString()}',
        ),
      );
      await Future.delayed(const Duration(milliseconds: 100));
      emit(
        RequestsLoaded(requests: currentRequests, lastUpdated: DateTime.now()),
      );
    }
  }

  /// Complete a rental request
  Future<void> completeRequest(String requestId) async {
    try {
      final currentState = state;
      if (currentState is! RequestsLoaded) return;

      emit(
        RequestActionLoading(
          requests: currentState.requests,
          requestId: requestId,
          action: 'complete',
        ),
      );

      await Future.delayed(const Duration(milliseconds: 800));

      final index = _requests.indexWhere((r) => r.requestId == requestId);
      if (index == -1) throw Exception('Request not found');

      final request = _requests[index];
      if (!request.status.canComplete)
        throw Exception('Cannot complete request');

      _requests[index] = request.copyWith(
        status: RequestStatus.completed,
        updatedAt: DateTime.now(),
      );

      emit(
        RequestActionSuccess(
          requests: List.from(_requests),
          message: 'Rental completed successfully',
          lastUpdated: DateTime.now(),
        ),
      );

      await Future.delayed(const Duration(milliseconds: 100));
      emit(
        RequestsLoaded(
          requests: List.from(_requests),
          lastUpdated: DateTime.now(),
        ),
      );
    } catch (e) {
      final currentRequests = _getCurrentRequests();
      emit(
        RequestActionError(
          requests: currentRequests,
          message: 'Failed to complete request: ${e.toString()}',
        ),
      );
      await Future.delayed(const Duration(milliseconds: 100));
      emit(
        RequestsLoaded(requests: currentRequests, lastUpdated: DateTime.now()),
      );
    }
  }

  List<RentalRequest> _getCurrentRequests() {
    final currentState = state;
    if (currentState is RequestsLoaded) return currentState.requests;
    if (currentState is RequestActionLoading) return currentState.requests;
    if (currentState is RequestActionSuccess) return currentState.requests;
    if (currentState is RequestActionError) return currentState.requests;
    return List.from(_requests);
  }
}
