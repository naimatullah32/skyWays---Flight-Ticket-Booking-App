const Notification = require('../models/notification.model');
const ApiError = require('../utils/apiError');
const asyncHandler = require('../utils/asyncHandler');
const { sendSuccess } = require('../utils/apiResponse');

const getNotifications = asyncHandler(async (req, res) => {
  const notifications = await Notification.find({ userId: req.user._id })
    .sort({ createdAt: -1 })
    .limit(50);

  const unreadCount = await Notification.countDocuments({
    userId: req.user._id,
    read: false,
  });

  sendSuccess(res, 200, 'Notifications fetched', { notifications, unreadCount });
});

const markAsRead = asyncHandler(async (req, res) => {
  const n = await Notification.findOneAndUpdate(
    { _id: req.params.id, userId: req.user._id },
    { read: true },
    { new: true }
  );
  if (!n) throw ApiError.notFound('Notification not found');

  sendSuccess(res, 200, 'Marked as read', { notification: n });
});

const markAllAsRead = asyncHandler(async (req, res) => {
  await Notification.updateMany({ userId: req.user._id, read: false }, { read: true });
  sendSuccess(res, 200, 'All notifications marked as read');
});

const deleteNotification = asyncHandler(async (req, res) => {
  const n = await Notification.findOneAndDelete({
    _id: req.params.id,
    userId: req.user._id,
  });
  if (!n) throw ApiError.notFound('Notification not found');

  sendSuccess(res, 200, 'Notification deleted');
});

const deleteAllNotifications = asyncHandler(async (req, res) => {
  const result = await Notification.deleteMany({ userId: req.user._id });
  sendSuccess(res, 200, 'All notifications cleared', {
    deleted: result.deletedCount,
  });
});



module.exports = { getNotifications, markAsRead, markAllAsRead, deleteNotification, deleteAllNotifications };