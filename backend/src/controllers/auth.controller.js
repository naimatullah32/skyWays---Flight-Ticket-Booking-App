const User = require('../models/user.model');
const Notification = require('../models/notification.model');
const ApiError = require('../utils/apiError');
const asyncHandler = require('../utils/asyncHandler');
const generateToken = require('../utils/generateToken');
const { sendSuccess } = require('../utils/apiResponse');
const notify = require('../utils/notify');

// @route POST /api/auth/register
const register = asyncHandler(async (req, res) => {
  const { name, email, phone, password } = req.body;

  const exists = await User.findOne({ email: email.toLowerCase() });
  if (exists) throw ApiError.conflict('This email is already registered');

  const user = await User.create({ name, email, phone, password });

  // Welcome notification
  await Notification.create({
    userId: user._id,
    title: 'Welcome to SkyWays ✈️',
    message: 'Your account is ready. Start exploring flights now!',
    type: 'general',
  });

  sendSuccess(res, 201, 'Account created successfully', {
    user,
    token: generateToken(user._id),
  });
});

// @route POST /api/auth/login
const login = asyncHandler(async (req, res) => {
  const { email, password } = req.body;

  const user = await User.findOne({ email: email.toLowerCase() }).select('+password');
  if (!user || !(await user.matchPassword(password))) {
    throw ApiError.unauthorized('Invalid email or password');
  }

  sendSuccess(res, 200, 'Login successful', {
    user,
    token: generateToken(user._id),
  });
});

// @route POST /api/auth/forgot-password
const forgotPassword = asyncHandler(async (req, res) => {
  const { email } = req.body;

  const user = await User.findOne({ email: email.toLowerCase() });
  // Security: email exist kare ya na kare, same response
  if (user) {
    const otp = Math.floor(100000 + Math.random() * 900000).toString();
    user.resetOtp = otp;
    user.resetOtpExpiry = Date.now() + 10 * 60 * 1000; // 10 min
    await user.save({ validateBeforeSave: false });

    // Production me yahan email service (nodemailer) lagti hai
    console.log(`📧 Reset OTP for ${email}: ${otp}`);
  }

  sendSuccess(res, 200, 'If this email exists, a reset code has been sent');
});

// @route POST /api/auth/reset-password
const resetPassword = asyncHandler(async (req, res) => {
  const { email, otp, newPassword } = req.body;

  const user = await User.findOne({ email: email.toLowerCase() }).select(
    '+resetOtp +resetOtpExpiry'
  );

  if (!user || user.resetOtp !== otp || user.resetOtpExpiry < Date.now()) {
    throw ApiError.badRequest('Invalid or expired reset code');
  }

  user.password = newPassword;
  user.resetOtp = undefined;
  user.resetOtpExpiry = undefined;
  await user.save();

  sendSuccess(res, 200, 'Password reset successfully');
});

// @route GET /api/auth/profile
const getProfile = asyncHandler(async (req, res) => {
  sendSuccess(res, 200, 'Profile fetched', { user: req.user });
});

// @route PUT /api/auth/profile
const updateProfile = asyncHandler(async (req, res) => {
  const user = await User.findById(req.user._id);
  if (!user) throw ApiError.notFound('User not found');

  user.name = req.body.name ?? user.name;
  user.phone = req.body.phone ?? user.phone;
  user.profileImage = req.body.profileImage ?? user.profileImage;

  const updated = await user.save();
  sendSuccess(res, 200, 'Profile updated', { user: updated });
});

// @route PUT /api/auth/change-password
const changePassword = asyncHandler(async (req, res) => {
  const { currentPassword, newPassword } = req.body;

  const user = await User.findById(req.user._id).select('+password');
  if (!(await user.matchPassword(currentPassword))) {
    throw ApiError.badRequest('Current password is incorrect');
  }

  user.password = newPassword;
  await user.save();

  sendSuccess(res, 200, 'Password changed successfully');
});

// @route GET /api/auth/verify-token
const verifyToken = asyncHandler(async (req, res) => {
  // protect middleware pehle hi token verify kar chuka hai
  sendSuccess(res, 200, 'Token is valid', { user: req.user });
});

// @route POST /api/auth/logout
const logout = asyncHandler(async (req, res) => {
  // JWT stateless hai — server par kuch delete nahi hota.
  // Client token hata dega. Ye endpoint audit/analytics ke liye hai.
  sendSuccess(res, 200, 'Logged out successfully');
});

module.exports = {
  register, login, forgotPassword, resetPassword,
  getProfile, updateProfile, changePassword,
  verifyToken,
  logout, 
};