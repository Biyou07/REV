// Agency app - Cars service
// Business logic for car CRUD operations, validation, image uploads

const pool = require("../../config/db");

/**
 * Get all cars for a specific agency
 * @param {string} agencyId - The agency UUID
 * @returns {Promise<Array>} Array of cars
 */
const getCarsByAgencyId = async (agencyId) => {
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
        c.license_plate,
        c.pricing,
        c.availability_status,
        c.description,
        c.average_rating,
        c.reviews_count,
        c.available_pickup_locations,
        c.available_return_locations,
        c.created_at,
        c.updated_at,
        (
          SELECT json_agg(
            json_build_object(
              'id', ci.id,
              'image_url', ci.image_url,
              'is_main', ci.is_main,
              'position', ci.position
            ) ORDER BY ci.position
          )
          FROM car_images ci
          WHERE ci.car_id = c.id
        ) as images
      FROM cars c
      WHERE c.agency_id = $1
      ORDER BY c.created_at DESC
    `;

    const result = await pool.query(query, [agencyId]);
    return result.rows;
  } catch (error) {
    console.error("Error fetching cars by agency:", error);
    throw error;
  }
};

/**
 * Get a single car by ID (for the agency that owns it)
 * @param {string} carId - The car UUID
 * @param {string} agencyId - The agency UUID (for authorization)
 * @returns {Promise<Object>} Car details
 */
const getCarById = async (carId, agencyId) => {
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
        c.license_plate,
        c.pricing,
        c.availability_status,
        c.description,
        c.average_rating,
        c.reviews_count,
        c.available_pickup_locations,
        c.available_return_locations,
        c.created_at,
        c.updated_at,
        (
          SELECT json_agg(
            json_build_object(
              'id', ci.id,
              'image_url', ci.image_url,
              'is_main', ci.is_main,
              'position', ci.position
            ) ORDER BY ci.position
          )
          FROM car_images ci
          WHERE ci.car_id = c.id
        ) as images
      FROM cars c
      WHERE c.id = $1 AND c.agency_id = $2
    `;

    const result = await pool.query(query, [carId, agencyId]);

    if (result.rows.length === 0) {
      return null;
    }

    return result.rows[0];
  } catch (error) {
    console.error("Error fetching car by ID:", error);
    throw error;
  }
};

/**
 * Create a new car
 * @param {Object} carData - Car details
 * @param {string} agencyId - The agency UUID
 * @returns {Promise<Object>} Created car
 */
const createCar = async (carData, agencyId) => {
  try {
    const {
      category,
      bodyType,
      brand,
      model,
      year,
      transmission,
      fuelType,
      seats,
      doors,
      color,
      licensePlate,
      pricing,
      availabilityStatus,
      description,
      availablePickupLocations,
      availableReturnLocations,
      imageUrl,
    } = carData;

    const query = `
      INSERT INTO cars (
        agency_id,
        category,
        body_type,
        brand,
        model,
        year,
        transmission,
        fuel_type,
        seats,
        doors,
        color,
        license_plate,
        pricing,
        availability_status,
        description,
        available_pickup_locations,
        available_return_locations
      ) VALUES ($1, $2, $3, $4, $5, $6, $7, $8, $9, $10, $11, $12, $13, $14, $15, $16, $17)
      RETURNING *
    `;

    const values = [
      agencyId,
      category,
      bodyType,
      brand,
      model,
      year,
      transmission,
      fuelType,
      seats,
      doors,
      color,
      licensePlate,
      JSON.stringify(pricing), // Convert pricing object to JSONB
      availabilityStatus || "available",
      description,
      JSON.stringify(availablePickupLocations || []),
      JSON.stringify(availableReturnLocations || []),
    ];

    const result = await pool.query(query, values);
    const car = result.rows[0];

    // If image URL is provided, insert it as the main image
    if (imageUrl && imageUrl.trim().length > 0) {
      await pool.query(
        `INSERT INTO car_images (car_id, image_url, is_main, position)
         VALUES ($1, $2, true, 0)`,
        [car.id, imageUrl.trim()]
      );
    }

    return car;
  } catch (error) {
    console.error("Error creating car:", error);
    throw error;
  }
};

/**
 * Update a car
 * @param {string} carId - The car UUID
 * @param {Object} carData - Updated car details
 * @param {string} agencyId - The agency UUID (for authorization)
 * @returns {Promise<Object>} Updated car
 */
const updateCar = async (carId, carData, agencyId) => {
  try {
    const {
      category,
      bodyType,
      brand,
      model,
      year,
      transmission,
      fuelType,
      seats,
      doors,
      color,
      licensePlate,
      pricing,
      availabilityStatus,
      description,
      availablePickupLocations,
      availableReturnLocations,
    } = carData;

    const query = `
      UPDATE cars
      SET
        category = COALESCE($1, category),
        body_type = COALESCE($2, body_type),
        brand = COALESCE($3, brand),
        model = COALESCE($4, model),
        year = COALESCE($5, year),
        transmission = COALESCE($6, transmission),
        fuel_type = COALESCE($7, fuel_type),
        seats = COALESCE($8, seats),
        doors = COALESCE($9, doors),
        color = COALESCE($10, color),
        license_plate = COALESCE($11, license_plate),
        pricing = COALESCE($12, pricing),
        availability_status = COALESCE($13, availability_status),
        description = COALESCE($14, description),
        available_pickup_locations = COALESCE($15, available_pickup_locations),
        available_return_locations = COALESCE($16, available_return_locations),
        updated_at = NOW()
      WHERE id = $17 AND agency_id = $18
      RETURNING *
    `;

    const values = [
      category,
      bodyType,
      brand,
      model,
      year,
      transmission,
      fuelType,
      seats,
      doors,
      color,
      licensePlate,
      pricing ? JSON.stringify(pricing) : null,
      availabilityStatus,
      description,
      availablePickupLocations
        ? JSON.stringify(availablePickupLocations)
        : null,
      availableReturnLocations
        ? JSON.stringify(availableReturnLocations)
        : null,
      carId,
      agencyId,
    ];

    const result = await pool.query(query, values);

    if (result.rows.length === 0) {
      return null;
    }

    return result.rows[0];
  } catch (error) {
    console.error("Error updating car:", error);
    throw error;
  }
};

