/// Cars State
/// Represents the different states of car management operations
abstract class CarsState {
  const CarsState();
}

/// Initial state before any operation
class CarsInitial extends CarsState {
  const CarsInitial();
}

/// Loading state while fetching cars
class CarsLoading extends CarsState {
  const CarsLoading();
}

/// Success state with list of cars
class CarsLoaded extends CarsState {
  final List<Map<String, dynamic>> cars;

  const CarsLoaded(this.cars);
}

/// Error state with error message
class CarsError extends CarsState {
  final String message;

  const CarsError(this.message);
}

/// State while creating a new car
class CarCreating extends CarsState {
  const CarCreating();
}

/// State after successfully creating a car
class CarCreated extends CarsState {
  final Map<String, dynamic> car;

  const CarCreated(this.car);
}

/// State while updating a car
class CarUpdating extends CarsState {
  const CarUpdating();
}

/// State after successfully updating a car
class CarUpdated extends CarsState {
  final Map<String, dynamic> car;

  const CarUpdated(this.car);
}

/// State while deleting a car
class CarDeleting extends CarsState {
  const CarDeleting();
}

/// State after successfully deleting a car
class CarDeleted extends CarsState {
  const CarDeleted();
}
