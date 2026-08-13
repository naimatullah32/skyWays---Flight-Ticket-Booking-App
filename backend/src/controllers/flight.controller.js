const Flight = require('../models/flight.model');
const ApiError = require('../utils/apiError');
const asyncHandler = require('../utils/asyncHandler');
const { sendSuccess } = require('../utils/apiResponse');

// @route GET /api/flights?limit=10
const getFlights = asyncHandler(async (req, res) => {
  const limit = Number(req.query.limit) || 20;
  const flights = await Flight.find({ departureTime: { $gte: new Date() } })
    .sort({ price: 1 })
    .limit(limit);

  sendSuccess(res, 200, 'Flights fetched', { flights, count: flights.length });
});

// @route GET /api/flights/popular
const getPopularDestinations = asyncHandler(async (req, res) => {
  const destinations = await Flight.aggregate([
    {
      $group: {
        _id: '$arrival.code',
        city: { $first: '$arrival.city' },
        country: { $first: '$arrival.country' },
        airportName: { $first: '$arrival.airportName' },
        minPrice: { $min: '$price' },
        flightCount: { $sum: 1 },
      },
    },
    { $sort: { flightCount: -1 } },
    { $limit: 6 },
    {
      $project: {
        _id: 0, code: '$_id', city: 1, country: 1,
        airportName: 1, minPrice: 1, flightCount: 1,
      },
    },
  ]);

  sendSuccess(res, 200, 'Popular destinations fetched', { destinations });
});

// @route GET /api/flights/search
// @route GET /api/flights/search
const searchFlights = asyncHandler(async (req, res) => {
  const {
    from, to, date, cabinClass, passengers = 1,
    minPrice, maxPrice, airlines, stops, maxDuration, departureSlot,
    sortBy, page = 1, limit = 20,
  } = req.query;

  if (!from || !to) {
    throw ApiError.badRequest('Departure and arrival airports are required');
  }
  if (from.toUpperCase() === to.toUpperCase()) {
    throw ApiError.badRequest('Departure and arrival cannot be the same');
  }

  const query = {
    'departure.code': from.toUpperCase(),
    'arrival.code': to.toUpperCase(),
    seatsAvailable: { $gte: Number(passengers) },
  };

  // ---------- Date range ----------
  if (date) {
    const start = new Date(date);
    start.setHours(0, 0, 0, 0);
    const end = new Date(date);
    end.setHours(23, 59, 59, 999);
    query.departureTime = { $gte: start, $lte: end };
  } else {
    query.departureTime = { $gte: new Date() };
  }

  if (cabinClass) query.cabinClass = cabinClass;

  // ---------- Price ----------
  if (minPrice || maxPrice) {
    query.price = {};
    if (minPrice) query.price.$gte = Number(minPrice);
    if (maxPrice) query.price.$lte = Number(maxPrice);
  }

  // ---------- Airlines: airlines=PK,EK ----------
  if (airlines) {
    query.airlineCode = {
      $in: airlines.split(',').map((a) => a.trim().toUpperCase()),
    };
  }

  // ---------- Stops ----------
  if (stops !== undefined && stops !== '') {
    query.stops = Number(stops) === 0 ? 0 : { $gte: Number(stops) };
  }

  // ---------- Max duration (minutes) ----------
  if (maxDuration) {
    query.duration = { $lte: Number(maxDuration) };
  }

  // ---------- Departure slot ----------
  if (departureSlot) {
    const ranges = {
      morning: [5, 12],
      afternoon: [12, 17],
      evening: [17, 21],
    };

    if (departureSlot === 'night') {
      // 21:00 - 04:59
      query.$expr = {
        $let: {
          vars: { h: { $hour: '$departureTime' } },
          in: { $or: [{ $gte: ['$$h', 21] }, { $lt: ['$$h', 5] }] },
        },
      };
    } else if (ranges[departureSlot]) {
      const [startHour, endHour] = ranges[departureSlot];
      query.$expr = {
        $let: {
          vars: { h: { $hour: '$departureTime' } },
          in: {
            $and: [
              { $gte: ['$$h', startHour] },
              { $lt: ['$$h', endHour] },
            ],
          },
        },
      };
    }
  }

  // ---------- Sorting ----------
  const sortMap = {
    price_asc: { price: 1 },
    price_desc: { price: -1 },
    duration_asc: { duration: 1 },
    departure_asc: { departureTime: 1 },
  };
  const sort = sortMap[sortBy] || { price: 1 };

  // ---------- Pagination ----------
  const pageNum = Math.max(1, Number(page));
  const limitNum = Math.min(50, Math.max(1, Number(limit)));
  const skip = (pageNum - 1) * limitNum;

  const [flights, total] = await Promise.all([
    Flight.find(query).sort(sort).skip(skip).limit(limitNum),
    Flight.countDocuments(query),
  ]);

  sendSuccess(res, 200, flights.length ? 'Flights found' : 'No flights found', {
    flights,
    total,
    page: pageNum,
    totalPages: Math.ceil(total / limitNum) || 1,
  });
});

