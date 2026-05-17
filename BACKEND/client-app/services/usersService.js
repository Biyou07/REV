const pool = require("../../config/db");
const User = require("../../shared/models/user");

// User Repository - Database Layer
// Handles all database queries for users table
class UserRepository {
  // Create a new user in the database
  // Returns the created user with generated ID
  async createUser({
    first_name,
    last_name,
    email,
    password_hash,
    phone,
    license_number,
    role,
  }) {
    const userRole = role || "customer"; // Default to customer if not provided

    const query = `
      INSERT INTO users (first_name, last_name, email, password_hash, phone, license_number, role)
      VALUES ($1, $2, $3, $4, $5, $6, $7)
      RETURNING *
    `;

    const values = [
      first_name,
      last_name,
      email,
      password_hash,
      phone || null,
      license_number || null,
      userRole,
    ];

    try {
      const result = await pool.query(query, values);
      return new User(result.rows[0]);
    } catch (error) {
      // Handle unique constraint violations with field-specific messages.
      if (error.code === "23505") {
        const conflictError = new Error("User already exists");
        conflictError.status = 409;

        if (error.constraint === "users_email_key") {
          conflictError.message = "Email already exists";
          throw conflictError;
        }
        if (error.constraint === "users_license_number_key") {
          conflictError.message = "License number already exists";
          throw conflictError;
        }
        throw conflictError;
      }
      throw error;
    }
  }

  // Find user by email
  // Used for login and checking if email exists
  async findByEmail(email) {
    const query = "SELECT * FROM users WHERE email = $1";

    try {
      const result = await pool.query(query, [email]);
      if (result.rows.length === 0) {
        return null;
      }
      return new User(result.rows[0]);
    } catch (error) {
      throw error;
    }
  }

  // Find user by email and role
  // Used for role-based login authentication
  async findByEmailAndRole(email, role) {
    const query = "SELECT * FROM users WHERE email = $1 AND role = $2";

    try {
      const result = await pool.query(query, [email, role]);
      if (result.rows.length === 0) {
        return null;
      }
      return new User(result.rows[0]);
    } catch (error) {
      throw error;
    }
  }

  // Find user by ID
  // Used for profile retrieval and authentication
  async findById(id) {
    const query = "SELECT * FROM users WHERE id = $1";

    try {
      const result = await pool.query(query, [id]);
      if (result.rows.length === 0) {
        return null;
      }
      return new User(result.rows[0]);
    } catch (error) {
      throw error;
    }
  }

  // Check if email exists in database
  // Used for validation before signup
  async emailExists(email) {
    const query = "SELECT COUNT(*) FROM users WHERE email = $1";

    try {
      const result = await pool.query(query, [email]);
      return parseInt(result.rows[0].count) > 0;
    } catch (error) {
      throw error;
    }
  }

  // Update user profile
  // Used for profile updates
  async updateUser(id, { first_name, last_name, phone, license_number }) {
    const updates = [];
    const values = [];
    let paramCount = 1;

    if (first_name) {
      updates.push(`first_name = $${paramCount++}`);
      values.push(first_name);
    }
    if (last_name) {
      updates.push(`last_name = $${paramCount++}`);
      values.push(last_name);
    }
    if (phone !== undefined) {
      updates.push(`phone = $${paramCount++}`);
      values.push(phone);
    }
    if (license_number !== undefined) {
      updates.push(`license_number = $${paramCount++}`);
      values.push(license_number);
    }

    if (updates.length === 0) {
      throw new Error("No fields to update");
    }

    updates.push(`updated_at = CURRENT_TIMESTAMP`);
    values.push(id);

    const query = `
      UPDATE users 
      SET ${updates.join(", ")}
      WHERE id = $${paramCount}
      RETURNING *
    `;

    try {
      const result = await pool.query(query, values);
      if (result.rows.length === 0) {
        return null;
      }
      return new User(result.rows[0]);
    } catch (error) {
      throw error;
    }
  }

  // Update user password
  // Used for password change functionality
  async updatePassword(userId, newPasswordHash) {
    const query = `
      UPDATE users
      SET password_hash = $1, updated_at = CURRENT_TIMESTAMP
      WHERE id = $2
      RETURNING id
    `;

    try {
      const result = await pool.query(query, [newPasswordHash, userId]);
      if (result.rows.length === 0) {
        throw new Error("User not found");
      }
      return true;
    } catch (error) {
      throw error;
    }
  }

  // Update FCM token for push notifications
  // Used when user logs in or token refreshes
  async updateFcmToken(userId, fcmToken) {
    const query = `
      UPDATE users
      SET fcm_token = $1, updated_at = CURRENT_TIMESTAMP
      WHERE id = $2
      RETURNING id, email, fcm_token
    `;

    try {
      console.log(`\n💾 DATABASE: Updating FCM token`);
      console.log(`   User ID: ${userId}`);
      console.log(`   Token: ${fcmToken.substring(0, 20)}... (length: ${fcmToken.length})`);
      console.log(`   Executing SQL query...`);
      
      const result = await pool.query(query, [fcmToken, userId]);
      
      if (result.rows.length === 0) {
        console.log(`❌ DATABASE ERROR: User not found in database: ${userId}`);
        throw new Error("User not found");
      }
      
      console.log(`✅ DATABASE: FCM token updated successfully`);
      console.log(`   Updated user: ${result.rows[0].email}`);
      console.log(`   Token saved: ${result.rows[0].fcm_token ? 'Yes' : 'No'}`);
      console.log(`   Saved token (first 20): ${result.rows[0].fcm_token?.substring(0, 20)}...`);
      console.log(`   Full token length: ${result.rows[0].fcm_token?.length || 0}\n`);
      
      return result.rows[0];
    } catch (error) {
      console.error(`\n❌ DATABASE ERROR: Failed to update FCM token`);
      console.error(`   Error message: ${error.message}`);
      console.error(`   Error code: ${error.code}`);
      console.error(`   Error stack: ${error.stack}\n`);
      throw error;
    }
  }
}

module.exports = new UserRepository();
