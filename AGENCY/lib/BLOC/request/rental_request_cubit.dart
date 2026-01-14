import 'package:flutter_bloc/flutter_bloc.dart';
import '../../entities/rental_request.dart';
import '../../data/repos/rentals/rentals_repository.dart';
import 'rental_request_state.dart';

class RequestsCubit extends Cubit<RequestsState> {
  final RentalsRepository _rentalsRepository;
  final List<RentalRequest> _requests = [];

  RequestsCubit(this._rentalsRepository) : super(const RequestsInitial());

  /// Load all rental requests from API
  Future<void> loadRequests() async {
    try {
      emit(const RequestsLoading());

      final rentalsData = await _rentalsRepository.getRentals();

      _requests.clear();
      _requests.addAll(
        rentalsData.map((rental) => RentalRequest.fromBackendJson(rental)),
      );

      emit(
        RequestsLoaded(
          requests: List.from(_requests),
          lastUpdated: DateTime.now(),
        ),
      );
    } catch (e) {
      print('❌ Load requests error: $e');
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

      // Update status via API (use 'reserved' since DB uses that value)
      await _rentalsRepository.updateRentalStatus(requestId, 'reserved');

      // Reload all requests to get fresh data
      await loadRequests();

      emit(
        RequestActionSuccess(
          requests: _requests,
          message: 'Request approved successfully',
          lastUpdated: DateTime.now(),
        ),
      );

      await Future.delayed(const Duration(milliseconds: 500));
      emit(
        RequestsLoaded(
          requests: List.from(_requests),
          lastUpdated: DateTime.now(),
        ),
      );
    } catch (e) {
      print('❌ Approve request error: $e');
      final currentRequests = _getCurrentRequests();
      emit(
        RequestActionError(
          requests: currentRequests,
          message: 'Failed to approve request: ${e.toString()}',
        ),
      );
      await Future.delayed(const Duration(milliseconds: 500));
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

      // Update status via API
      await _rentalsRepository.updateRentalStatus(requestId, 'rejected');

      // Reload all requests to get fresh data
      await loadRequests();

      emit(
        RequestActionSuccess(
          requests: _requests,
          message: 'Request rejected',
          lastUpdated: DateTime.now(),
        ),
      );

      await Future.delayed(const Duration(milliseconds: 500));
      emit(
        RequestsLoaded(
          requests: List.from(_requests),
          lastUpdated: DateTime.now(),
        ),
      );
    } catch (e) {
      print('❌ Reject request error: $e');
      final currentRequests = _getCurrentRequests();
      emit(
        RequestActionError(
          requests: currentRequests,
          message: 'Failed to reject request: ${e.toString()}',
        ),
      );
      await Future.delayed(const Duration(milliseconds: 500));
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

      // Update status via API
      await _rentalsRepository.updateRentalStatus(requestId, 'cancelled');

      // Reload all requests to get fresh data
      await loadRequests();

      emit(
        RequestActionSuccess(
          requests: _requests,
          message: 'Request cancelled',
          lastUpdated: DateTime.now(),
        ),
      );

      await Future.delayed(const Duration(milliseconds: 500));
      emit(
        RequestsLoaded(
          requests: List.from(_requests),
          lastUpdated: DateTime.now(),
        ),
      );
    } catch (e) {
      print('❌ Cancel request error: $e');
      final currentRequests = _getCurrentRequests();
      emit(
        RequestActionError(
          requests: currentRequests,
          message: 'Failed to cancel request: ${e.toString()}',
        ),
      );
      await Future.delayed(const Duration(milliseconds: 500));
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

      // Update status via API
      await _rentalsRepository.updateRentalStatus(requestId, 'completed');

      // Reload all requests to get fresh data
      await loadRequests();

      emit(
        RequestActionSuccess(
          requests: _requests,
          message: 'Rental completed successfully',
          lastUpdated: DateTime.now(),
        ),
      );

      await Future.delayed(const Duration(milliseconds: 500));
      emit(
        RequestsLoaded(
          requests: List.from(_requests),
          lastUpdated: DateTime.now(),
        ),
      );
    } catch (e) {
      print('❌ Complete request error: $e');
      final currentRequests = _getCurrentRequests();
      emit(
        RequestActionError(
          requests: currentRequests,
          message: 'Failed to complete request: ${e.toString()}',
        ),
      );
      await Future.delayed(const Duration(milliseconds: 500));
      emit(
        RequestsLoaded(requests: currentRequests, lastUpdated: DateTime.now()),
      );
    }
  }

  /// Mark a reserved rental as rented
  Future<void> rentRequest(String requestId) async {
    try {
      final currentState = state;
      if (currentState is! RequestsLoaded) return;

      emit(
        RequestActionLoading(
          requests: currentState.requests,
          requestId: requestId,
          action: 'rent',
        ),
      );

      // Update status via API to 'rented'
      await _rentalsRepository.updateRentalStatus(requestId, 'rented');

      // Reload all requests to get fresh data
      await loadRequests();

      emit(
        RequestActionSuccess(
          requests: _requests,
          message: 'Rental marked as rented',
          lastUpdated: DateTime.now(),
        ),
      );

      await Future.delayed(const Duration(milliseconds: 500));
      emit(
        RequestsLoaded(
          requests: List.from(_requests),
          lastUpdated: DateTime.now(),
        ),
      );
    } catch (e) {
      print('❌ Rent request error: $e');
      final currentRequests = _getCurrentRequests();
      emit(
        RequestActionError(
          requests: currentRequests,
          message: 'Failed to mark request as rented: ${e.toString()}',
        ),
      );
      await Future.delayed(const Duration(milliseconds: 500));
      emit(
        RequestsLoaded(requests: currentRequests, lastUpdated: DateTime.now()),
      );
    }
  }

  /// Get a specific rental request by ID
  Future<RentalRequest?> getRentalById(String rentalId) async {
    try {
      final rentalData = await _rentalsRepository.getRentalById(rentalId);
      return RentalRequest.fromBackendJson(rentalData);
    } catch (e) {
      print('❌ Get rental by ID error: $e');
      return null;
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
