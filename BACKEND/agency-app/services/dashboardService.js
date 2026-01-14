const pool = require("../../config/db");

class DashboardService {
    async getDashboardStats(agencyId) {
        try {
            // 1. CARS STATS
            const carsQuery = `
        SELECT 
          COUNT(*) as total_cars,
          COUNT(CASE WHEN availability_status = 'available' THEN 1 END) as available_cars,
          COUNT(CASE WHEN availability_status = 'rented' THEN 1 END) as rented_cars,
          COUNT(CASE WHEN availability_status = 'reserved' THEN 1 END) as reserved_cars,
          COALESCE(AVG(average_rating), 0) as avg_car_rating
        FROM cars
        WHERE agency_id = $1
      `;

            // 2. RENTALS STATS
            // We join rentals with cars to filter by agency_id
            const rentalsQuery = `
        SELECT 
          COUNT(CASE WHEN r.status = 'pending_approval' THEN 1 END) as pending_rentals,
          COUNT(CASE WHEN r.status = 'rented' THEN 1 END) as active_rentals,
          COUNT(CASE WHEN r.status = 'overdue' THEN 1 END) as overdue_rentals,
          COALESCE(SUM(CASE WHEN r.status IN ('completed', 'rented') THEN r.total_price ELSE 0 END), 0) as total_revenue
        FROM rentals r
        JOIN cars c ON r.car_id = c.id
        WHERE c.agency_id = $1
      `;

            // 3. REVIEWS & AGENCY RATING
            const agencyQuery = `
        SELECT 
          reviews_count as total_reviews,
          average_rating as agency_rating
        FROM agencies
        WHERE id = $1
      `;

            // 4. RECENT ACTIVITY LOGS
            const logsQuery = `
        SELECT 
          l.id,
          l.action,
          l.details,
          l.created_at,
          u.first_name,
          u.last_name,
          c.brand,
          c.model,
          r.status as rental_status
        FROM logs l
        JOIN users u ON l.user_id = u.id
        LEFT JOIN rentals r ON l.entity_id = r.id AND l.entity_type = 'rental'
        LEFT JOIN cars c ON (l.entity_id = c.id AND l.entity_type = 'car') OR (r.car_id = c.id)
        WHERE (c.agency_id = $1)
        ORDER BY l.created_at DESC
        LIMIT 10
      `;

            // Execute queries in parallel
            const [carsResult, rentalsResult, agencyResult, logsResult] = await Promise.all([
                pool.query(carsQuery, [agencyId]),
                pool.query(rentalsQuery, [agencyId]),
                pool.query(agencyQuery, [agencyId]),
                pool.query(logsQuery, [agencyId]),
            ]);

            const carsStats = carsResult.rows[0];
            const rentalsStats = rentalsResult.rows[0];
            const agencyStats = agencyResult.rows[0];
            const activities = logsResult.rows.map(log => ({
                id: log.id,
                action: log.action,
                details: log.details,
                timestamp: log.created_at,
                user: `${log.first_name} ${log.last_name}`,
                car: log.brand ? `${log.brand} ${log.model}` : null,
                status: log.rental_status
            }));

            return {
                cars: {
                    total: parseInt(carsStats.total_cars),
                    available: parseInt(carsStats.available_cars),
                    rented: parseInt(carsStats.rented_cars),
                    reserved: parseInt(carsStats.reserved_cars),
                },
                rentals: {
                    pending: parseInt(rentalsStats.pending_rentals),
                    active: parseInt(rentalsStats.active_rentals),
                    overdue: parseInt(rentalsStats.overdue_rentals),
                    revenue: parseFloat(rentalsStats.total_revenue),
                },
                reviews: {
                    count: parseInt(agencyStats.total_reviews),
                    rating: parseFloat(agencyStats.agency_rating),
                },
                activities: activities
            };

        } catch (error) {
            console.error("Error fetching dashboard stats:", error);
            throw error;
        }
    }
}

module.exports = new DashboardService();
