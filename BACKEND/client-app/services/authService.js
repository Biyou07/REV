const bcrypt = require("bcryptjs");
const jwt = require("jsonwebtoken");
const userRepository = require("./usersService");

// User Service - Business Logic Layer
// Handles validation, password hashing, JWT generation
// Mirrors Flutter frontend validation rules exactly
class UserService {
  // ==========================================
  // VALIDATION METHODS (Match Flutter Rules)
  // ==========================================

  // Validate first name - matches Flutter validateFirstName()
  validateFirstName(firstName) {
    if (!firstName || firstName.trim().length === 0) {
      return "First name is required";
    }
    if (firstName.trim().length < 2) {
      return "Enter a valid first name";
    }
    // Only letters allowed (matches Flutter regex: ^[a-zA-Z]+$)
    const nameRegex = /^[a-zA-Z]+$/;
    if (!nameRegex.test(firstName.trim())) {
      return "Only letters allowed";
    }
    return null;
  }

  // Validate last name - matches Flutter validateLastName()
  validateLastName(lastName) {
    if (!lastName || lastName.trim().length === 0) {
      return "Last name is required";
    }
    if (lastName.trim().length < 2) {
      return "Enter a valid last name";
    }
    // Only letters allowed (matches Flutter regex: ^[a-zA-Z]+$)
    const nameRegex = /^[a-zA-Z]+$/;
    if (!nameRegex.test(lastName.trim())) {
      return "Only letters allowed";
    }
    return null;
  }

  // Validate email - matches Flutter validateEmail()
  validateEmail(email) {
    if (!email || email.trim().length === 0) {
      return "Email is required";
    }
    // Matches Flutter regex: ^.+@.+\..+$
    const emailRegex = /^.+@.+\..+$/;
    if (!emailRegex.test(email.trim())) {
      return "Enter a valid email";
    }
    return null;
  }

  // Validate password - matches Flutter validatePassword()
  validatePassword(password) {
    if (!password || password.trim().length === 0) {
      return "Password is required";
    }
    if (password.trim().length < 6) {
      return "Minimum 6 characters";
    }
    return null;
  }

  // Validate phone - matches Flutter validatePhone()
  // Optional field, but must be exactly 10 digits if provided (Algerian standard)
  validatePhone(phone) {
    if (!phone || phone.trim().length === 0) {
      return null; // Optional field
    }
    // Must be exactly 10 digits (matches Flutter regex: ^\d{10}$)
    const phoneRegex = /^\d{10}$/;
    if (!phoneRegex.test(phone.trim())) {
      return "Must be exactly 10 digits";
    }
    return null;
  }

  // Validate license number - matches Flutter validateLicenseNumber()
  // Optional field
  validateLicenseNumber(licenseNumber) {
    if (!licenseNumber || licenseNumber.trim().length === 0) {
      return null; // Optional field
    }
    if (licenseNumber.trim().length < 5) {
      return "Enter a valid license number";
    }
    return null;
  }

  // Validate all signup fields
  // Returns object with all validation errors or null if valid
  validateSignupData({
    first_name,
    last_name,
    email,
    password,
    phone,
    license_number,
  }) {
    const errors = {};

    const firstNameError = this.validateFirstName(first_name);
    if (firstNameError) errors.first_name = firstNameError;

    const lastNameError = this.validateLastName(last_name);
    if (lastNameError) errors.last_name = lastNameError;

    const emailError = this.validateEmail(email);
    if (emailError) errors.email = emailError;

    const passwordError = this.validatePassword(password);
    if (passwordError) errors.password = passwordError;

    const phoneError = this.validatePhone(phone);
    if (phoneError) errors.phone = phoneError;

    const licenseError = this.validateLicenseNumber(license_number);
    if (licenseError) errors.license_number = licenseError;

    return Object.keys(errors).length > 0 ? errors : null;
  }

  // ==========================================
  // BUSINESS LOGIC METHODS
  // ==========================================

  // Signup - Create new customer or agency account
  async signup({
    first_name,
    last_name,
    email,
    password,
    phone,
    license_number,
    role,
    agency_name,
    address,
  }) {
    // 1. Validate all input fields
    const validationErrors = this.validateSignupData({
      first_name,
      last_name,
      email,
      password,
      phone,
      license_number,
    });

    if (validationErrors) {
      const error = new Error("Validation failed");
      error.status = 400;
      error.errors = validationErrors;
      throw error;
    }

    // 2. Validate role
    const userRole = role || "customer"; // Default to customer if not provided
    if (!["customer", "agency"].includes(userRole)) {
      const error = new Error("Invalid role");
      error.status = 400;
      throw error;
    }

    // 3. Validate agency-specific fields if role is agency
    if (
      userRole === "agency" &&
      (!agency_name || agency_name.trim().length === 0)
    ) {
      const error = new Error("Agency name is required for agency accounts");
      error.status = 400;
      throw error;
    }

    // 4. Check if email already exists
    const emailExists = await userRepository.emailExists(email.trim());
    if (emailExists) {
      const error = new Error("Email already exists");
      error.status = 409; // Conflict
      throw error;
    }

    // 5. Hash the password securely (bcrypt with salt rounds 10)
    const password_hash = await bcrypt.hash(password.trim(), 10);

    // 6. Create user in database
    const user = await userRepository.createUser({
      first_name: first_name.trim(),
      last_name: last_name.trim(),
      email: email.trim(),
      password_hash,
      phone: phone?.trim() || null,
      license_number: license_number?.trim() || null,
      role: userRole,
    });

    // 7. If agency, create agency record
    let agency_id = null;
    if (userRole === "agency") {
      const pool = require("../../config/db");
      const agencyResult = await pool.query(
        `INSERT INTO agencies (user_id, name, address, phone, email)
         VALUES ($1, $2, $3, $4, $5)
         RETURNING id`,
        [
          user.id,
          agency_name.trim(),
          address?.trim() || null,
          phone?.trim() || null,
          email.trim(),
        ]
      );
      agency_id = agencyResult.rows[0].id;
    }

    // 8. Generate JWT token for immediate login
    const token = this.generateToken(user, agency_id);

    // 9. Return user data (without password) and token
    return {
      success: true,
      message: "User created successfully",
      userId: user.id,
      token,
      user: user.toJSON(),
    };
  }

