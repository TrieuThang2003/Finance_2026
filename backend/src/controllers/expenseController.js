const Expense = require('../models/Expense');

const getExpenses = async (req, res) => {
  const page = Number(req.query.page || 1);
  const limit = Number(req.query.limit || 10);
  const expenses = await Expense.find({ userId: req.user.id })
    .sort({ date: -1 })
    .skip((page - 1) * limit)
    .limit(limit);
  res.json(expenses);
};

const createExpense = async (req, res) => {
  const expense = await Expense.create({ ...req.body, userId: req.user.id });
  res.status(201).json(expense);
};

const updateExpense = async (req, res) => {
  const expense = await Expense.findOneAndUpdate({ _id: req.params.id, userId: req.user.id }, req.body, { new: true });
  res.json(expense);
};

const deleteExpense = async (req, res) => {
  await Expense.findOneAndDelete({ _id: req.params.id, userId: req.user.id });
  res.status(204).send();
};

module.exports = { getExpenses, createExpense, updateExpense, deleteExpense };