// @route GET /api/flights/airports
const getAirports = asyncHandler(async (req, res) => {
  const airports = await Flight.aggregate([
    {
      $project: {
        both: [
          { code: '$departure.code', city: '$departure.city', country: '$departure.country', airportName: '$departure.airportName' },
          { code: '$arrival.code', city: '$arrival.city', country: '$arrival.country', airportName: '$arrival.airportName' },
        ],
      },
    },
    { $unwind: '$both' },
    { $group: { _id: '$both.code', doc: { $first: '$both' } } },
    { $replaceRoot: { newRoot: '$doc' } },
    { $sort: { city: 1 } },
  ]);

  sendSuccess(res, 200, 'Airports fetched', { airports });
});

// @route GET /api/flights/:id
const getFlightById = asyncHandler(async (req, res) => {
  const flight = await Flight.findById(req.params.id);
  if (!flight) throw ApiError.notFound('Flight not found');

  sendSuccess(res, 200, 'Flight details fetched', { flight });
});

// @route GET /api/flights/recommended
const getRecommendedFlights = asyncHandler(async (req, res) => {
  const limit = Number(req.query.limit) || 6;

  // Aane wale 7 din ki sab se sasti flights, har route se ek
  const weekLater = new Date();
  weekLater.setDate(weekLater.getDate() + 7);

  const flights = await Flight.aggregate([
    {
      $match: {
        departureTime: { $gte: new Date(), $lte: weekLater },
        seatsAvailable: { $gt: 0 },
      },
    },
    { $sort: { price: 1 } },
    {
      $group: {
        _id: { from: '$departure.code', to: '$arrival.code' },
        flight: { $first: '$$ROOT' },
      },
    },
    { $replaceRoot: { newRoot: '$flight' } },
    { $sort: { price: 1 } },
    { $limit: limit },
  ]);

  sendSuccess(res, 200, 'Recommended flights fetched', { flights });
});

// @route GET /api/flights/filter-meta?from=ISB&to=DXB&date=2026-08-10
const getFilterMeta = asyncHandler(async (req, res) => {
  const { from, to, date } = req.query;

  if (!from || !to) {
    throw ApiError.badRequest('Departure and arrival airports are required');
  }

  const match = {
    'departure.code': from.toUpperCase(),
    'arrival.code': to.toUpperCase(),
  };

  if (date) {
    const start = new Date(date);
    start.setHours(0, 0, 0, 0);
    const end = new Date(date);
    end.setHours(23, 59, 59, 999);
    match.departureTime = { $gte: start, $lte: end };
  } else {
    match.departureTime = { $gte: new Date() };
  }

  const [meta] = await Flight.aggregate([
    { $match: match },
    {
      $group: {
        _id: null,
        minPrice: { $min: '$price' },
        maxPrice: { $max: '$price' },
        minDuration: { $min: '$duration' },
        maxDuration: { $max: '$duration' },
        airlines: { $addToSet: { name: '$airline', code: '$airlineCode' } },
        maxStops: { $max: '$stops' },
        total: { $sum: 1 },
      },
    },
    { $project: { _id: 0 } },
  ]);

  sendSuccess(res, 200, 'Filter metadata fetched', {
    meta: meta || {
      minPrice: 0,
      maxPrice: 0,
      minDuration: 0,
      maxDuration: 0,
      airlines: [],
      maxStops: 0,
      total: 0,
    },
  });
});

module.exports = {
  getFlights, getPopularDestinations, searchFlights, getAirports, getFlightById, getRecommendedFlights,
  getFilterMeta
};