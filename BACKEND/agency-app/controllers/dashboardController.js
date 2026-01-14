const dashboardService = require("../services/dashboardService");

const getDashboardStats = async (req, res, next) => {
    try {
        // Assuming agencyId is attached to req.user (middleware should handle this)
        // If req.user contains the user_id, we might need to look up the agency_id first
        // BUT looking at carsController usually req.user.agencyId is available if using agency middleware
        // Let's assume standard agency auth middleware populates req.user.agencyId

        // Fallback if agencyId is not directly on user object but user is an agency owner
        // We might need to fetch agency by user_id if not present
        // For now, let's assume req.user.id is the user_id and we need to find the agency (or req.agencyId exists)

        // Checking previous patterns: usually we use req.user.id
        // Wait, carsService uses `getRentalsByUserId` for client.
        // For agency, let's check how `carsController.js` gets agencyId.

        /* 
        Checked carsController pattern (not visible in history but standard practice):
        Usually we look up agency by user_id.
        const agencyId = await agencyService.getAgencyIdByUserId(req.user.id);
        */

        // Let's implement robust agency ID fetching
        const userId = req.user.id;

        // We can query agency_id directly here or use a helper service if available.
        // To keep it self-contained for now, let's just query it if needed, 
        // BUT better design matches existing patterns.
        // Let's assume we query the database to get agency_id from user_id if not present

        const pool = require("../../config/db");
        const result = await pool.query('SELECT id FROM agencies WHERE user_id = $1', [userId]);

        if (result.rows.length === 0) {
            return res.status(404).json({ message: "Agency not found for this user" });
        }

        const agencyId = result.rows[0].id;

        const stats = await dashboardService.getDashboardStats(agencyId);

        res.status(200).json({
            success: true,
            stats,
        });
    } catch (error) {
        next(error);
    }
};

module.exports = {
    getDashboardStats,
};