  // Signin - Authenticate existing user
  async signin({ email, password, role }) {
    // 1. Validate email and password
    const emailError = this.validateEmail(email);
    if (emailError) {
      const error = new Error(emailError);
      error.status = 400;
      throw error;
    }

    const passwordError = this.validatePassword(password);
    if (passwordError) {
      const error = new Error(passwordError);
      error.status = 400;
      throw error;
    }

    // 2. Find user by email and role (if role is provided)
    let user;
    if (role) {
      // Validate role
      if (!["customer", "agency"].includes(role)) {
        const error = new Error("Invalid role");
        error.status = 400;
        throw error;
      }
      // Find user with specific role
      user = await userRepository.findByEmailAndRole(email.trim(), role);
    } else {
      // Find user without role filter (backward compatibility)
      user = await userRepository.findByEmail(email.trim());
    }

    if (!user) {
      const error = new Error("Invalid email or password");
      error.status = 401; // Unauthorized
      throw error;
    }

    // 3. Verify password
    const isPasswordValid = await bcrypt.compare(
      password.trim(),
      user.password_hash
    );
    if (!isPasswordValid) {
      const error = new Error("Invalid email or password");
      error.status = 401;
      throw error;
    }

    // 4. If user is an agency, fetch their agency_id
    let agency_id = null;
    if (user.role === "agency") {
      const pool = require("../../config/db");
      const agencyResult = await pool.query(
        "SELECT id FROM agencies WHERE user_id = $1",
        [user.id]
      );
      if (agencyResult.rows.length > 0) {
        agency_id = agencyResult.rows[0].id;
      }
    }

    // 5. Generate JWT token with agency_id if applicable
    const token = this.generateToken(user, agency_id);

    // 6. Return user data and token
    return {
      success: true,
      message: "Login successful",
      userId: user.id,
      token,
      user: user.toJSON(),
    };
  }

  // Generate JWT token
  // Token expires in 7 days (matches common practices)
  generateToken(user, agency_id = null) {
    const payload = user.toTokenPayload();

    // Add agency_id to payload if provided
    if (agency_id) {
      payload.agency_id = agency_id;
    }

    const secret =
      process.env.JWT_SECRET || "your-secret-key-change-in-production";
    const expiresIn = process.env.JWT_EXPIRES_IN || "7d";

    return jwt.sign(payload, secret, { expiresIn });
  }

  // Verify JWT token
  // Used by authentication middleware
  verifyToken(token) {
    const secret =
      process.env.JWT_SECRET || "your-secret-key-change-in-production";
    try {
      return jwt.verify(token, secret);
    } catch (error) {
      throw new Error("Invalid or expired token");
    }
  }

  // Get user by ID
  async getUserById(id) {
    const user = await userRepository.findById(id);
    if (!user) {
      const error = new Error("User not found");
      error.status = 404;
      throw error;
    }
    return user.toJSON();
  }

  // Check if email exists (for frontend validation)
  async checkEmailExists(email) {
    return await userRepository.emailExists(email);
  }

  // Change password - Update user's password after verifying current password
  async changePassword({ userId, currentPassword, newPassword }) {
    // 1. Validate current password
    if (!currentPassword || currentPassword.trim().length === 0) {
      const error = new Error("Current password is required");
      error.status = 400;
      throw error;
    }

    // 2. Validate new password (same rules as signup)
    const passwordError = this.validatePassword(newPassword);
    if (passwordError) {
      const error = new Error(passwordError);
      error.status = 400;
      throw error;
    }

    // 3. Get user from database
    const user = await userRepository.findById(userId);
    if (!user) {
      const error = new Error("User not found");
      error.status = 404;
      throw error;
    }

    // 4. Verify current password
    const isCurrentPasswordValid = await bcrypt.compare(
      currentPassword.trim(),
      user.password_hash
    );
    if (!isCurrentPasswordValid) {
      const error = new Error("Current password is incorrect");
      error.status = 401;
      throw error;
    }

    // 5. Hash new password
    const newPasswordHash = await bcrypt.hash(newPassword.trim(), 10);

    // 6. Update password in database
    await userRepository.updatePassword(userId, newPasswordHash);

    return true;
  }
}

module.exports = new UserService();
