// Client app - Cars service
// Business logic for car search, filtering, availability checking

const pool = require("../../config/db");

/**
 * Get cars, optionally filtered by category
 */
const getCars = async (category = null) => {
  try {
    let query = `
      SELECT 
        c.id,
        c.brand,
        c.model,
        c.year,
        c.category,
        c.pricing,
        c.average_rating,
        c.reviews_count,
        (
          SELECT ci.image_url
          FROM car_images ci
          WHERE ci.car_id = c.id AND ci.is_main = true
          LIMIT 1
        ) as main_image
      FROM cars c
    `;

    const params = [];

    // Filter by category if provided
    if (category && category.toLowerCase() !== "all") {
      query += ` WHERE c.category::text = $1`;
      params.push(category);
    }

    query += ` ORDER BY c.id ASC`;

    const result = await pool.query(query, params);

    // Transform data to match expected format
    const cars = result.rows.map((car) => {
      // Parse pricing (JSONB automatically parsed by PostgreSQL)
      let numOfDays = 1;
      let price = 0.0;

      if (car.pricing) {
        // JSONB is already an object, no need to parse
        const pricing = car.pricing;
        numOfDays = pricing.numOfDays || 1;
        price = pricing.price || 0.0;
      }

      return {
        id: car.id,
        brand: car.brand,
        model: car.model,
        year: car.year,
        category: car.category,
        numOfDays,
        price,
        average_rating: car.average_rating || 0,
        reviews_count: car.reviews_count || 0,
        main_image: car.main_image,
      };
    });

    return cars;
  } catch (error) {
    console.error("Error in getCars service:", error);
    throw error;
  }
};

/**
 * Get car by ID with full details
 */
const getCarById = async (carId) => {
  try {
    const query = `
      SELECT 
        c.id,
        c.agency_id,
        c.category,
        c.body_type,
        c.brand,
        c.model,
        c.year,
        c.transmission,
        c.fuel_type,
        c.seats,
        c.doors,
        c.color,
        c.pricing,
        c.description,
        c.average_rating,
        c.reviews_count,
        c.available_pickup_locations,
        c.available_return_locations,
        a.name as agency_name,
        a.email as agency_email,
        a.phone as agency_phone,
        a.address as agency_address,
        (
          SELECT ci.image_url
          FROM car_images ci
          WHERE ci.car_id = c.id AND ci.is_main = true
          LIMIT 1
        ) as main_image
      FROM cars c
      LEFT JOIN agencies a ON c.agency_id = a.id
      WHERE c.id = $1
    `;

    const result = await pool.query(query, [carId]);

    if (result.rows.length === 0) {
      return null;
    }

    const car = result.rows[0];

    // Parse pricing (JSONB automatically parsed by PostgreSQL)
    let numOfDays = 1;
    let price = 0.0;

    if (car.pricing) {
      // JSONB is already an object
      const pricing = car.pricing;
      numOfDays = pricing.numOfDays || 1;
      price = pricing.price || 0.0;
    }

    // Transform to match CarDetails.fromJson() expectations
    return {
      id: car.id,
      agency_id: car.agency_id,
      main_image: car.main_image || "",
      agency_name: car.agency_name || "Unknown Agency",
      category: car.category,
      type: car.body_type,
      brand: car.brand,
      model: car.model,
      year: car.year,
      transmission: car.transmission,
      fuel_type: car.fuel_type,
      seats: car.seats,
      doors: car.doors,
      color: car.color,
      numOfDays,
      price,
      description: car.description,
      average_rating: car.average_rating || 0,
      reviews_count: car.reviews_count || 0,
      available_pickup_locations: car.available_pickup_locations || [],
      available_return_locations: car.available_return_locations || [],
    };
  } catch (error) {
    console.error("Error in getCarById service:", error);
    throw error;
  }
};

/**
 * Search cars by brand, model, or category
 */
const searchCars = async (searchQuery) => {
  try {
    const searchTerm = `%${searchQuery.toLowerCase()}%`;

    const query = `
      SELECT 
        c.id,
        c.brand,
        c.model,
        c.year,
        c.category,
        c.pricing,
        c.average_rating,
        c.reviews_count,
        (
          SELECT ci.image_url
          FROM car_images ci
          WHERE ci.car_id = c.id AND ci.is_main = true
          LIMIT 1
        ) as main_image
      FROM cars c
      WHERE 
        LOWER(c.brand) LIKE $1 OR
        LOWER(c.model) LIKE $1 OR
        LOWER(c.category::text) LIKE $1
      ORDER BY c.id ASC
    `;

    const result = await pool.query(query, [searchTerm]);

    // Transform data to match expected format
    const cars = result.rows.map((car) => {
      let numOfDays = 1;
      let price = 0.0;

      if (car.pricing) {
        // JSONB is already an object, no need to parse
        const pricing = car.pricing;
        numOfDays = pricing.numOfDays || 1;
        price = pricing.price || 0.0;
      }

      return {
        id: car.id,
        brand: car.brand,
        model: car.model,
        year: car.year,
        category: car.category,
        numOfDays,
        price,
        average_rating: car.average_rating || 0,
        reviews_count: car.reviews_count || 0,
        main_image: car.main_image,
      };
    });

    return cars;
  } catch (error) {
    console.error("Error in searchCars service:", error);
    throw error;
  }
};

module.exports = {
  getCars,
  getCarById,
  searchCars,
};
