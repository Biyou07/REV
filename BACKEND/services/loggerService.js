const pool = require("../config/db");

class LoggerService {
    async log({ userId, action, entityType, entityId, details }) {
        const query = `
      INSERT INTO logs (user_id, action, entity_type, entity_id, details)
      VALUES ($1, $2, $3, $4, $5)
      RETURNING *
    `;
        const values = [userId, action, entityType, entityId, details];

        try {
            const result = await pool.query(query, values);
            return result.rows[0];
        } catch (error) {
            console.error("LoggerService Error:", error);
            // We don't want log failures to crash the main request
            return null;
        }
    }
}

module.exports = new LoggerService();
