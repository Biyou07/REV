import '../models/rental.dart';

final List<Rental> sampleRentals = [
  Rental(
    id: '1',
    title: 'BMW M3 2021',
    status: RentalStatus.active,
    startDate: DateTime(2025, 10, 20),
    endDate: DateTime(2025, 10, 27),
    pickupLocation: 'Airport Terminal',
    dropoffLocation: 'Downtown Office',
    price: 40000.0,
    imageAsset: 'assets/images/cars pics/bmw.jpg',
    provider: 'Ekrili',
    rating: 4.8,
  ),
  Rental(
    id: '2',
    title: 'Range Rover Evoque',
    status: RentalStatus.completed,
    startDate: DateTime(2025, 10, 12),
    endDate: DateTime(2025, 10, 14),
    pickupLocation: 'Downtown Office',
    dropoffLocation: 'CHU Mustapha Bacha',
    price: 16000.0,
    imageAsset: 'assets/images/cars pics/truck.jpg',
    provider: 'Ekrili',
    rating: 4.9,
  ),
];

