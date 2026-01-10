// Client app - Cars controller
// Handles car browsing, search, filtering by category

const carsService = require("../services/carsService");

/**
 * Get all cars or filter by category
 * Query params: ?category=event (optional)
 */
const getCars = async (req, res, next) => {
  try {
    const { category } = req.query;

    console.log(
      "🚗 GET /cars - Fetching cars",
      category ? `for category: ${category}` : "(all)"
    );

    const cars = await carsService.getCars(category);

    console.log(`✅ Found ${cars.length} cars`);

    res.json({
      success: true,
      cars,
    });
  } catch (error) {
    console.error("❌ Error fetching cars:", error);
    next(error);
  }
};

/**
 * Get car by ID with full details
 */
const getCarById = async (req, res, next) => {
  try {
    const carId = req.params.id;

    if (!carId) {
      return res.status(400).json({
        success: false,
        error: "Invalid car ID",
      });
    }

    console.log(`🚗 GET /cars/${carId} - Fetching car details`);

    const car = await carsService.getCarById(carId);

    if (!car) {
      return res.status(404).json({
        success: false,
        error: "Car not found",
      });
    }

    console.log(`✅ Found car: ${car.brand} ${car.model}`);

    res.json({
      success: true,
      car,
    });
  } catch (error) {
    console.error("❌ Error fetching car details:", error);
    next(error);
  }
};

/**
 * Get cars by category
 */
const getCarsByCategory = async (req, res, next) => {
  try {
    const { category } = req.params;

    console.log(`🚗 GET /cars/category/${category} - Fetching cars`);

    const cars = await carsService.getCars(category);

    console.log(`✅ Found ${cars.length} cars in category: ${category}`);

    res.json({
      success: true,
      category,
      cars,
    });
  } catch (error) {
    console.error("❌ Error fetching cars by category:", error);
    next(error);
  }
};

/**
 * Search cars by brand, model, or category
 */
const searchCars = async (req, res, next) => {
  try {
    const { q } = req.query;

    if (!q || q.trim().length === 0) {
      return res.status(400).json({
        success: false,
        error: "Search query is required",
      });
    }

    console.log(`🔍 Searching cars for: "${q}"`);

    const cars = await carsService.searchCars(q);

    console.log(`✅ Found ${cars.length} cars matching: "${q}"`);

    res.json({
      success: true,
      query: q,
      cars,
    });
  } catch (error) {
    console.error("❌ Error searching cars:", error);
    next(error);
  }
};

module.exports = {
  getCars,
  getCarById,
  getCarsByCategory,
  searchCars,
};
