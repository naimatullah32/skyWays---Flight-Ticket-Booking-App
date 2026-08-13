const { validationResult } = require('express-validator');
const ApiError = require('../utils/apiError');

const validate = (req, res, next) => {
  const errors = validationResult(req);
  if (!errors.isEmpty()) {
    // Flutter ko sirf pehla message chahiye
    throw ApiError.badRequest(errors.array()[0].msg);
  }
  next();
};

module.exports = validate;