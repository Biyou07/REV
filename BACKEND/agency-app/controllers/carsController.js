// Agency app - Cars controller
// Handles CRUD operations for cars (create, read, update, delete)

const carsService = require("../services/carsService");

class CarsController {
  // POST /api/agency/cars
  // Create a new car
  async createCar(req, res, next) {
    try {
      const agencyId = req.user.agency_id; // From JWT token after login

      if (!agencyId) {
        return res.status(403).json({
          success: false,
          message: "Agency ID not found in session",
        });
      }

      console.log(`🚗 CREATE CAR - agencyId: ${agencyId}`);
      console.log("📝 Car data:", req.body);

      const car = await carsService.createCar(req.body, agencyId);

      console.log(`✅ CAR CREATED:`, car);

      res.status(201).json({
        success: true,
        message: "Car created successfully",
        car,
      });
    } catch (error) {
      console.error("❌ ERROR creating car:", error);
      next(error);
    }
  }

  // GET /api/agency/cars
  // Get all cars for the logged-in agency
  async getCars(req, res, next) {
    try {
      const agencyId = req.user.agency_id;

      if (!agencyId) {
        return res.status(403).json({
          success: false,
          message: "Agency ID not found in session",
        });
      }

      console.log(`📋 GET CARS - agencyId: ${agencyId}`);

      const cars = await carsService.getCarsByAgencyId(agencyId);

      console.log(`✅ FOUND ${cars.length} CARS`);

      res.status(200).json({
        success: true,
        cars,
      });
    } catch (error) {
      console.error("❌ ERROR getting cars:", error);
      next(error);
    }
  }

  // GET /api/agency/cars/:id
  // Get a specific car by ID
  async getCarById(req, res, next) {
    try {
      const { id } = req.params;
      const agencyId = req.user.agency_id;

      if (!agencyId) {
        return res.status(403).json({
          success: false,
          message: "Agency ID not found in session",
        });
      }

      console.log(`🔍 GET CAR BY ID - carId: ${id}, agencyId: ${agencyId}`);

      const car = await carsService.getCarById(id, agencyId);

      if (!car) {
        console.log("⚠️ CAR NOT FOUND");
        return res.status(404).json({
          success: false,
          message: "Car not found",
        });
      }

      console.log(`✅ CAR FOUND:`, car);

      res.status(200).json({
        success: true,
        car,
      });
    } catch (error) {
      console.error("❌ ERROR getting car by ID:", error);
      next(error);
    }
  }

  // PUT /api/agency/cars/:id
  // Update a car
  async updateCar(req, res, next) {
    try {
      const { id } = req.params;
      const agencyId = req.user.agency_id;

      if (!agencyId) {
        return res.status(403).json({
          success: false,
          message: "Agency ID not found in session",
        });
      }

      console.log(`✏️ UPDATE CAR - carId: ${id}, agencyId: ${agencyId}`);
      console.log("📝 Update data:", req.body);

      const car = await carsService.updateCar(id, req.body, agencyId);

      if (!car) {
        console.log("⚠️ CAR NOT FOUND");
        return res.status(404).json({
          success: false,
          message: "Car not found or unauthorized",
        });
      }

      console.log(`✅ CAR UPDATED:`, car);

      res.status(200).json({
        success: true,
        message: "Car updated successfully",
        car,
      });
    } catch (error) {
      console.error("❌ ERROR updating car:", error);
      next(error);
    }
  }

  // DELETE /api/agency/cars/:id
  // Delete a car
  async deleteCar(req, res, next) {
    try {
      const { id } = req.params;
      const agencyId = req.user.agency_id;

      if (!agencyId) {
        return res.status(403).json({
          success: false,
          message: "Agency ID not found in session",
        });
      }

      console.log(`🗑️ DELETE CAR - carId: ${id}, agencyId: ${agencyId}`);

      const deleted = await carsService.deleteCar(id, agencyId);

      if (!deleted) {
        console.log("⚠️ CAR NOT FOUND");
        return res.status(404).json({
          success: false,
          message: "Car not found or unauthorized",
        });
      }

      console.log(`✅ CAR DELETED`);

      res.status(200).json({
        success: true,
        message: "Car deleted successfully",
      });
    } catch (error) {
      console.error("❌ ERROR deleting car:", error);
      next(error);
    }
  }
}

module.exports = new CarsController();
