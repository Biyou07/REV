// Agency app - Agency profile service
const db = require("../../config/db");
const bcrypt = require("bcrypt");

/**
 * Get agency profile with ratings
 * @param {string} userId - The user UUID
 * @returns {Promise<Object>} Agency profile data
 */
const getAgencyProfile = async (userId) => {
  const query = `
    SELECT 
      u.id as user_id,
      u.first_name,
      u.last_name,
      u.email as user_email,
      u.phone as user_phone,
      a.id as agency_id,
      a.name as agency_name,
      a.address,
      a.phone as agency_phone,
      a.email as agency_email,
      a.average_rating,
      a.reviews_count,
      a.created_at,
      a.updated_at
    FROM users u
    LEFT JOIN agencies a ON u.id = a.user_id
    WHERE u.id = $1 AND u.role = 'agency'
  `;

  const result = await db.query(query, [userId]);

  if (result.rows.length === 0) {
    throw new Error("Agency profile not found");
  }

  return result.rows[0];
};

/**
 * Update agency profile
 * @param {string} userId - The user UUID
 * @param {Object} data - Profile data to update
 * @returns {Promise<Object>} Updated profile
 */
const updateAgencyProfile = async (userId, data) => {
  const { first_name, last_name, email, phone, agency_name, address } = data;

  // Start transaction
  const client = await db.pool.connect();

  try {
    await client.query("BEGIN");

    // Update users table
    const updateUserQuery = `
      UPDATE users
      SET 
        first_name = COALESCE($1, first_name),
        last_name = COALESCE($2, last_name),
        email = COALESCE($3, email),
        phone = COALESCE($4, phone),
        updated_at = NOW()
      WHERE id = $5 AND role = 'agency'
      RETURNING id, first_name, last_name, email, phone
    `;

    const userResult = await client.query(updateUserQuery, [
      first_name,
      last_name,
      email,
      phone,
      userId,
    ]);

    if (userResult.rows.length === 0) {
      throw new Error("User not found");
    }

    // Update agencies table
    const updateAgencyQuery = `
      UPDATE agencies
      SET 
        name = COALESCE($1, name),
        address = COALESCE($2, address),
        phone = COALESCE($3, phone),
        email = COALESCE($4, email),
        updated_at = NOW()
      WHERE user_id = $5
      RETURNING id, name, address, phone, email, average_rating, reviews_count
    `;

    const agencyResult = await client.query(updateAgencyQuery, [
      agency_name,
      address,
      phone,
      email,
      userId,
    ]);

    await client.query("COMMIT");

    // Combine results
    return {
      user_id: userResult.rows[0].id,
      first_name: userResult.rows[0].first_name,
      last_name: userResult.rows[0].last_name,
      user_email: userResult.rows[0].email,
      user_phone: userResult.rows[0].phone,
      agency_id: agencyResult.rows[0]?.id,
      agency_name: agencyResult.rows[0]?.name,
      address: agencyResult.rows[0]?.address,
      agency_phone: agencyResult.rows[0]?.phone,
      agency_email: agencyResult.rows[0]?.email,
      average_rating: agencyResult.rows[0]?.average_rating || 0,
      reviews_count: agencyResult.rows[0]?.reviews_count || 0,
    };
  } catch (error) {
    await client.query("ROLLBACK");
    throw error;
  } finally {
    client.release();
  }
};

/**
 * Change agency password
 * @param {string} userId - The user UUID
 * @param {string} currentPassword - Current password
 * @param {string} newPassword - New password
 * @returns {Promise<void>}
 */
const changePassword = async (userId, currentPassword, newPassword) => {
  // Get current password hash
  const getUserQuery = `
    SELECT password_hash
    FROM users
    WHERE id = $1 AND role = 'agency'
  `;

  const result = await db.query(getUserQuery, [userId]);

  if (result.rows.length === 0) {
    throw new Error("User not found");
  }

  // Verify current password
  const isValid = await bcrypt.compare(
    currentPassword,
    result.rows[0].password_hash
  );

  if (!isValid) {
    throw new Error("Current password is incorrect");
  }

  // Hash new password
  const saltRounds = 10;
  const newPasswordHash = await bcrypt.hash(newPassword, saltRounds);

  // Update password
  const updateQuery = `
    UPDATE users
    SET 
      password_hash = $1,
      updated_at = NOW()
    WHERE id = $2
  `;

  await db.query(updateQuery, [newPasswordHash, userId]);
};

module.exports = {
  getAgencyProfile,
  updateAgencyProfile,
  changePassword,
};
