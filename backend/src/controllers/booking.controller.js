const Booking = require('../models/booking.model');
const Flight = require('../models/flight.model');
const Notification = require('../models/notification.model');
const ApiError = require('../utils/apiError');
const asyncHandler = require('../utils/asyncHandler');
const { sendSuccess } = require('../utils/apiResponse');
const notify = require('../utils/notify');


const TAX_RATE = 0.12;

// @route POST /api/bookings
const createBooking = asyncHandler(async (req, res) => {
  const { flightId, passengers, cabinClass } = req.body;

  if (!Array.isArray(passengers) || passengers.length === 0) {
    throw ApiError.badRequest('At least one passenger is required');
  }

  for (const p of passengers) {
    if (!p.fullName?.trim() || !p.email?.trim() ||
        !p.phone?.trim() || !p.passportNumber?.trim()) {
      throw ApiError.badRequest('All passenger fields are required');
    }
  }

  // 👇 flight YAHAN declare hota hai — is se pehle kahin use na ho
  const flight = await Flight.findById(flightId);
  if (!flight) throw ApiError.notFound('Flight not found');

  if (flight.seatsAvailable < passengers.length) {
    throw ApiError.badRequest(
      `Only ${flight.seatsAvailable} seat(s) left on this flight`
    );
  }
  if (flight.departureTime < new Date()) {
    throw ApiError.badRequest('This flight has already departed');
  }

  const basePrice = flight.price * passengers.length;
  const taxes = Math.round(basePrice * TAX_RATE);
  const serviceFee = passengers.length * 5;

  const booking = await Booking.create({
    userId: req.user._id,
    flightId: flight._id,
    passengers,
    cabinClass: cabinClass || flight.cabinClass,
    basePrice,
    taxes,
    serviceFee,
    totalPrice: basePrice + taxes + serviceFee,
    status: 'confirmed',
  });

  flight.seatsAvailable -= passengers.length;
  await flight.save();

  await notify({
    userId: req.user._id,
    title: 'Booking Confirmed ✅',
    message: `Your flight ${flight.flightNumber} from ${flight.departure.city} to ${flight.arrival.city} is confirmed. Booking ID: ${booking.bookingId}`,
    type: 'booking',
  });

  const populated = await booking.populate('flightId');
  sendSuccess(res, 201, 'Booking confirmed successfully', { booking: populated });
});

// @route GET /api/bookings?status=confirmed
const getMyBookings = asyncHandler(async (req, res) => {
  const filter = { userId: req.user._id };
  if (req.query.status) filter.status = req.query.status;

  const bookings = await Booking.find(filter)
    .populate('flightId')
    .sort({ createdAt: -1 });

  sendSuccess(res, 200, 'Bookings fetched', { bookings, count: bookings.length });
});

// @route GET /api/bookings/:id
const getBookingById = asyncHandler(async (req, res) => {
  const booking = await Booking.findById(req.params.id).populate('flightId');
  if (!booking) throw ApiError.notFound('Booking not found');

  if (booking.userId.toString() !== req.user._id.toString()) {
    throw ApiError.forbidden('You cannot access this booking');
  }

  sendSuccess(res, 200, 'Booking details fetched', { booking });
});

// @route PUT /api/bookings/:id/cancel
const cancelBooking = asyncHandler(async (req, res) => {

  
  const booking = await Booking.findById(req.params.id).populate('flightId');
  if (!booking) throw ApiError.notFound('Booking not found');

  if (booking.userId.toString() !== req.user._id.toString()) {
    throw ApiError.forbidden('You cannot cancel this booking');
  }
  if (booking.status === 'cancelled') {
    throw ApiError.badRequest('This booking is already cancelled');
  }

  // 24 hour rule
  const hoursLeft = (new Date(booking.flightId.departureTime) - Date.now()) / 36e5;
  if (hoursLeft < 24) {
    throw ApiError.badRequest('Cancellation is not allowed within 24 hours of departure');
  }

  booking.status = 'cancelled';
  booking.cancelledAt = new Date();
  await booking.save();

  // Seats wapas
  await Flight.findByIdAndUpdate(booking.flightId._id, {
    $inc: { seatsAvailable: booking.passengers.length },
  });

  await Notification.create({
    userId: req.user._id,
    title: 'Booking Cancelled',
    message: `Booking ${booking.bookingId} has been cancelled. Refund will be processed in 5-7 business days.`,
    type: 'booking',
  });

  sendSuccess(res, 200, 'Booking cancelled successfully', { booking });
});

// @route GET /api/bookings/stats
const getBookingStats = asyncHandler(async (req, res) => {
  const userId = req.user._id;
  const now = new Date();

  const [stats] = await Booking.aggregate([
    { $match: { userId } },
    {
      $lookup: {
        from: 'flights',
        localField: 'flightId',
        foreignField: '_id',
        as: 'flight',
      },
    },
    { $unwind: '$flight' },
    {
      $group: {
        _id: null,
        totalBookings: { $sum: 1 },
        totalSpent: {
          $sum: {
            $cond: [{ $ne: ['$status', 'cancelled'] }, '$totalPrice', 0],
          },
        },
        upcoming: {
          $sum: {
            $cond: [
              {
                $and: [
                  { $ne: ['$status', 'cancelled'] },
                  { $gt: ['$flight.departureTime', now] },
                ],
              },
              1,
              0,
            ],
          },
        },
        countries: { $addToSet: '$flight.arrival.country' },
      },
    },
    {
      $project: {
        _id: 0,
        totalBookings: 1,
        totalSpent: 1,
        upcoming: 1,
        countriesVisited: { $size: '$countries' },
      },
    },
  ]);

  sendSuccess(res, 200, 'Stats fetched', {
    stats: stats || {
      totalBookings: 0,
      totalSpent: 0,
      upcoming: 0,
      countriesVisited: 0,
    },
  });
});

// @route POST /api/bookings/quote
const getBookingQuote = asyncHandler(async (req, res) => {
  const { flightId, passengerCount = 1 } = req.body;

  const flight = await Flight.findById(flightId);
  if (!flight) throw ApiError.notFound('Flight not found');

  const count = Number(passengerCount);
  if (count < 1 || count > 9) {
    throw ApiError.badRequest('Passenger count must be between 1 and 9');
  }
  if (flight.seatsAvailable < count) {
    throw ApiError.badRequest(
      `Only ${flight.seatsAvailable} seat(s) left on this flight`
    );
  }

  const basePrice = flight.price * count;
  const taxes = Math.round(basePrice * TAX_RATE);
  const serviceFee = count * 5;

  sendSuccess(res, 200, 'Quote generated', {
    quote: {
      pricePerPassenger: flight.price,
      passengerCount: count,
      basePrice,
      taxes,
      serviceFee,
      totalPrice: basePrice + taxes + serviceFee,
      currency: 'USD',
      seatsAvailable: flight.seatsAvailable,
    },
  });
});

module.exports = { createBooking, getMyBookings, getBookingById, cancelBooking,getBookingQuote, getBookingStats  };