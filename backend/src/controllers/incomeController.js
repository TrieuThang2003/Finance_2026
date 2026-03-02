const Income = require('../models/Income');

const getIncomes = async (req, res) => {
  const incomes = await Income.find({ userId: req.user.id }).sort({ date: -1 });
  res.json(incomes);
};

const createIncome = async (req, res) => {
  const income = await Income.create({ ...req.body, userId: req.user.id });
  res.status(201).json(income);
};

const updateIncome = async (req, res) => {
  const income = await Income.findOneAndUpdate({ _id: req.params.id, userId: req.user.id }, req.body, { new: true });
  res.json(income);
};

const deleteIncome = async (req, res) => {
  await Income.findOneAndDelete({ _id: req.params.id, userId: req.user.id });
  res.status(204).send();
};

module.exports = { getIncomes, createIncome, updateIncome, deleteIncome };
