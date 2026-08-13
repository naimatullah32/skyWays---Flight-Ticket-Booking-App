const express = require('express');
const { body } = require('express-validator');
const ctrl = require('../controllers/auth.controller');
const { protect } = require('../middleware/auth.middleware');
const validate = require('../middleware/validate.middleware');

const router = express.Router();

router.post(
  '/register',
  [
    body('name').trim().isLength({ min: 3 }).withMessage('Name must be at least 3 characters'),
    body('email').isEmail().withMessage('Enter a valid email'),
    body('phone').trim().isLength({ min: 10 }).withMessage('Enter a valid phone number'),
    body('password').isLength({ min: 8 }).withMessage('Password must be at least 8 characters'),
  ],
  validate,
  ctrl.register
);

router.post(
  '/login',
  [
    body('email').isEmail().withMessage('Enter a valid email'),
    body('password').notEmpty().withMessage('Password is required'),
  ],
  validate,
  ctrl.login
);

router.post('/forgot-password',
  [body('email').isEmail().withMessage('Enter a valid email')],
  validate, ctrl.forgotPassword);

router.post('/reset-password',
  [
    body('email').isEmail(),
    body('otp').isLength({ min: 6, max: 6 }).withMessage('Enter the 6-digit code'),
    body('newPassword').isLength({ min: 8 }).withMessage('Password must be at least 8 characters'),
  ],
  validate, ctrl.resetPassword);
  
router.post('/logout', protect, ctrl.logout);
router.get('/profile', protect, ctrl.getProfile);
router.put('/profile', protect, ctrl.updateProfile);
router.get('/verify-token', protect, ctrl.verifyToken);
router.put('/change-password', protect,
  [body('newPassword').isLength({ min: 8 }).withMessage('Password must be at least 8 characters')],
  validate, ctrl.changePassword);



module.exports = router;
