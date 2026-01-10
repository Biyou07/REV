const favoritesRepository = require("../services/favoritesService");

// Favorites Controller - Request/Response Layer
class FavoritesController {
  // POST /api/client/favorites
  // Add a car to favorites
  async addFavorite(req, res, next) {
    try {
      const { car_id } = req.body;
      const userId = req.user.id; // From JWT token

      console.log(`💚 ADD FAVORITE - userId: ${userId}, carId: ${car_id}`);

      if (!car_id) {
        return res.status(400).json({
          success: false,
          message: "car_id is required",
        });
      }

      const favorite = await favoritesRepository.addFavorite({
        userId,
        carId: car_id,
      });

      console.log(`✅ FAVORITE ADDED:`, favorite);

      res.status(201).json({
        success: true,
        message: "Added to favorites",
        favorite,
      });
    } catch (error) {
      console.error("❌ ERROR adding favorite:", error);
      next(error);
    }
  }

  // DELETE /api/client/favorites/:carId
  // Remove a car from favorites
  async removeFavorite(req, res, next) {
    try {
      const { carId } = req.params;
      const userId = req.user.id;

      console.log(`🗑️  REMOVE FAVORITE - userId: ${userId}, carId: ${carId}`);

      const removed = await favoritesRepository.removeFavorite({
        userId,
        carId,
      });

      if (!removed) {
        console.log("⚠️ FAVORITE NOT FOUND");
        return res.status(404).json({
          success: false,
          message: "Favorite not found",
        });
      }

      console.log(`✅ FAVORITE REMOVED:`, removed);

      res.status(200).json({
        success: true,
        message: "Removed from favorites",
      });
    } catch (error) {
      console.error("❌ ERROR removing favorite:", error);
      next(error);
    }
  }

  // GET /api/client/favorites
  // Get all favorites for current user
  async getFavorites(req, res, next) {
    try {
      const userId = req.user.id;

      console.log(`📋 GET FAVORITES - userId: ${userId}`);

      const favorites = await favoritesRepository.getFavorites(userId);

      console.log(`✅ FOUND ${favorites.length} FAVORITES`);

      res.status(200).json({
        success: true,
        favorites,
      });
    } catch (error) {
      console.error("❌ ERROR getting favorites:", error);
      next(error);
    }
  }

  // GET /api/client/favorites/check/:carId
  // Check if a car is favorited
  async checkFavorite(req, res, next) {
    try {
      const { carId } = req.params;
      const userId = req.user.id;

      console.log(`🔍 CHECK FAVORITE - userId: ${userId}, carId: ${carId}`);

      const isFavorite = await favoritesRepository.isFavorite({
        userId,
        carId,
      });

      console.log(`✅ IS FAVORITE: ${isFavorite}`);

      res.status(200).json({
        success: true,
        isFavorite,
      });
    } catch (error) {
      console.error("❌ ERROR checking favorite:", error);
      next(error);
    }
  }
}

module.exports = new FavoritesController();
