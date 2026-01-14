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
        a.name as agency_name,
        (
          SELECT ci.image_url
          FROM car_images ci
          WHERE ci.car_id = c.id AND ci.is_main = true
          LIMIT 1
        ) as main_image
      FROM cars c
      LEFT JOIN agencies a ON c.agency_id = a.id
    `;

    const params = [];

    // Filter by category and availability status
    if (category && category.toLowerCase() !== "all") {
      query += ` WHERE c.category::text = $1 AND c.availability_status = 'available'`;
      params.push(category);
    } else {
      query += ` WHERE c.availability_status = 'available'`;
    }

    query += ` ORDER BY c.id ASC`;

    const result = await pool.query(query, params);

    // Transform data to match expected format
    const cars = result.rows.map((car) => {
      // Parse pricing - Expected format: { "1": 50.0, "3": 135.0, "7": 280.0, "30": 1200.0 }
      // Keys are number of days, values are total price for that duration
      let numOfDays = 1; // Default to 1 day for preview
      let price = 0.0;

      if (car.pricing) {
        const pricing = car.pricing;

        console.log(
          `🏷️  Car ${car.brand} ${car.model} pricing:`,
          JSON.stringify(pricing)
        );

        // Get 1-day price for preview (keys can be strings or numbers)
        const oneDayPrice = pricing["1"] || pricing[1];

        if (oneDayPrice !== undefined) {
          price = parseFloat(oneDayPrice) || 0.0;
          numOfDays = 1;
          console.log(`   → Preview: ${price} for 1 day`);

          // Log all available durations
          const durations = Object.keys(pricing).sort(
            (a, b) => parseInt(a) - parseInt(b)
          );
          console.log(`   → Available durations: ${durations.join(", ")} days`);
        } else {
          console.warn(
            `⚠️  No 1-day pricing found for car ${car.id}. Available keys:`,
            Object.keys(pricing)
          );
        }
      } else {
        console.warn(
          `⚠️  No pricing data for car ${car.id} (${car.brand} ${car.model})`
        );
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
        agency_name: car.agency_name || "Unknown Agency",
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

    // Fetch all images for this car ordered by position
    const imagesQuery = `
      SELECT image_url
      FROM car_images
      WHERE car_id = $1
      ORDER BY is_main DESC, position ASC
    `;
    const imagesResult = await pool.query(imagesQuery, [carId]);
    const images = imagesResult.rows.map((row) => row.image_url);

    // Parse pricing - Expected format: { "1": 50.0, "3": 135.0, "7": 280.0, "30": 1200.0 }
    // Keys are number of days, values are total price for that duration
    let numOfDays = 1; // Default to 1 day
    let price = 0.0;
    let pricingTiers = {};

    if (car.pricing) {
      const pricing = car.pricing;

      console.log(
        `🏷️  Car ${car.brand} ${car.model} (${car.id}) pricing:`,
        JSON.stringify(pricing)
      );

      // Store all pricing tiers
      pricingTiers = pricing;

      // Get 1-day price as default (keys can be strings or numbers)
      const oneDayPrice = pricing["1"] || pricing[1];

      if (oneDayPrice !== undefined) {
        price = parseFloat(oneDayPrice) || 0.0;
        numOfDays = 1;

        // Log all available durations with daily rates
        const durations = Object.keys(pricing).sort(
          (a, b) => parseInt(a) - parseInt(b)
        );
        console.log(`   → Available pricing tiers:`);
        durations.forEach((days) => {
          const totalPrice = parseFloat(pricing[days]) || 0;
          const dailyRate = totalPrice / parseInt(days);
          console.log(
            `      ${days} day(s): ${totalPrice} (${dailyRate.toFixed(2)}/day)`
          );
        });
      } else {
        console.warn(
          `⚠️  No 1-day pricing found for car ${car.id}. Available keys:`,
          Object.keys(pricing)
        );
      }
    } else {
      console.warn(
        `⚠️  No pricing data for car ${car.id} (${car.brand} ${car.model})`
      );
    }

    // Transform to match CarDetails.fromJson() expectations
    return {
      id: car.id,
      agency_id: car.agency_id,
      main_image: car.main_image || "",
      images: images, // All images ordered by position
      agency_name: car.agency_name || "Unknown Agency",
      agency_email: car.agency_email,
      agency_phone: car.agency_phone,
      agency_address: car.agency_address,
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
      pricing_tiers: pricingTiers, // Include all pricing tiers for flexibility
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
 * Search cars by filters
 * @param {Object} filters - Search filters object
 */
const searchCars = async (filters) => {
  try {
    const {
      searchQuery,
      category,
      transmission,
      fuelType,
      bodyType,
      minYear,
      maxYear,
      minSeats,
      maxSeats,
      agency,
    } = filters;

    // Build WHERE conditions dynamically
    const conditions = ["c.availability_status = 'available'"];
    const params = [];
    let paramIndex = 1;

    // Search query (brand, model, category)
    if (searchQuery && searchQuery.trim().length > 0) {
      const searchTerm = `%${searchQuery.toLowerCase()}%`;
      conditions.push(
        `(LOWER(c.brand) LIKE $${paramIndex} OR LOWER(c.model) LIKE $${paramIndex} OR LOWER(c.category::text) LIKE $${paramIndex})`
      );
      params.push(searchTerm);
      paramIndex++;
    }

    // Category filter
    if (category) {
      conditions.push(`c.category = $${paramIndex}`);
      params.push(category);
      paramIndex++;
    }

    // Transmission filter
    if (transmission) {
      conditions.push(`LOWER(c.transmission) = $${paramIndex}`);
      params.push(transmission.toLowerCase());
      paramIndex++;
    }

    // Fuel type filter
    if (fuelType) {
      conditions.push(`LOWER(c.fuel_type) = $${paramIndex}`);
      params.push(fuelType.toLowerCase());
      paramIndex++;
    }

    // Body type filter
    if (bodyType) {
      conditions.push(`c.body_type = $${paramIndex}`);
      params.push(bodyType);
      paramIndex++;
    }

    // Year range filter
    if (minYear) {
      conditions.push(`c.year >= $${paramIndex}`);
      params.push(minYear);
      paramIndex++;
    }
    if (maxYear) {
      conditions.push(`c.year <= $${paramIndex}`);
      params.push(maxYear);
      paramIndex++;
    }

    // Seats range filter
    if (minSeats) {
      conditions.push(`c.seats >= $${paramIndex}`);
      params.push(minSeats);
      paramIndex++;
    }
    if (maxSeats) {
      conditions.push(`c.seats <= $${paramIndex}`);
      params.push(maxSeats);
      paramIndex++;
    }

    // Agency filter
    if (agency) {
      conditions.push(`LOWER(a.name) = $${paramIndex}`);
      params.push(agency.toLowerCase());
      console.log(
        `🏢 Filtering by agency: "${agency}" (lowercase: "${agency.toLowerCase()}")`
      );
      paramIndex++;
    }

    // Build the final WHERE clause
    const whereClause =
      conditions.length > 0 ? `WHERE ${conditions.join(" AND ")}` : "";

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
        a.name as agency_name,
        (
          SELECT ci.image_url
          FROM car_images ci
          WHERE ci.car_id = c.id AND ci.is_main = true
          LIMIT 1
        ) as main_image
      FROM cars c
      LEFT JOIN agencies a ON c.agency_id = a.id
      ${whereClause}
      ORDER BY c.id ASC
    `;

    console.log("🔍 Search query:", query);
    console.log("🔍 Query params:", params);

    const result = await pool.query(query, params);

    // Transform data to match expected format
    const cars = result.rows.map((car) => {
      // Parse pricing - Expected format: { "1": 50.0, "3": 135.0, "7": 280.0, "30": 1200.0 }
      // Keys are number of days, values are total price for that duration
      let numOfDays = 1; // Default to 1 day for preview
      let price = 0.0;

      if (car.pricing) {
        const pricing = car.pricing;

        console.log(
          `🏷️  Car ${car.brand} ${car.model} pricing:`,
          JSON.stringify(pricing)
        );

        // Get 1-day price for preview (keys can be strings or numbers)
        const oneDayPrice = pricing["1"] || pricing[1];

        if (oneDayPrice !== undefined) {
          price = parseFloat(oneDayPrice) || 0.0;
          numOfDays = 1;
          console.log(`   → Preview: ${price} for 1 day`);

          // Log all available durations
          const durations = Object.keys(pricing).sort(
            (a, b) => parseInt(a) - parseInt(b)
          );
          console.log(`   → Available durations: ${durations.join(", ")} days`);
        } else {
          console.warn(
            `⚠️  No 1-day pricing found for car ${car.id}. Available keys:`,
            Object.keys(pricing)
          );
        }
      } else {
        console.warn(`⚠️  No pricing data for car ${car.id}`);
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
        agency_name: car.agency_name || "Unknown Agency",
      };
    });

    return cars;
  } catch (error) {
    console.error("Error in searchCars service:", error);
    throw error;
  }
};

/**
 * Get all registered agencies
 */
const getAllAgencies = async () => {
  try {
    const query = `
      SELECT 
        id,
        name,
        email,
        phone
      FROM agencies
      ORDER BY name ASC
    `;

    const result = await pool.query(query);

    return result.rows.map((agency) => ({
      id: agency.id,
      name: agency.name,
      email: agency.email,
      phone: agency.phone,
    }));
  } catch (error) {
    console.error("Error in getAllAgencies service:", error);
    throw error;
  }
};

module.exports = {
  getCars,
  getCarById,
  searchCars,
  getAllAgencies,
};
