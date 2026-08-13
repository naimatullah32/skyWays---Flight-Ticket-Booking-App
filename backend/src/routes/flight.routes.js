const express = require('express');
const ctrl = require('../controllers/flight.controller');

const router = express.Router();

// Order matters: specific routes before /:id
router.get('/popular', ctrl.getPopularDestinations);
router.get('/recommended', ctrl.getRecommendedFlights); 
router.get('/filter-meta', ctrl.getFilterMeta);
router.get('/airports', ctrl.getAirports);
router.get('/search', ctrl.searchFlights);
router.get('/:id', ctrl.getFlightById);
router.get('/', ctrl.getFlights);

module.exports = router;