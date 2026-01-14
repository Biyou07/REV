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

  // POST /api/agency/cars/:id/images
  // Upload images for a car
  async uploadCarImages(req, res, next) {
    try {
      const { id: carId } = req.params;
      const agencyId = req.user.agency_id;

      if (!agencyId) {
        return res.status(403).json({
          success: false,
          message: "Agency ID not found in session",
        });
      }

      // Check if car belongs to this agency
      const car = await carsService.getCarById(carId, agencyId);
      if (!car) {
        return res.status(404).json({
          success: false,
          message: "Car not found or unauthorized",
        });
      }

      // Check if files were uploaded OR if existing images are provided (mixed update)
      const existingImages = req.body.existingImages ? JSON.parse(req.body.existingImages) : [];

      if ((!req.files || req.files.length === 0) && existingImages.length === 0) {
        return res.status(400).json({
          success: false,
          message: "No images provided",
        });
      }

      console.log(`📸 UPLOAD IMAGES - carId: ${carId}, new files: ${req.files ? req.files.length : 0}, existing: ${existingImages.length}`);

      // Upload images to Supabase and save to database
      const uploadedImages = await carsService.uploadCarImages(
        carId,
        req.files || [],
        existingImages
      );

      console.log(`✅ ${uploadedImages.length} IMAGES UPLOADED`);

      res.status(200).json({
        success: true,
        message: "Images uploaded successfully",
        images: uploadedImages,
      });
    } catch (error) {
      console.error("❌ ERROR uploading images:", error);
      next(error);
    }
  }
}

module.exports = new CarsController();
