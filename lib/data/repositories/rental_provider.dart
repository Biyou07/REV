import 'package:flutter/material.dart';
import '../../domain/entities/rental.dart';

class RentalProvider with ChangeNotifier {
  List<Rental> _rentals = [];
  Set<String> _favorites = {};

  List<Rental> get rentals => _rentals;
  Set<String> get favorites => _favorites;
  
  RentalProvider() {
    // Rentals list starts empty - rentals are added when confirmed through checkout
  }

  bool isFavorite(String rentalId) => _favorites.contains(rentalId);

  void toggleFavorite(String rentalId) {
    if (_favorites.contains(rentalId)) {
      _favorites.remove(rentalId);
    } else {
      _favorites.add(rentalId);
    }
    notifyListeners();
  }

  void deleteRental(String id) {
    _rentals.removeWhere((rental) => rental.id == id);
    notifyListeners();
  }

  Rental? getRentalById(String id) {
    try {
      return _rentals.firstWhere((rental) => rental.id == id);
    } catch (e) {
      return null;
    }
  }

  void modifyRental(String id, Rental updatedRental) {
    final index = _rentals.indexWhere((rental) => rental.id == id);
    if (index != -1) {
      _rentals[index] = updatedRental;
      notifyListeners();
    }
  }

  void addRental(Rental rental) {
    _rentals.add(rental);
    notifyListeners();
  }
}

