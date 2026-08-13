const express = require('express');
const ctrl = require('../controllers/notification.controller');
const { protect } = require('../middleware/auth.middleware');

const router = express.Router();
router.use(protect);

router.delete('/clear-all', ctrl.deleteAllNotifications);   // /:id se pehle
router.delete('/:id', ctrl.deleteNotification);
router.get('/', ctrl.getNotifications);
router.put('/read-all', ctrl.markAllAsRead);
router.put('/:id/read', ctrl.markAsRead);
router.delete('/:id', ctrl.deleteNotification);

module.exports = router;