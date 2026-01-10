import 'package:flutter_bloc/flutter_bloc.dart';
import '../../data/repos/api/favorites_repository_api.dart';
import 'favorites_state.dart';

class FavoritesCubit extends Cubit<FavoritesState> {
  final FavoritesRepositoryApi favoritesRepository;
  final int userId;

  FavoritesCubit({
    required this.favoritesRepository,
    required this.userId,
  }) : super(const FavoritesState());

  /// Load all favorites for the current user
  Future<void> loadFavorites() async {
    print('\n🎯 CUBIT: FavoritesCubit.loadFavorites() called');
    print('👤 Current userId: $userId');

    emit(state.copyWith(isLoading: true, error: null));

    try {
      print('📞 Calling favoritesRepository.getFavorites($userId)...');
      final favorites = await favoritesRepository.getFavorites(userId);
      final favoriteIds = favorites.map((car) => car.id).toSet();

      print('✅ CUBIT: Received ${favorites.length} favorites from repository');

      emit(state.copyWith(
        favorites: favorites,
        favoriteCarIds: favoriteIds,
        isLoading: false,
      ));
    } catch (e) {
      print('❌ CUBIT ERROR: Failed to load favorites - $e');
      print('Stack trace: ${StackTrace.current}');

      emit(state.copyWith(
        isLoading: false,
        error: 'Failed to load favorites: $e',
      ));
    }
  }

  /// Toggle favorite status for a car
  Future<void> toggleFavorite(String carId) async {
    final isFavorite = state.favoriteCarIds.contains(carId);

    try {
      if (isFavorite) {
        await favoritesRepository.removeFavorite(userId, carId);
      } else {
        await favoritesRepository.addFavorite(userId, carId);
      }

      // Reload favorites to update UI
      await loadFavorites();
    } catch (e) {
      emit(state.copyWith(
        error: 'Failed to ${isFavorite ? 'remove' : 'add'} favorite: $e',
      ));
    }
  }

  /// Check if a car is in favorites (O(1) lookup)
  bool isFavorite(String carId) {
    return state.favoriteCarIds.contains(carId);
  }

  /// Add a car to favorites
  Future<void> addFavorite(String carId) async {
    if (state.favoriteCarIds.contains(carId)) return;

    try {
      await favoritesRepository.addFavorite(userId, carId);
      await loadFavorites();
    } catch (e) {
      emit(state.copyWith(error: 'Failed to add favorite: $e'));
    }
  }

  /// Remove a car from favorites
  Future<void> removeFavorite(String carId) async {
    if (!state.favoriteCarIds.contains(carId)) return;

    try {
      await favoritesRepository.removeFavorite(userId, carId);
      await loadFavorites();
    } catch (e) {
      emit(state.copyWith(error: 'Failed to remove favorite: $e'));
    }
  }

  /// Clear all favorites
  Future<void> clearAllFavorites() async {
    try {
      await favoritesRepository.clearFavorites(userId);
      await loadFavorites();
    } catch (e) {
      emit(state.copyWith(error: 'Failed to clear favorites: $e'));
    }
  }

  /// Get count of favorites
  int get favoritesCount => state.favorites.length;
}
