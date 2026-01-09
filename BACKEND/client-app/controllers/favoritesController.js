const favoritesRepository = require("../services/favoritesService");

// Favorites Controller - Request/Response Layer
class FavoritesController {
  // POST /api/client/favorites
  // Add a car to favorites
  async addFavorite(req, res, next) {
    try {
      const { car_id } = req.body;
      const userId = req.user.id; // From JWT token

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

      res.status(201).json({
        success: true,
        message: "Added to favorites",
        favorite,
      });
    } catch (error) {
      next(error);
    }
  }

  // DELETE /api/client/favorites/:carId
  // Remove a car from favorites
  async removeFavorite(req, res, next) {
    try {
      const { carId } = req.params;
      const userId = req.user.id;

      const removed = await favoritesRepository.removeFavorite({
        userId,
        carId: parseInt(carId),
      });

      if (!removed) {
        return res.status(404).json({
          success: false,
          message: "Favorite not found",
        });
      }

      res.status(200).json({
        success: true,
        message: "Removed from favorites",
      });
    } catch (error) {
      next(error);
    }
  }

  // GET /api/client/favorites
  // Get all favorites for current user
  async getFavorites(req, res, next) {
    try {
      const userId = req.user.id;

      const favorites = await favoritesRepository.getFavorites(userId);

      res.status(200).json({
        success: true,
        favorites,
      });
    } catch (error) {
      next(error);
    }
  }

  // GET /api/client/favorites/check/:carId
  // Check if a car is favorited
  async checkFavorite(req, res, next) {
    try {
      const { carId } = req.params;
      const userId = req.user.id;

      const isFavorite = await favoritesRepository.isFavorite({
        userId,
        carId: parseInt(carId),
      });

      res.status(200).json({
        success: true,
        isFavorite,
      });
    } catch (error) {
      next(error);
    }
  }
}

module.exports = new FavoritesController();
