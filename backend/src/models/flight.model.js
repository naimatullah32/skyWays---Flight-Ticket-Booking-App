const mongoose = require('mongoose');

const airportSchema = new mongoose.Schema(
  {
    code: { type: String, required: true, uppercase: true }, // ISB
    city: { type: String, required: true },                  // Islamabad
    country: { type: String, required: true },
    airportName: { type: String, required: true },
    terminal: { type: String, default: 'T1' },
  },
  { _id: false }
);

const flightSchema = new mongoose.Schema(
  {
    airline: { type: String, required: true, trim: true },
    airlineCode: { type: String, required: true, uppercase: true },
    airlineLogo: { type: String, default: '' },
    flightNumber: { type: String, required: true, uppercase: true },

    departure: { type: airportSchema, required: true },
    arrival: { type: airportSchema, required: true },

    departureTime: { type: Date, required: true },
    arrivalTime: { type: Date, required: true },
    duration: { type: Number, required: true }, // minutes

    stops: { type: Number, default: 0, min: 0 },
    stopDetails: [{ code: String, city: String, layoverMinutes: Number }],

    price: { type: Number, required: true, min: 0 },
    cabinClass: {
      type: String,
      enum: ['economy', 'premium_economy', 'business', 'first'],
      default: 'economy',
    },
    seatsAvailable: { type: Number, default: 60, min: 0 },

    baggage: {
      cabin: { type: String, default: '7 kg' },
      checkIn: { type: String, default: '20 kg' },
    },
    refundable: { type: Boolean, default: false },
    cancellationPolicy: {
      type: String,
      default: 'Cancellation allowed up to 24 hours before departure with fee.',
    },
    aircraft: { type: String, default: 'Boeing 737-800' },
  },
  { timestamps: true }
);

// Search fast karne ke liye indexes
flightSchema.index({ 'departure.code': 1, 'arrival.code': 1, departureTime: 1 });
flightSchema.index({ price: 1 });

module.exports = mongoose.model('Flight', flightSchema);