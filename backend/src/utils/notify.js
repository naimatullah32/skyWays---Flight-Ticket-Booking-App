const Notification = require('../models/notification.model');

/**
 * Notification banata hai. Fail ho to app na ruke — sirf log ho.
 */
const notify = async ({ userId, title, message, type = 'general' }) => {
  try {
    await Notification.create({ userId, title, message, type });
  } catch (err) {
    console.error('⚠️ Notification failed:', err.message);
  }
};

module.exports = notify;