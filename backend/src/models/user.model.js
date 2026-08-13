const mongoose = require('mongoose');
const bcrypt = require('bcryptjs');

const userSchema = new mongoose.Schema(
  {
    name: {
      type: String,
      required: [true, 'Name is required'],
      trim: true,
      minlength: [3, 'Name must be at least 3 characters'],
    },
    email: {
      type: String,
      required: [true, 'Email is required'],
      unique: true,
      lowercase: true,
      trim: true,
    },
    password: {
      type: String,
      required: [true, 'Password is required'],
      minlength: [8, 'Password must be at least 8 characters'],
      select: false, // by default query me nahi aayega
    },
    phone: {
      type: String,
      required: [true, 'Phone is required'],
      trim: true,
    },
    profileImage: { type: String, default: '' },
    resetOtp: { type: String, select: false },
    resetOtpExpiry: { type: Date, select: false },
  },
  { timestamps: true }
);

// Password hash — save se pehle
// Password hash — save se pehle
userSchema.pre('save', async function () {
  if (!this.isModified('password')) return;

  const salt = await bcrypt.genSalt(10);
  this.password = await bcrypt.hash(this.password, salt);
});

userSchema.methods.matchPassword = async function (entered) {
  return bcrypt.compare(entered, this.password);
};

// JSON me password kabhi na jaye
userSchema.methods.toJSON = function () {
  const obj = this.toObject();
  delete obj.password;
  delete obj.resetOtp;
  delete obj.resetOtpExpiry;
  delete obj.__v;
  return obj;
};

module.exports = mongoose.model('User', userSchema);