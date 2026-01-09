const rentalsRepository = require("../services/rentalsService");

// Rentals Controller - Request/Response Layer
class RentalsController {
  // POST /api/client/rentals
  // Create a new rental
  async createRental(req, res, next) {
    try {
      const {
        car_id,
        start_date,
        end_date,
        total_price,
        pickup_location,
        dropoff_location,
      } = req.body;
      const customerId = req.user.id; // From JWT token

      // Validate required fields
      if (!car_id || !start_date || !end_date || !total_price) {
        return res.status(400).json({
          success: false,
          message: "car_id, start_date, end_date, and total_price are required",
        });
      }

      const rental = await rentalsRepository.createRental({
        customerId,
        carId: car_id,
        startDate: start_date,
        endDate: end_date,
        totalPrice: total_price,
        status: "active",
        pickupLocation: pickup_location,
        dropoffLocation: dropoff_location,
      });

      res.status(201).json({
        success: true,
        message: "Rental created successfully",
        rental,
      });
    } catch (error) {
      next(error);
    }
  }

  // GET /api/client/rentals
  // Get all rentals for current user
  async getRentals(req, res, next) {
    try {
      const userId = req.user.id;

      const rentals = await rentalsRepository.getRentalsByUserId(userId);

      res.status(200).json({
        success: true,
        rentals,
      });
    } catch (error) {
      next(error);
    }
  }

  // GET /api/client/rentals/:id
  // Get rental by ID
  async getRentalById(req, res, next) {
    try {
      const { id } = req.params;

      const rental = await rentalsRepository.getRentalById(id);

      if (!rental) {
        return res.status(404).json({
          success: false,
          message: "Rental not found",
        });
      }

      // Verify ownership
      if (rental.customer_id !== req.user.id) {
        return res.status(403).json({
          success: false,
          message: "Access denied",
        });
      }

      res.status(200).json({
        success: true,
        rental,
      });
    } catch (error) {
      next(error);
    }
  }

  // PUT /api/client/rentals/:id/status
  // Update rental status
  async updateRentalStatus(req, res, next) {
    try {
      const { id } = req.params;
      const { status } = req.body;

      if (!status) {
        return res.status(400).json({
          success: false,
          message: "status is required",
        });
      }

      // Get rental to verify ownership
      const rental = await rentalsRepository.getRentalById(id);
      if (!rental) {
        return res.status(404).json({
          success: false,
          message: "Rental not found",
        });
      }

      if (rental.customer_id !== req.user.id) {
        return res.status(403).json({
          success: false,
          message: "Access denied",
        });
      }

      const updated = await rentalsRepository.updateRentalStatus(id, status);

      res.status(200).json({
        success: true,
        message: "Rental status updated",
        rental: updated,
      });
    } catch (error) {
      next(error);
    }
  }

  // GET /api/client/rentals/active
  // Get active rentals for current user
  async getActiveRentals(req, res, next) {
    try {
      const userId = req.user.id;

      const rentals = await rentalsRepository.getActiveRentals(userId);

      res.status(200).json({
        success: true,
        rentals,
      });
    } catch (error) {
      next(error);
    }
  }
}

module.exports = new RentalsController();
