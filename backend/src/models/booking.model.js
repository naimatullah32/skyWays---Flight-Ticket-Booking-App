const mongoose = require('mongoose');

const passengerSchema = new mongoose.Schema(
  {
    fullName: { type: String, required: true, trim: true },
    email: { type: String, required: true, lowercase: true, trim: true },
    phone: { type: String, required: true, trim: true },
    passportNumber: { type: String, required: true, uppercase: true, trim: true },
    seatNumber: { type: String, default: '' },
  },
  { _id: false }
);

const bookingSchema = new mongoose.Schema(
  {
    bookingId: { type: String, unique: true },
    userId: { type: mongoose.Schema.Types.ObjectId, ref: 'User', required: true },
    flightId: { type: mongoose.Schema.Types.ObjectId, ref: 'Flight', required: true },

    passengers: {
      type: [passengerSchema],
      validate: {
        validator: (v) => v.length > 0,
        message: 'At least one passenger is required',
      },
    },

    cabinClass: {
      type: String,
      enum: ['economy', 'premium_economy', 'business', 'first'],
      default: 'economy',
    },
    status: {
      type: String,
      enum: ['confirmed', 'pending', 'cancelled', 'completed'],
      default: 'confirmed',
    },

    basePrice: { type: Number, required: true },
    taxes: { type: Number, default: 0 },
    serviceFee: { type: Number, default: 0 },
    totalPrice: { type: Number, required: true },

    cancelledAt: { type: Date },
  },
  { timestamps: true }
);

// Booking ID auto-generate: SKY-A7X9K2
bookingSchema.pre('save', function () {
  if (!this.bookingId) {
    const rand = Math.random().toString(36).substring(2, 8).toUpperCase();
    this.bookingId = `SKY-${rand}`;
  }
});

module.exports = mongoose.model('Booking', bookingSchema);