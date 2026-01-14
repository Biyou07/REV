// Agency app - Rentals controller
// Handles viewing rentals, updating rental status (confirm, complete, cancel)

const rentalsService = require("../services/rentalsService");

class RentalsController {
  // GET /api/agency/rentals
  // Get all rental requests for the agency's cars
  async getRentals(req, res, next) {
    try {
      const agencyId = req.user.agency_id;

      if (!agencyId) {
        return res.status(403).json({
          success: false,
          message: "Agency ID not found in session",
        });
      }

      console.log(`📋 GET RENTAL REQUESTS - agencyId: ${agencyId}`);

      const rentals = await rentalsService.getRentalsByAgencyId(agencyId);

      console.log(`✅ FOUND ${rentals.length} RENTAL REQUESTS`);

      res.status(200).json({
        success: true,
        rentals,
      });
    } catch (error) {
      console.error("❌ ERROR getting rental requests:", error);
      next(error);
    }
  }

  // GET /api/agency/rentals/:id
  // Get a specific rental request by ID
  async getRentalById(req, res, next) {
    try {
      const { id } = req.params;
      const agencyId = req.user.agency_id;

      if (!agencyId) {
        return res.status(403).json({
          success: false,
          message: "Agency ID not found in session",
        });
      }

      console.log(
        `🔍 GET RENTAL BY ID - rentalId: ${id}, agencyId: ${agencyId}`
      );

      const rental = await rentalsService.getRentalById(id, agencyId);

      if (!rental) {
        console.log("⚠️ RENTAL NOT FOUND OR UNAUTHORIZED");
        return res.status(404).json({
          success: false,
          message: "Rental not found",
        });
      }

      console.log(`✅ RENTAL FOUND:`, rental);

      res.status(200).json({
        success: true,
        rental,
      });
    } catch (error) {
      console.error("❌ ERROR getting rental by ID:", error);
      next(error);
    }
  }

  // PATCH /api/agency/rentals/:id/status
  // Update rental status (approve, reject, etc.)
  async updateRentalStatus(req, res, next) {
    try {
      const { id } = req.params;
      const { status } = req.body;
      const agencyId = req.user.agency_id;

      if (!agencyId) {
        return res.status(403).json({
          success: false,
          message: "Agency ID not found in session",
        });
      }

      if (!status) {
        return res.status(400).json({
          success: false,
          message: "Status is required",
        });
      }

      // Map client-friendly statuses to DB statuses. In our DB schema
      // there is no `approved` enum; treat `approved` as `reserved`.
      const mappedStatus = status === "approved" ? "reserved" : status;

      // Validate status (DB-supported values)
      const validStatuses = [
        "pending_approval",
        "rejected",
        "reserved",
        "rented",
        "active",
        "completed",
        "cancelled",
      ];

      if (!validStatuses.includes(mappedStatus)) {
        return res.status(400).json({
          success: false,
          message: `Invalid status. Must be one of: ${validStatuses.join(
            ", "
          )}`,
        });
      }

      console.log(
        `✏️ UPDATE RENTAL STATUS - rentalId: ${id}, status: ${status}`
      );

      const rental = await rentalsService.updateRentalStatus(
        id,
        mappedStatus,
        agencyId
      );

      if (!rental) {
        console.log("⚠️ RENTAL NOT FOUND OR UNAUTHORIZED");
        return res.status(404).json({
          success: false,
          message: "Rental not found or unauthorized",
        });
      }

      console.log(`✅ RENTAL STATUS UPDATED:`, rental);

      res.status(200).json({
        success: true,
        message: "Rental status updated successfully",
        rental,
      });
    } catch (error) {
      console.error("❌ ERROR updating rental status:", error);
      next(error);
    }
  }

  // GET /api/agency/rentals/stats
  // Get rental statistics for dashboard
  async getStats(req, res, next) {
    try {
      const agencyId = req.user.agency_id;

      if (!agencyId) {
        return res.status(403).json({
          success: false,
          message: "Agency ID not found in session",
        });
      }

      console.log(`📊 GET RENTAL STATS - agencyId: ${agencyId}`);

      const stats = await rentalsService.getRentalStats(agencyId);

      console.log(`✅ STATS RETRIEVED:`, stats);

      res.status(200).json({
        success: true,
        stats,
      });
    } catch (error) {
      console.error("❌ ERROR getting rental stats:", error);
      next(error);
    }
  }
}

module.exports = new RentalsController();