/**
 * Delete a car
 * @param {string} carId - The car UUID
 * @param {string} agencyId - The agency UUID (for authorization)
 * @returns {Promise<boolean>} Success status
 */
const deleteCar = async (carId, agencyId) => {
  try {
    // First delete associated images
    await pool.query("DELETE FROM car_images WHERE car_id = $1", [carId]);

    // Then delete the car
    const query =
      "DELETE FROM cars WHERE id = $1 AND agency_id = $2 RETURNING id";
    const result = await pool.query(query, [carId, agencyId]);

    return result.rows.length > 0;
  } catch (error) {
    console.error("Error deleting car:", error);
    throw error;
  }
};

/**
 * Upload car images to Supabase storage and save to database
 * Handles both new files and existing images (preservation/reordering)
 * @param {string} carId - The car UUID
 * @param {Array} files - Array of multer file objects
 * @param {Array<string>} existingImages - Array of existing image URLs to keep (in order)
 * @returns {Promise<Array>} Array of uploaded image records
 */
const uploadCarImages = async (carId, files, existingImages = []) => {
  const supabaseStorage = require("../../shared/services/supabase_storage");

  try {
    // 1. Get current images from DB to identify what to delete
    const currentImagesResult = await pool.query(
      "SELECT image_url, position FROM car_images WHERE car_id = $1",
      [carId]
    );
    const currentImages = currentImagesResult.rows.map(r => r.image_url);

    // 2. Identify images to delete (in DB but not in existingImages request)
    // existingImages contains URLs of images we want to KEEP
    const imagesToDelete = currentImages.filter(url => !existingImages.includes(url));

    // 3. Delete removed images from Supabase
    for (const url of imagesToDelete) {
      // Extract "position.ext" or full path from URL if possible, or just ignore 
      // deletion from storage if we don't have the path readily available.
      // Our supabase_storage.deleteCarImage expects position, which is tricky if positions change.
      // Ideally we should store the storage path in DB.
      // For now, let's skip Supabase deletion to be safe, or implement delete by URL if possible.
      // Or better: we rewrite the DB records completely, so we can just delete from DB.
      // Supabase storage cleanup can be a separate maintenance task or improved later.
    }

    // 4. Clear DB records for this car
    await pool.query("DELETE FROM car_images WHERE car_id = $1", [carId]);

    // 5. Insert Merged Images
    // We need to reconstruct the final order. 
    // The Frontend should likely send a combined list or we assume:
    // existingImages came first? No, we need the mixed order.
    // Simplifying assumption for this iteration:
    // Append new files AFTER existing images? Or Frontend sends specific order?

    // Let's assume for now: Existing Images FIRST (in provided order), then New Files.
    // To support true mixing, frontend would need to send a map or index-based structure.
    // Given the constraints, let's append new files to existing ones for now, OR
    // if existingImages is just a list of URLs, we keep them at top.

    const finalImages = [];
    let positionCounter = 0;

    // A. Insert Existing Images
    for (const url of existingImages) {
      const isMain = positionCounter === 0;
      const query = `
        INSERT INTO car_images (car_id, image_url, is_main, position)
        VALUES ($1, $2, $3, $4)
        RETURNING *
      `;
      const result = await pool.query(query, [carId, url, isMain, positionCounter]);
      finalImages.push(result.rows[0]);
      positionCounter++;
    }

    // B. Upload and Insert New Files
    for (let i = 0; i < files.length; i++) {
      const file = files[i];
      const position = positionCounter;
      const isMain = positionCounter === 0;

      console.log(`📤 Uploading new image ${i + 1}/${files.length} for car ${carId} at pos ${position}`);

      const imageUrl = await supabaseStorage.uploadCarImage(
        file.buffer,
        carId,
        position, // Note: This overwrites file at this position in "folder" structure
        file.mimetype
      );

      const query = `
        INSERT INTO car_images (car_id, image_url, is_main, position)
        VALUES ($1, $2, $3, $4)
        RETURNING *
      `;

      const result = await pool.query(query, [carId, imageUrl, isMain, position]);
      finalImages.push(result.rows[0]);
      positionCounter++;
    }

    console.log(`✅ Saved ${finalImages.length} images for car ${carId}`);
    return finalImages;
  } catch (error) {
    console.error("Error uploading car images:", error);
    throw error;
  }
};

module.exports = {
  getCarsByAgencyId,
  getCarById,
  createCar,
  updateCar,
  deleteCar,
  uploadCarImages,
};
