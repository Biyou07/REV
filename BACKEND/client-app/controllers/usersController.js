const authService = require("../services/authService");

// User Controller - Request/Response Layer
// Handles HTTP requests and sends responses
class UsersController {
  // POST /api/client/users/register
  // Signup endpoint - Create new customer or agency account
  async register(req, res, next) {
    try {
      const {
        first_name,
        last_name,
        email,
        password,
        phone,
        license_number,
        role,
        agency_name,
        address,
      } = req.body;

      // Call service to handle business logic
      const result = await authService.signup({
        first_name,
        last_name,
        email,
        password,
        phone,
        license_number,
        role,
        agency_name,
        address,
      });

      // Send success response (201 Created)
      res.status(201).json(result);
    } catch (error) {
      // Pass error to error handling middleware
      next(error);
    }
  }

  // POST /api/client/users/login
  // Signin endpoint - Authenticate user
  async login(req, res, next) {
    try {
      const { email, password } = req.body;

      // Call service to handle authentication
      const result = await authService.signin({ email, password });

      // Send success response (200 OK)
      res.status(200).json(result);
    } catch (error) {
      // Pass error to error handling middleware
      next(error);
    }
  }

  // GET /api/client/users/email-exists?email=user@example.com
  // Check if email exists (for frontend validation)
  async checkEmailExists(req, res, next) {
    try {
      const { email } = req.query;

      if (!email) {
        return res.status(400).json({
          success: false,
          message: "Email parameter is required",
        });
      }

      const exists = await authService.checkEmailExists(email);

      res.status(200).json({
        exists,
      });
    } catch (error) {
      next(error);
    }
  }

  // GET /api/client/users/:id
  // Get user profile by ID
  async getUserById(req, res, next) {
    try {
      const { id } = req.params;

      const user = await authService.getUserById(id);

      res.status(200).json(user);
    } catch (error) {
      next(error);
    }
  }

  // PUT /api/client/users/:id
  // Update user profile
  async updateUser(req, res, next) {
    try {
      const { id } = req.params;
      const { first_name, last_name, phone, license_number } = req.body;

      console.log("📝 UPDATE: User profile update requested");
      console.log("👤 User ID:", id);
      console.log("📦 Data:", { first_name, last_name, phone, license_number });

      // Verify the user is updating their own profile
      if (req.user.id !== id) {
        return res.status(403).json({
          success: false,
          message: "Unauthorized to update this profile",
        });
      }

      // Get userRepository from authService
      const userRepository = require("../services/usersService");

      // Update user profile
      const updatedUser = await userRepository.updateUser(id, {
        first_name,
        last_name,
        phone,
        license_number,
      });

      if (!updatedUser) {
        return res.status(404).json({
          success: false,
          message: "User not found",
        });
      }

      console.log("✅ UPDATE: Profile updated successfully");

      res.status(200).json({
        success: true,
        message: "Profile updated successfully",
        data: {
          id: updatedUser.id,
          first_name: updatedUser.first_name,
          last_name: updatedUser.last_name,
          email: updatedUser.email,
          phone: updatedUser.phone,
          license_number: updatedUser.license_number,
          role: updatedUser.role,
        },
      });
    } catch (error) {
      console.error("❌ UPDATE ERROR:", error.message);
      next(error);
    }
  }

  // PUT /api/client/users/:id/password
  // Change user password
  async changePassword(req, res, next) {
    try {
      const { id } = req.params;
      const { currentPassword, newPassword } = req.body;

      // Call service to handle password change logic
      await authService.changePassword({
        userId: id,
        currentPassword,
        newPassword,
      });

      // Send success response
      res.status(200).json({
        success: true,
        message: "Password changed successfully",
      });
    } catch (error) {
      // Pass error to error handling middleware
      next(error);
    }
  }
}

module.exports = new UsersController();
