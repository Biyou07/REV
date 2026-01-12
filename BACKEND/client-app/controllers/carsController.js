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
 * Also supports advanced filtering
 */
const searchCars = async (req, res, next) => {
  try {
    const {
      q,
      category,
      transmission,
      fuelType,
      bodyType,
      minYear,
      maxYear,
      minSeats,
      maxSeats,
      agency,
    } = req.query;

    // Build filters object
    const filters = {
      searchQuery: q,
      category,
      transmission,
      fuelType,
      bodyType,
      minYear: minYear ? parseInt(minYear) : null,
      maxYear: maxYear ? parseInt(maxYear) : null,
      minSeats: minSeats ? parseInt(minSeats) : null,
      maxSeats: maxSeats ? parseInt(maxSeats) : null,
      agency,
    };

    console.log(`🔍 Searching cars with filters:`, filters);

    const cars = await carsService.searchCars(filters);

    console.log(`✅ Found ${cars.length} cars matching filters`);

    res.json({
      success: true,
      filters,
      cars,
    });
  } catch (error) {
    console.error("❌ Error searching cars:", error);
    next(error);
  }
};

/**
 * Get all registered agencies
 */
const getAllAgencies = async (req, res, next) => {
  try {
    console.log("🏢 GET /agencies - Fetching all agencies");

    const agencies = await carsService.getAllAgencies();

    console.log(`✅ Found ${agencies.length} agencies`);

    res.json({
      success: true,
      agencies,
    });
  } catch (error) {
    console.error("❌ Error fetching agencies:", error);
    next(error);
  }
};

module.exports = {
  getCars,
  getCarById,
  getCarsByCategory,
  searchCars,
  getAllAgencies,
};
