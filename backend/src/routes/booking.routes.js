const express = require('express');
const ctrl = require('../controllers/booking.controller');
const { protect } = require('../middleware/auth.middleware');

const router = express.Router();

router.use(protect); // saari booking routes protected

router.post('/quote', ctrl.getBookingQuote);
router.get('/stats', ctrl.getBookingStats);
router.post('/', ctrl.createBooking);
router.get('/', ctrl.getMyBookings);
router.get('/:id', ctrl.getBookingById);
router.put('/:id/cancel', ctrl.cancelBooking);

module.exports = router;