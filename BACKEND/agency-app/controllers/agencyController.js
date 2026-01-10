// Agency app - Agency profile controller
const agencyService = require("../services/agencyService");

/**
 * Get current agency profile
 * GET /api/agency/profile
 */
const getProfile = async (req, res) => {
  try {
    console.log("📋 PROFILE: GET Profile");
    console.log("👤 User ID:", req.user.id);

    const profile = await agencyService.getAgencyProfile(req.user.id);

    console.log("✅ PROFILE: Retrieved successfully");

    res.json({
      success: true,
      profile: {
        id: profile.user_id,
        first_name: profile.first_name,
        last_name: profile.last_name,
        email: profile.user_email,
        phone: profile.user_phone,
        agency_id: profile.agency_id,
        agency_name: profile.agency_name,
        address: profile.address,
        agency_phone: profile.agency_phone,
        agency_email: profile.agency_email,
        average_rating: parseFloat(profile.average_rating) || 0,
        reviews_count: profile.reviews_count || 0,
        created_at: profile.created_at,
        updated_at: profile.updated_at,
      },
    });
  } catch (error) {
    console.error("❌ PROFILE ERROR:", error.message);
    res.status(500).json({
      success: false,
      message: "Failed to retrieve profile",
      error: error.message,
    });
  }
};

/**
 * Update agency profile
 * PUT /api/agency/profile
 */
const updateProfile = async (req, res) => {
  try {
    console.log("📝 PROFILE: UPDATE Profile");
    console.log("👤 User ID:", req.user.id);
    console.log("📦 Data:", req.body);

    const { first_name, last_name, email, phone, agency_name, address } =
      req.body;

    const updatedProfile = await agencyService.updateAgencyProfile(
      req.user.id,
      {
        first_name,
        last_name,
        email,
        phone,
        agency_name,
        address,
      }
    );

    console.log("✅ PROFILE: Updated successfully");

    res.json({
      success: true,
      message: "Profile updated successfully",
      profile: {
        id: updatedProfile.user_id,
        first_name: updatedProfile.first_name,
        last_name: updatedProfile.last_name,
        email: updatedProfile.user_email,
        phone: updatedProfile.user_phone,
        agency_id: updatedProfile.agency_id,
        agency_name: updatedProfile.agency_name,
        address: updatedProfile.address,
        agency_phone: updatedProfile.agency_phone,
        agency_email: updatedProfile.agency_email,
        average_rating: parseFloat(updatedProfile.average_rating) || 0,
        reviews_count: updatedProfile.reviews_count || 0,
      },
    });
  } catch (error) {
    console.error("❌ PROFILE UPDATE ERROR:", error.message);
    res.status(500).json({
      success: false,
      message: "Failed to update profile",
      error: error.message,
    });
  }
};

/**
 * Change password
 * POST /api/agency/profile/change-password
 */
const changePassword = async (req, res) => {
  try {
    console.log("🔒 PROFILE: CHANGE Password");
    console.log("👤 User ID:", req.user.id);

    const { current_password, new_password } = req.body;

    if (!current_password || !new_password) {
      return res.status(400).json({
        success: false,
        message: "Current password and new password are required",
      });
    }

    if (new_password.length < 6) {
      return res.status(400).json({
        success: false,
        message: "New password must be at least 6 characters long",
      });
    }

    await agencyService.changePassword(
      req.user.id,
      current_password,
      new_password
    );

    console.log("✅ PROFILE: Password changed successfully");

    res.json({
      success: true,
      message: "Password changed successfully",
    });
  } catch (error) {
    console.error("❌ PASSWORD CHANGE ERROR:", error.message);

    if (error.message === "Current password is incorrect") {
      return res.status(400).json({
        success: false,
        message: error.message,
      });
    }

    res.status(500).json({
      success: false,
      message: "Failed to change password",
      error: error.message,
    });
  }
};

module.exports = {
  getProfile,
  updateProfile,
  changePassword,
};
