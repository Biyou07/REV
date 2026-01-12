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
        return_location,
      } = req.body;
      const customerId = req.user.id; // From JWT token

      console.log(`🚗 CREATE RENTAL - userId: ${customerId}, carId: ${car_id}`);
      console.log(`📅 Dates: ${start_date} to ${end_date}`);
      console.log(`💰 Total Price: ${total_price}`);
      console.log(`📍 Pickup: ${pickup_location}, Return: ${return_location}`);

      // Validate required fields (check for undefined/null, not falsy values)
      if (
        !car_id ||
        !start_date ||
        !end_date ||
        total_price === undefined ||
        total_price === null
      ) {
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
        status: "pending_approval",
        pickupLocation: pickup_location,
        returnLocation: return_location,
      });

      console.log(`✅ RENTAL CREATED:`, rental);

      res.status(201).json({
        success: true,
        message: "Rental created successfully",
        rental,
      });
    } catch (error) {
      console.error("❌ ERROR creating rental:", error);
      next(error);
    }
  }

  // GET /api/client/rentals
  // Get all rentals for current user
  async getRentals(req, res, next) {
    try {
      const userId = req.user.id;

      console.log(`📋 GET RENTALS - userId: ${userId}`);

      const rentals = await rentalsRepository.getRentalsByUserId(userId);

      console.log(`✅ FOUND ${rentals.length} RENTALS`);

      res.status(200).json({
        success: true,
        rentals,
      });
    } catch (error) {
      console.error("❌ ERROR getting rentals:", error);
      next(error);
    }
  }

  // GET /api/client/rentals/:id
  // Get rental by ID
  async getRentalById(req, res, next) {
    try {
      const { id } = req.params;

      console.log(`🔍 GET RENTAL BY ID - rentalId: ${id}`);

      const rental = await rentalsRepository.getRentalById(id);

      if (!rental) {
        console.log("⚠️ RENTAL NOT FOUND");
        return res.status(404).json({
          success: false,
          message: "Rental not found",
        });
      }

      // Verify ownership
      if (rental.customer_id !== req.user.id) {
        console.log("⚠️ ACCESS DENIED - User does not own this rental");
        return res.status(403).json({
          success: false,
          message: "Access denied",
        });
      }

      console.log(`✅ RENTAL LOADED:`, rental);

      res.status(200).json({
        success: true,
        rental,
      });
    } catch (error) {
      console.error("❌ ERROR getting rental:", error);
      next(error);
    }
  }

  // PUT /api/client/rentals/:id/status
  // Update rental status
  async updateRentalStatus(req, res, next) {
    try {
      const { id } = req.params;
      const { status } = req.body;

      console.log(
        `🔄 UPDATE RENTAL STATUS - rentalId: ${id}, newStatus: ${status}`
      );

      if (!status) {
        return res.status(400).json({
          success: false,
          message: "status is required",
        });
      }

      // Get rental to verify ownership
      const rental = await rentalsRepository.getRentalById(id);
      if (!rental) {
        console.log("⚠️ RENTAL NOT FOUND");
        return res.status(404).json({
          success: false,
          message: "Rental not found",
        });
      }

      if (rental.customer_id !== req.user.id) {
        console.log("⚠️ ACCESS DENIED - User does not own this rental");
        return res.status(403).json({
          success: false,
          message: "Access denied",
        });
      }

      const updated = await rentalsRepository.updateRentalStatus(id, status);

      console.log(`✅ RENTAL STATUS UPDATED:`, updated);

      res.status(200).json({
        success: true,
        message: "Rental status updated",
        rental: updated,
      });
    } catch (error) {
      console.error("❌ ERROR updating rental status:", error);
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

  // DELETE /api/client/rentals/:id
  // Delete a rental
  async deleteRental(req, res, next) {
    try {
      const { id } = req.params;

      console.log(`🗑️ DELETE RENTAL - rentalId: ${id}`);

      // Get rental to verify ownership
      const rental = await rentalsRepository.getRentalById(id);
      if (!rental) {
        console.log("⚠️ RENTAL NOT FOUND");
        return res.status(404).json({
          success: false,
          message: "Rental not found",
        });
      }

      if (rental.customer_id !== req.user.id) {
        console.log("⚠️ ACCESS DENIED - User does not own this rental");
        return res.status(403).json({
          success: false,
          message: "Access denied",
        });
      }

      await rentalsRepository.deleteRental(id);

      console.log(`✅ RENTAL DELETED: ${id}`);

      res.status(200).json({
        success: true,
        message: "Rental deleted successfully",
      });
    } catch (error) {
      console.error("❌ ERROR deleting rental:", error);
      next(error);
    }
  }
}

module.exports = new RentalsController();
