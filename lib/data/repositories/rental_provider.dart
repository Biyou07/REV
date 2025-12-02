import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show rootBundle;
import 'dart:convert';
import '../../domain/entities/rental.dart';

class RentalProvider with ChangeNotifier {
  List<Rental> _rentals = [];
  Set<String> _favorites = {};

  List<Rental> get rentals => _rentals;
  Set<String> get favorites => _favorites;
  RentalProvider() {
    _loadFromJson();
  }

  Future<void> _loadFromJson() async {
    try {
      final String raw = await rootBundle
          .loadString('lib/data/datasources/local/data_sample.json');
      final List<dynamic> list = json.decode(raw) as List<dynamic>;
      _rentals = list.map((e) {
        final Map<String, dynamic> c = e as Map<String, dynamic>;
        return Rental(
          id: '${c['car_make']}-${c['car_model']}-${c['car_year']}',
          title: '${c['car_make']} ${c['car_model']} ${c['car_year']}',
          status: RentalStatus.active,
          startDate: DateTime.now(),
          endDate: DateTime.now().add(const Duration(days: 3)),
          pickupLocation: 'Downtown',
          dropoffLocation: 'Airport',
          price: ((c['pricing'] as List).first as Map<String, dynamic>)['price'] * 1000.0,
          imageAsset: c['image_url'] as String,
          provider: c['agency_name'] as String? ?? 'Provider',
          rating: (c['reviews'] as num).toDouble(),
        );
      }).toList();
      notifyListeners();
    } catch (_) {
      // ignore parse errors
    }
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

