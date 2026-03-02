const User = require('../models/User');
const Expense = require('../models/Expense');
const Income = require('../models/Income');

const getUsers = async (_req, res) => {
  const users = await User.find().select('-password');
  res.json(users);
};

const blockUser = async (req, res) => {
  const { blocked } = req.body;
  const user = await User.findByIdAndUpdate(req.params.id, { blocked }, { new: true }).select('-password');
  res.json(user);
};

const systemStats = async (_req, res) => {
  const [userCount, totalExpense, totalIncome] = await Promise.all([
    User.countDocuments(),
    Expense.aggregate([{ $group: { _id: null, total: { $sum: '$amount' } } }]),
    Income.aggregate([{ $group: { _id: null, total: { $sum: '$amount' } } }])
  ]);
  res.json({
    userCount,
    totalExpense: totalExpense[0]?.total || 0,
    totalIncome: totalIncome[0]?.total || 0
  });
};

module.exports = { getUsers, blockUser, systemStats };
